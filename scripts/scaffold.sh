#!/usr/bin/env bash
#
# Project Blueprint — scaffold generator
#
# Usage:
#   scaffold.sh <target-dir> [project-name]
#
# Creates:
#   docs/00-index.md ... docs/14-drp.md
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

for tpl in "$TPL_DIR"/*.md; do
  render "$tpl" "$TARGET/docs/$(basename "$tpl")"
done

if [[ ! -e "$TARGET/docs/phases/.gitkeep" ]]; then
  : > "$TARGET/docs/phases/.gitkeep"
fi

render "$SCAFFOLD_DIR/AGENTS.md" "$TARGET/AGENTS.md"
render "$SCAFFOLD_DIR/.env.example" "$TARGET/.env.example"
render "$SCAFFOLD_DIR/gitignore" "$TARGET/.gitignore"

cat <<EOF

Scaffold ready: $TARGET
Project name : $PROJECT_NAME
Date         : $DOC_DATE

Next steps:
  1. Fill the "Project brief" section in docs/00-index.md.
  2. Complete the documents in order (01-brd -> 14-drp).
  3. Create docs/phases/phase-NN-*.md and update the trackers.
EOF
