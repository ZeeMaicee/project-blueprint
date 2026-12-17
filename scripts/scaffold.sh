#!/usr/bin/env bash
#
# Project Blueprint — scaffold generator
#
# Usage:
#   scaffold.sh <target-dir> [project-name]
#
# Creates:
#   README.md
#   docs/00-index.md ... docs/14-drp.md
#   docs/agents/00-project-rules.md ... docs/agents/20-roadmap.md
#   docs/checklists/requirements.md
#   docs/checklists/pre-execution.md
#   docs/checklists/web-launch.md
#   docs/design/            (optional existing-design references)
#   docs/phases/
#   AGENTS.md
#   .env.example
#   .gitignore
#
# Environment:
#   FORCE=1   Overwrite existing files instead of skipping them.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scaffold.sh <target-dir> [project-name]

Creates the Project Blueprint documentation scaffold in <target-dir>.

Environment:
  FORCE=1   Overwrite existing files instead of skipping them.
EOF
}

case "${1:-}" in
  -h|--help|"")
    usage
    exit 0
    ;;
esac

TARGET="$1"
PROJECT_NAME="${2:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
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

mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"
PROJECT_NAME="${PROJECT_NAME:-$(basename "$TARGET")}"
DOC_DATE="$(date +%Y-%m-%d)"

render() {
  # render <source> <destination>
  local src="$1"
  local dest="$2"

  if [[ -e "$dest" && "${FORCE:-0}" != "1" ]]; then
    echo "skip (exists): $dest"
    return 0
  fi

  PROJECT_NAME="$PROJECT_NAME" DOC_DATE="$DOC_DATE" \
    perl -pe 's/\{\{PROJECT_NAME\}\}/$ENV{PROJECT_NAME}/g; s/\{\{DATE\}\}/$ENV{DOC_DATE}/g' "$src" > "$dest"

  echo "create: $dest"
}

mkdir -p "$TARGET/docs/phases"
mkdir -p "$TARGET/docs/agents"
mkdir -p "$TARGET/docs/checklists"
mkdir -p "$TARGET/docs/design"

for tpl in "$TPL_DIR"/*.md; do
  render "$tpl" "$TARGET/docs/$(basename "$tpl")"
done

if [[ -d "$VIBE_DIR" ]]; then
  for tpl in "$VIBE_DIR"/*.md; do
    render "$tpl" "$TARGET/docs/agents/$(basename "$tpl")"
  done
fi

if [[ -d "$CHECKLIST_DIR" ]]; then
  for tpl in "$CHECKLIST_DIR"/*.md; do
    render "$tpl" "$TARGET/docs/checklists/$(basename "$tpl")"
  done
fi

if [[ ! -e "$TARGET/docs/phases/.gitkeep" ]]; then
  : > "$TARGET/docs/phases/.gitkeep"
fi

if [[ ! -e "$TARGET/docs/design/.gitkeep" ]]; then
  : > "$TARGET/docs/design/.gitkeep"
fi

render "$SCAFFOLD_DIR/README.md" "$TARGET/README.md"
render "$SCAFFOLD_DIR/AGENTS.md" "$TARGET/AGENTS.md"
render "$SCAFFOLD_DIR/.env.example" "$TARGET/.env.example"
render "$SCAFFOLD_DIR/gitignore" "$TARGET/.gitignore"

cat <<EOF

Scaffold ready: $TARGET
Project name : $PROJECT_NAME
Date         : $DOC_DATE

Next steps:
  1. Record existing design, architecture docs, and code sources (or "None — new project")
     and fill the "Project brief" and "Scope boundaries" (1.1) in docs/00-index.md.
  2. Complete the documents in order (01-brd -> 14-drp).
  3. Complete the vibe coding pack in docs/agents/ (start with 00-project-rules.md;
     record initial decisions and the first handoff in 14-project-memory.md).
  4. Run clarify and consistency checks before asking for user sign-off.
  5. Create docs/phases/phase-NN-*.md and update the trackers.
  6. Complete docs/checklists/pre-execution.md, get the user to confirm G1-14,
     and run scripts/preflight.sh <project-dir> before the first line of code.
  7. For projects with a web UI, complete docs/checklists/web-launch.md (WR-01)
     before deploy (Gate 2); mark it N/A for projects with no web UI.
EOF
