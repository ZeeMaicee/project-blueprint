#!/usr/bin/env bash
#
# Project Blueprint — review digest
#
# Usage:
#   review-digest.sh <project-dir> [--stage <1-4>] [--include <path>]... [--exclude <glob>]...
#
# Prints every [ASSUMPTION: ...], [NEEDS CLARIFICATION: ...], and unresolved
# placeholder ([Fill...], {{NAME}}, TODO, TBD) found in the blueprint's Markdown
# files, outside code fences and inline code, with file and line references.
# Use it to fill docs/00-index.md §2.4 Decisions to confirm and to verify that
# nothing is silently guessed before each stage sign-off.
#
# Scan scope (see scripts/lib/BlueprintScan.pm):
#   - default: docs/ plus root README.md and AGENTS.md only when they carry the
#     scaffold marker <!-- project-blueprint:scaffold -->. Repo-owned Markdown
#     (CHANGELOG.md, vendor/, legacy docs) is not scanned.
#   - --stage <1-4>: cumulative blueprint documents through that sign-off stage.
#   - --include <path>: add a project-relative file or directory (repeatable),
#     e.g. a legacy Markdown file outside docs/.
#   - --exclude <glob>: skip matching project-relative paths (repeatable);
#     patterns in .blueprintignore at the project root are also applied to all
#     files, including includes.
#   - docs/design/* and common vendor/build directories are skipped by default.
#     Glob: '*' matches any characters including '/', '?' matches one character.
#
# Exit codes:
#   0  digest printed (even when markers are found)
#   2  usage error or missing prerequisite

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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
  --stage <1-4>      Scan cumulative blueprint documents through that stage.
  --include <path>   Add a project-relative file or directory (repeatable).
  --exclude <glob>   Skip matching paths (repeatable); .blueprintignore is also
                     read from the project root. Excludes also win over includes.
EOF
}

if [[ $# -eq 0 ]]; then
  usage
  exit 0
fi

TARGET=""
STAGE=""
INCLUDES=""
EXCLUDES=""

add_pattern() {
  local var="$1"
  local value="$2"
  if [[ -z "${!var}" ]]; then
    printf -v "$var" '%s' "$value"
  else
    printf -v "$var" '%s\n%s' "${!var}" "$value"
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --stage)
      [[ $# -ge 2 ]] || {
        echo "error: --stage requires a value (1-4)" >&2
        exit 2
      }
      STAGE="$2"
      shift 2
      ;;
    --stage=*)
      STAGE="${1#*=}"
      shift
      ;;
    --include)
      [[ $# -ge 2 ]] || {
        echo "error: --include requires a path" >&2
        exit 2
      }
      add_pattern INCLUDES "$2"
      shift 2
      ;;
    --include=*)
      add_pattern INCLUDES "${1#*=}"
      shift
      ;;
    --exclude)
      [[ $# -ge 2 ]] || {
        echo "error: --exclude requires a glob" >&2
        exit 2
      }
      add_pattern EXCLUDES "$2"
      shift 2
      ;;
    --exclude=*)
      add_pattern EXCLUDES "${1#*=}"
      shift
      ;;
    -*)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      if [[ -z "$TARGET" ]]; then
        TARGET="$1"
        shift
      else
        echo "error: unexpected argument: $1" >&2
        usage >&2
        exit 2
      fi
      ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  echo "error: project directory is required" >&2
  usage >&2
  exit 2
fi

if [[ -n "$STAGE" && ! "$STAGE" =~ ^[1-4]$ ]]; then
  echo "error: unknown stage '$STAGE' (expected 1-4)" >&2
  exit 2
fi

if [[ ! -d "$TARGET" ]]; then
  echo "error: project directory not found: $TARGET" >&2
  exit 2
fi

if ! command -v perl >/dev/null 2>&1; then
  echo "error: perl is required" >&2
  exit 2
fi

TARGET="$(cd "$TARGET" && pwd)"
LIST_FILE="$(mktemp "${TMPDIR:-/tmp}/pb-digest.XXXXXX")"
trap 'rm -f "$LIST_FILE"' EXIT

if ! PB_TARGET="$TARGET" PB_STAGE="$STAGE" PB_INCLUDES="$INCLUDES" PB_EXCLUDES="$EXCLUDES" \
  perl -I"$SCRIPT_DIR/lib" -MBlueprintScan -e '
    my @includes = length($ENV{PB_INCLUDES} // "") ? split(/\n/, $ENV{PB_INCLUDES}) : ();
    my @excludes = length($ENV{PB_EXCLUDES} // "") ? split(/\n/, $ENV{PB_EXCLUDES}) : ();
    my $stage = length($ENV{PB_STAGE} // "") ? $ENV{PB_STAGE} : undef;
    my @files = BlueprintScan::blueprint_markdown_files(
      $ENV{PB_TARGET},
      stage    => $stage,
      includes => \@includes,
      excludes => \@excludes,
    );
    print "$_\n" for @files;
  ' >"$LIST_FILE"; then
  echo "error: could not determine the review digest scope" >&2
  exit 2
fi

PB_TARGET="$TARGET" PB_LIST_FILE="$LIST_FILE" PB_STAGE="$STAGE" \
PB_INCLUDES="$INCLUDES" PB_EXCLUDES="$EXCLUDES" \
perl - <<'PERL'
use strict;
use warnings;

my $target = $ENV{PB_TARGET};
my $list_file = $ENV{PB_LIST_FILE};
my $stage = $ENV{PB_STAGE} // '';
my $includes = $ENV{PB_INCLUDES} // '';
my $excludes = $ENV{PB_EXCLUDES} // '';

my @files;
open my $lfh, '<', $list_file or die "error: cannot read file list: $!\n";
while (my $rel = <$lfh>) {
    chomp $rel;
    push @files, $rel if length $rel;
}
close $lfh;

my (@assumptions, @clarifications, @placeholders);

for my $rel (@files) {
    my $abs = "$target/$rel";
    open my $fh, '<', $abs or next;
    my $fence = 0;
    my $line_no = 0;
    while (my $line = <$fh>) {
        $line_no++;
        if ($line =~ /^\s*(?:```|~~~)/) {
            $fence = !$fence;
            next;
        }
        next if $fence;
        $line =~ s/`[^`]*`//g;
        while ($line =~ /(\[ASSUMPTION:[^\]]*\])/g) {
            push @assumptions, "$rel:$line_no: $1";
        }
        while ($line =~ /(\[NEEDS CLARIFICATION:[^\]]*\])/g) {
            push @clarifications, "$rel:$line_no: $1";
        }
        while ($line =~ /(\[Fill(?::[^\]]*)?\]|\{\{[A-Z0-9_]+\}\}|\bTODO\b|\bTBD\b)/g) {
            push @placeholders, "$rel:$line_no: $1";
        }
    }
    close $fh;
}

my $count = scalar @files;
print "Review digest — $target\n";
if ($stage ne '') {
    print "Scope: cumulative blueprint documents through Stage $stage";
} else {
    print "Scope: blueprint Markdown (docs/ + scaffold-marked README.md/AGENTS.md)";
}
my @extras;
push @extras, 'explicit includes' if length $includes;
push @extras, 'excludes applied' if length $excludes;
print " (" . join(', ', @extras) . ")" if @extras;
print "\n";
print "Scanned $count Markdown file(s).\n\n";

sub print_section {
    my ($title, $items) = @_;
    print "$title (" . scalar(@$items) . "):\n";
    if (@$items) {
        print "  $_\n" for @$items;
    }
    else {
        print "  none\n";
    }
    print "\n";
}

print_section('Assumptions to confirm', \@assumptions);
print_section('Open clarifications', \@clarifications);
print_section('Unresolved placeholders', \@placeholders);

print 'Summary: ' . scalar(@assumptions) . ' assumption(s), '
    . scalar(@clarifications) . ' open clarification(s), '
    . scalar(@placeholders) . " unresolved placeholder(s).\n";
PERL
