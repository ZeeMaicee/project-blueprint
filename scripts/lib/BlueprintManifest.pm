package BlueprintManifest;

# Project Blueprint — scaffold version marker and manifest helpers.
#
# The manifest (.project-blueprint.json at the project root) records the
# scaffold version and the SHA-256 of every file the scaffold created. The
# upgrade script uses it to distinguish untouched template files (safe to
# update) from files the user has edited (never overwritten).

use strict;
use warnings;
use Exporter 'import';
use Digest::SHA qw(sha256_hex);
use JSON::PP ();

our @EXPORT_OK = qw(
    sha256_text marker_version strip_version_markers template_core
    append_version_marker read_manifest write_manifest record_scaffold
);

sub sha256_text {
    return sha256_hex($_[0] // '');
}

sub marker_version {
    my ($text) = @_;
    return undef unless defined $text;
    my @versions = $text =~ /<!--\s*project-blueprint:\s*v(\d+\.\d+\.\d+)\s*-->/g;
    return @versions ? $versions[-1] : undef;
}

sub strip_version_markers {
    my ($text) = @_;
    return '' unless defined $text;
    $text =~ s/^[ \t]*<!--\s*project-blueprint:\s*v\d+\.\d+\.\d+\s*-->[ \t]*\r?\n?//mg;
    return $text;
}

sub template_core {
    my ($text) = @_;
    my $core = strip_version_markers($text);
    $core =~ s/[ \t]+\n/\n/g;
    $core =~ s/\n+\z/\n/;
    return $core;
}

sub append_version_marker {
    my ($text, $version) = @_;
    return $text unless defined $version && $version =~ /^\d+\.\d+\.\d+$/;
    $text =~ s/\n*\z/\n/;
    $text .= "\n<!-- project-blueprint: v$version -->\n";
    return $text;
}

sub _manifest_path { return "$_[0]/.project-blueprint.json" }

sub read_manifest {
    my ($root) = @_;
    my $path = _manifest_path($root);
    return undef unless -f $path && !-l $path;
    open my $fh, '<:raw', $path or return undef;
    local $/;
    my $raw = <$fh>;
    close $fh;
    my $data = eval { JSON::PP->new->decode($raw // '') };
    return undef unless ref $data eq 'HASH' && ref $data->{files} eq 'HASH';
    return $data;
}

sub write_manifest {
    my ($root, $data) = @_;
    my $json = JSON::PP->new->canonical->pretty->encode($data);
    my $path = _manifest_path($root);
    open my $fh, '>:raw', $path or die "error: cannot write $path: $!\n";
    print $fh $json or die "error: cannot write $path: $!\n";
    close $fh or die "error: cannot write $path: $!\n";
    return 1;
}

# Called by scaffold.sh after rendering: files listed on stdin were created
# or re-rendered by this run, so their hashes become the new untouched base.
sub record_scaffold {
    my ($root, $mode, $version) = @_;
    my $existing = read_manifest($root);
    my %files = $existing ? %{ $existing->{files} } : ();
    while (my $rel = <STDIN>) {
        chomp $rel;
        $rel =~ s/\r$//;
        next if $rel eq '';
        my $path = "$root/$rel";
        next unless -f $path && !-l $path;
        open my $fh, '<:raw', $path or die "error: cannot read $rel: $!\n";
        local $/;
        my $text = <$fh>;
        close $fh;
        # Hash the template body without the version marker, so a marker-only
        # version bump never looks like a template change.
        $files{$rel} = sha256_text(template_core($text));
    }
    my %manifest = (
        version => $version,
        mode => $mode,
        files => \%files,
    );
    write_manifest($root, \%manifest);
    return 1;
}

1;
