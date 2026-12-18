#!/usr/bin/env bash
#
# Project Blueprint — review digest
#
# Usage:
#   review-digest.sh <project-dir> [--stage <1-4>] [--include <path>]... [--exclude <glob>]...
#
# Prints every [ASSUMPTION: ...], [NEEDS CLARIFICATION: ...], and unresolved
# placeholder ([Fill], [Fill: ...], {{NAME}}, TODO, TBD) found in the
# blueprint's Markdown files, outside code fences and inline code, with file
# and line references. Uses the same scope and parser as validate-docs.sh.
#
# Exit codes:
#   0  digest printed (even when markers are found)
#   1  scope or read errors (hidden required document, unreadable file, invalid N/A)
#   2  usage error or missing prerequisite

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: review-digest.sh <project-dir> [--stage <1-4>] [--include <path>]... [--exclude <glob>]...

Lists [ASSUMPTION], [NEEDS CLARIFICATION], and unresolved placeholder markers
across the blueprint's Markdown files so the user can confirm them before each
stage sign-off (docs/00-index.md §2.3–§2.4 and §2.6 coverage map).

Scope: docs/ plus scaffold-marked root README.md and AGENTS.md by default.
Repo-owned files (CHANGELOG.md, vendor/, legacy docs) are ignored unless
included with --include.

Options:
  --stage <1-4>      Scan the cumulative blueprint manifest through that stage.
  --include <path>   Add a project-relative file or directory (repeatable).
  --exclude <glob>   Skip matching paths (repeatable); .blueprintignore is also
                     read from the project root. Required documents are protected.
EOF
}

if [[ $# -eq 0 || "$1" == --help || "$1" == -h ]]; then
  usage
  exit 0
fi
command -v perl >/dev/null || { echo "error: perl is required" >&2; exit 2; }
SCRIPT_DIR="$(cd -- "$(dirname "$0")" && pwd -P)"
exec perl -I"$SCRIPT_DIR/lib" "$SCRIPT_DIR/lib/scan_docs.pl" digest "$@"
