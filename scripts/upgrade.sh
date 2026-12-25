#!/usr/bin/env bash
#
# Project Blueprint — upgrade an existing project to the current templates
#
# Usage:
#   upgrade.sh <project-dir> [--dry-run] [--quiet]
#
# Compares the project's scaffold-managed files with the current templates.
# Files untouched since scaffold (matching .project-blueprint.json hashes) are
# updated in place. Files edited by the user are never overwritten: the new
# template is written next to them as <file>.blueprint-new for manual merge.
# Projects without a manifest (older scaffolds) are treated as customized.
#
# Exit codes:
#   0  upgrade check/apply completed (review *.blueprint-new if reported)
#   1  errors found
#   2  usage error or missing prerequisite

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: upgrade.sh <project-dir> [--dry-run] [--quiet]

Compares a generated Project Blueprint project with the skill's current
templates. Reads docs/00-index.md for the project mode and .project-blueprint.json
for the scaffold version and untouched-file hashes.

  --dry-run   Show what would change and print unified diffs; write nothing.
  --quiet     Suppress up-to-date lines and diffs.

Safety: files matching their scaffold hash are updated in place. User-edited
files and projects without a manifest are never overwritten; the candidate
template is written to <file>.blueprint-new instead. Missing files are only
reported; rerun scaffold.sh if they should be added.
EOF
}

if [[ $# -eq 0 || "$1" == "--help" || "$1" == "-h" ]]; then
  usage
  exit 0
fi
command -v perl >/dev/null || { echo "error: perl is required" >&2; exit 2; }
SCRIPT_DIR="$(cd -- "$(dirname "$0")" && pwd -P)"
exec perl -I"$SCRIPT_DIR/lib" "$SCRIPT_DIR/lib/upgrade_project.pl" "$@"
