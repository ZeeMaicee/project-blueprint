#!/usr/bin/env bash
#
# Project Blueprint — deterministic execution-readiness preflight
#
# Usage:
#   preflight.sh <project-dir> [--phase <file>] [--prepare] [--closeout] [--quiet]
#
# Exit codes:
#   0  ready for Phase 4 (final), closeout ready (--closeout), or preparation checks pass with --prepare
#   1  not ready (errors found)
#   2  usage error or missing prerequisite (including a missing validator)
#
# The final run is the blocking check before the first line of code. It
# verifies the staged sign-off records, required answers, execution
# readiness, coverage map, and Gate 1 evidence. --prepare runs the same
# deterministic checks before the user is asked to confirm G1-14 and before
# Gate 1 is recorded Passed; only the not-yet-due user confirmation fields
# (§2.5, pre-execution User row, and Gate 1 status) may still be pending.
# --closeout is run after the last phase: it verifies every phase is Done with
# complete tasks and evidence, the latest session handoff covers the last
# completed phase, local web-launch evidence exists for web UIs, and Gate 1 is
# still Passed. Gate 2 and Gate 3 remain separate deploy gates.
#
# This script checks deterministic records only. It never replaces the user's
# sign-off or the agent's substantive review.

set -euo pipefail

ERRORS=0
WARNINGS=0
QUIET=0
PREPARE=0
CLOSEOUT=0
PHASE_ARG=""

usage() {
  cat <<'EOF'
Usage: preflight.sh <project-dir> [--phase <file>] [--prepare | --closeout] [--quiet]

Checks that a generated project is ready for Phase 4 (first line of code), or
ready for deploy review with --closeout after the last phase is Done.
Exit code 0 = ready, 1 = errors found, 2 = usage error or missing prerequisite.

Options:
  --phase <file>  Canonical phase file inside the project: either
                  docs/phases/phase-NN-slug.md or its file name phase-NN-slug.md.
                  Defaults to the only phase file, or the unique one marked
                  In progress. Its file and status must agree with index §4.
                  Not used with --closeout.
  --prepare       Preparation run after Stage 4 approval: everything is checked
                  except the final user confirmation fields (§2.5, the User
                  (confirmed) row in the pre-execution checklist) and Gate 1
                  being Passed with G1-12 evidence.
  --closeout      Post-implementation run after every phase is Done: checks all
                  phase files and §4 rows, checked tasks and acceptance items,
                  verification evidence, handoff freshness, and web-launch
                  coverage. Does not pass Gate 2 or Gate 3.
  --quiet         Suppress ok lines; print errors, warnings, and the result.

Final readiness requires: validator passes; all four stage approvals and all
applicable document sign-offs are Approved/Verified with approver and date;
§2.4 decisions are initialed and dated; §2.6 coverage has no Pending due rows;
the pre-execution checklist (all 28 PRE items) and reviewer checklist are
checked and signed; §2.5 and Gate 1 are confirmed with evidence; and the active
phase is valid, not Blocked/Done, with complete traceable tasks.

Closeout readiness requires: validator passes; every phase row and phase file
is Done with Started/Completed dates and evidence; every task, acceptance
criterion and security check is checked; no open convergence task remains;
the latest session handoff is not older than the last completed phase; local
web-launch evidence is recorded (or N/A — no web UI); and Gate 1 is Passed.
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 0
fi

case "$1" in
  -h|--help)
    usage
    exit 0
    ;;
esac

TARGET="$1"
shift

while [[ $# -gt 0 ]]; do
  case "$1" in
    --phase)
      if [[ $# -lt 2 || -z "$2" ]]; then
        echo "error: --phase requires a non-empty canonical phase file (docs/phases/phase-*.md)" >&2
        exit 2
      fi
      PHASE_ARG="$2"
      shift 2
      ;;
    --phase=*)
      PHASE_ARG="${1#*=}"
      if [[ -z "$PHASE_ARG" ]]; then
        echo "error: --phase requires a non-empty canonical phase file (docs/phases/phase-*.md)" >&2
        exit 2
      fi
      shift
      ;;
    --prepare)
      PREPARE=1
      shift
      ;;
    --closeout)
      CLOSEOUT=1
      shift
      ;;
    --quiet)
      QUIET=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ "$PREPARE" == "1" && "$CLOSEOUT" == "1" ]]; then
  echo "error: --prepare and --closeout cannot be combined" >&2
  exit 2
fi
if [[ "$CLOSEOUT" == "1" && -n "$PHASE_ARG" ]]; then
  echo "error: --closeout checks every phase; do not pass --phase" >&2
  exit 2
fi

if [[ ! -d "$TARGET" || "$TARGET" =~ [[:cntrl:]] ]]; then
  echo "error: project directory not found: $TARGET" >&2
  exit 2
fi

TARGET="$(cd -- "$TARGET" && pwd -P)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ ! -f "$SCRIPT_DIR/validate-docs.sh" ]]; then
  echo "error: required validator not found next to preflight.sh: $SCRIPT_DIR/validate-docs.sh" >&2
  exit 2
fi
if [[ ! -f "$SCRIPT_DIR/lib/preflight_checks.pl" ]]; then
  echo "error: required helper not found: $SCRIPT_DIR/lib/preflight_checks.pl" >&2
  exit 2
fi
command -v perl >/dev/null 2>&1 || {
  echo "error: perl is required" >&2
  exit 2
}

error() {
  ERRORS=$((ERRORS + 1))
  printf 'ERROR: %s\n' "$*"
}

warn() {
  WARNINGS=$((WARNINGS + 1))
  printf 'WARN:  %s\n' "$*"
}

ok() {
  if [[ "$QUIET" != "1" ]]; then
    printf 'ok:    %s\n' "$*"
  fi
}

# Resolve the active phase strictly inside $TARGET/docs/phases. Never consult
# the current working directory and never follow a symlink.
PHASE_REL=""
PHASE_DIR="$TARGET/docs/phases"
if [[ -n "$PHASE_ARG" ]]; then
  case "$PHASE_ARG" in
    *[[:cntrl:]]*|*\\*)
      echo "error: --phase contains unsupported characters: $PHASE_ARG" >&2
      exit 2
      ;;
  esac
  if [[ "$PHASE_ARG" == /* || "$PHASE_ARG" == "~"* ]]; then
    echo "error: --phase must be project-relative inside docs/phases: $PHASE_ARG" >&2
    exit 2
  fi
  phase_base="$PHASE_ARG"
  case "$PHASE_ARG" in
    */*)
      if [[ "$PHASE_ARG" == docs/phases/* ]]; then
        phase_base="${PHASE_ARG#docs/phases/}"
      else
        echo "error: --phase must be docs/phases/phase-*.md or phase-*.md: $PHASE_ARG" >&2
        exit 2
      fi
      ;;
  esac
  if [[ -z "$phase_base" || "$phase_base" == */* || "$phase_base" == . || "$phase_base" == .. || ! "$phase_base" =~ ^phase-[0-9]{2,}-.+\.md$ ]]; then
    echo "error: --phase must name a canonical phase-*.md file in docs/phases: $PHASE_ARG" >&2
    exit 2
  fi
  if [[ -L "$TARGET/docs" || -L "$PHASE_DIR" || -L "$PHASE_DIR/$phase_base" || ! -f "$PHASE_DIR/$phase_base" ]]; then
    echo "error: phase file is not a regular file directly under docs/phases/: $PHASE_ARG" >&2
    exit 2
  fi
  PHASE_REL="docs/phases/$phase_base"
fi

echo "== Document validation =="
V_RC=0
V_OUT="$(bash "$SCRIPT_DIR/validate-docs.sh" "$TARGET" --quiet 2>&1)" || V_RC=$?
while IFS= read -r line; do
  case "$line" in
    WARN:*) warn "validate-docs: ${line#WARN:  }" ;;
    ERROR:*) error "validate-docs: ${line#ERROR: }" ;;
  esac
done <<< "$V_OUT"
if [[ "$V_RC" -eq 1 ]]; then
  if [[ "$ERRORS" -eq 0 ]]; then printf '%s\n' "$V_OUT" >&2; fi
  echo "Result: NOT READY"
  exit 1
elif [[ "$V_RC" -ne 0 ]]; then
  printf 'error: validate-docs.sh could not run (exit %s)\n%s\n' "$V_RC" "$V_OUT" >&2
  exit 2
fi
ok "validate-docs.sh reports no errors"

echo "== Readiness records =="
exec perl -I"$SCRIPT_DIR/lib" "$SCRIPT_DIR/lib/preflight_checks.pl" \
  "$TARGET" "$PHASE_REL" "$PREPARE" "$QUIET" "$WARNINGS" "$CLOSEOUT"
