#!/usr/bin/env bash
#
# Project Blueprint — scaffold generator
#
# Usage:
#   scaffold.sh <target-dir> [project-name] [--mode full|lean]
#
# Modes:
#   full      All 15 document templates and the full agent pack (default).
#   lean      Core documents (12) and core agent pack; skipped documents
#             (05-hld, 06-lld, 10-tdd) are marked N/A in docs/00-index.md.
#
# Creates:
#   README.md, AGENTS.md, .env.example, .gitignore
#   docs/00-index.md ... docs/14-drp.md (Lean skips 05/06/10)
#   docs/agents/00-project-rules.md ... docs/agents/20-roadmap.md (Lean core)
#   docs/checklists/requirements.md, pre-execution.md, web-launch.md
#   docs/design/, docs/phases/
#
# Environment:
#   FORCE=1        Overwrite existing files instead of skipping them.
#   MODE=full|lean Same as --mode (a --mode flag overrides it).

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scaffold.sh <target-dir> [project-name] [--mode full|lean]

Creates the Project Blueprint documentation scaffold in <target-dir>.

Modes:
  full    All 15 document templates and the full agent pack (default).
  lean    Core documents (12) and core agent pack; 05-hld, 06-lld, and
          10-tdd are tracked as N/A in docs/00-index.md. Security gates,
          the operations runbook, and all verification steps stay mandatory.

Environment:
  FORCE=1        Overwrite existing files instead of skipping them.
  MODE=full|lean Same as --mode (a --mode flag overrides it).
EOF
}

MODE="${MODE:-full}"
TARGET=""
PROJECT_NAME=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --mode)
      if [[ $# -lt 2 || -z "$2" ]]; then
        echo "error: --mode requires a value (full or lean)" >&2
        usage >&2
        exit 2
      fi
      MODE="$2"
      shift 2
      ;;
    --mode=*)
      MODE="${1#*=}"
      if [[ -z "$MODE" ]]; then
        echo "error: --mode requires a value (full or lean)" >&2
        exit 2
      fi
      shift
      ;;
    --)
      shift
      while [[ $# -gt 0 ]]; do
        if [[ -z "$TARGET" ]]; then
          TARGET="$1"
        elif [[ -z "$PROJECT_NAME" ]]; then
          PROJECT_NAME="$1"
        else
          echo "error: unexpected argument: $1" >&2
          exit 2
        fi
        shift
      done
      ;;
    -*)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      if [[ -z "$TARGET" ]]; then
        TARGET="$1"
      elif [[ -z "$PROJECT_NAME" ]]; then
        PROJECT_NAME="$1"
      else
        echo "error: unexpected argument: $1" >&2
        exit 2
      fi
      shift
      ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  usage
  exit 0
fi

MODE="$(printf '%s' "$MODE" | tr '[:upper:]' '[:lower:]')"
case "$MODE" in
  full|lean) ;;
  *)
    echo "error: unknown mode '$MODE' (expected: full or lean)" >&2
    usage >&2
    exit 2
    ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
if [[ ! -f "$SKILL_DIR/VERSION" ]]; then
  echo "error: skill VERSION file not found: $SKILL_DIR/VERSION" >&2
  exit 1
fi
SKILL_VERSION="$(tr -d '[:space:]' < "$SKILL_DIR/VERSION")"
if [[ ! "$SKILL_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "error: invalid skill version '$SKILL_VERSION' in $SKILL_DIR/VERSION" >&2
  exit 1
fi
TPL_DIR="$SKILL_DIR/references/document-templates"
VIBE_DIR="$SKILL_DIR/references/vibe-coding"
CHECKLIST_DIR="$SKILL_DIR/references/checklists"
SCAFFOLD_DIR="$SKILL_DIR/references/scaffold"

if [[ ! -d "$TPL_DIR" ]]; then
  echo "error: template directory not found: $TPL_DIR" >&2
  exit 1
fi

if [[ ! -d "$SCAFFOLD_DIR" ]]; then
  echo "error: scaffold directory not found: $SCAFFOLD_DIR" >&2
  exit 1
fi

command -v perl >/dev/null 2>&1 || {
  echo "error: perl is required for placeholder substitution" >&2
  exit 1
}

if [[ -e "$TARGET" && ! -d "$TARGET" ]]; then
  echo "error: target exists and is not a directory: $TARGET" >&2
  exit 2
fi
if [[ "$TARGET" =~ [[:cntrl:]] || -L "${TARGET%/}" ]]; then
  echo "error: target must be a real directory without control characters" >&2
  exit 2
fi
mkdir -p -- "$TARGET"
TARGET="$(cd -- "$TARGET" && pwd -P)"
PROJECT_NAME="${PROJECT_NAME:-$(basename "$TARGET")}"
if [[ "$PROJECT_NAME" =~ [[:cntrl:]] ]]; then
  echo "error: project name must not contain control characters" >&2
  exit 2
fi
DOC_DATE="$(date +%Y-%m-%d)"

safe_assert() {
  local rel="$1" path="$TARGET" part
  local -a parts
  IFS=/ read -r -a parts <<< "$rel"
  for part in "${parts[@]}"; do
    path="$path/$part"
    if [[ "$part" == ".." || -L "$path" ]]; then
      echo "error: refusing traversal or symlink: $rel" >&2
      exit 2
    fi
  done
}
safe_assert "docs/00-index.md"

# Refuse mode drift on rerun; never silently keep a different mode.
if [[ -f "$TARGET/docs/00-index.md" && ! -L "$TARGET/docs/00-index.md" ]]; then
  EXISTING_MODE="$(awk -F'|' '/^\|[[:space:]]*Project mode[[:space:]]*\|/ { gsub(/^[ \t]+|[ \t]+$/, "", $3); print $3; exit }' "$TARGET/docs/00-index.md")"
  case "$EXISTING_MODE" in
    "Full blueprint") EXISTING_LABEL="Full blueprint" ;;
    "Lean mode") EXISTING_LABEL="Lean mode" ;;
    "Custom subset") EXISTING_LABEL="Custom subset" ;;
    *) EXISTING_LABEL="" ;;
  esac
  if [[ "$MODE" == "full" ]]; then REQUESTED_LABEL="Full blueprint"; else REQUESTED_LABEL="Lean mode"; fi
  if [[ -n "$EXISTING_LABEL" && "$EXISTING_LABEL" != "$REQUESTED_LABEL" ]]; then
    {
      echo "error: project at $TARGET uses '$EXISTING_LABEL' but scaffold was asked for '$REQUESTED_LABEL'."
      echo "No files were changed. Mode migration steps:"
      echo "  1. Keep the existing project: rerun with the mode matching '$EXISTING_LABEL' (--mode full for Full blueprint; --mode lean for Lean mode)."
      echo "  2. Lean -> Full: record and get approval for a CR-xx change request in docs/00-index.md, set Project mode to Full blueprint, rerun with --mode full (existing files are skipped, missing documents are added), then update the tracker, §2.6 coverage map, and sign-off rows."
      echo "  3. Full -> Lean or a Custom subset: do not delete existing files; record the approved migration in docs/00-index.md §8, mark only the allowed optional documents (05-hld, 06-lld, 08-api-spec, 09-uiux-spec, 10-tdd) N/A in the tracker and §2.6, and update sign-off rows manually."
      echo "  4. Custom subset: continue manually; scaffold.sh only reruns for Full blueprint or Lean mode without changing the recorded mode."
    } >&2
    exit 1
  fi
fi

ensure_dir() {
  local rel="$1"
  safe_assert "$rel"
  mkdir -p "$TARGET/$rel"
}

# Documents skipped in Lean mode (marked N/A in docs/00-index.md).
LEAN_SKIP_DOCS=" 05-hld.md 06-lld.md 10-tdd.md "
# Agent-pack documents copied in Lean mode (plus docs/agents/README.md).
LEAN_AGENT_DOCS=" README.md 00-project-rules.md 03-orchestrator.md 04-planner-agent.md 12-reporter-agent.md 14-project-memory.md 15-workflow.md 20-roadmap.md "

LAST_RENDERED=0
CREATED_RELS=()
render() {
  # render <source> <destination>
  local src="$1"
  local dest="$2"
  local rel="${dest#"$TARGET"/}"

  safe_assert "$rel"

  if [[ -e "$dest" && "${FORCE:-0}" != "1" ]]; then
    LAST_RENDERED=0
    echo "skip (exists): $dest"
    return 0
  fi

  local name="$PROJECT_NAME"
  if [[ "$rel" == *.md ]]; then name="${PROJECT_NAME//|/\\|}"; fi
  PROJECT_NAME="$name" DOC_DATE="$DOC_DATE" \
    perl -pe 's/\{\{PROJECT_NAME\}\}/$ENV{PROJECT_NAME}/g; s/\{\{DATE\}\}/$ENV{DOC_DATE}/g' "$src" > "$dest"
  if [[ "$rel" == *.md ]]; then
    printf '\n<!-- project-blueprint: v%s -->\n' "$SKILL_VERSION" >> "$dest"
  fi

  LAST_RENDERED=1
  CREATED_RELS+=("$rel")
  echo "create: $dest"
}

ensure_dir "docs"
ensure_dir "docs/phases"
ensure_dir "docs/agents"
ensure_dir "docs/checklists"
ensure_dir "docs/design"

INDEX_CREATED=0
for tpl in "$TPL_DIR"/*.md; do
  base="$(basename "$tpl")"
  if [[ "$MODE" == "lean" && "$LEAN_SKIP_DOCS" == *" $base "* ]]; then
    continue
  fi
  render "$tpl" "$TARGET/docs/$base"
  if [[ "$base" == "00-index.md" && "$LAST_RENDERED" == "1" ]]; then
    INDEX_CREATED=1
  fi
done

if [[ "$INDEX_CREATED" == "1" ]]; then
  INDEX_FILE="$TARGET/docs/00-index.md"
  if [[ "$MODE" == "lean" ]]; then
    perl -pi -e 's/\| Project mode \| \[Fill: Full blueprint \/ Lean mode \/ Custom subset\] \|/| Project mode | Lean mode |/' "$INDEX_FILE"
    perl -pi -e 's/\| (05-hld|06-lld|10-tdd)\.md \| Draft \|/| $1.md | N\/A |/' "$INDEX_FILE"
    perl -pi -e '
      if (/^\| (?:ui-ux-pro-max|security-audit) \|/) { s/\| Not asked \|/| No — lean mode |/; }
      if (/^\| [23] \| `(?:05-hld|06-lld|10-tdd)\.md`/) { s/` \| \|/` | N\/A |/; }
      if (/`docs\/(?:05-hld|06-lld|10-tdd)\.md`/) { s/\| Pending \|$/| N\/A — lean mode |/; }
      if (/`docs\/agents\/(?!README\.md`|00-project-rules\.md`|03-orchestrator\.md`|04-planner-agent\.md`|12-reporter-agent\.md`|14-project-memory\.md`|15-workflow\.md`|20-roadmap\.md`)[^`]+\.md`/) { s/\| Pending \|$/| N\/A — lean mode |/; }
    ' "$INDEX_FILE"
  else
    perl -pi -e 's/\| Project mode \| \[Fill: Full blueprint \/ Lean mode \/ Custom subset\] \|/| Project mode | Full blueprint |/' "$INDEX_FILE"
  fi
fi

if [[ -d "$VIBE_DIR" ]]; then
  for tpl in "$VIBE_DIR"/*.md; do
    base="$(basename "$tpl")"
    if [[ "$MODE" == "lean" ]]; then
      if [[ "$base" == "README.md" ]]; then
        continue
      fi
      if [[ "$LEAN_AGENT_DOCS" != *" $base "* ]]; then
        continue
      fi
    fi
    render "$tpl" "$TARGET/docs/agents/$base"
  done
fi

if [[ "$MODE" == "lean" ]]; then
  render "$SCAFFOLD_DIR/agents-readme-lean.md" "$TARGET/docs/agents/README.md"
fi

if [[ -d "$CHECKLIST_DIR" ]]; then
  for tpl in "$CHECKLIST_DIR"/*.md; do
    render "$tpl" "$TARGET/docs/checklists/$(basename "$tpl")"
  done
fi

for keep in "docs/phases/.gitkeep" "docs/design/.gitkeep"; do
  safe_assert "$keep"
  if [[ ! -e "$TARGET/$keep" ]]; then
    : > "$TARGET/$keep"
  fi
done

render "$SCAFFOLD_DIR/README.md" "$TARGET/README.md"
render "$SCAFFOLD_DIR/AGENTS.md" "$TARGET/AGENTS.md"
render "$SCAFFOLD_DIR/.env.example" "$TARGET/.env.example"
render "$SCAFFOLD_DIR/gitignore" "$TARGET/.gitignore"

printf '%s\n' "${CREATED_RELS[@]+"${CREATED_RELS[@]}"}" | \
  perl -I"$SKILL_DIR/scripts/lib" -MBlueprintManifest=record_scaffold \
  -e 'record_scaffold($ARGV[0], $ARGV[1], $ARGV[2])' "$TARGET" "$MODE" "$SKILL_VERSION"

printf '\nScaffold ready: %s (%s, %s)\n' "$PROJECT_NAME" "$MODE" "$DOC_DATE"
printf 'Scaffold version: v%s (manifest: .project-blueprint.json)\n' "$SKILL_VERSION"
printf 'SKILL_DIR=%q\nPROJECT_DIR=%q\n' "$SKILL_DIR" "$TARGET"
cat <<'EOF'

0. New project: if this directory is not a Git repository yet, initialize it
   before editing so tracked-secret checks and CI work from the start:
   git init && git add -A && git commit -m "chore: scaffold"
   Existing repository: skip this step.
1. Record discovery, existing assets, scope and explicit integration choices in
   docs/00-index.md §1. Start §2.4, §2.6, §6 and project memory now. Fill only
   Stage 1 (index, BRD, PRD). Lean skips 05, 06 and 10 and keeps the runbook.
2. Run both commands before each sign-off. Set STAGE to 1, then 2, 3 and 4.
   STAGE=1
   bash "$SKILL_DIR/scripts/validate-docs.sh" "$PROJECT_DIR" --stage "$STAGE"
   bash "$SKILL_DIR/scripts/review-digest.sh" "$PROJECT_DIR" --stage "$STAGE"
   Record user approval in §2.3 before starting each subsequent stage.
3. For Stage 4 complete the agent pack, root files, phases and reviewer checklist.
   Before Stage 4 approval also run both commands without --stage and review
   full consistency. Leave future evidence marked Not yet due.
4. After Stage 4 approval repeat full consistency before coding. Prepare PRE
   and §2.5 evidence. Use the real phase filename in §4 and the commands below.
   PHASE=phase-01-setup.md
   bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE" --prepare
5. Obtain G1-14 confirmation. Record PRE and §2.5 sign-off, §2.6 and Gate 1
   Passed with the G1-12 report and date. Require READY before coding.
   bash "$SKILL_DIR/scripts/preflight.sh" "$PROJECT_DIR" --phase "$PHASE"
6. Recheck consistency before Gate 2. Complete WR-01 for web UIs.
EOF
