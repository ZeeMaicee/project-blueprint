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
use warnings;

my $file = shift @ARGV or die "usage: $0 <discovery.md>\n";
open my $fh, '<', $file or die "cannot open $file: $!\n";

my @errors;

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

    for my $opt (@q_options) {
        my ($line, $label, $desc) = @$opt;

        if ($label =~ /^(other|select all.*)$/i) {
            push @errors, "$file:$line: $q_title: never hardcode '$label' as an option";
        }

        (my $base = $label) =~ s/\s+\(Recommended\)$//;
        if ($base =~ /[A-Z]/ && $base !~ /[a-z]/) {
            push @errors, "$file:$line: $q_title: label '$label' is a bare acronym; add a plain-language gloss";
        }
        my @words = grep { /[A-Za-z0-9]/ } split /\s+/, $base;
        if (@words < 1 || @words > 5) {
            push @errors, "$file:$line: $q_title: label '$label' has "
                . scalar(@words) . " words (allowed 1-5, excluding '(Recommended)')";
        }

        if ($desc =~ /^\s*$/ || $desc =~ /\s$/) {
            push @errors, "$file:$line: $q_title: option '$label' needs a trimmed one-line description";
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

if (@errors) {
    print STDERR "$_\n" for @errors;
    exit 1;
}

print "ok: question bank satisfies the portable contract\n";
