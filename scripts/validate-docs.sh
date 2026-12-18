#!/usr/bin/env bash
#
# Project Blueprint — deterministic document validator
#
# Usage:
#   validate-docs.sh <project-dir> [--quiet] [--stage <1-4>] [--include <path>]... [--exclude <glob>]...
#
# Exit codes:
#   0  no errors (warnings allowed)
#   1  errors found
#   2  usage error or missing prerequisite
#
# Deterministic checks:
#   - project mode from 00-index.md (Full blueprint / Lean mode / Custom subset);
#     only mode-appropriate optional documents may be marked N/A in the §3 tracker
#   - required project files for the requested stage/mode manifest exist
#   - required documents cannot be hidden by --exclude or .blueprintignore
#   - no unresolved placeholders or malformed markers outside code fences/inline code
#   - balanced CommonMark fences; relative Markdown links resolve
#   - required content anchors for documents due through the selected stage
#   - secrets hygiene: .env-style files untracked, ignore rules verified with Git
#
# Markdown scan scope (see scripts/lib/BlueprintScan.pm):
#   - default: docs/ plus scaffold-marked root README.md and AGENTS.md
#   - --stage <1-4>: cumulative blueprint manifest through that stage
#   - --include <path>: validate an extra project-relative file or directory
#   - --exclude <glob>: skip matching paths (required documents are protected)

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: validate-docs.sh <project-dir> [--quiet] [--stage <1-4>] [--include <path>]... [--exclude <glob>]...

Deterministic document checks for a generated Project Blueprint project.
Exit code 0 = no errors, 1 = errors found, 2 = usage error.

Options:
  --quiet            Print only errors and warnings.
  --stage <1-4>      Validate the cumulative blueprint manifest through that
                     sign-off stage (existence, content anchors, Markdown).
  --include <path>   Validate an extra project-relative file or directory
                     (repeatable), e.g. legacy Markdown outside docs/.
  --exclude <glob>   Skip matching project-relative paths (repeatable);
                     .blueprintignore at the project root is also applied.
                     Required documents for the selected stage/mode are never skipped.

Scan scope: docs/ plus scaffold-marked root README.md and AGENTS.md by default.
Repo-owned Markdown (CHANGELOG.md, vendor/, legacy docs) is not scanned.
EOF
}

if [[ $# -eq 0 || "$1" == --help || "$1" == -h ]]; then
  usage
  exit 0
fi
command -v perl >/dev/null || { echo "error: perl is required" >&2; exit 2; }
SCRIPT_DIR="$(cd -- "$(dirname "$0")" && pwd -P)"
exec perl -I"$SCRIPT_DIR/lib" "$SCRIPT_DIR/lib/scan_docs.pl" validate "$@"
