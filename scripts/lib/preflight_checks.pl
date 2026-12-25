#!/usr/bin/env perl
# Project Blueprint — preflight record checks (called by scripts/preflight.sh)

use strict;
use warnings;
use BlueprintScan qw(read_project_mode read_output_language valid_na_docs read_text markdown_lines
    project_docs agent_docs document_stage phase_files);

my ($target, $phase_rel, $prepare, $quiet, $warnings, $closeout) = @ARGV;
$closeout = $closeout ? 1 : 0;
my $errors = 0;
sub ok  { print "ok:    $_[0]\n" unless $quiet }
sub err { $errors++; print "ERROR: $_[0]\n" }
sub hdr { print "== $_[0] ==\n" unless $quiet }

sub trim {
    my ($s) = @_;
    return '' unless defined $s;
    $s =~ s/^\s+|\s+$//g;
    $s =~ s/\r$//;
    return $s;
}

sub read_lines {
    my ($path) = @_;
    $path =~ s{^\Q$target\E/}{};
    my $text = eval { read_text($target, $path) };
    return (undef, $@) if $@;
    my @lines = map { trim($_) } markdown_lines($text);
    return (\@lines, undef);
}

sub has_letter {
    my ($s) = @_;
    $s = trim($s);
    return ($s =~ /[A-Za-z0-9]/ || $s =~ /[\x80-\xFF]/) ? 1 : 0;
}

sub valid_date {
    my ($s) = @_;
    $s = trim($s);
    return 0 unless $s =~ /^(\d{4})-(\d{2})-(\d{2})$/;
    my ($y, $m, $d) = ($1, $2, $3);
    my $leap = $y % 4 == 0 && ($y % 100 != 0 || $y % 400 == 0);
    my @days = (0, 31, ($leap ? 29 : 28), 31, 30, 31, 30, 31, 31, 30, 31, 30, 31);
    return $m >= 1 && $m <= 12 && $d >= 1 && $d <= $days[$m];
}

sub is_placeholder {
    my ($s) = @_;
    $s = trim($s);
    return 1 if $s =~ /\[Fill\b/i || $s =~ /\{\{[^}]*\}\}/ || $s =~ /\b(?:TODO|TBD)\b/;
    return 1 if $s =~ /\[NEEDS CLARIFICATION/i;
    return 0;
}

sub is_blankish {
    my ($s) = @_;
    $s = trim($s);
    return 1 if $s eq '' || $s eq '—' || $s eq '-' || $s eq '...';
    return 1 if $s =~ m{^(?:Not yet due|Pending|Changes requested|Rejected|Declined|N/A)\b}i;
    return 1 if $s =~ /^(?:no|denied|unconfirmed|not approved|not confirmed)$/i;
    return 1 if is_placeholder($s);
    return 0;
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
    return undef unless $lines;
    my ($start, $level, $end);
    for my $i (0 .. $#$lines) {
        next unless $lines->[$i] =~ /^(#{1,6})\s+(.*?)\s*$/;
        my ($depth, $title) = (length($1), $2);
        $end //= $i if defined $start && $depth <= $level;
        next unless $title =~ $heading_re;
        if (defined $start) {
            err("duplicate record section: $title");
            return undef;
        }
        ($start, $level) = ($i + 1, $depth);
    }
    return undef unless defined $start;
    $end //= scalar @$lines;
    return [ @$lines[$start .. $end - 1] ];
}

sub find_tables {
    my ($lines, @headers) = @_;
    my @out;
    return @out unless defined $lines;
    my $n = scalar @$lines;
    for (my $i = 0; $i < $n; $i++) {
        next unless $lines->[$i] =~ /^\s*\|/;
        my @h = split_row($lines->[$i]);
        next unless @h >= @headers;
        my $match = 1;
        for my $j (0 .. $#headers) {
            my $want = lc trim($headers[$j]);
            my $got  = lc trim($h[$j]);
            if (length($got) < length($want) || substr($got, 0, length($want)) ne $want) {
                $match = 0;
                last;
            }
        }
        next unless $match;
        next unless $i + 1 < $n && $lines->[$i + 1] =~ /^\s*\|[\s:\-|]+\|\s*$/;
        my (@rows, @raw);
        my $j = $i + 2;
        while ($j < $n && $lines->[$j] =~ /^\s*\|/) {
            if ($lines->[$j] !~ /^\s*\|[\s:\-|]+\|\s*$/) {
                push @rows, [ split_row($lines->[$j]) ];
                push @raw, $lines->[$j];
            }
            $j++;
        }
        push @out, { header => \@h, rows => \@rows, raw => \@raw, line => $i + 1 };
        $i = $j - 1;
    }
    return @out;
}

sub table_in {
    my ($body, @headers) = @_;
    return undef unless defined $body;
    my @tables = find_tables($body, @headers);
    err("duplicate table: @headers") if @tables > 1;
    return @tables ? $tables[0] : undef;
}

# Auto-selection uses exactly the same fenced-code filtering and field table
# as readiness validation. An explicit filename never overrides another active phase.
my @phases = phase_files($target);
my (@active, %phase_numbers);
for my $file (@phases) {
    my ($num) = $file =~ m{/phase-(\d+)-};
    err("duplicate or invalid phase number: $file") if !$num || $num == 0 || $phase_numbers{int $num}++;
    my ($lines, $error) = read_lines($file);
    if ($error) { err($error); next }
    my $fields = table_in($lines, 'Field', 'Value');
    push @active, $file if grep { lc $_->[0] eq 'status' && $_->[1] eq 'In progress' }
        @{ $fields->{rows} || [] };
}
# In --closeout mode every phase is inspected, so no active phase is selected.
if (!$closeout) {
    $phase_rel ||= @phases == 1 ? $phases[0] : @active == 1 ? $active[0] : '';
    err("multiple phases marked In progress") if @active > 1;
    err("selected phase conflicts with the active phase $active[0]") if @active == 1 && $phase_rel ne $active[0];
}
my $phase_basename = $phase_rel;
$phase_basename =~ s{^docs/phases/}{};

my @DOC_FILES = map { s{^docs/}{}r } project_docs();
my @AGENT_FILES = agent_docs('full');
my @LEAN_AGENT_FILES = agent_docs('lean');
my @PRE_IDS = (
    qw(PRE-001 PRE-002 PRE-003 PRE-004 PRE-005),
    qw(PRE-010 PRE-011 PRE-012 PRE-013 PRE-014 PRE-015),
    qw(PRE-020 PRE-021 PRE-022 PRE-023 PRE-024 PRE-025 PRE-026),
    qw(PRE-030 PRE-031 PRE-032 PRE-033 PRE-034),
    qw(PRE-040 PRE-041 PRE-042 PRE-043 PRE-044),
);
my @CHK_IDS = (
    qw(CHK-001 CHK-002 CHK-003 CHK-004 CHK-005 CHK-006 CHK-007),
    qw(CHK-010 CHK-011 CHK-012 CHK-013 CHK-014 CHK-015),
    qw(CHK-020 CHK-021 CHK-022 CHK-023),
    qw(CHK-030 CHK-031 CHK-032 CHK-033),
    qw(CHK-040 CHK-041 CHK-042 CHK-043 CHK-044 CHK-045),
    qw(CHK-050 CHK-051 CHK-052 CHK-053),
    qw(CHK-060 CHK-061 CHK-062 CHK-063 CHK-064 CHK-065 CHK-066 CHK-067 CHK-068 CHK-069),
);

my ($mode, $mode_state) = read_project_mode($target);
my ($output_language, $language_state) = read_output_language($target);
my $effective_mode = ($mode_state eq 'ok' && length $mode) ? $mode : 'full';
my $valid_na = valid_na_docs($target, $effective_mode);
my %valid_na = %$valid_na;

my %stage_dates;
my %waived_chk;

# ---------------------------------------------------------------------------
hdr('Index: scope contract, sign-off, decisions, readiness, coverage, gates');

if ($language_state ne 'ok') {
    err("Output language row in docs/00-index.md is $language_state (expected Bahasa Indonesia or English)");
}
else {
    ok("Output language row is $output_language");
}

my $index_path = "$target/docs/00-index.md";
my ($ilines, $ierr) = read_lines($index_path);
if (!defined $ilines) {
    err("cannot read docs/00-index.md: $ierr");
}
else {
    # §1.1 Scope boundaries
    my $scope = section_body($ilines, qr/^1\.1\s+Scope boundaries\b/);
    if (!defined $scope) {
        err("00-index.md is missing §1.1 Scope boundaries");
    }
    else {
        ok("00-index.md has §1.1 Scope boundaries");
        my $t = table_in($scope, 'Boundary', 'Content');
        if (!$t) {
            err("00-index.md §1.1 Scope boundaries has no Boundary/Content table");
        }
        else {
            my %rows;
            for my $r (@{ $t->{rows} }) {
                my ($k, $v) = @$r;
                next unless defined $k && $k ne '';
                $rows{ lc trim($k) } = trim($v // '');
            }
            for my $needle (
                'In scope (v1)', 'Out of scope (v1)', 'Non-goals', 'Allowed paths',
                'Read-only areas', 'Forbidden actions', 'Approved dependencies/services',
                'Data boundaries'
            ) {
                my $key = lc $needle;
                if (!exists $rows{$key}) {
                    err("scope contract (§1.1) is missing row: $needle");
                }
                elsif (is_blankish($rows{$key})) {
                    err("scope contract (§1.1) row '$needle' is empty or unresolved");
                }
                else {
                    ok("scope contract covers: $needle");
                }
            }
        }
    }

    my $integrations = table_in(section_body($ilines, qr/^1\.3\s+Integrations/), 'Skill', 'Status');
    my %opt;
    for my $r (@{ $integrations->{rows} || [] }) {
        my ($skill, $status) = @$r;
        err("duplicate integration $skill") if exists $opt{$skill};
        $opt{$skill} = $status;
    }
    for my $skill (qw(ui-ux-pro-max security-audit)) {
        my $status = $opt{$skill} // '';
        my $valid = $effective_mode eq 'lean' ? $status eq 'No — lean mode'
            : $status =~ /^(?:Yes|Already installed|No)$/ ||
              ($skill eq 'ui-ux-pro-max' && $status =~ /^(?:Not relevant|Skipped — existing design)$/);
        err("missing integration decision for $skill (§1.3)") unless $valid;
    }

    my $tracker = table_in(section_body($ilines, qr/^3\.\s+Document tracker/), '#', 'Document', 'File', 'Status');
    for my $r (@{ $tracker->{rows} || [] }) {
        my ($file, $status) = @$r[2,3];
        next if $valid_na{"docs/$file"};
        err("document tracker $file is not Approved") unless $status eq 'Approved';
    }

    # §2.3 Stage approvals
    my $stage_sec = section_body($ilines, qr/^Stage approvals\b/);
    my $st = table_in($stage_sec, 'Stage', 'Decision', 'Approved by', 'Date');
    if (!$st) {
        err("00-index.md §2.3 Stage approvals table is missing");
    }
    else {
        my %seen;
        for my $r (@{ $st->{rows} }) {
            my ($stage, $dec, $by, $date, $notes) = @$r;
            next unless defined $stage && $stage ne '';
            my ($n) = $stage =~ /^Stage\s+([1-4])\b/;
            next unless defined $n;
            $seen{$n}++;
            if ($seen{$n} > 1) {
                err("00-index.md §2.3 has duplicate Stage $n approval row");
                next;
            }
            $stage_dates{$n} = $date;
            if ($dec ne 'Approved') {
                err("Stage $n approval is '$dec' (must be Approved)");
                next;
            }
            if (is_blankish($by) || !has_letter($by)) {
                err("Stage $n approval is missing the approving user name");
            }
            if (!valid_date($date)) {
                err("Stage $n approval is missing a YYYY-MM-DD date");
            }
            if ($dec eq 'Approved' && !is_blankish($by) && has_letter($by) && valid_date($date)) {
                ok("Stage $n approval is Approved with approver and date");
            }
        }
        for my $n (1 .. 4) {
            err("Stage $n approval predates the previous approval")
                if $n > 1 && $seen{$n} && $seen{$n-1} && $stage_dates{$n} lt $stage_dates{$n-1};
            err("00-index.md §2.3 is missing the Stage $n approval row") unless $seen{$n};
        }
    }

    # §2.3 Document sign-off
    my $doc_sec = section_body($ilines, qr/^Document sign-off\b/);
    my $dt = table_in($doc_sec, 'Stage', 'Document', 'Decision', 'Approved by', 'Date');
    if (!$dt) {
        err("00-index.md §2.3 Document sign-off table is missing");
    }
    else {
        my %rows;
        my %count;
        for my $r (@{ $dt->{rows} }) {
            my ($stage, $doc, $dec, $by, $date, $notes) = @$r;
            next unless defined $doc && $doc ne '';
            my $key;
            if ($doc =~ /`([^`]+)`/) {
                my $tok = $1;
                if ($tok =~ /^(?:\d\d-[a-z0-9-]+\.md)$/) {
                    $key = "docs/$tok";
                }
                elsif ($tok eq 'AGENTS.md') {
                    $key = 'AGENTS.md';
                }
                elsif ($tok =~ m{^docs/checklists/requirements\.md$}) {
                    $key = 'docs/checklists/requirements.md';
                }
            }
            if (!defined $key && $doc =~ /Core agent pack/i) {
                $key = 'CORE_AGENT_PACK';
            }
            if (!defined $key && $doc =~ /Phase plan/i) {
                $key = 'PHASE_PLAN';
            }
            next unless defined $key;
            err("wrong stage in document sign-off for $key") if $stage ne document_stage($key);
            $count{$key}++;
            $rows{$key} = [ $dec // '', $by // '', $date // '' ];
        }
        my @required = ((map { "docs/$_" } @DOC_FILES), 'AGENTS.md',
            'docs/checklists/requirements.md', 'CORE_AGENT_PACK', 'PHASE_PLAN');
        for my $key (@required) {
            if (!$count{$key}) {
                err("00-index.md §2.3 Document sign-off is missing the row for $key");
                next;
            }
            if ($count{$key} > 1) {
                err("00-index.md §2.3 Document sign-off has duplicate rows for $key");
                next;
            }
            my ($dec, $by, $date) = @{ $rows{$key} };
            if ($key =~ m{^docs/} && $valid_na{$key}) {
                if ($dec ne 'N/A') {
                    err("document $key is N/A in the tracker; its sign-off Decision must be N/A (found '$dec')");
                }
                else {
                    ok("document sign-off: $key is N/A (skipped by mode)");
                }
                next;
            }
            if ($dec ne 'Verified') {
                err("document sign-off for $key is '$dec' (must be Verified)");
                next;
            }
            if (is_blankish($by) || !has_letter($by)) {
                err("document sign-off for $key is missing Approved by");
            }
            if (!valid_date($date)) {
                err("document sign-off for $key is missing a YYYY-MM-DD date");
            }
            if ($dec eq 'Verified' && !is_blankish($by) && has_letter($by) && valid_date($date)) {
                ok("document sign-off: $key Verified");
            }
        }
    }
    # §2.4 Waivers and decisions to confirm
    my $s24 = section_body($ilines, qr/^2\.4\s+/);
    if (!defined $s24) {
        err("00-index.md is missing §2.4");
    }
    else {
        my $wt = table_in($s24, 'ID / Location', 'Item', 'Resolution', 'Approved by', 'Date');
        if (!$wt) {
            err("00-index.md §2.4 waivers table is missing");
        }
        else {
            my $waiver_count = 0;
            for my $r (@{ $wt->{rows} }) {
                my @c = map { trim($_ // '') } @$r;
                my $joined = join('', @c);
                next if $joined eq '' || $joined =~ /^[—\-\s]*$/;
                $waiver_count++;
                my ($id, $item, $res, $by, $date) = @c;
                if ($id eq '' || $item eq '' || $res eq '') {
                    err("00-index.md §2.4 waiver row has empty ID/Item/Resolution fields");
                }
                foreach my $pair ([ 'ID/Location', $id ], [ 'Item', $item ], [ 'Resolution', $res ]) {
                    my ($label, $val) = @$pair;
                    if (is_blankish($val)) {
                        err("00-index.md §2.4 waiver $label is empty or unresolved");
                    }
                }
                if (is_blankish($by) || !has_letter($by)) {
                    err("00-index.md §2.4 waiver $id is missing Approved by");
                }
                if (!valid_date($date)) {
                    err("00-index.md §2.4 waiver $id is missing a YYYY-MM-DD date");
                }
                if ($id =~ /\b(?:CHK-0(?:0[456]|1[2-5]|3[123]|4\d|5[0-3])|G[123]-\d+|AS-\d+|PRE-\d+|HA-\d+|VR-\d+|PD-\d+|WR-\d+)\b/) {
                    err("00-index.md §2.4 cannot waive mandatory control $id");
                }
                elsif ($id =~ /^CHK-\d{3}$/) {
                    err("duplicate waiver for $id") if $waived_chk{$id}++;
                    err("waiver $id requires owner and expiry in Resolution")
                        unless $res =~ /\bowner\s+\S+/i && $res =~ /\bexpiry\s+(\d{4}-\d{2}-\d{2})\b/i
                            && valid_date($1) && $1 ge $date;
                }
            }
            ok("00-index.md §2.4 waivers table present ($waiver_count recorded waiver(s))");
        }

        my $dct = table_in($s24, 'ID', 'Decision / assumption', 'Source (file §)', 'User initials', 'Date');
        if (!$dct) {
            err("00-index.md §2.4 Decisions to confirm table is missing");
        }
        else {
            my %seen_dec;
            my $decision_count = 0;
            for my $r (@{ $dct->{rows} }) {
                my @c = map { trim($_ // '') } @$r;
                my $joined = join('', @c);
                next if $joined eq '' || $joined =~ /^[—\-\s]*$/;
                my ($id, $item, $source, $initials, $date) = @c;
                if ($id !~ /^D-\d+$/) {
                    err("00-index.md §2.4 decision row has invalid ID '$id' (expected D-xx)");
                    next;
                }
                if ($seen_dec{$id}++) {
                    err("00-index.md §2.4 has duplicate decision ID $id");
                }
                my $good = 1;
                if (is_blankish($item) || length($item) < 3) {
                    err("00-index.md §2.4 decision $id is missing the decision or assumption text");
                    $good = 0;
                }
                if (is_blankish($source)) {
                    err("00-index.md §2.4 decision $id is missing its source (file §)");
                    $good = 0;
                }
                if (is_blankish($initials)) {
                    err("00-index.md §2.4 decision $id is missing the user's initials");
                    $good = 0;
                }
                if (!valid_date($date)) {
                    err("00-index.md §2.4 decision $id is missing a YYYY-MM-DD date");
                    $good = 0;
                }
                $decision_count++ if $good;
            }
            if ($decision_count < 1) {
                err("00-index.md §2.4 Decisions to confirm has no complete, initialed decision row");
            }
            else {
                ok("00-index.md §2.4 Decisions to confirm has $decision_count complete initialed row(s)");
            }
        }
    }

    # §2.5 Execution readiness
    my $s25 = section_body($ilines, qr/^2\.5\s+Execution readiness\b/);
    my $rt = table_in($s25, 'Check', 'Evidence', 'Confirmed by', 'Date');
    if (!$rt) {
        err("00-index.md §2.5 Execution readiness table is missing");
    }
    else {
        my %want = (
            'pre-execution checklist complete'      => 'pre',
            'active phase passes definition of ready' => 'phase',
            'test baseline and rollback defined'    => 'baseline',
            'memory read and last handoff current'  => 'memory',
        );
        my %seen;
        for my $r (@{ $rt->{rows} }) {
            my ($check, $evidence, $by, $date) = map { trim($_ // '') } @$r;
            next if $check eq '';
            my $key = lc $check;
            my $slot = $want{$key};
            if (!defined $slot) {
                next;
            }
            $seen{$slot}++;
            if ($seen{$slot} > 1) {
                err("00-index.md §2.5 has duplicate readiness row: $check");
                next;
            }
            if (is_blankish($evidence)) {
                err("00-index.md §2.5 readiness row '$check' has no evidence recorded");
            }
            elsif (!$closeout && $slot eq 'phase' && (!$phase_rel || index($evidence, $phase_rel) < 0)) {
                err("00-index.md §2.5 must cite the selected phase file $phase_rel");
            }
            elsif ($slot eq 'pre' && $evidence !~ m{docs/checklists/pre-execution\.md}) {
                err("00-index.md §2.5 readiness row '$check' must reference docs/checklists/pre-execution.md");
            }
            next if $prepare && ($by eq '' || $by eq 'Not yet due')
                && ($date eq '' || $date eq 'Not yet due');
            err("00-index.md §2.5 readiness row '$check' is missing Confirmed by")
                if is_blankish($by) || !has_letter($by);
            err("00-index.md §2.5 readiness row '$check' is missing a YYYY-MM-DD date")
                unless valid_date($date);
        }
        for my $pair (
            [ pre => 'Pre-execution checklist complete' ],
            [ phase => 'Active phase passes Definition of Ready' ],
            [ baseline => 'Test baseline and rollback defined' ],
            [ memory => 'Memory read and last handoff current' ],
        ) {
            err("00-index.md §2.5 is missing the readiness row: $pair->[1]") unless $seen{$pair->[0]};
        }
    }

    # §2.6 Verification coverage map
    my $s26 = section_body($ilines, qr/^2\.6\s+Verification coverage map\b/);
    my $ct = table_in($s26, 'File', 'Who verifies', 'Required before / when', 'Status');
    if (!$ct) {
        err("00-index.md §2.6 Verification coverage map table is missing");
    }
    else {
        my %allowed_status = map { $_ => 1 } (
            'Pending', 'Verified', 'Agent-checked', 'Changes requested', 'Not yet due',
            'N/A — lean mode', 'N/A — custom subset', 'N/A — no UI',
            'N/A — no API', 'N/A — no web UI',
        );
        my %omitted_agent;
        if ($effective_mode eq 'lean') {
            my %lean = map { $_ => 1 } @LEAN_AGENT_FILES;
            for my $a (@AGENT_FILES) {
                $omitted_agent{"docs/agents/$a"} = 1 unless $lean{$a};
            }
        }
        my @req = (
            (map { "docs/$_" } @DOC_FILES),
            'docs/checklists/requirements.md', 'docs/checklists/pre-execution.md',
            'docs/checklists/web-launch.md',
            (map { "docs/agents/$_" } @AGENT_FILES),
            'docs/phases/phase-*.md', 'README.md', 'AGENTS.md', '.env.example', '.gitignore'
        );
        my %rows;
        my %count;
        for my $r (@{ $ct->{rows} }) {
            my ($file, $who, $when, $status) = map { trim($_ // '') } @$r;
            next if $file eq '';
            my $key = $file;
            if ($file =~ /`([^`]+)`/) {
                $key = $1;
            }
            elsif ($file =~ /phase-.*\.md/) {
                $key = 'docs/phases/phase-*.md';
            }
            $count{$key}++;
            $rows{$key} = [ $who, $when, $status ];
        }
        for my $key (@req) {
            if (!$count{$key}) {
                err("00-index.md §2.6 coverage map is missing the row for $key");
                next;
            }
            if ($count{$key} > 1) {
                err("00-index.md §2.6 coverage map has duplicate rows for $key");
                next;
            }
            my ($who, $when, $status) = @{ $rows{$key} };
            if (!$allowed_status{$status}) {
                err("00-index.md §2.6 coverage row $key has invalid status '$status'");
                next;
            }
            my $is_omitted_doc = ($key =~ m{^docs/} && $valid_na{$key}) ? 1 : 0;
            my $is_omitted_agent = $omitted_agent{$key} ? 1 : 0;
            my $is_web_launch = ($key eq 'docs/checklists/web-launch.md') ? 1 : 0;
            if ($is_omitted_doc || $is_omitted_agent) {
                my $why = $effective_mode eq 'lean' ? 'lean mode' : 'custom subset';
                $why = 'no UI' if $key eq 'docs/09-uiux-spec.md';
                $why = 'no API' if $key eq 'docs/08-api-spec.md';
                if ($status ne "N/A — $why") {
                    err("00-index.md §2.6 row $key is skipped for mode '$effective_mode' but status is '$status' (expected N/A — $why)");
                }
                next;
            }
            if ($is_web_launch) {
                err("00-index.md §2.6 invalid future web launch status '$status'")
                    unless $status =~ m{^(?:Not yet due|N/A — no web UI|Verified|Agent-checked)$};
                err("00-index.md §2.6 web launch checklist is still 'Not yet due' at closeout; record local web-launch evidence (or N/A — no web UI)")
                    if $closeout && $status eq 'Not yet due';
                next;
            }
            next if $prepare && $key eq 'docs/checklists/pre-execution.md'
                && ($status eq 'Not yet due' || $status eq 'Agent-checked');
            my $user_due = $who =~ /\bUser\b/ || $key =~ m{^docs/(?:\d\d-|phases/|checklists/)}
                || $key =~ m{^docs/agents/(?:00-|15-|20-)} || $key eq 'AGENTS.md';
            err("00-index.md §2.6 coverage row $key is due before coding (found '$status')")
                unless $status eq 'Verified' || (!$user_due && $status eq 'Agent-checked');
        }
    }

    # §5 Security gates
    my $s5 = section_body($ilines, qr/^5\.\s+Security gates\b/);
    my $gt = table_in($s5, 'Gate', 'Required before', 'Status', 'Evidence', 'Date');
    if (!$gt) {
        err("00-index.md §5 Security gates table is missing");
    }
    else {
        my %gate_status = map { $_ => 1 } ('Not started', 'In progress', 'Passed', 'Failed');
        my %seen;
        for my $r (@{ $gt->{rows} }) {
            my ($gate, $req, $status, $evidence, $date) = map { trim($_ // '') } @$r;
            next if $gate eq '';
            my ($n) = $gate =~ /^Gate\s+([1-3])\b/;
            next unless defined $n;
            $seen{$n}++;
            if ($seen{$n} > 1) {
                err("00-index.md §5 has duplicate Gate $n row");
                next;
            }
            if (!$gate_status{$status}) {
                err("00-index.md §5 Gate $n has invalid status '$status'");
                next;
            }
            if ($status eq 'Passed') {
                err("Gate $n is Passed without evidence and date") if is_blankish($evidence) || !valid_date($date);
                if ($n == 1) {
                    err("Gate 1 evidence does not cite G1-12 and a consistency report")
                        unless $evidence =~ /\bG1-12\b/i && $evidence =~ m{(?:\.md\b|https?://\S+|report\s+\S+)}i;
                    err("Gate 1 predates Stage 4 approval")
                        if $stage_dates{4} && valid_date($date) && $date lt $stage_dates{4};
                }
            }
            elsif ($n == 1 && (!$prepare || $status eq 'Failed')) {
                err("Gate 1 is marked $status (final readiness requires Passed)");
            }
        }
        for my $n (1 .. 3) {
            err("00-index.md §5 is missing the Gate $n row") unless $seen{$n};
        }
    }
}

# ---------------------------------------------------------------------------
# Checklist IDs are fixed. A deleted or empty item cannot count as completed.
sub check_items {
    my ($file, $lines, $prefix, $required) = @_;
    my %expected = map { $_ => 1 } @$required;
    my %seen;
    for my $line (@$lines) {
        if ($line !~ /^- \[([ xX])\]\s+(\Q$prefix\E-\d{3})\s+\S/) {
            err("$file has an unchecked or malformed item: $line") if $line =~ /^- \[ \]/;
            next;
        }
        my ($mark, $id) = ($1, $2);
        err("$file has unexpected item $id") unless $expected{$id};
        err("$file has duplicate item $id") if $seen{$id}++;
        err("$file item $id is unchecked") if $mark eq ' ' && !$waived_chk{$id};
    }
    err("$file is missing required item $_") for grep { !$seen{$_} } @$required;
}

sub keyed_rows {
    my ($file, $table) = @_;
    my %rows;
    for my $row (@{ $table->{rows} || [] }) {
        my ($key, @values) = @$row;
        err("$file has duplicate field: $key") if exists $rows{$key};
        $rows{$key} = \@values;
    }
    return %rows;
}

sub check_pre {
    my $file = 'docs/checklists/pre-execution.md';
    my ($lines, $error) = read_lines($file);
    if ($error) { err($error); return }
    check_items($file, $lines, 'PRE', \@PRE_IDS);
    my %rows = keyed_rows($file, table_in($lines, 'Field', 'Value'));
    my %field = map { $_ => $rows{$_}[0] // '' } keys %rows;
    my $active = $field{'Active phase'} // '';
    if ($closeout) {
        err("$file Active phase is missing") if is_blankish($active);
    }
    else {
        err("$file Active phase does not match the selected phase file")
            unless $phase_basename && $active =~ m{^`?(?:docs/phases/)?\Q$phase_basename\E`?$};
    }
    err("$file Prepared by is missing") if is_blankish($field{'Prepared by'}) || !has_letter($field{'Prepared by'});
    err("$file Date is missing a YYYY-MM-DD date") unless valid_date($field{Date});
    err("$file Gate must be G1-14") unless ($field{Gate} // '') eq 'G1-14';

    my $signoff = section_body($lines, qr/^Sign-off\b/);
    my %role = keyed_rows($file, table_in($signoff, 'Role', 'Name', 'Date', 'Decision'));
    my ($agent, $prepared, $decision) = @{ $role{'Agent (prepared)'} || [] };
    err("$file requires the Agent (prepared) signature, date and Prepared decision")
        if is_blankish($agent) || !has_letter($agent) || !valid_date($prepared) || ($decision // '') ne 'Prepared';

    my ($name, $date, $result) = @{ $role{'User (confirmed)'} || [] };
    my $confirmation = $field{'User confirmation'};
    if ($prepare && defined $confirmation && defined $result &&
            !grep { !defined $_ || ($_ ne '' && $_ ne 'Not yet due') } ($name, $date, $result, $confirmation)) {
        ok("PRE prepared for G1-14 confirmation");
        return;
    }
    err("$file records Changes requested") if ($result // '') eq 'Changes requested' ||
        ($confirmation // '') =~ /Changes requested/i;
    err("$file missing confirmed user, date or decision")
        if is_blankish($name) || !has_letter($name) || !valid_date($date) || ($result // '') ne 'Confirmed'
            || is_blankish($confirmation) || !has_letter($confirmation);
}

sub check_reviewer {
    my $file = 'docs/checklists/requirements.md';
    my ($lines, $error) = read_lines($file);
    if ($error) { err($error); return }
    check_items($file, $lines, 'CHK', \@CHK_IDS);
    my $section = section_body($lines, qr/^Reviewer sign-off\b/);
    my %rows = keyed_rows($file, table_in($section, 'Field', 'Value'));
    my $reviewer = $rows{'Reviewed by'}[0];
    err("$file Reviewed by is missing") if is_blankish($reviewer) || !has_letter($reviewer);
    err("$file reviewer date is missing a YYYY-MM-DD date") unless valid_date($rows{Date}[0]);
}

hdr('PRE and reviewer sign-off');
check_pre();
check_reviewer();

hdr('Project memory');

my $mem_path = "$target/docs/agents/14-project-memory.md";
my ($mlines, $merr) = read_lines($mem_path);
if (!defined $mlines) {
    err("cannot read docs/agents/14-project-memory.md: $merr");
}
else {
    if (defined section_body($mlines, qr/^9\.\s+Session handoff log\b/)) {
        ok("memory has the session handoff log (§9)");
    }
    else {
        err("memory is missing the session handoff log heading '## 9. Session handoff log'");
    }
    my $history = section_body($mlines, qr/^9\.\s+Session handoff log\b/);
    my $handoffs = grep { /^\|\s*SH-\d+\s*\|\s*\d{4}-\d{2}-\d{2}\s*\|/ } @{ $history || [] };
    if ($handoffs > 0) {
        ok("memory has at least one session handoff row (SH-xxx)");
    }
    else {
        err("memory has no session handoff row (SH-xxx)");
    }
    if (defined section_body($mlines, qr/^12\.\s+Memory health check\b/)) {
        ok("memory has a health check section (§12)");
    }
    else {
        err("memory is missing the memory health check heading '## 12. Memory health check'");
    }
}
# ---------------------------------------------------------------------------
# Closeout mode inspects every phase after implementation. It never replaces
# Gate 2 or Gate 3, which stay separate deploy checks.
sub check_closeout {
    my $tracker = table_in(section_body($ilines, qr/^4\.\s+Phase tracker/),
        'Phase', 'File', 'Status', 'Started', 'Completed', 'Evidence');
    if (!$tracker) {
        err('00-index.md §4 Phase tracker table is missing');
        return;
    }
    my %disk = map { my $rel = $_; $rel =~ s{^docs/}{}; ($rel => 1) } @phases;
    err('no phase files found in docs/phases/') unless @phases;

    my (%seen, %tracked, @rows);
    for my $row (@{ $tracker->{rows} }) {
        my ($num, $file, $state, $started, $completed, $evidence) = map { trim($_ // '') } @$row;
        next if $num eq '' && $file eq '';
        if ($num !~ /^\d+$/ || int($num) < 1) {
            err("00-index.md §4 has an invalid phase number '$num'");
            next;
        }
        my $n = int $num;
        err("00-index.md §4 has duplicate phase $n") if $seen{$n}++;
        $file =~ s/`//g;
        $file =~ s{^docs/}{};
        $tracked{$file} = 1 if $file ne '';
        err("Phase $n in 00-index.md §4 is '$state'; closeout requires every phase Done") if $state ne 'Done';
        if ($file !~ m{^phases/phase-(\d{2,})-[^/]+\.md$} || int($1) != $n) {
            err("Phase $n in 00-index.md §4 must name a canonical phases/phase-" . sprintf('%02d', $n) . "-slug.md file");
        }
        elsif (!$disk{$file}) {
            err("Phase $n file docs/$file is missing from docs/phases/");
        }
        err("Phase $n is missing a YYYY-MM-DD Started date in 00-index.md §4") unless valid_date($started);
        err("Phase $n is missing a YYYY-MM-DD Completed date in 00-index.md §4") unless valid_date($completed);
        err("Phase $n Completed date predates Started")
            if valid_date($started) && valid_date($completed) && $completed lt $started;
        err("Phase $n is missing verification evidence in 00-index.md §4")
            if is_blankish($evidence) || length($evidence) < 3;
        push @rows, [ $n, $file, $state, $started, $completed ];
    }
    err('00-index.md §4 Phase tracker has no phase rows') unless @rows;

    my @nums = sort { $a <=> $b } keys %seen;
    my $expect = 1;
    for my $n (@nums) {
        if ($n != $expect) {
            err('00-index.md §4 phase numbers must be contiguous from 01 (missing ' . sprintf('%02d', $expect) . ')');
            last;
        }
        $expect++;
    }
    for my $rel (sort keys %disk) {
        err("phase file docs/$rel is not listed in 00-index.md §4") unless $tracked{$rel};
    }

    my ($latest_done, $latest_phase);
    my %ready;
    for my $r (@rows) {
        my ($n, $file, $state, $started, $completed) = @$r;
        if (valid_date($completed) && (!$latest_done || $completed gt $latest_done
                || ($completed eq $latest_done && $n > $latest_phase))) {
            $latest_done = $completed;
            $latest_phase = $n;
        }
        next unless $file =~ m{^phases/phase-\d{2,}-[^/]+\.md$} && $disk{$file} && $state eq 'Done';
        my ($plines, $perr) = read_lines("$target/docs/$file");
        if (!defined $plines) {
            err("cannot read phase docs/$file: $perr");
            next;
        }
        my ($pnum) = $file =~ m{^phases/phase-(\d+)-};
        my $before = $errors;
        my $fields = table_in($plines, 'Field', 'Value');
        my %pf;
        for my $fr (@{ $fields->{rows} || [] }) {
            my ($k, $v) = map { trim($_ // '') } @$fr;
            next if $k eq '';
            err("phase docs/$file has duplicate field: $k") if exists $pf{lc $k};
            $pf{lc $k} = $v;
        }
        err("phase docs/$file Status must be Done at closeout (found '" . ($pf{'status'} // '') . "')")
            unless ($pf{'status'} // '') eq 'Done';
        err("phase docs/$file is missing a Goal") if is_blankish($pf{'goal'});

        my $deps = $pf{'depends on'} // '';
        if ($deps !~ /^(?:—|-|none|n\/a|no dependency)$/i) {
            for my $part (split /,/, $deps) {
                if ($part =~ /^\s*(?:phase[-\s]?)?(\d+)\s*$/i && $1 > 0 && $1 < $pnum) {
                    my @dep = grep { $_->[0] == $1 && $_->[2] eq 'Done' } @rows;
                    err("phase docs/$file depends on Phase $1 which is not Done") unless @dep;
                }
                else {
                    err("phase docs/$file has invalid dependency '$part'");
                }
            }
        }

        my %sections;
        for my $spec (
            [ Scope => qr/^Scope\b/ ],
            [ Tasks => qr/^Tasks\b/ ],
            [ 'Acceptance criteria' => qr/^Acceptance criteria\b/ ],
            [ 'Security checks' => qr/^Security checks\b/ ],
            [ 'Verification evidence' => qr/^Verification evidence\b/ ],
        ) {
            my ($name, $re) = @$spec;
            my $body = section_body($plines, $re);
            if (!defined $body) {
                err("phase docs/$file is missing section '## $name'");
            }
            else {
                $sections{$name} = $body;
            }
        }
        if (defined $sections{Scope}) {
            my $scope_txt = join(' ', @{ $sections{Scope} });
            err("phase docs/$file Scope section is empty or unresolved")
                if $scope_txt !~ /\S/ || is_placeholder($scope_txt);
        }
        if (defined $sections{Tasks}) {
            my $count = 0;
            for my $line (@{ $sections{Tasks} }) {
                if ($line =~ /^- \[ \]\s+CT-(\d{2,})\b/) {
                    err("phase docs/$file has an open convergence task CT-$1: $line");
                }
                elsif ($line =~ /^- \[ \]\s+T-(\d{2,})\b/) {
                    err("phase docs/$file has an unchecked task T-$1: $line");
                }
                elsif ($line =~ /^- \[[xX]\]\s+(?:T|CT)-\d{2,}\b/) {
                    $count++;
                }
                elsif ($line =~ /^- \[[ xX]\]\s+/) {
                    err("phase docs/$file has a malformed task line: $line");
                }
            }
            err("phase docs/$file Tasks has no tasks") unless $count;
        }
        for my $kind ([ 'Acceptance criteria', 'AC' ], [ 'Security checks', 'SC' ]) {
            my ($name, $prefix) = @$kind;
            next unless defined $sections{$name};
            my $count = 0;
            for my $line (@{ $sections{$name} }) {
                if ($line =~ /^- \[ \]\s+([A-Z]{2}-\d{2,})\b/) {
                    err("phase docs/$file has an unchecked $name item $1");
                }
                elsif ($line =~ /^- \[[xX]\]\s+([A-Z]{2}-\d{2,})\b/) {
                    if ($1 !~ /^\Q$prefix\E-/) {
                        err("phase docs/$file $name item $1 must use the $prefix-xx ID prefix");
                    }
                    else {
                        $count++;
                    }
                }
                elsif ($line =~ /^- \[[ xX]\]/) {
                    err("phase docs/$file $name has a malformed item line: $line");
                }
            }
            err("phase docs/$file $name has no checked $prefix-xx items") unless $count;
        }
        if (defined $sections{'Verification evidence'}) {
            my $et = table_in($sections{'Verification evidence'}, 'Check', 'Command / evidence', 'Result');
            if (!$et) {
                err("phase docs/$file Verification evidence has no evidence table");
            }
            else {
                my $ev_rows = 0;
                for my $er (@{ $et->{rows} }) {
                    my ($check, $command, $result) = map { trim($_ // '') } @$er;
                    $ev_rows++;
                    if (is_blankish($check) || is_blankish($command) || is_blankish($result)
                            || $result =~ /^(?:Planned|Not started|In progress|Not run)\b/i) {
                        err("phase docs/$file has incomplete verification evidence for '$check' (result '$result')");
                    }
                }
                err("phase docs/$file Verification evidence table has no rows") unless $ev_rows;
            }
        }
        $ready{$n} = 1 if $errors == $before;
    }
    for my $r (@rows) {
        ok("Phase $r->[0] is Done with complete tasks and evidence")
            if $ready{$r->[0]} && $r->[2] eq 'Done';
    }

    if ($latest_done) {
        my ($memlines) = read_lines('docs/agents/14-project-memory.md');
        my $history = $memlines ? section_body($memlines, qr/^9\.\s+Session handoff log\b/) : undef;
        my @dates;
        for my $line (@{ $history || [] }) {
            push @dates, $1 if $line =~ /^\|\s*SH-\d+\s*\|\s*(\d{4}-\d{2}-\d{2})\s*\|/;
        }
        if (@dates) {
            my ($latest) = sort { $b cmp $a } @dates;
            if ($latest lt $latest_done) {
                err("latest session handoff ($latest) predates the last completed phase (Phase $latest_phase, $latest_done); append an SH-xx handoff");
            }
            else {
                ok("latest session handoff ($latest) covers the last completed phase (Phase $latest_phase, $latest_done)");
            }
        }
        else {
            err('no dated session handoff row found for closeout');
        }
    }

    my $gt = table_in(section_body($ilines, qr/^5\.\s+Security gates\b/),
        'Gate', 'Required before', 'Status', 'Evidence', 'Date');
    for my $r (@{ $gt->{rows} || [] }) {
        my ($gate, $req, $state) = map { trim($_ // '') } @$r;
        next unless $gate =~ /^Gate\s+([23])\b/;
        ok("Gate $1 status is '$state' (deploy gates stay separate from closeout)");
    }
}

# ---------------------------------------------------------------------------
hdr($closeout ? 'Phase closeout' : 'Active phase plan');

if ($closeout) {
    check_closeout();
}
elsif ($phase_rel eq '') {
    err('no unique active phase, pass --phase phase-NN-slug.md');
}
else {
    my $phase_path = "$target/$phase_rel";
    my ($phlines, $pherr) = read_lines($phase_path);
    if (!defined $phlines) {
        err("cannot read active phase $phase_rel: $pherr");
    }
    else {
        ok("active phase: $phase_rel");
        my ($phase_num) = $phase_basename =~ /^phase-(\d+)/;
        $phase_num = defined $phase_num ? int($phase_num) : -1;

        # Field table
        my %pf;
        my $pt = table_in($phlines, 'Field', 'Value');
        if ($pt) {
            for my $r (@{ $pt->{rows} }) {
                my ($k, $v) = map { trim($_ // '') } @$r;
                next if $k eq '';
                err("duplicate phase field: $k") if exists $pf{lc $k};
                $pf{ lc $k } = $v;
            }
        }
        my $status = $pf{'status'} // '';
        if ($status eq 'Blocked') {
            err("active phase status is Blocked; unblock and re-plan before coding");
        }
        elsif ($status eq 'Done') {
            err("active phase status is Done; select the next planned phase");
        }
        elsif ($status eq 'Not started' || $status eq 'In progress') {
            ok("active phase status is '$status'");
        }
        else {
            err("active phase has invalid or missing Status '$status' (expected Not started or In progress)");
        }

        err("active phase has no goal") if is_blankish($pf{goal});
        my $tracker = table_in(section_body($ilines, qr/^4\.\s+Phase tracker/), 'Phase', 'File', 'Status');
        my %phases;
        for my $row (@{ $tracker->{rows} || [] }) {
            my ($n, $file, $state) = @$row;
            next unless $n =~ /^\d+$/;
            $n = int $n;
            $file =~ s/`//g;
            $file =~ s{^docs/}{};
            err("duplicate phase $n in §4") if exists $phases{$n};
            err("another phase is In progress in §4") if $n != $phase_num && $state eq 'In progress';
            $phases{$n} = [$file, $state];
        }
        my ($active, $tracked) = @{ $phases{$phase_num} || [] };
        err("selected phase must match the file and status in §4")
            unless $phase_num > 0 && $active && "docs/$active" eq $phase_rel && $tracked eq $status;

        my $deps = $pf{'depends on'} // '';
        if ($deps !~ /^(?:—|-|none|n\/a|no dependency)$/i) {
            for my $part (split /,/, $deps) {
                err("invalid or unfinished dependency '$part'")
                    unless $part =~ /^\s*(?:phase[-\s]?)?(\d+)\s*$/i && $1 > 0 && $1 < $phase_num;
            }
        }
        my @previous = sort { $a <=> $b } grep { $_ > 0 && $_ < $phase_num } keys %phases;
        err("missing earlier phases in §4") unless @previous == $phase_num - 1;
        for my $n (@previous) {
            my ($file, $state) = @{ $phases{$n} };
            if ($state ne 'Done' || $file !~ m{^phases/phase-(\d{2,})-[^/]+\.md$} || $1 != $n) {
                err("dependency Phase $n must be Done with a canonical file in §4");
                next;
            }
            my ($lines) = read_lines("$target/docs/$file");
            my $fields = table_in($lines, 'Field', 'Value');
            my @states = grep { $_->[0] eq 'Status' } @{ $fields->{rows} || [] };
            err("dependency $file must be Done") unless @states == 1 && $states[0][1] eq 'Done';
        }

        # Required sections
        my %sections;
        for my $spec (
            [ Scope => qr/^Scope\b/ ],
            [ Tasks => qr/^Tasks\b/ ],
            [ 'Acceptance criteria' => qr/^Acceptance criteria\b/ ],
            [ 'Security checks' => qr/^Security checks\b/ ],
            [ 'Verification evidence' => qr/^Verification evidence\b/ ],
        ) {
            my ($name, $re) = @$spec;
            my $body = section_body($phlines, $re);
            if (!defined $body) {
                err("active phase is missing section '## $name'");
            }
            else {
                ok("phase has '## $name'");
                $sections{$name} = $body;
            }
        }
        if (defined $sections{Scope}) {
            my $scope_txt = join(' ', @{ $sections{Scope} });
            if ($scope_txt !~ /\S/ || is_placeholder($scope_txt)) {
                err("active phase Scope section is empty or unresolved");
            }
        }

        # Tasks
        my (%task_ids, @tasks, %trace_ac_sc, @trace_req);
        if (defined $sections{Tasks}) {
            for my $line (@{ $sections{Tasks} }) {
                next unless $line =~ /^- \[([ xX])\] ((?:T|CT)-\d{2,})\b(.*)$/;
                my ($mark, $id, $rest) = ($1, $2, $3);
                if ($task_ids{$id}++) {
                    err("active phase has duplicate task ID $id");
                }
                my @tags = ($rest =~ /\[((?:BR|FR|NFR|AC|SC)-\d{2,})\]/g);
                if (!@tags) {
                    err("task $id has no requirement/acceptance/security trace tag ([BR-xx], [FR-xx], [NFR-xx], [AC-xx], or [SC-xx])");
                }
                for my $tag (@tags) {
                    if ($tag =~ /^(AC|SC)-/) {
                        $trace_ac_sc{$tag} = 1;
                    }
                    elsif ($tag =~ /^(BR|FR|NFR)-/) {
                        push @trace_req, [ $id, $tag ];
                    }
                }
                my ($group) = $rest =~ /\[(`[^`]+`(?:,\s*`[^`]+`)*)\]/;
                my @paths = (($group // '') =~ /`([^`]+)`/g);
                if (!@paths) {
                    err("task $id has no backticked file path");
                }
                for my $p (@paths) {
                    if ($p eq '' || $p =~ /[\x00-\x1f\x7f]/ || $p =~ m{^[/~]} || $p =~ /^[A-Za-z]:[\\\/]/
                        || $p =~ m{(?:^|[\\/])\.\.(?:[\\/]|$)}) {
                        err("task $id has an unsafe or absolute path: $p");
                    }
                }
                my $desc = $rest;
                $desc =~ s/\[(?:BR|FR|NFR|AC|SC)-\d{2,}\]//g;
                $desc =~ s/`[^`]*`//g;
                $desc =~ s/\[P\]//g;
                $desc =~ s/[\[\]\s,\-]+//g;
                if ($desc eq '') {
                    err("task $id has no description of the observable outcome");
                }
                push @tasks, { id => $id, mark => $mark, tags => \@tags };
            }
            if (!@tasks) {
                err("active phase Tasks section has no tasks (expected '- [ ] T-001 ...')");
            }
            else {
                for my $line (@{ $sections{Tasks} }) {
                    if ($line =~ /^- \[[ xX]\] / && $line !~ /^- \[[ xX]\] (?:T|CT)-\d{2,}\b/) {
                        err("active phase has a malformed task line (missing T-xxx ID): $line");
                    }
                }
            }
        }

        # Acceptance criteria
        my (%ac_ids, %sc_ids);
        my $collect = sub {
            my ($name, $prefix, $store) = @_;
            return unless defined $sections{$name};
            my $count = 0;
            for my $line (@{ $sections{$name} }) {
                if ($line =~ /^- \[([ xX])\] ([A-Z]{2}-\d{2,})\b(.*)$/) {
                    my ($mark, $id, $rest) = ($1, $2, $3);
                    if ($id !~ /^\Q$prefix\E-/) {
                        err("$name item '$id' must use the $prefix-xx ID prefix");
                        next;
                    }
                    if ($store->{$id}++) {
                        err("$name has duplicate item $id");
                        next;
                    }
                    $count++;
                    my $txt = $rest;
                    $txt =~ s/`[^`]*`//g;
                    $txt =~ s/[\s().,;:\-]+//g;
                    if ($txt eq '') {
                        err("$name item $id has no measurable description");
                    }
                }
                elsif ($line =~ /^- \[[ xX]\]/) {
                    err("$name has a malformed item line: $line");
                }
            }
            if (!$count) {
                err("active phase $name section has no $prefix-xx items");
            }
        };
        $collect->('Acceptance criteria', 'AC', \%ac_ids);
        $collect->('Security checks', 'SC', \%sc_ids);

        # Verification evidence table
        my $evidence_txt = '';
        my $et = table_in($sections{'Verification evidence'}, 'Check', 'Command / evidence', 'Result');
        my $evidence_rows = 0;
        if (!$et) {
            err("active phase Verification evidence section has no evidence table (Check | Command / evidence | Result)");
        }
        else {
            for my $r (@{ $et->{rows} }) {
                my ($check, $command, $result) = @$r;
                $evidence_txt .= " $check";
                if (is_blankish($check) || is_blankish($command) || is_blankish($result)) {
                    err("incomplete verification evidence row for $check");
                }
                $evidence_rows++;
            }
            if (!$evidence_rows) {
                err("active phase Verification evidence table has no rows");
            }
            else {
                ok("verification evidence table has $evidence_rows row(s)");
            }
        }

        # Trace cross-references
        for my $id (sort keys %trace_ac_sc) {
            my $defined = ($id =~ /^AC-/) ? $ac_ids{$id} : $sc_ids{$id};
            err("a task traces to $id which is not defined in the phase") unless $defined;
        }
        for my $id (sort keys %ac_ids) {
            if (!$trace_ac_sc{$id} && $evidence_txt !~ /\Q$id\E\b/) {
                err("acceptance criterion $id is not mapped to any task trace or evidence row");
            }
        }
        for my $id (sort keys %sc_ids) {
            if (!$trace_ac_sc{$id} && $evidence_txt !~ /\Q$id\E\b/) {
                err("security check $id is not mapped to any task trace or evidence row");
            }
        }

        my %defined;
        for my $source (qw(01-brd 02-prd 03-srs)) {
            my ($lines, $error) = read_lines("$target/docs/$source.md");
            if ($error) { err($error); next }
            for (@$lines) {
                $defined{$1} = 1 if /^(?:\|\s*|#{2,4}\s+)((?:BR|FR|NFR)-\d{2,})\b/;
            }
        }
        for my $trace (@trace_req) {
            my ($task, $id) = @$trace;
            err("task $task traces to undefined requirement $id") unless $defined{$id};
        }
    }
}

print "Summary: $errors error(s), $warnings warning(s)\n";
if ($errors) {
    print "Result: NOT READY\n";
    exit 1;
}
if ($closeout) {
    print "Result: CLOSEOUT READY (all phases Done; Gate 2 and Gate 3 remain separate deploy gates)\n";
    exit 0;
}
print $prepare ? "Result: PREPARED (obtain G1-14 confirmation, record Gate 1, then rerun without --prepare)\n"
               : "Result: READY\n";
