#!/usr/bin/env bash
#
# Project Blueprint — traceability report
#
# Usage:
#   trace-report.sh <project-dir> [--strict] [--quiet]
#
# Read-only checks across the canonical requirement documents, test plan, and
# phase files:
#   - every FR (PRD/SRS) is traced by at least one phase task ([FR-xx])
#   - every phase task trace tag points to a defined requirement or phase AC/SC
#   - every phase AC/SC is mapped to a task trace or a verification evidence row
#   - test cases reference defined requirements
#   - file paths cited in completed verification evidence rows exist
# Warnings (FR listed in only one document, NFR without task/test, unlinked BR)
# fail only with --strict.
#
# Exit codes:
#   0  no errors, 1  errors found, 2  usage error or missing prerequisite

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: trace-report.sh <project-dir> [--strict] [--quiet]

Prints the requirement → phase task → acceptance/security criterion → test
case → evidence matrix and fails on traceability gaps.

  --strict   Treat warnings as errors.
  --quiet    Print only warnings, errors, summary, and result.

Run after Stage 3/4 and before closeout; pair with validate-docs.sh and
preflight.sh --closeout.
EOF
}

if [[ $# -eq 0 || "$1" == "--help" || "$1" == "-h" ]]; then
  usage
  exit 0
fi
command -v perl >/dev/null || { echo "error: perl is required" >&2; exit 2; }
SCRIPT_DIR="$(cd -- "$(dirname "$0")" && pwd -P)"
exec perl -I"$SCRIPT_DIR/lib" "$SCRIPT_DIR/lib/trace_report.pl" "$@"
