package BlueprintScan;

# Project Blueprint — shared Markdown scan scope
#
# Used by scripts/validate-docs.sh and scripts/review-digest.sh.
#
# Default scope:
#   - docs/ (all Markdown), skipping docs/design/* and common vendor/build
#     directories
#   - root README.md and AGENTS.md only when they carry the scaffold marker
#     <!-- project-blueprint:scaffold -->
#
# Options:
#   - stage 1..4: cumulative blueprint documents through that sign-off stage
#   - includes:   explicit project-relative files/directories added (outside
#                 default scope; docs/design/* is scanned when included)
#   - excludes:   project-relative glob patterns (also read from
#                 .blueprintignore at the project root) applied to all files,
#                 including explicit includes; '*' matches any characters
#                 including '/', '?' matches one character

use strict;
use warnings;
use Exporter 'import';
use Cwd qw(abs_path);
use File::Spec;

our @EXPORT_OK = qw(blueprint_markdown_files sentinel_file);

my %SKIP_DIR = map { $_ => 1 } qw(.git .hg .svn node_modules vendor .venv venv dist build coverage target);
my @DEFAULT_EXCLUDES = ('docs/design/*');

my %STAGE_DOCS = (
    1 => [qw(
        docs/00-index.md
        docs/01-brd.md
        docs/02-prd.md
    )],
    2 => [qw(
        docs/03-srs.md
        docs/04-sad.md
        docs/05-hld.md
        docs/06-lld.md
        docs/07-ddd.md
        docs/08-api-spec.md
        docs/09-uiux-spec.md
    )],
    3 => [qw(
        docs/10-tdd.md
        docs/11-test-plan.md
        docs/12-deployment-plan.md
        docs/13-operations-runbook.md
        docs/14-drp.md
    )],
);

sub sentinel_file {
    my ($abs) = @_;
    open my $fh, '<', $abs or return 0;
    local $/;
    my $content = <$fh>;
    close $fh;
    $content //= '';
    return $content =~ /<!--\s*project-blueprint:scaffold\s*-->/ ? 1 : 0;
}

sub _norm_rel {
    my ($path) = @_;
    $path =~ s/^\s+|\s+$//g;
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
        if ($ch eq '*') {
            $re .= '.*';
        }
        elsif ($ch eq '?') {
            $re .= '.';
        }
        else {
            $re .= quotemeta($ch);
        }
    }
    return qr/^$re$/;
}

sub _rel_from_abs {
    my ($target, $abs) = @_;
    $abs =~ s/^\Q$target\E\/?//;
    return _norm_rel($abs);
}

sub _inside_target {
    my ($target, $abs) = @_;
    return $abs eq $target || index($abs, "$target/") == 0;
}

sub _walk_md {
    my ($dir, $target, $seen, $explicit) = @_;
    return unless -d $dir;
    my @queue = ($dir);
    while (my $current = shift @queue) {
        opendir my $dh, $current or next;
        my @names = sort grep { $_ ne '.' && $_ ne '..' } readdir $dh;
        closedir $dh;
        for my $name (@names) {
            my $path = "$current/$name";
            if (-d $path) {
                next if $SKIP_DIR{$name};
                push @queue, $path;
            }
            elsif (-f $path && $path =~ /\.md$/i) {
                my $rel = _rel_from_abs($target, $path);
                $seen->{$rel} //= $path;
                $explicit->{$rel} = 1 if $explicit;
            }
        }
    }
}

sub blueprint_markdown_files {
    my ($target, %opt) = @_;
    my $resolved = abs_path($target);
    die "error: project directory not found: $target\n" unless defined $resolved && -d $resolved;
    $resolved =~ s{/$}{};

    my $stage = $opt{stage};
    if (defined $stage) {
        die "error: unknown stage '$stage' (expected 1-4)\n"
            unless $stage =~ /^[1-4]$/;
    }

    my @includes = @{ $opt{includes} || [] };
    my @excludes = @{ $opt{excludes} || [] };

    my @exclude_patterns;
    my $ignore_file = "$resolved/.blueprintignore";
    if (-f $ignore_file) {
        open my $fh, '<', $ignore_file
            or die "error: cannot read $ignore_file: $!\n";
        while (my $line = <$fh>) {
            $line =~ s/^\s+|\s+$//g;
            next if $line eq '' || $line =~ /^#/;
            push @exclude_patterns, _norm_rel($line);
        }
        close $fh;
    }
    push @exclude_patterns, map { _norm_rel($_) } @excludes;
    my @exclude_re = map { _glob_re($_) } grep { $_ ne '' } @exclude_patterns;
    my @default_re = map { _glob_re($_) } grep { $_ ne '' } @DEFAULT_EXCLUDES;

    my (%seen, %explicit);

    if (defined $stage) {
        for my $n (1 .. $stage) {
            for my $rel (@{ $STAGE_DOCS{$n} || [] }) {
                my $abs = "$resolved/$rel";
                $seen{$rel} //= $abs if -f $abs;
            }
        }
        if ($stage >= 4) {
            _walk_md("$resolved/docs/agents", $resolved, \%seen, 0);
            my $phases = "$resolved/docs/phases";
            if (opendir my $dh, $phases) {
                for my $name (sort readdir $dh) {
                    next unless $name =~ /^phase-.*\.md$/i;
                    my $abs = "$phases/$name";
                    my $rel = _rel_from_abs($resolved, $abs);
                    $seen{$rel} //= $abs if -f $abs;
                }
                closedir $dh;
            }
            my $checklist = "$resolved/docs/checklists/requirements.md";
            $seen{'docs/checklists/requirements.md'} //= $checklist if -f $checklist;
            for my $root (qw(README.md AGENTS.md)) {
                my $abs = "$resolved/$root";
                $seen{$root} //= $abs if -f $abs && sentinel_file($abs);
            }
        }
    }
    else {
        _walk_md("$resolved/docs", $resolved, \%seen, 0);
        for my $root (qw(README.md AGENTS.md)) {
            my $abs = "$resolved/$root";
            $seen{$root} //= $abs if -f $abs && sentinel_file($abs);
        }
    }

    # Explicit includes add files outside the default scope; user excludes still win.
    for my $inc (@includes) {
        $inc = _norm_rel($inc);
        die "error: --include path is empty\n" if $inc eq '';
        my $abs = File::Spec->file_name_is_absolute($inc) ? $inc : "$resolved/$inc";
        my $canon = abs_path($abs);
        die "error: include path not found: $inc\n" unless defined $canon && -e $canon;
        die "error: include path is outside the project: $inc\n"
            unless _inside_target($resolved, $canon);
        if (-f $canon) {
            if ($canon =~ /\.md$/i) {
                my $rel = _rel_from_abs($resolved, $canon);
                $seen{$rel} = $canon;
                $explicit{$rel} = 1;
            }
        }
        elsif (-d $canon) {
            _walk_md($canon, $resolved, \%seen, 1);
        }
    }

    my @files;
    for my $rel (sort keys %seen) {
        next if grep { $rel =~ $_ } @exclude_re;
        next if !$explicit{$rel} && grep { $rel =~ $_ } @default_re;
        push @files, $rel;
    }
    return @files;
}

1;
