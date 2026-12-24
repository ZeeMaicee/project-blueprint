#!/usr/bin/env perl
# Validates the discovery question bank against the portable question contract:
#   - 1-3 questions per round (one round = one question-tool call)
#   - header <= 12 characters
#   - question ends with "?"
#   - 2-3 options per single-select question; 2-4 per (multi-select) question
#   - every option uses: `Label` — one-line description (label 1-5 words)
#
# Usage: perl tests/check-question-bank.pl references/discovery.md

use strict;
use utf8;
use open qw(:std :encoding(UTF-8));
use warnings;

my $file = shift @ARGV or die "usage: $0 <discovery.md>\n";
open my $fh, '<', $file or die "cannot open $file: $!\n";

my (@errors, %headers, %rounds, %ids);
my $deploy_target = 0;

my $round         = '';
my $round_line    = 0;
my $round_q_count = 0;

my $q_line     = 0;
my $q_title    = '';
my $q_multi    = 0;
my $q_header;
my $q_question;
my @q_options;

sub finalize_question {
    return unless $q_line;

    if (!defined $q_header) {
        push @errors, "$file:$q_line: $q_title: missing '- header:'";
    } elsif (length($q_header) > 12) {
        push @errors, "$file:$q_line: $q_title: header '$q_header' is "
            . length($q_header) . " chars (max 12)";
    }

    if (defined $q_header && $headers{lc $q_header}++) {
        push @errors, "$file:$q_line: duplicate header '$q_header'";
    }
    my ($id) = $q_title =~ /^(Q\d+\.\d+)/;
    push @errors, "$file:$q_line: invalid or duplicate question ID" unless $id && !$ids{$id}++;
    if (!defined $q_question) {
        push @errors, "$file:$q_line: $q_title: missing '- question:'";
    } elsif ($q_question !~ /\?$/) {
        push @errors, "$file:$q_line: $q_title: question must end with '?'";
    }

    my $count = scalar @q_options;
    my $max   = $q_multi ? 4 : 3;
    if ($count < 2) {
        push @errors, "$file:$q_line: $q_title: $count option(s) (min 2)";
    } elsif ($count > $max) {
        my $kind = $q_multi ? ' for multi-select' : '';
        push @errors, "$file:$q_line: $q_title: $count options (max $max$kind)";
    }

    my $i = 0;
    for my $opt (@q_options) {
        my ($line, $label, $desc) = @$opt;

        if ($label =~ /\(Recommended\)/i) {
            push @errors, "$file:$line: recommendation must be first and unique" if $i || $label !~ / \(Recommended\)$/;
            push @errors, "$file:$line: no recommendation allowed for $id"
                if $id && $id =~ /^Q(?:0\.2|1\.[4678]|2\.[23]|4\.\d+)$/;
        }
        $i++;
        push @errors, "$file:$line: add a gloss to '$label'"
            if $label =~ /^(?:Vue \/ Nuxt \/ SvelteKit|Blue-green \/ canary)$/;
        if ($label =~ /^(other|select all.*)$/i) {
            push @errors, "$file:$line: $q_title: never hardcode '$label' as an option";
        }

        (my $base = $label) =~ s/\s+\(Recommended\)$//;
        if ($base =~ /[A-Z]/ && $base !~ /[a-z]/) {
            push @errors, "$file:$line: $q_title: label '$label' is a bare acronym; add a plain-language gloss";
        }
        my @words = grep { /[\p{L}\p{N}]/ } split /\s+/, $base;
        if (@words < 1 || @words > 5) {
            push @errors, "$file:$line: $q_title: label '$label' has "
                . scalar(@words) . " words (allowed 1-5, excluding '(Recommended)')";
        }

        if ($desc =~ /^\s*$/ || $desc =~ /\s$/) {
            push @errors, "$file:$line: $q_title: option '$label' needs a trimmed one-line description";
        }
    }

    if (($q_title // '') =~ /^Q0\.2\b/) {
        my %labels = map { $_->[1] => 1 } @q_options;
        if (@q_options != 2 || !$labels{'Bahasa Indonesia'} || !$labels{'English'}) {
            push @errors, "$file:$q_line: $q_title: output language must offer exactly 'Bahasa Indonesia' and 'English'";
        }
    }

    $q_line     = 0;
    $q_title    = '';
    $q_multi    = 0;
    $q_header   = undef;
    $q_question = undef;
    @q_options  = ();
}

sub finalize_round {
    finalize_question();
    return unless $round ne '';

    if ($round =~ /plain text/i) {
        if ($round_q_count > 0) {
            push @errors, "$file:$round_line: $round: plain-text rounds must not use structured questions";
        }
    } elsif ($round_q_count < 1 || $round_q_count > 3) {
        push @errors, "$file:$round_line: $round: $round_q_count question(s) (must be 1-3 per call)";
    }

    $round         = '';
    $round_line    = 0;
    $round_q_count = 0;
}

my $line_no = 0;
while (my $line = <$fh>) {
    $line_no++;
    chomp $line;

    if ($line =~ /^##\s+(.+?)\s*$/) {
        finalize_round();
        my $heading = $1;
        if ($heading =~ /^Round\b/) {
            my ($code) = $heading =~ /^Round\s+(\w+)/;
            push @errors, "$file:$line_no: duplicate round $code" if defined $code && $rounds{$code}++;
            $round      = $heading;
            $round_line = $line_no;
        }
        next;
    }

    if ($line =~ /^###\s+(Q\S+.*?)\s*$/ && $round ne '') {
        finalize_question();
        $q_line    = $line_no;
        $q_title   = $1;
        $q_multi   = ($q_title =~ /\(multi-select\)/) ? 1 : 0;
        $round_q_count++;
        next;
    }

    $deploy_target = 1 if $round =~ /^Round 6\b/ && $line =~ /^\d+\..*deployment target.*provider.*region.*\?$/i;
    next unless $q_line;

    if ($line =~ /^- header:\s*`([^`]+)`\s*$/) {
        $q_header = $1;
    } elsif ($line =~ /^- question:\s*`([^`]+)`\s*$/) {
        $q_question = $1;
    } elsif ($line =~ /^  - `([^`]+)` — (.+)$/) {
        push @q_options, [$line_no, $1, $2];
    } elsif ($line =~ /^  - /) {
        push @errors, "$file:$line_no: $q_title: option must use `Label` — description";
    }
}

finalize_round();
close $fh;
for my $code (qw(0 1A 1B 1C 2A 2B 3A 3B 3C 4 5A 5B 5C 5D 6)) {
    push @errors, "$file: missing round $code" unless $rounds{$code};
}
for my $id (qw(Q0.1 Q0.2 Q1.4 Q1.6 Q1.7 Q1.8 Q2.2 Q2.3 Q4.1 Q4.2)) {
    push @errors, "$file: missing question $id" unless $ids{$id};
}
push @errors, "$file: missing explicit deployment target" unless $deploy_target;

if (@errors) {
    print STDERR "$_\n" for @errors;
    exit 1;
}

print "ok: question bank satisfies the portable contract\n";
