#!/usr/bin/env perl
# Project Blueprint — requirement → task → test → evidence traceability report.
# Called by scripts/trace-report.sh.

use strict;
use warnings;
use Cwd qw(abs_path);
use BlueprintScan qw(read_text markdown_lines phase_files read_project_mode);

my ($strict, $quiet, $target_arg) = (0, 0, '');
while (@ARGV) {
    my $arg = shift;
    if ($arg eq '--strict') { $strict = 1 }
    elsif ($arg eq '--quiet') { $quiet = 1 }
    elsif ($arg eq '-h' || $arg eq '--help') {
        print "Usage: trace-report.sh <project-dir> [--strict] [--quiet]\n";
        exit 0;
    }
    elsif ($arg =~ /^-/) { usage_error("unknown option: $arg") }
    elsif ($target_arg eq '') { $target_arg = $arg }
    else { usage_error("unexpected argument: $arg") }
}
usage_error('project directory required') if $target_arg eq '';

sub usage_error {
    print STDERR "error: $_[0]\n";
    exit 2;
}

my $target = abs_path($target_arg);
usage_error("project directory not found: $target_arg") unless defined $target && -d $target;
usage_error('select a project directory below filesystem root') if $target eq '/';
usage_error('project path contains unsupported control characters') if $target =~ /[\x00-\x1f\x7f]/;
usage_error("not a Project Blueprint project (missing $target/docs/00-index.md)")
    unless -f "$target/docs/00-index.md" && !-l "$target/docs/00-index.md";

my (@errors, @warnings);
sub err { push @errors, $_[0] }
sub warn_line { push @warnings, $_[0] }
sub trim {
    my ($s) = @_;
    return '' unless defined $s;
    $s =~ s/^\s+|\s+$//g;
    $s =~ s/\r$//;
    return $s;
}

sub split_row {
    my ($line) = @_;
    my $s = $line;
    $s =~ s/^\s*\|\s*//;
    $s =~ s/\s*\|\s*$//;
    my @cells;
    my $cur = '';
    my @chars = split //, $s;
    for (my $i = 0; $i < @chars; $i++) {
        my $c = $chars[$i];
        if ($c eq '\\' && $i + 1 < @chars && $chars[$i + 1] eq '|') {
            $cur .= '|';
            $i++;
            next;
        }
        if ($c eq '|') {
            push @cells, trim($cur);
            $cur = '';
            next;
        }
        $cur .= $c;
    }
    push @cells, trim($cur);
    return @cells;
}

sub section_body {
    my ($lines, $heading_re) = @_;
    my ($inside, $level, @body);
    for my $line (@$lines) {
        if (defined $inside) {
            last if $line =~ /^(#{1,6})\s+\S/ && length($1) <= $level;
            push @body, $line;
        }
        elsif ($line =~ /^(#{1,6})\s+(.*?)\s*$/) {
            my ($depth, $title) = (length($1), $2);
            if ($title =~ $heading_re) { ($inside, $level) = (1, $depth) }
        }
    }
    return @body;
}

sub table_in {
    my ($lines, @headers) = @_;
    my $n = scalar @$lines;
    for (my $i = 0; $i < $n; $i++) {
        next unless $lines->[$i] =~ /^\s*\|/;
        my @head = split_row($lines->[$i]);
        next unless @head >= @headers;
        my $match = 1;
        for my $j (0 .. $#headers) {
            my $want = lc trim($headers[$j]);
            my $got = lc trim($head[$j]);
            if (length($got) < length($want) || substr($got, 0, length($want)) ne $want) {
                $match = 0;
                last;
            }
        }
        next unless $match;
        next unless $i + 1 < $n && $lines->[$i + 1] =~ /^\s*\|[\s:\-|]+\|\s*$/;
        my @rows;
        my $j = $i + 2;
        while ($j < $n && $lines->[$j] =~ /^\s*\|/) {
            push @rows, [ split_row($lines->[$j]) ] unless $lines->[$j] =~ /^\s*\|[\s:\-|]+\|\s*$/;
            $j++;
        }
        return \@rows;
    }
    return undef;
}

sub doc_lines {
    my ($rel) = @_;
    my $text = eval { read_text($target, $rel) };
    if ($@) {
        my $msg = $@;
        $msg =~ s/\s+\z//;
        $msg =~ s/^error: //;
        err("cannot read $rel: $msg");
        return [];
    }
    return [ markdown_lines($text) ];
}

my (%req, %req_tasks, %req_tcp, %tc_req, %br_links);
sub add_req {
    my ($id, $source) = @_;
    my ($kind) = $id =~ /^([A-Z]+)-/;
    $req{$id}{kind} = $kind;
    $req{$id}{sources}{$source} = 1;
}

# Requirement definitions in the canonical documents.
my $brd = doc_lines('docs/01-brd.md');
for my $line (@$brd) {
    add_req($1, 'BRD') if $line =~ /^(?:\|\s*|#{2,4}\s+)(BR-\d{2,})\b/;
}
my $prd = doc_lines('docs/02-prd.md');
for my $line (@$prd) {
    if ($line =~ /^\|\s*(FR-\d{2,})\s*\|/) {
        add_req($1, 'PRD');
        for my $br ($line =~ /\b(BR-\d{2,})\b/g) { $br_links{$br} = 1 }
    }
    elsif ($line =~ /^#{2,4}\s+(FR-\d{2,})\b/) { add_req($1, 'PRD') }
}
my $srs = doc_lines('docs/03-srs.md');
for my $line (@$srs) {
    if ($line =~ /^#{2,4}\s+(FR-\d{2,})\b/) { add_req($1, 'SRS') }
    elsif ($line =~ /^\|\s*(NFR-\d{2,})\s*\|/) {
        my $id = $1;
        add_req($id, 'SRS');
        # A requirement explicitly marked N/A (for example web quality NFRs
        # in a project without a web UI) is reported as N/A, not as a gap.
        $req{$id}{na} = 1 if $line =~ /\bN\/A\b/;
    }
    elsif ($line =~ /^\|\s*BR-\d{2,}\s*\|/) {
        for my $fr ($line =~ /\b(FR-\d{2,})\b/g) {
            my ($br) = $line =~ /^\|\s*(BR-\d{2,})\s*\|/;
            $br_links{$br} = 1 if defined $br;
        }
    }
}

# Test cases from the test plan (§6).
my $testplan = doc_lines('docs/11-test-plan.md');
my @tc_body = section_body($testplan, qr/^6\.\s+Test cases\b/);
my $tc_rows = @tc_body ? table_in(\@tc_body, 'ID', 'Requirement') : undef;
if (!defined $tc_rows) {
    warn_line('docs/11-test-plan.md has no §6 Test cases table (ID | Requirement | ...)') if @$testplan;
}
else {
    for my $row (@$tc_rows) {
        my ($id, $reqcell) = @$row;
        next unless defined $id && $id =~ /^TC-\d{2,}$/;
        my @refs = defined $reqcell ? ($reqcell =~ /\b((?:BR|FR|NFR)-\d{2,})\b/g) : ();
        warn_line("test case $id has no requirement ID in docs/11-test-plan.md") unless @refs;
        $tc_req{$id} = \@refs;
        for my $ref (@refs) {
            if (!$req{$ref}) {
                err("test case $id references undefined requirement $ref in docs/11-test-plan.md");
            }
            else {
                push @{ $req_tcp{$ref} }, $id;
            }
        }
    }
}

# Phase files: task traces, AC/SC definitions, evidence rows and cited paths.
my @phases = eval { phase_files($target) };
if ($@) {
    my $msg = $@; $msg =~ s/\s+\z//; $msg =~ s/^error: //;
    err($msg);
    @phases = ();
}
err('no phase files found in docs/phases/') unless @phases;

my (@criteria_rows, @checked_paths, %seen_paths, %completed_paths);
sub is_pathish {
    my ($tok) = @_;
    return 0 if $tok eq '' || $tok =~ /\s/;
    return 0 if $tok =~ m{^(?:[A-Za-z][A-Za-z0-9+.-]*:|/|~|#)};
    return 0 if $tok =~ /[*?<>|;&$`]/;
    return 0 unless $tok =~ m{^[A-Za-z0-9._@+\-/]+$};
    return 0 if $tok =~ m{(?:^|/)\.\.(?:/|$)};
    return $tok =~ /\.[A-Za-z0-9]{1,8}\z/ ? 1 : 0;
}

for my $rel (@phases) {
    my $lines = doc_lines($rel);
    my $label = $rel;
    $label =~ s{^docs/phases/}{};
    $label =~ s{\.md$}{};

    my @task_body = section_body($lines, qr/^Tasks\b/);
    err("docs/phases/$label.md is missing section '## Tasks'") unless @task_body;
    my @task_lines = grep { /^- \[[ xX]\]/ } @task_body;
    err("docs/phases/$label.md has no tasks") unless @task_lines;

    my (%ac, %sc);
    for my $spec ([ 'Acceptance criteria', qr/^Acceptance criteria\b/, 'AC', \%ac ],
                  [ 'Security checks', qr/^Security checks\b/, 'SC', \%sc ]) {
        my ($name, $re, $prefix, $store) = @$spec;
        my @body = section_body($lines, $re);
        if (!@body) {
            err("docs/phases/$label.md is missing section '## $name'");
            next;
        }
        for my $line (@body) {
            if ($line =~ /^- \[[ xX]\] ([A-Z]{2}-\d{2,})\b/) {
                my $id = $1;
                if ($id !~ /^\Q$prefix\E-/) {
                    err("$label $name item $id must use the $prefix-xx prefix");
                }
                elsif ($store->{$id}++) {
                    err("$label has duplicate $name item $id");
                }
            }
            elsif ($line =~ /^- \[[ xX]\]/) {
                err("$label has a malformed $name item line: $line");
            }
        }
        err("docs/phases/$label.md has no $prefix-xx items") unless keys %$store;
    }

    my (%task_map, %task_tags);
    for my $line (@task_lines) {
        next unless $line =~ /^- \[[ xX]\] ((?:T|CT)-\d{2,})\b(.*)$/;
        my ($id, $rest) = ($1, $2);
        my @tags = ($rest =~ /\[((?:BR|FR|NFR|AC|SC)-\d{2,})\]/g);
        if (!@tags) {
            err("$label task $id has no trace tag ([BR-xx], [FR-xx], [NFR-xx], [AC-xx], or [SC-xx])");
            next;
        }
        $task_tags{$id} = \@tags;
        for my $tag (@tags) {
            if ($tag =~ /^(?:AC|SC)-/) {
                my $store = $tag =~ /^AC-/ ? \%ac : \%sc;
                if (!$store->{$tag}) {
                    err("$label task $id traces to undefined item $tag");
                }
                else {
                    push @{ $task_map{$tag} }, $id;
                }
            }
            else {
                if (!$req{$tag}) {
                    err("$label task $id traces to undefined requirement $tag");
                }
                else {
                    push @{ $req_tasks{$tag} }, "$label:$id";
                }
            }
        }
    }

    my %ev_map;
    my @ev_body = section_body($lines, qr/^Verification evidence\b/);
    my $ev_rows = @ev_body ? table_in(\@ev_body, 'Check', 'Command / evidence', 'Result') : undef;
    if (!defined $ev_rows) {
        err("docs/phases/$label.md is missing the Verification evidence table");
    }
    else {
        for my $row (@$ev_rows) {
            my ($check, $cmd, $result) = map { trim($_ // '') } @$row;
            $check //= ''; $cmd //= ''; $result //= '';
            for my $tag ($check =~ /\b((?:AC|SC)-\d{2,})\b/g) {
                my $store = $tag =~ /^AC-/ ? \%ac : \%sc;
                if (!$store->{$tag}) {
                    err("$label evidence row references undefined item $tag");
                }
                else {
                    $ev_map{$tag} = 1;
                }
            }
            my $complete = $result ne '' && $result !~ /^(?:Planned|Not run|Not yet due|Pending|In progress|Not started|[—-])\b/i
                && $result !~ /\[Fill\b|\[NEEDS CLARIFICATION/i;
            next unless $complete;
            my @tokens;
            for my $cell ($cmd, $result) {
                while ($cell =~ /`([^`]+)`/g) { push @tokens, trim($1) }
                while ($cell =~ /\]\(([^)\s]+)\)/g) {
                    my $link = $1;
                    $link =~ s/[?#].*$//;
                    push @tokens, $link unless $link =~ m{^[A-Za-z][A-Za-z0-9+.-]*:};
                }
            }
            for my $tok (@tokens) {
                next unless is_pathish($tok);
                push @checked_paths, [ $label, $check, $tok ];
                next if $seen_paths{$tok}++;
                if (-e "$target/$tok") { $completed_paths{$tok} = 1 }
                else { err("evidence path '$tok' cited in docs/phases/$label.md ($check) does not exist") }
            }
        }
    }

    for my $spec ([ 'AC', \%ac ], [ 'SC', \%sc ]) {
        my ($prefix, $store) = @$spec;
        for my $id (sort keys %$store) {
            my @tasks = @{ $task_map{$id} || [] };
            my $has_ev = $ev_map{$id} ? 1 : 0;
            push @criteria_rows, [ $id, $label, \@tasks, $has_ev, (@tasks || $has_ev) ? 'Covered' : 'GAP' ];
            err("$label $id is not mapped to any task trace or evidence row") unless @tasks || $has_ev;
        }
    }
}

# Cross-phase checks: every FR needs a phase task; NFR and BR are reported.
for my $id (sort keys %req) {
    my $kind = $req{$id}{kind};
    next unless $kind eq 'FR';
    if (!$req_tasks{$id}) {
        err("$id has no phase task trace (add [$id] to a task in docs/phases/)");
    }
    my $in_prd = $req{$id}{sources}{PRD};
    my $in_srs = $req{$id}{sources}{SRS};
    warn_line("$id is listed in docs/02-prd.md but has no detail block in docs/03-srs.md") if $in_prd && !$in_srs;
    warn_line("$id has an SRS detail block but is missing from docs/02-prd.md") if $in_srs && !$in_prd;
}
for my $id (sort keys %req) {
    my $kind = $req{$id}{kind};
    next unless $kind eq 'NFR';
    if (!$req_tasks{$id} && !$req_tcp{$id} && !$req{$id}{na}) {
        warn_line("$id has no phase task trace or test case");
    }
}
for my $id (sort keys %req) {
    next unless $req{$id}{kind} eq 'BR';
    warn_line("$id is not linked to any FR in the PRD or SRS traceability matrix")
        unless $br_links{$id};
}

my ($mode) = read_project_mode($target);
print "Traceability report — $target\n";
print "Project mode: $mode\n" if defined $mode && $mode ne '';
my %counts;
$counts{ $req{$_}{kind} }++ for keys %req;
my @source_files = grep { -f "$target/docs/$_" } qw(01-brd.md 02-prd.md 03-srs.md 11-test-plan.md);
printf "Requirements: %d BR, %d FR, %d NFR (from %s)\n",
    ($counts{BR} || 0), ($counts{FR} || 0), ($counts{NFR} || 0),
    (@source_files ? join(', ', map { "docs/$_" } @source_files) : 'no requirement documents');
printf "Test cases: %d; phase files: %d; evidence paths verified: %d\n\n",
    scalar(keys %tc_req), scalar(@phases), scalar(keys %completed_paths);

unless ($quiet) {
    print "Requirement coverage\n";
    print "| ID | Source | Phase tasks | Test cases | Status |\n";
    print "|---|---|---|---|---|\n";
    for my $id (sort keys %req) {
        my @src = sort keys %{ $req{$id}{sources} };
        my @tasks = @{ $req_tasks{$id} || [] };
        my @tcs = @{ $req_tcp{$id} || [] };
        my $kind = $req{$id}{kind};
        my $status = $kind eq 'FR' ? (@tasks ? 'Covered' : 'GAP (no task)')
            : $kind eq 'NFR' ? ($req{$id}{na} ? 'N/A' : (@tasks || @tcs ? 'Covered' : 'GAP (no task/test)'))
            : ($br_links{$id} ? 'Linked' : 'GAP (no FR)');
        print "| $id | " . join(', ', @src) . " | " . (@tasks ? join(', ', @tasks) : '—')
            . " | " . (@tcs ? join(', ', @tcs) : '—') . " | $status |\n";
    }
    print "\nPhase criteria and evidence coverage\n";
    print "| Item | Phase | Tasks | Evidence | Status |\n";
    print "|---|---|---|---|---|\n";
    for my $row (@criteria_rows) {
        my ($id, $label, $tasks, $has_ev, $status) = @$row;
        print "| $id | $label | " . (@$tasks ? join(', ', @$tasks) : '—')
            . " | " . ($has_ev ? 'Yes' : '—') . " | $status |\n";
    }
    print "\n";
}

print "WARN:  $_\n" for @warnings;
print "ERROR: $_\n" for @errors;
my $failed = @errors + ($strict ? scalar(@warnings) : 0);
print "Summary: " . scalar(@errors) . " error(s), " . scalar(@warnings) . " warning(s)"
    . ($strict ? ' (strict: warnings count as errors)' : '') . "\n";
if ($failed) {
    print "Result: FAIL\n";
    exit 1;
}
print "Result: PASS\n";
exit 0;
