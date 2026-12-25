#!/usr/bin/env bash
#
# Project Blueprint — installation and project health check
#
# Usage:
#   doctor.sh [--help] [project-dir]

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: doctor.sh [project-dir]

Checks the Project Blueprint installation: required commands (bash, perl, git),
VERSION, skill files, templates, checklists, helper scripts, and the optional
/project-blueprint command. When [project-dir] is given, also checks whether
the project is scaffolded, reports its mode and output language, and runs
validate-docs.sh in quiet mode.

Exit code 0 = healthy (and project valid, if given), 1 = problems found,
2 = usage error.
EOF
}

PROJECT=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      if [[ -n "$PROJECT" ]]; then
        echo "error: unexpected argument: $1" >&2
        usage >&2
        exit 2
      fi
      PROJECT="$1"
      ;;
  esac
  shift
done

SCRIPT_DIR="$(cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
SKILL_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
failures=0

ok() { printf 'ok:   %s\n' "$*"; }
fail() {
  failures=$((failures + 1))
  printf 'FAIL: %s\n' "$*"
}

check_cmd() {
  local label="$1" name="$2"
  if command -v "$name" >/dev/null 2>&1; then
    ok "$label: $name found"
  else
    fail "$label: $name not found"
  fi
}

check_file() {
  local label="$1" path="$2"
  if [[ -f "$path" ]]; then
    ok "$label"
  else
    fail "$label (missing: ${path#"$SKILL_DIR"/})"
  fi
}

check_run() {
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    ok "$label"
  else
    fail "$label"
  fi
}

echo "== Installation =="
check_cmd "required command" bash
check_cmd "required command" perl
check_cmd "required command" git

check_file "VERSION present" "$SKILL_DIR/VERSION"
if [[ -f "$SKILL_DIR/VERSION" ]]; then
  version_value="$(tr -d '[:space:]' < "$SKILL_DIR/VERSION")"
  if [[ "$version_value" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    ok "version: v$version_value"
  else
    fail "VERSION is not a semantic version: '$version_value'"
  fi
fi

check_file "SKILL.md present" "$SKILL_DIR/SKILL.md"
if [[ -f "$SKILL_DIR/SKILL.md" ]] && [[ "$(head -n 1 "$SKILL_DIR/SKILL.md")" == "---" ]] &&
   grep -q '^name: project-blueprint$' "$SKILL_DIR/SKILL.md"; then
  ok "SKILL.md has valid frontmatter"
else
  fail "SKILL.md frontmatter is missing or invalid"
fi

check_file "slash command file present" "$SKILL_DIR/commands/project-blueprint.md"
if [[ -f "$SKILL_DIR/commands/project-blueprint.md" ]] && grep -qF "\$ARGUMENTS" "$SKILL_DIR/commands/project-blueprint.md"; then
  ok "slash command forwards \$ARGUMENTS"
else
  fail "slash command does not forward \$ARGUMENTS"
fi

for helper in scaffold validate-docs review-digest preflight upgrade trace-report doctor; do
  check_file "script present: $helper.sh" "$SCRIPT_DIR/$helper.sh"
  if [[ -f "$SCRIPT_DIR/$helper.sh" ]]; then
    check_run "shell syntax: $helper.sh" bash -n "$SCRIPT_DIR/$helper.sh"
  fi
done

for helper in BlueprintScan.pm BlueprintManifest.pm scan_docs.pl preflight_checks.pl upgrade_project.pl trace_report.pl; do
  check_file "Perl helper present: $helper" "$SCRIPT_DIR/lib/$helper"
  if [[ -f "$SCRIPT_DIR/lib/$helper" ]]; then
    check_run "Perl syntax: $helper" perl -I"$SCRIPT_DIR/lib" -c "$SCRIPT_DIR/lib/$helper"
  fi
done

shopt -s nullglob
templates=("$SKILL_DIR"/references/document-templates/[0-9][0-9]-*.md)
shopt -u nullglob
if [[ ${#templates[@]} -eq 15 ]]; then
  ok "document templates: 15 found"
else
  fail "document templates: expected 15, found ${#templates[@]}"
fi

vibe_count=0
if [[ -d "$SKILL_DIR/references/vibe-coding" ]]; then
  vibe_count="$(find "$SKILL_DIR/references/vibe-coding" -maxdepth 1 -type f -name '*.md' | wc -l | tr -d ' ')"
fi
if [[ "$vibe_count" == "22" ]]; then
  ok "vibe coding templates: 22 found (README + 21 documents)"
else
  fail "vibe coding templates: expected 22, found $vibe_count"
fi

checklist_count=0
if [[ -d "$SKILL_DIR/references/checklists" ]]; then
  checklist_count="$(find "$SKILL_DIR/references/checklists" -maxdepth 1 -type f -name '*.md' | wc -l | tr -d ' ')"
fi
if [[ "$checklist_count" == "3" ]]; then
  ok "checklist templates: 3 found"
else
  fail "checklist templates: expected 3, found $checklist_count"
fi

for required in AGENTS.md README.md agents-readme-lean.md .env.example gitignore; do
  check_file "scaffold file present: $required" "$SKILL_DIR/references/scaffold/$required"
done

check_file "glossary present" "$SKILL_DIR/references/glossary.md"
check_file "quick start present" "$SKILL_DIR/QUICKSTART.md"
check_file "worked example present" "$SKILL_DIR/examples/link-checker/docs/00-index.md"
check_file "examples index present" "$SKILL_DIR/examples/README.md"

if [[ -n "$PROJECT" ]]; then
  echo
  echo "== Project =="
  if [[ ! -d "$PROJECT" ]]; then
    echo "error: project directory not found: $PROJECT" >&2
    exit 2
  fi
  PROJECT_ABS="$(cd -- "$PROJECT" && pwd -P)"
  echo "Path: $PROJECT_ABS"
  if [[ -f "$PROJECT_ABS/docs/00-index.md" ]]; then
    ok "docs/00-index.md present"
    mode_value="$(perl -I"$SCRIPT_DIR/lib" -MBlueprintScan=read_project_mode \
      -e 'my ($v) = read_project_mode($ARGV[0]); print $v' "$PROJECT_ABS")"
    mode_state="$(perl -I"$SCRIPT_DIR/lib" -MBlueprintScan=read_project_mode \
      -e 'my (undef, $s) = read_project_mode($ARGV[0]); print $s' "$PROJECT_ABS")"
    case "$mode_state:$mode_value" in
      ok:full) ok "project mode: Full blueprint" ;;
      ok:lean) ok "project mode: Lean mode" ;;
      ok:custom) ok "project mode: Custom subset" ;;
      *) fail "project mode row in docs/00-index.md is $mode_state (expected Full blueprint, Lean mode, or Custom subset)" ;;
    esac
    language_value="$(perl -I"$SCRIPT_DIR/lib" -MBlueprintScan=read_output_language \
      -e 'my ($v) = read_output_language($ARGV[0]); print $v' "$PROJECT_ABS")"
    language_state="$(perl -I"$SCRIPT_DIR/lib" -MBlueprintScan=read_output_language \
      -e 'my (undef, $s) = read_output_language($ARGV[0]); print $s' "$PROJECT_ABS")"
    if [[ "$language_state" == "ok" ]]; then
      ok "output language: $language_value"
    else
      fail "output language row in docs/00-index.md is $language_state (expected Bahasa Indonesia or English)"
    fi
    if validate_out="$(bash "$SCRIPT_DIR/validate-docs.sh" "$PROJECT_ABS" --quiet 2>&1)"; then
      ok "validate-docs: PASS"
    else
      fail "validate-docs: FAIL"
      printf '%s\n' "$validate_out" | sed 's/^/  /'
    fi
    echo "hint: open $PROJECT_ABS/docs/00-index.md to see the next pending stage or gate."
  else
    fail "docs/00-index.md present (project is not scaffolded yet)"
    echo "hint: run scripts/scaffold.sh \"$PROJECT_ABS\" \"Project Name\" --mode lean"
  fi
fi

echo
if [[ "$failures" -eq 0 ]]; then
  echo "Result: OK"
  exit 0
fi
echo "Result: FAIL ($failures problem(s))"
exit 1
