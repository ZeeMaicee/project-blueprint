package BlueprintScan;

# Project Blueprint — shared Markdown scan scope and parser.
#
# Used by scripts/validate-docs.sh and scripts/review-digest.sh. Both tools
# share this module so scope rules, marker detection, fences, and link checks
# cannot drift apart.

use strict;
use warnings;
use Exporter 'import';
use Cwd qw(abs_path);
use File::Spec;
use File::Basename qw(dirname basename);

our @EXPORT_OK = qw(
    blueprint_markdown_files blueprint_scan parse_markdown_text
    read_project_mode read_output_language valid_na_docs allowed_na_docs stage_manifest
    project_docs agent_docs document_stage read_text markdown_lines phase_files
);

my %SKIP_DIR = map { $_ => 1 } qw(.git .hg .svn node_modules vendor .venv venv dist build coverage target .next out);

my @STAGES = (
    [qw(docs/00-index.md docs/01-brd.md docs/02-prd.md)],
    [qw(docs/03-srs.md docs/04-sad.md docs/05-hld.md docs/06-lld.md
        docs/07-ddd.md docs/08-api-spec.md docs/09-uiux-spec.md)],
    [qw(docs/10-tdd.md docs/11-test-plan.md docs/12-deployment-plan.md
        docs/13-operations-runbook.md docs/14-drp.md)],
);
my @ALL_DOCS = map { @$_ } @STAGES;
my %DOC_STAGE;
for my $i (0 .. $#STAGES) {
    $DOC_STAGE{$_} = $i + 1 for @{ $STAGES[$i] };
}

# Documents whose optional N/A status is allowed per mode. Core security and
# gate evidence documents (index, BRD, PRD, SRS, SAD, DDD, test plan,
# deployment plan, runbook, DRP, checklists) are never in this list.
my %OPTIONAL = map { $_ => 1 } qw(
    docs/05-hld.md docs/06-lld.md docs/08-api-spec.md docs/09-uiux-spec.md docs/10-tdd.md
);
my %ALLOWED_NA = (full => {}, lean => \%OPTIONAL, custom => \%OPTIONAL);

my @ALL_AGENT_DOCS = qw(
    README.md 00-project-rules.md 01-system-overview.md 02-architecture.md
    03-orchestrator.md 04-planner-agent.md 05-architect-agent.md 06-backend-agent.md
    07-frontend-agent.md 08-qa-agent.md 09-debug-agent.md 10-security-agent.md
    11-devops-agent.md 12-reporter-agent.md 13-agent-communication.md
    14-project-memory.md 15-workflow.md 16-repository-structure.md
    17-coding-standard.md 18-testing-standard.md 19-deployment.md 20-roadmap.md
);
my @LEAN_AGENT_DOCS = qw(
    README.md 00-project-rules.md 03-orchestrator.md 04-planner-agent.md
    12-reporter-agent.md 14-project-memory.md 15-workflow.md 20-roadmap.md
);
sub project_docs { return @ALL_DOCS }
sub agent_docs { return $_[0] eq 'lean' ? @LEAN_AGENT_DOCS : @ALL_AGENT_DOCS }
sub document_stage { return $DOC_STAGE{$_[0]} // 4 }

# All reads of managed documents share containment and I/O checks.
sub read_text {
    my ($root, $rel) = @_;
    die "error: unsafe path $rel\n" if _bad_path_chars($rel) || $rel =~ m{(?:^|/)\.\.(?:/|$)}
        || $rel =~ m{^/} || _has_symlink_component($root, $rel);
    my $path = "$root/$rel";
    die "error: cannot read regular file $rel\n" unless -f $path && -r _ && ((stat _)[2] & 0444);
    open my $fh, '<:raw', $path or die "error: cannot read $rel: $!\n";
    my $text = '';
    while (1) {
        my $n = read $fh, my $buf, 65536;
        die "error: read failed for $rel: $!\n" unless defined $n;
        last unless $n;
        $text .= $buf;
    }
    close $fh or die "error: close failed for $rel: $!\n";
    return $text;
}

sub allowed_na_docs {
    my ($mode) = @_;
    $mode = 'full' unless defined $mode && exists $ALLOWED_NA{$mode};
    return { %{ $ALLOWED_NA{$mode} } };
}

sub _norm_rel {
    my ($path) = @_;
    $path =~ s{^\./}{};
    $path =~ s{^/+}{};
    $path =~ s{/+}{/}g;
    $path =~ s{/$}{};
    return $path;
}

sub _glob_re {
    my ($pattern) = @_;
    my $re = '';
    for my $ch (split //, $pattern) {
        if ($ch eq '*') { $re .= '.*'; }
        elsif ($ch eq '?') { $re .= '.'; }
        else { $re .= quotemeta($ch); }
    }
    return qr/^$re$/;
}

sub _rel_from_abs {
    my ($target, $abs) = @_;
    $abs =~ s/^\Q$target\E\/?//;
    return $abs;
}

sub _inside_target {
    my ($target, $abs) = @_;
    return $abs eq $target || index($abs, "$target/") == 0;
}

sub _bad_path_chars {
    my ($s) = @_;
    return 1 if $s =~ /[\x00-\x1f\x7f]/;
    return 0;
}

sub _has_symlink_component {
    my ($target, $rel) = @_;
    my $path = $target;
    for my $part (split m{/}, $rel) {
        next if $part eq '' || $part eq '.';
        $path .= "/$part";
        return 1 if -l $path;
    }
    return 0;
}

sub _read_index_lines {
    my ($target) = @_;
    my $rel = 'docs/00-index.md';
    return () if _has_symlink_component($target, $rel);
    my $index = "$target/$rel";
    return () unless -f $index;
    return markdown_lines(read_text($target, $rel));
}

sub read_project_mode {
    my ($target) = @_;
    my @lines = _read_index_lines($target);
    my $value;
    my $count = 0;
    for my $line (@lines) {
        if ($line =~ /^\|\s*Project mode\s*\|\s*(.*?)\s*\|\s*$/) {
            $value = $1;
            $count++;
        }
    }
    return ('', 'missing') unless $count;
    return ('', 'ambiguous') if $count > 1;
    my $v = $value;
    $v =~ s/^\s+|\s+$//g;
    $v = lc $v;
    if ($v eq 'full blueprint') { return ('full', 'ok'); }
    if ($v eq 'lean mode')       { return ('lean', 'ok'); }
    if ($v eq 'custom subset')   { return ('custom', 'ok'); }
    return ('', 'invalid');
}

sub read_output_language {
    my ($target) = @_;
    my @lines = _read_index_lines($target);
    my ($value, $count) = ('', 0);
    for my $line (@lines) {
        if ($line =~ /^\|\s*Output language\s*\|\s*(.*?)\s*\|\s*$/) {
            $value = $1;
            $count++;
        }
    }
    return ('', 'missing') unless $count;
    return ('', 'ambiguous') if $count > 1;
    my $v = lc $value;
    $v =~ s/^\s+|\s+$//g;
    return ('Bahasa Indonesia', 'ok') if $v eq 'bahasa indonesia';
    return ('English', 'ok') if $v eq 'english';
    return ('', 'invalid');
}

# Parse the Document tracker (§3) only. Returns a hashref:
#   statuses => { basename => status }, duplicates => [names], invalid_na => [docs], na => { site-relative => 1 }
sub _tracker_state {
    my ($target, $mode) = @_;
    my @lines = _read_index_lines($target);
    my $in = 0;
    my %status;
    my %count;
    for my $line (@lines) {
        if ($line =~ /^##\s+3\.\s+Document tracker\b/) { $in = 1; next; }
        if ($in && $line =~ /^##\s+/) { last; }
        next unless $in;
        if ($line =~ /^\|\s*\d+\s*\|\s*[^|]*\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|/) {
            my ($file, $st) = ($1, $2);
            $file =~ s/^\s+|\s+$//g;
            $st =~ s/^\s+|\s+$//g;
            $count{$file}++;
            $status{$file} = $st if !exists $status{$file};
        }
    }
    my %allowed = %{ allowed_na_docs($mode) };
    my (%na, @dup, @invalid);
    for my $file (sort keys %status) {
        push @dup, $file if $count{$file} > 1;
        my $rel = "docs/$file";
        if ($status{$file} eq 'N/A') {
            if ($allowed{$rel}) { $na{$rel} = 1; }
            else { push @invalid, $rel; }
        }
    }
    return { statuses => \%status, na => \%na, duplicates => \@dup, invalid_na => \@invalid };
}

sub valid_na_docs {
    my ($target, $mode) = @_;
    my $mode_eff = defined $mode ? $mode : (read_project_mode($target))[0];
    $mode_eff = 'full' unless length $mode_eff;
    my $st = _tracker_state($target, $mode_eff);
    return $st->{na};
}

sub stage_manifest {
    my ($mode, $stage, $na) = @_;
    $mode = 'full' unless defined $mode && exists $ALLOWED_NA{$mode};
    $na ||= {};
    my @out;
    for my $doc (@ALL_DOCS) {
        my $st = $DOC_STAGE{$doc};
        next if defined $stage && $st > $stage;
        next if $na->{$doc};
        push @out, $doc;
    }
    if (!defined $stage || $stage >= 4) {
        my @agents = agent_docs($mode);
        push @out, map { "docs/agents/$_" } @agents;
        push @out, 'docs/checklists/requirements.md';
        push @out, 'README.md', 'AGENTS.md';
        if (!defined $stage) {
            push @out, 'docs/checklists/pre-execution.md', 'docs/checklists/web-launch.md';
        }
    }
    return @out;
}

sub _esc {
    my ($s) = @_;
    $s = '' unless defined $s;
    $s =~ s/([\x00-\x1f\x7f])/sprintf('\\x%02x', ord($1))/ge;
    return $s;
}

sub phase_files {
    my ($target) = @_;
    my $dir = "$target/docs/phases";
    return () if _has_symlink_component($target, 'docs/phases') || -l $dir || !-d $dir;
    opendir my $dh, $dir or die "error: cannot read docs/phases: $!\n";
    my @names = sort grep { /^phase-.*\.md$/is } readdir $dh;
    closedir $dh;
    my @out;
    for my $name (@names) {
        my $abs = "$dir/$name";
        die "error: unsafe phase file " . _esc($name) . "\n" if -l $abs || _bad_path_chars($name);
        die "error: invalid phase file " . _esc($name) . "\n"
            unless -f $abs && $name =~ /^phase-\d{2,}-.+\.md$/;
        push @out, "docs/phases/$name";
    }
    return @out;
}

sub _walk_md {
    my ($dir, $target, $add, $origin) = @_;
    return if -l $dir || !-d $dir;
    my %visited;
    my @queue = ($dir);
    while (my $current = shift @queue) {
        my $canon = abs_path($current);
        die "error: directory outside project or unreadable: $current\n"
            unless defined $canon && _inside_target($target, $canon);
        next if $visited{$canon}++;
        opendir my $dh, $current or die "error: cannot read directory $current: $!\n";
        my @names = sort grep { $_ ne '.' && $_ ne '..' } readdir $dh;
        closedir $dh;
        for my $name (@names) {
            my $path = "$current/$name";
            if (_bad_path_chars($name)) {
                push @{ $add->{unsafe_names} }, _esc(_rel_from_abs($target, $path));
                next;
            }
            next if -l $path;
            if (-d $path) {
                next if $SKIP_DIR{$name};
                next if $origin eq 'default' && $path eq "$target/docs/design";
                push @queue, $path;
            }
            elsif (-f $path && $path =~ /\.md$/i) {
                my $rel = _rel_from_abs($target, $path);
                if (!exists $add->{files}{$rel}) {
                    $add->{files}{$rel} = { abs => $path, origin => $origin };
                }
            }
        }
    }
}

sub blueprint_scan {
    my ($target, %opt) = @_;
    my $resolved = abs_path($target);
    die "error: project directory not found: $target\n" unless defined $resolved && -d $resolved;
    die "error: select a project directory below filesystem root\n" if $resolved eq '/';

    my $stage = $opt{stage};
    if (defined $stage) {
        die "error: unknown stage '$stage' (expected 1-4)\n" unless $stage =~ /^[1-4]$/;
    }

    my ($detected_mode, $mode_state) = read_project_mode($resolved);
    my ($output_language, $language_state) = read_output_language($resolved);
    my $mode = defined $opt{mode} && length $opt{mode} ? $opt{mode} : $detected_mode;
    $mode = 'full' unless length $mode && exists $ALLOWED_NA{$mode};

    my $tracker = _tracker_state($resolved, $mode);
    my $na = $tracker->{na};

    my @includes = @{ $opt{includes} || [] };
    my @excludes = @{ $opt{excludes} || [] };

    for my $kind ([ '--include', \@includes ], [ '--exclude', \@excludes ]) {
        my ($label, $arr) = @$kind;
        for my $raw (@$arr) {
            die "error: $label requires a non-empty value\n" unless defined $raw && $raw =~ /\S/;
            die "error: $label value contains unsupported control characters\n" if _bad_path_chars($raw);
            my $trimmed = $raw;
            $trimmed =~ s/^\s+|\s+$//g;
            if ($trimmed =~ m{^(?:/|~|[A-Za-z]:[\\/])} || File::Spec->file_name_is_absolute($trimmed)) {
                die "error: $label must be project-relative, not absolute: $raw\n";
            }
        }
    }

    my @ignore_lines;
    my $ignore_file = "$resolved/.blueprintignore";
    if (-e $ignore_file || -l $ignore_file) {
        for my $line (split /\r?\n/, read_text($resolved, '.blueprintignore')) {
            $line =~ s/^\s+|\s+$//g;
            next if $line eq '' || $line =~ /^#/;
            die "error: invalid .blueprintignore pattern\n" if _bad_path_chars($line);
            push @ignore_lines, _norm_rel($line);
        }
    }
    my @cli_excludes = map { _norm_rel($_) } @excludes;
    my @exclude_patterns = grep { length } (@ignore_lines, @cli_excludes);
    my @exclude_re = map { _glob_re($_) } grep { $_ ne '' } @exclude_patterns;

    my $acc = { files => {}, unsafe_names => [] };

    my @manifest = stage_manifest($mode, $stage, $na);
    my @missing;
    if (!defined($stage) || $stage == 4) {
        my @phases = phase_files($resolved);
        push @missing, 'docs/phases/phase-NN-*.md' unless @phases;
        push @manifest, @phases;
    }
    for my $rel (@manifest) {
        my $abs = "$resolved/$rel";
        if (_has_symlink_component($resolved, $rel) || !-f $abs) {
            push @missing, $rel;
            next;
        }
        # Preserve existing root instructions. Only scaffold-owned content is scanned.
        if ($rel eq 'README.md' || $rel eq 'AGENTS.md') {
            next unless read_text($resolved, $rel) =~ /<!--\s*project-blueprint:scaffold\s*-->/;
        }
        $acc->{files}{$rel} = { abs => $abs, origin => 'manifest' };
    }
    if (!defined $stage) {
        _walk_md("$resolved/docs", $resolved, $acc, 'default');
        delete $acc->{files}{$_} for keys %$na;
    }

    # Explicit includes add project-relative files or directories; exclusions still apply.
    for my $raw (@includes) {
        my $inc = _norm_rel($raw);
        die "error: include path is empty\n" if $inc eq '';
        my $abs = "$resolved/$inc";
        die "error: include path is outside the project or uses a symlink: $raw\n"
            if $inc =~ m{(?:^|/)\.\.(?:/|$)} || _has_symlink_component($resolved, $inc);
        my $canon = abs_path($abs);
        die "error: include path not found: $inc\n" unless defined $canon && -e $canon;
        die "error: include path is outside the project: $raw\n"
            unless _inside_target($resolved, $canon);
        if (-f $canon) {
            if ($canon =~ /\.md$/i) {
                my $rel = _rel_from_abs($resolved, $canon);
                if (!exists $acc->{files}{$rel}) {
                    $acc->{files}{$rel} = { abs => $canon, origin => 'include' };
                }
            }
            else { die "error: include must be a Markdown file or directory: $inc\n"; }
        }
        elsif (-d $canon) {
            _walk_md($canon, $resolved, $acc, 'include');
        }
        else { die "error: unsupported include: $inc\n"; }
    }

    my (%files, @excluded_required, @excluded);
    for my $rel (sort keys %{ $acc->{files} }) {
        my $entry = $acc->{files}{$rel};
        $entry->{rel} = $rel;
        my $matched;
        for my $i (0 .. $#exclude_patterns) {
            if ($rel =~ $exclude_re[$i]) { $matched = $exclude_patterns[$i]; last; }
        }
        if (defined $matched) {
            if ($entry->{origin} eq 'manifest') {
                push @excluded_required, { rel => $rel, pattern => $matched };
                $files{$rel} = $entry;
            }
            else {
                push @excluded, { rel => $rel, pattern => $matched };
            }
            next;
        }
        $files{$rel} = $entry;
    }

    my @file_list = map { $files{$_} } sort keys %files;

    return {
        target => $resolved,
        mode => $mode,
        mode_state => $mode_state,
        output_language => $output_language,
        language_state => $language_state,
        stage => $stage,
        files => \@file_list,
        manifest => \@manifest,
        missing_required => \@missing,
        excluded_required => \@excluded_required,
        excluded => \@excluded,
        missing_rows => [grep { $_ ne "docs/00-index.md" && (!$stage || document_stage($_) <= $stage)
            && !exists $tracker->{statuses}{basename($_)} } @ALL_DOCS],
        invalid_na => $tracker->{invalid_na},
        duplicate_tracker_rows => $tracker->{duplicates},
        unsafe_names => $acc->{unsafe_names},
        valid_na => [ sort keys %$na ],
        ignore_patterns => \@ignore_lines,
        cli_excludes => \@cli_excludes,
        includes => [ map { _norm_rel($_) } @includes ],
    };
}

sub blueprint_markdown_files {
    my ($target, %opt) = @_;
    my $res = blueprint_scan($target, %opt);
    return map { $_->{rel} } @{ $res->{files} };
}

sub _strip_inline_code {
    my ($line) = @_;
    my $out = '';
    my $i = 0;
    my $len = length $line;
    while ($i < $len) {
        if (substr($line, $i, 1) eq '`') {
            my $start = $i;
            my $n = 0;
            $n++ while $i + $n < $len && substr($line, $i + $n, 1) eq '`';
            my $run = substr($line, $start, $n);
            my $j = $i + $n;
            my $found = -1;
            while ($j < $len) {
                my $k = index($line, $run, $j);
                last if $k < 0;
                my $before = $k > 0 ? substr($line, $k - 1, 1) : '';
                my $after = $k + $n < $len ? substr($line, $k + $n, 1) : '';
                if ($before ne '`' && $after ne '`') { $found = $k; last; }
                $j = $k + 1;
            }
            if ($found >= 0) {
                $out .= ' ' x ($found + $n - $start);
                $i = $found + $n;
            }
            else {
                $out .= $run;
                $i += $n;
            }
        }
        else {
            $out .= substr($line, $i, 1);
            $i++;
        }
    }
    return $out;
}

# Keep line numbers while hiding fenced examples from the record parsers too.
sub markdown_lines {
    my ($text, $state) = @_;
    my @lines = split /\n/, $text, -1;
    my ($in_fence, $fence_char, $fence_len) = (0, '', 0);
    my @visible;
    for my $raw (@lines) {
        push @visible, "";
        my $line = $raw;
        $line =~ s/\r$//;
        if (!$in_fence) {
            if ($line =~ /^ {0,3}(`{3,}|~{3,})(.*)$/) {
                my ($f, $info) = ($1, $2);
                if (!($f =~ /^`/ && $info =~ /`/)) {
                    $in_fence = 1;
                    $fence_char = substr($f, 0, 1);
                    $fence_len = length $f;
                    next;
                }
            }
        }
        else {
            if ($line =~ /^ {0,3}(`{3,}|~{3,})[ \t]*$/) {
                my $f = $1;
                if (substr($f, 0, 1) eq $fence_char && length($f) >= $fence_len) {
                    $in_fence = 0;
                    $fence_char = '';
                    $fence_len = 0;
                    next;
                }
            }
            next;
        }

        $visible[-1] = $line;
    }
    $$state = $in_fence if $state;
    return @visible;
}

sub parse_markdown_text {
    my ($text, %opt) = @_;
    my $abs = $opt{abs};
    my $in_fence;
    my @lines = markdown_lines($text, \$in_fence);
    my (@placeholders, @assumptions, @clarifications, @malformed, @broken_links);
    my $line_no = 0;
    for my $line (@lines) {
        $line_no++;
        my $s = _strip_inline_code($line);
        while ($s =~ /(\[Fill(?::[^\]\n]*)?\]|\{\{[A-Z0-9_]+\}\}|\bTODO\b|\bTBD\b)/g) {
            push @placeholders, { line => $line_no, text => $1 };
        }
        while ($s =~ /(\[ASSUMPTION:(?=[^\]\n]*[^\s\]])[^\]\n]+\])/g) {
            push @assumptions, { line => $line_no, text => $1 };
        }
        while ($s =~ /(\[NEEDS CLARIFICATION:(?=[^\]\n]*[^\s\]])[^\]\n]+\])/g) {
            push @clarifications, { line => $line_no, text => $1 };
        }
        my $rem = $s;
        $rem =~ s/\[Fill(?::[^\]\n]*)?\]//g;
        $rem =~ s/\{\{[A-Z0-9_]+\}\}//g;
        $rem =~ s/\[ASSUMPTION:(?=[^\]\n]*[^\s\]])[^\]\n]+\]//g;
        $rem =~ s/\[NEEDS CLARIFICATION:(?=[^\]\n]*[^\s\]])[^\]\n]+\]//g;
        $rem =~ s/\[WAIVED:(?=[^\]\n]*[^\s\]])[^\]\n]+\]//g;
        while ($rem =~ /(\[(?:Fill|NEEDS CLARIFICATION|ASSUMPTION|WAIVED)\b[^\]]*\]?|\{\{[A-Za-z0-9_]+)/g) {
            push @malformed, { line => $line_no, text => $1 };
        }

        my @targets;
        if ($s =~ /^\s{0,3}\[([^\]]+)\]:\s*(<[^>]*>|\S+)/) {
            my $t = $2;
            $t =~ s/^<//; $t =~ s/>$//;
            push @targets, $t;
        }
        while ($s =~ /\]\(/g) {
            my $rest = substr($s, pos($s));
            my $dest;
            if ($rest =~ /^\s*<([^>\n]*)>/) { $dest = $1; }
            elsif ($rest =~ /^\s*([^\s)]+)/)  { $dest = $1; }
            else { next; }
            push @targets, $dest;
        }
        for my $t (@targets) {
            $t =~ s/^\s+|\s+$//g;
            $t =~ s/[?#].*$//;
            $t =~ s/%20/ /ig;
            next if $t eq '';
            next if $t =~ m{^(?:[A-Za-z][A-Za-z0-9+.-]*:|/|~|#)}i;
            next unless $t =~ /\.md$/i;
            my $check = defined $abs ? File::Spec->catfile(dirname($abs), $t) : $t;
            if (defined $abs && !-f $check) {
                push @broken_links, { line => $line_no, target => $t };
            }
        }
    }
    return {
        placeholders => \@placeholders,
        assumptions => \@assumptions,
        clarifications => \@clarifications,
        malformed => \@malformed,
        broken_links => \@broken_links,
        fence_error => $in_fence ? 1 : 0,
    };
}

1;
