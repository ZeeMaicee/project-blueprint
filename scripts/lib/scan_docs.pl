#!/usr/bin/env perl
# Shared CLI for the validator and digest. Keep paths in process, never line-delimited.
use strict;
use warnings;
use File::Temp qw(tempdir);
use BlueprintScan qw(blueprint_scan read_text parse_markdown_text markdown_lines);

my $validate = shift eq 'validate';
my ($target, $stage, $quiet, @includes, @excludes);
sub usage_error { print STDERR "error: $_[0]\n"; exit 2 }
while (@ARGV) {
    my $arg = shift;
    if ($arg eq '--quiet' && $validate) { $quiet = 1; next }
    if ($arg =~ /^--(stage|include|exclude)(?:=(.*))?\z/s) {
        my ($key, $value) = ($1, $2);
        $value = shift unless defined $value;
        usage_error("--$key needs a value") unless defined $value && $value =~ /\S/ && $value !~ /^--/;
        if ($key eq 'stage') {
            usage_error("unknown stage '$value' (expected 1-4)") unless $value =~ /^[1-4]\z/;
            $stage = $value;
        } else {
            push @{ $key eq 'include' ? \@includes : \@excludes }, $value;
        }
    } elsif ($arg =~ /^-/ || defined $target) { usage_error("unexpected argument: $arg") }
    else { $target = $arg }
}
usage_error('project directory required') unless defined $target && -d $target && $target !~ /[\x00-\x1f\x7f]/;

my %anchors = (
    'docs/04-sad.md' => [
        '3-2-1-1-0',
        'Current state (as-is baseline)',
        'MFA',
        '```mermaid',
    ],
    'docs/14-drp.md' => [
        '3-2-1-1-0',
        'RTO',
        'RPO',
    ],
    'docs/07-ddd.md' => [
        '3NF',
        'erDiagram',
    ],
    'docs/agents/15-workflow.md' => [
        '```mermaid',
    ],
    'docs/00-index.md' => [
        '1.1 Scope boundaries',
        'Project mode',
        'Output language',
        'Decisions to confirm',
        'Stage approvals',
        'Stage 1 — Business scope',
        '2.6 Verification coverage map',
        'Design source',
        'Existing docs & code',
        '2.5 Execution readiness',
    ],
    'docs/checklists/pre-execution.md' => [
        'G1-14',
    ],
    'docs/checklists/web-launch.md' => [
        'WR-01',
        'WL-20',
    ],
    'docs/agents/14-project-memory.md' => [
        'Session handoff',
    ],
    'docs/03-srs.md' => [
        'NFR-16',
    ],
    'docs/09-uiux-spec.md' => [
        'Design sources and wireframes',
        'Page inventory, goals and CTAs',
        'SEO, share metadata and branding',
        'Measurement and analytics',
    ],
    'docs/11-test-plan.md' => [
        'Compatibility matrix',
        'Existing test baseline',
    ],
    'docs/12-deployment-plan.md' => [
        'Web launch record',
    ],
);

my $res = eval { blueprint_scan($target, stage => $stage, includes => \@includes, excludes => \@excludes) };
if ($@) {
    my $msg = $@;
    $msg =~ s/\s+$//;
    if ($msg =~ /^error: (?:--|include |unsupported include|select a project)/) {
        print STDERR "$msg\n";
        exit 2;
    }
    print "ERROR: $msg\n";
    exit 1;
}

$target = $res->{target};
my (@errors, @warnings);
sub ok { print "ok:    $_[0]\n" unless $quiet }
push @errors, "Project mode row in docs/00-index.md is $res->{mode_state} (expected Full blueprint, Lean mode, or Custom subset)"
    if $res->{mode_state} ne 'ok';
push @errors, "Output language row in docs/00-index.md is $res->{language_state} (expected Bahasa Indonesia or English)"
    if $res->{language_state} ne 'ok';
push @errors, "missing required document: $_" for @{ $res->{missing_required} };
push @errors, "required document hidden by exclude/ignore pattern '$_->{pattern}': $_->{rel}"
    for @{ $res->{excluded_required} };
push @errors, "document marked N/A is not allowed for mode '$res->{mode}': $_" for @{ $res->{invalid_na} };
push @errors, "duplicate document tracker row in 00-index.md §3: $_" for @{ $res->{duplicate_tracker_rows} };
push @errors, "unsupported control character in path: $_" for @{ $res->{unsafe_names} };
push @errors, "no Markdown files found in scan scope" unless @{ $res->{files} };

push @errors, "missing document tracker row in 00-index.md §3: $_" for @{ $res->{missing_rows} };
my (@main, @extra);
for my $f (@{ $res->{files} }) {
    if ($f->{origin} eq 'include') { push @extra, $f; }
    else { push @main, $f; }
}

my %bucket = (
    main  => { assumptions => [], clarifications => [], placeholders => [], malformed => [] },
    extra => { assumptions => [], clarifications => [], placeholders => [], malformed => [] },
);
my ($read_ok, $read_fail, $total_files) = (0, 0, 0);

for my $pair ([ main => \@main ], [ extra => \@extra ]) {
    my ($key, $files) = @$pair;
    for my $f (@$files) {
        $total_files++;
        my $rel = $f->{rel};
        my $text = eval { read_text($target, $rel) };
        if ($@) {
            my $msg = $@;
            chomp $msg;
            push @errors, $msg;
            $read_fail++;
            next;
        }
        $read_ok++;
        my $r = parse_markdown_text($text, abs => $f->{abs});
        push @errors, "unbalanced code fences in $rel" if $r->{fence_error};
        if ($validate) {
            ok("scanned: $rel ($f->{origin})");
            if ($f->{origin} eq 'manifest') {
                for my $needle (@{ $anchors{$rel} || [] }) {
                    push @errors, "missing '$needle' in $rel" if index($text, $needle) < 0;
                }
            }
            push @errors, "unresolved placeholder in $rel:$_->{line}: $_->{text}" for @{ $r->{placeholders} };
            push @errors, "unresolved clarification in $rel:$_->{line}: $_->{text}" for @{ $r->{clarifications} };
            push @errors, "broken Markdown link in $rel:$_->{line} -> $_->{target}" for @{ $r->{broken_links} };
            push @errors, "malformed marker in $rel:$_->{line}: $_->{text}" for @{ $r->{malformed} };
            next;
        }
        push @{ $bucket{$key}{assumptions} }, "$f->{rel}:$_->{line}: $_->{text}" for @{ $r->{assumptions} };
        push @{ $bucket{$key}{clarifications} }, "$f->{rel}:$_->{line}: $_->{text}" for @{ $r->{clarifications} };
        push @{ $bucket{$key}{placeholders} }, "$f->{rel}:$_->{line}: $_->{text}" for @{ $r->{placeholders} };
        if (@{ $r->{malformed} }) {
            push @{ $bucket{$key}{malformed} }, map { "$f->{rel}:$_->{line}: $_->{text}" } @{ $r->{malformed} };
            push @errors, map { "malformed marker in $f->{rel}:$_->{line}: $_->{text}" } @{ $r->{malformed} };
        }
    }
}

# Status values in docs/00-index.md must be exact canonical tokens because
# preflight.sh compares them literally. Catch typos here, before sign-off,
# instead of leaving them for the blocking preflight run.
sub index_section_lines {
    my ($lines, $heading_re) = @_;
    my ($inside, $level, @body);
    for my $line (@$lines) {
        if (defined $inside) {
            last if $line =~ /^(#{1,6})\s+\S/ && length($1) <= $level;
            push @body, $line;
        }
        elsif ($line =~ /^(#{1,6})\s+(.*?)\s*$/) {
            my ($depth, $title) = (length($1), $2);
            ($inside, $level) = (1, $depth) if $title =~ $heading_re;
        }
    }
    return @body;
}

sub index_row_cells {
    my ($line) = @_;
    my $s = $line;
    $s =~ s/^\s*\|//;
    $s =~ s/\|\s*$//;
    my @cells = split /\|/, $s, -1;
    for (@cells) { s/^\s+|\s+$//g; }
    return @cells;
}

sub index_table_rows {
    my ($lines, @wanted_header) = @_;
    my $n = scalar @$lines;
    for (my $i = 0; $i < $n; $i++) {
        next unless $lines->[$i] =~ /^\s*\|/;
        my @header = index_row_cells($lines->[$i]);
        next unless @header == @wanted_header;
        my $match = 1;
        for my $j (0 .. $#wanted_header) {
            my $got = lc $header[$j];
            $got =~ s/`//g;
            if ($got ne lc $wanted_header[$j]) { $match = 0; last }
        }
        next unless $match;
        next unless $i + 1 < $n && $lines->[$i + 1] =~ /^\s*\|[\s:\-|]+\|\s*$/;
        my @rows;
        my $j = $i + 2;
        while ($j < $n && $lines->[$j] =~ /^\s*\|/) {
            if ($lines->[$j] !~ /^\s*\|[\s:\-|]+\|\s*$/) {
                push @rows, [ index_row_cells($lines->[$j]) ];
            }
            $j++;
        }
        return @rows;
    }
    return ();
}

sub check_index_statuses {
    my $text = eval { read_text($target, 'docs/00-index.md') };
    return if $@;
    my @lines = markdown_lines($text);
    my %statuses = (
        '2.6' => [ qr/^2\.6\s+Verification coverage map\b/,
            ['File', 'Who verifies', 'Required before / when', 'Status'], 3,
            [ 'Pending', 'Verified', 'Agent-checked', 'Changes requested', 'Not yet due',
              'N/A — lean mode', 'N/A — custom subset', 'N/A — no UI', 'N/A — no API', 'N/A — no web UI' ] ],
        '4' => [ qr/^4\.\s+Phase tracker\b/,
            ['Phase', 'File', 'Status', 'Started', 'Completed', 'Evidence'], 2,
            [ 'Not started', 'In progress', 'Blocked', 'Done' ] ],
        '5' => [ qr/^5\.\s+Security gates\b/,
            ['Gate', 'Required before', 'Status', 'Evidence', 'Date'], 2,
            [ 'Not started', 'In progress', 'Passed', 'Failed' ] ],
    );
    for my $section ('2.6', '4', '5') {
        my ($heading_re, $header, $status_idx, $allowed) = @{ $statuses{$section} };
        my %ok = map { $_ => 1 } @$allowed;
        my @rows = index_table_rows([ index_section_lines(\@lines, $heading_re) ], @$header);
        for my $row (@rows) {
            next if $status_idx >= @$row;
            my $status = $row->[$status_idx];
            next if $ok{$status};
            my $label = $row->[0];
            my $what = $section eq '2.6' ? 'coverage row' : $section eq '4' ? 'phase tracker row' : 'security gate row';
            if ($section eq '2.6' && $label =~ /`([^`]+)`/) { $label = $1 }
            $label =~ s/`//g;
            push @errors, "00-index.md §$section $what '$label' has invalid status '$status' (expected one of: "
                . join(', ', @$allowed) . ")";
        }
    }
}

if ($validate) {
    check_index_statuses();
    ok("project mode: $res->{mode}");
    ok("output language: $res->{output_language}") if $res->{language_state} eq 'ok';
    ok("stage scan: cumulative through Stage $stage") if defined $stage;
    ok("marked N/A: $_") for @{ $res->{valid_na} };
    ok("excluded by pattern '$_->{pattern}': $_->{rel}") for @{ $res->{excluded} };
    ok("read successfully: $read_ok of $total_files file(s); read failures: $read_fail");
    check_git();
    print "WARN:  $_\n" for @warnings;
    print "ERROR: $_\n" for @errors;
    print "Summary: ".scalar(@errors)." error(s), ".scalar(@warnings)." warning(s)\n";
    print @errors ? "Result: FAIL\n" : "Result: PASS\n";
    exit(@errors ? 1 : 0);
}

print "Review digest — $target\n";
print "Project mode: $res->{mode}\n";
print "Output language: $res->{output_language}\n" if $res->{language_state} eq 'ok';
if (defined $stage) {
    print "Scope: cumulative blueprint manifest through Stage $stage\n";
}
else {
    print "Scope: full blueprint Markdown (docs/ + scaffold-marked README.md/AGENTS.md)\n";
}
my @ign = @{ $res->{ignore_patterns} };
my @cli = @{ $res->{cli_excludes} };
print "Ignore patterns (.blueprintignore): " . (@ign ? join(', ', @ign) : '(none)') . "\n";
print "Exclude patterns (--exclude): " . (@cli ? join(', ', @cli) : '(none)') . "\n";
if (@{ $res->{valid_na} }) {
    print "Skipped as valid N/A for $res->{mode} mode: " . join(', ', @{ $res->{valid_na} }) . "\n";
}
print "Effective scan: " . scalar(@main) . " file(s) in blueprint scope";
print " + " . scalar(@extra) . " additional include file(s)" if @extra;
print "\n";
print "Readable: $read_ok of $total_files file(s); read failures: $read_fail\n";
for my $f (@main) {
    print "  - $f->{rel} [$f->{origin}]\n";
}
if (@extra) {
    print "Additional includes (outside the stage manifest):\n";
    print "  - $_->{rel}\n" for @extra;
}
if (@{ $res->{excluded} }) {
    print "Excluded files:\n";
    print "  - $_->{rel} (pattern '$_->{pattern}')\n" for @{ $res->{excluded} };
}
print "\n";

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

print_section('Assumptions to confirm', $bucket{main}{assumptions});
print_section('Open clarifications', $bucket{main}{clarifications});
print_section('Unresolved placeholders', $bucket{main}{placeholders});
print_section('Malformed markers', $bucket{main}{malformed});
if (@extra) {
    print "Additional includes (outside the stage manifest):\n";
    print_section('  Assumptions to confirm', $bucket{extra}{assumptions});
    print_section('  Open clarifications', $bucket{extra}{clarifications});
    print_section('  Unresolved placeholders', $bucket{extra}{placeholders});
    print_section('  Malformed markers', $bucket{extra}{malformed});
}

print 'Summary: ' . scalar(@{ $bucket{main}{assumptions} }) . ' assumption(s), '
    . scalar(@{ $bucket{main}{clarifications} }) . ' open clarification(s), '
    . scalar(@{ $bucket{main}{placeholders} }) . " unresolved placeholder(s), "
    . scalar(@{ $bucket{main}{malformed} }) . " malformed marker(s) in blueprint scope";
if (@extra) {
    print '; additional includes: ' . scalar(@{ $bucket{extra}{assumptions} }) . ' assumption(s), '
        . scalar(@{ $bucket{extra}{clarifications} }) . ' open clarification(s), '
        . scalar(@{ $bucket{extra}{placeholders} }) . ' unresolved placeholder(s)';
}
print ".\n";

if (@errors) {
    print "\n";
    print "ERROR: $_\n" for @errors;
    print "Result: SCOPE ERROR (" . scalar(@errors) . " error(s))\n";
    exit 1;
}

# Only the explicit "not a git repository" case can fall back to checking
# ignore rules in an empty temporary repository. Never hide index failures.
sub check_git {
    for my $rel (qw(.env.example .gitignore)) {
        eval { read_text($target, $rel) };
        if ($@) { push @errors, "missing, unreadable or unsafe $rel"; return }
    }
    push @warnings, ".env exists in the project root (local only)" if -e "$target/.env";
    local %ENV = %ENV;
    $ENV{LC_ALL} = 'C';
    delete @ENV{qw(GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_PREFIX)};
    my @git = ('git', '-C', $target);
    my $tmp = tempdir(CLEANUP => 1);
    my $status;
    {
        open my $saved, '>&', \*STDERR or die "$!";
        open STDERR, '>', "$tmp/git.err" or die "$!";
        if (open my $probe, '-|', @git, 'rev-parse', '--is-inside-work-tree') {
            $status = <$probe>;
            $status = undef unless close $probe;
        }
        open STDERR, '>&', $saved or die "$!";
    }
    if (($status // '') eq "true\n") {
        open my $files, '-|', @git, 'ls-files', '-z', '--', '.'
            or do { push @errors, 'cannot list tracked files'; return };
        local $/ = "\0";
        while (my $file = <$files>) {
            chomp $file;
            $file =~ s/([\x00-\x1f\x7f])/sprintf('\\x%02x', ord($1))/ge;
            my ($base) = $file =~ m{([^/]+)$};
            push @errors, "tracked .env-style file in git: $file"
                if $base =~ /^\.env(?:\.|$)/ && $base ne '.env.example';
            push @warnings, "tracked key-like file (verify it is not a secret): $file"
                if $base =~ /^(?:id_rsa|id_ed25519)$|\.(?:pem|key|p12|pfx)$/i;
        }
        push @errors, "git ls-files failed, cannot verify tracked files" unless close $files;
    } elsif (!-e "$target/.git" && !-l "$target/.git" &&
             read_text($tmp, 'git.err') =~ /not a git repository/) {
        push @warnings, 'not a git repository, tracked files cannot be checked';
        if (system('git', 'init', '--template=', '--bare', '-q', "$tmp/repo")) {
            push @errors, 'cannot initialize temporary Git ignore check';
            return;
        }
        push @git, "--git-dir=$tmp/repo", "--work-tree=$target";
    } else {
        push @errors, 'Git unavailable or unable to read the repository';
        return;
    }
    for my $path (qw(.env .env.local .env.production .env.example)) {
        my $rc = system(@git, 'check-ignore', '--no-index', '-q', '--', $path);
        if ($rc != 0 && $rc != 256) { push @errors, "git check-ignore failed for $path" }
        elsif ($path eq '.env.example') { push @errors, "$path is ignored by Git rules" unless $rc }
        elsif ($rc) { push @errors, "Git ignore rules do not ignore $path" }
    }
}
