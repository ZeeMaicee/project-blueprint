#!/usr/bin/env perl
# Project Blueprint — upgrade an existing project to the current templates.
# Called by scripts/upgrade.sh. Never overwrites user-edited files.

use strict;
use warnings;
use Cwd qw(abs_path);
use File::Basename qw(basename dirname);
use File::Find qw(find);
use File::Spec;
use File::Temp qw(tempdir tempfile);
use POSIX qw(strftime);
use BlueprintScan qw(read_project_mode read_text);
use BlueprintManifest qw(
    sha256_text marker_version strip_version_markers template_core
    append_version_marker read_manifest write_manifest
);

my ($dry_run, $quiet, $target_arg) = (0, 0, '');
while (@ARGV) {
    my $arg = shift;
    if ($arg eq '--dry-run') { $dry_run = 1 }
    elsif ($arg eq '--quiet') { $quiet = 1 }
    elsif ($arg eq '-h' || $arg eq '--help') {
        print "Usage: upgrade.sh <project-dir> [--dry-run] [--quiet]\n";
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
my $index_path = "$target/docs/00-index.md";
usage_error("not a Project Blueprint project (missing $index_path)") unless -f $index_path && !-l $index_path;

my $script_dir = abs_path(File::Spec->catdir(dirname(__FILE__)));
my $skill_dir = abs_path(File::Spec->catdir($script_dir, '..', '..'));
my $version = '';
if (open my $vfh, '<:raw', "$skill_dir/VERSION") {
    local $/;
    $version = <$vfh> // '';
    close $vfh;
    $version =~ s/\s+//g;
}
usage_error("skill VERSION file is missing or invalid in $skill_dir") unless $version =~ /^\d+\.\d+\.\d+$/;

sub slurp {
    my ($path) = @_;
    open my $fh, '<:raw', $path or die "error: cannot read $path: $!\n";
    local $/;
    my $text = <$fh>;
    close $fh or die "error: cannot close $path: $!\n";
    return $text // '';
}

sub write_file {
    my ($path, $text) = @_;
    open my $fh, '>:raw', $path or die "error: cannot write $path: $!\n";
    print $fh $text or die "error: cannot write $path: $!\n";
    close $fh or die "error: cannot close $path: $!\n";
}

sub run_quiet {
    my ($log, @cmd) = @_;
    my $pid = fork();
    die "error: cannot fork: $!\n" unless defined $pid;
    if ($pid == 0) {
        open STDOUT, '>', $log or exit 127;
        open STDERR, '>&', \*STDOUT or exit 127;
        exec @cmd or exit 127;
    }
    waitpid($pid, 0);
    return $? == 0;
}

my $index_text = slurp($index_path);
my ($mode, $mode_state) = read_project_mode($target);
my $render_mode = ($mode_state eq 'ok' && $mode eq 'lean') ? 'lean' : 'full';
my ($project_name) = $index_text =~ /^#\s+(.+?)\s+—\s+Project Index\s*$/m;
$project_name = basename($target) unless defined $project_name && $project_name =~ /\S/;
$project_name =~ s/[\r\n]+/ /g;

my $manifest = read_manifest($target);
my $project_version = $manifest && $manifest->{version} ? $manifest->{version}
    : marker_version($index_text) // 'legacy (pre-1.14)';
my %manifest_files = $manifest ? %{ $manifest->{files} } : ();

my $tmp = tempdir(CLEANUP => 1);
my $baseline = "$tmp/scaffold";
my $log = "$tmp/scaffold.log";
unless (run_quiet($log, 'bash', "$skill_dir/scripts/scaffold.sh", $baseline, $project_name, '--mode', $render_mode)) {
    my $why = -f $log ? slurp($log) : '';
    print STDERR "error: could not render current templates\n$why";
    exit 1;
}

my @base_files;
find({ no_chdir => 0, wanted => sub {
    return unless -f $_ && !-l $_;
    my $abs = $File::Find::name;
    my $rel = $abs;
    $rel =~ s/^\Q$baseline\E\/?//;
    push @base_files, $rel;
} }, $baseline);
@base_files = sort grep { $_ ne '.project-blueprint.json' && $_ !~ /\.gitkeep$/ } @base_files;

print "Upgrade — $target\n";
print "Project: $project_name (mode: " . ($mode_state eq 'ok' ? $mode : 'full (mode $mode_state)') . ")\n";
print "Scaffold version: " . ($project_version =~ /^\d/ ? "v$project_version" : $project_version) . " -> skill v$version\n";
print "Manifest: " . ($manifest ? 'present' : 'missing (legacy scaffold: no file is overwritten automatically)') . "\n";
print "\n";

my $today = strftime('%Y-%m-%d', localtime);
my (%action_count, @errors, @warnings);
my @pending_manifest_updates;

sub print_diff {
    my ($rel, $existing_abs, $candidate_text, $tmpdir) = @_;
    my ($fh_tmp, $cand_path) = tempfile('pb-cand-XXXXXX', DIR => $tmpdir);
    print $fh_tmp $candidate_text;
    close $fh_tmp;
    open my $diff, '-|', 'diff', '-u', '--label', "a/$rel", '--label', "b/$rel", $existing_abs, $cand_path
        or return;
    while (my $line = <$diff>) { print $line }
    close $diff;
}

for my $rel (@base_files) {
    my $existing_abs = "$target/$rel";
    my $candidate = slurp("$baseline/$rel");

    if (-l $existing_abs) {
        push @warnings, "skipped symlink: $rel";
        next;
    }
    if (!-e $existing_abs) {
        $action_count{missing}++;
        print "missing: $rel (not created; rerun scaffold.sh --mode $render_mode if intended)\n" unless $quiet;
        next;
    }
    unless (-f $existing_abs) {
        push @warnings, "skipped non-regular file: $rel";
        next;
    }
    my $existing = eval { read_text($target, $rel) };
    if ($@) {
        my $msg = $@; $msg =~ s/\s+\z//;
        push @errors, $msg;
        next;
    }

    # Keep the original Created date so a template refresh does not churn dates.
    if ($existing =~ /^\|\s*Created\s*\|\s*(\d{4}-\d{2}-\d{2})\s*\|/m && $today ne $1) {
        my $created = $1;
        $candidate =~ s/\Q$today\E/$created/g;
    }

    my $candidate_core_sha = sha256_text(template_core($candidate));
    my $existing_core_sha = sha256_text(template_core($existing));
    my $recorded = $manifest ? $manifest_files{$rel} : undef;
    my $template_unchanged = defined $recorded && $recorded eq $candidate_core_sha;
    my $core_equal = $existing_core_sha eq $candidate_core_sha;

    # If the template itself did not change since the manifest was written,
    # a user-filled document is already current; only its version marker moves.
    if ($template_unchanged || $core_equal) {
        my $existing_version = $rel =~ /\.md$/ ? marker_version($existing) : $version;
        if (defined $existing_version && $existing_version eq $version) {
            $action_count{up_to_date}++;
            print "up to date: $rel\n" unless $quiet;
            push @pending_manifest_updates, [ $rel, $existing_core_sha ]
                if !$manifest || !exists $manifest_files{$rel};
            next;
        }
        $action_count{marker}++;
        print "version marker: $rel\n";
        next if $dry_run;
        my $updated = append_version_marker(strip_version_markers($existing), $version);
        write_file($existing_abs, $updated);
        push @pending_manifest_updates, [ $rel, $existing_core_sha ]
            if !$manifest || !exists $manifest_files{$rel};
        next;
    }

    my $safe = defined $recorded && $existing_core_sha eq $recorded;
    if ($safe) {
        $action_count{safe_update}++;
        print "safe update (untouched since scaffold): $rel\n";
        print_diff($rel, $existing_abs, $candidate, $tmp) unless $quiet || !$dry_run;
        next if $dry_run;
        write_file($existing_abs, $candidate);
        push @pending_manifest_updates, [ $rel, $candidate_core_sha ];
    }
    else {
        $action_count{manual_merge}++;
        my $why = defined $recorded ? 'customized' : 'legacy or custom file';
        print "manual merge ($why): $rel -> $rel.blueprint-new\n";
        print_diff($rel, $existing_abs, $candidate, $tmp) unless $quiet || !$dry_run;
        next if $dry_run;
        write_file("$existing_abs.blueprint-new", $candidate);
    }
}

if (!$dry_run) {
    my %files = %manifest_files;
    for my $pair (@pending_manifest_updates) {
        $files{$pair->[0]} = $pair->[1];
    }
    my $should_write = $manifest || @pending_manifest_updates;
    if ($should_write) {
        my %data = (
            version => $version,
            mode => ($mode_state eq 'ok' ? $mode : 'full'),
            files => \%files,
        );
        eval { write_manifest($target, \%data) };
        if ($@) { my $msg = $@; $msg =~ s/\s+\z//; push @errors, $msg }
    }
}

my $total_changes = ($action_count{safe_update} || 0) + ($action_count{marker} || 0);
print "\n";
print "WARN:  $_\n" for @warnings;
print "ERROR: $_\n" for @errors;

if (@errors) {
    print "Summary: " . scalar(@errors) . " error(s), " . scalar(@warnings) . " warning(s)\n";
    print "Result: FAIL\n";
    exit 1;
}

my $summary = join(', ',
    ($action_count{up_to_date} || 0) . " up to date",
    ($action_count{marker} || 0) . " version marker update(s)",
    ($action_count{safe_update} || 0) . " safe update(s)",
    ($action_count{manual_merge} || 0) . " manual merge(s)",
    ($action_count{missing} || 0) . " missing");
print "Summary: $summary\n";
if ($dry_run) {
    print "Result: DRY RUN (no files changed)\n";
}
elsif (($action_count{manual_merge} || 0) > 0) {
    print "Result: UPGRADED WITH REVIEW (merge *.blueprint-new files manually; originals untouched)\n";
}
elsif (($action_count{missing} || 0) > 0) {
    print "Result: UP TO DATE WITH MISSING FILES (rerun scaffold.sh --mode $render_mode to restore them)\n";
}
elsif ($total_changes > 0) {
    print "Result: UPGRADED\n";
}
else {
    print "Result: UP TO DATE\n";
}
exit 0;
