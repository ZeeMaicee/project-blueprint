#!/usr/bin/env perl
#
# Static SEO and asset checks for the GitHub Pages landing site.
# Usage: perl tests/check-site.pl [site-dir]

use strict;
use warnings;
use JSON::PP qw(decode_json);

my $dir = shift @ARGV // 'site';
$dir =~ s{/$}{};

my $BASE = 'https://zeemaicee.github.io/project-blueprint/';
my $REPO = 'https://github.com/ZeeMaicee/project-blueprint';

my @errors;
sub err { push @errors, $_[0] }

sub visible_text {
    my ($s) = @_;
    utf8::decode($s) or die "invalid UTF-8";
    $s =~ s/<[^>]*>//g;
    $s =~ s/&lt;/</g;
    $s =~ s/&gt;/>/g;
    $s =~ s/&quot;/"/g;
    $s =~ s/&#(?:39|x27);/'/g;
    $s =~ s/&amp;/&/g;
    $s =~ s/\s+/ /g;
    $s =~ s/^\s+|\s+$//g;
    return $s;
}

sub check_alternates {
    my ($label, $markup) = @_;
    for my $hl (qw(en id x-default)) {
        my $expected = $BASE . ($hl eq 'id' ? 'id/' : '');
        my @links = $markup =~ /<[\w:]+ rel="alternate" hreflang="\Q$hl\E" href="([^"]+)"/g;
        err("$label: incorrect hreflang=$hl alternate") unless @links == 1 && $links[0] eq $expected;
    }
}

sub slurp {
    my ($path) = @_;
    open my $fh, '<:raw', $path or do { err("cannot read $path: $!"); return '' };
    local $/;
    my $data = <$fh>;
    close $fh;
    return $data;
}

for my $required (qw(
    index.html
    id/index.html
    404.html
    robots.txt
    sitemap.xml
    llms.txt
    assets/style.css
    assets/og.png
    assets/favicon.svg
)) {
    err("missing file: $dir/$required") unless -f "$dir/$required";
}

my @pages = (
    { file => 'index.html',    lang => 'en', canonical => $BASE,        asset_prefix => 'assets/',    alt_href => 'id/' },
    { file => 'id/index.html', lang => 'id', canonical => $BASE . 'id/', asset_prefix => '../assets/', alt_href => '../' },
);

for my $page (@pages) {
    my $path = "$dir/$page->{file}";
    next unless -f $path;
    my $html = slurp($path);
    my $label = $page->{file};

    err("$label: expected <html lang=\"$page->{lang}\">") unless $html =~ /<html lang="\Q$page->{lang}\E">/;
    err("$label: missing <title>") unless $html =~ /<title>([^<]{20,80})<\/title>/;
    err("$label: missing meta description") unless $html =~ /<meta name="description" content="([^"]{70,180})">/;
    err("$label: canonical URL mismatch") unless $html =~ /<link rel="canonical" href="\Q$page->{canonical}\E">/;

    check_alternates($label, $html);

    err("$label: missing Open Graph URL") unless $html =~ /<meta property="og:url" content="\Q$page->{canonical}\E">/;
    err("$label: missing Open Graph image") unless $html =~ /<meta property="og:image" content="\Q${BASE}assets\/og.png\E">/;
    err("$label: missing Open Graph title") unless $html =~ /<meta property="og:title" content="[^"]+">/;
    err("$label: missing Open Graph description") unless $html =~ /<meta property="og:description" content="[^"]+">/;
    err("$label: missing Twitter card") unless $html =~ /<meta name="twitter:card" content="summary_large_image">/;
    err("$label: missing Twitter image") unless $html =~ /<meta name="twitter:image" content="\Q${BASE}assets\/og.png\E">/;

    my $h1_count = () = $html =~ /<h1\b/g;
    err("$label: expected exactly one <h1>, found $h1_count") unless $h1_count == 1;
    err("$label: missing skip link") unless $html =~ /class="skip" href="#main"/;
    err("$label: language switcher link missing") unless $html =~ /class="lang" href="\Q$page->{alt_href}\E"/;
    err("$label: contains insecure http:// link") if $html =~ /(?:href|src)="http:\/\//;

    while ($html =~ /(?:href|src)="((?:\.\.\/)?assets\/[^"]+)"/g) {
        my $rel = $1;
        my $asset = $rel;
        $asset =~ s{^\.\./}{};
        my $resolved = "$dir/$asset";
        err("$label: broken asset link $rel") unless -f $resolved;
    }

    my @blocks = $html =~ m{<script type="application/ld\+json">(.*?)</script>}sg;
    err("$label: expected one JSON-LD block, found " . scalar(@blocks)) unless @blocks == 1;

    my @visible;
    while ($html =~ m{<details>\s*<summary>(.*?)</summary>(.*?)</details>}sg) {
        push @visible, [visible_text($1), visible_text($2)];
    }
    my $faq_count = 0;
    if (@blocks) {
        my $data = eval { decode_json($blocks[0]) };
        if ($@ || ref $data ne 'HASH') {
            err("$label: invalid JSON-LD: " . ($@ || 'not an object'));
        } else {
            my %by_type;
            for my $node (@{ $data->{'@graph'} // [] }) {
                $by_type{ $node->{'@type'} // '' } = $node;
            }
            my $sw = $by_type{SoftwareSourceCode};
            err("$label: JSON-LD SoftwareSourceCode missing") unless $sw;
            if ($sw) {
                err("$label: JSON-LD codeRepository mismatch") unless ($sw->{codeRepository} // '') eq $REPO;
                err("$label: JSON-LD url mismatch") unless ($sw->{url} // '') eq $page->{canonical};
                err("$label: JSON-LD license missing") unless ($sw->{license} // '') =~ m{^https://};
            }
            my $faq = $by_type{FAQPage};
            err("$label: JSON-LD FAQPage missing") unless $faq;
            if ($faq) {
                my $entities = $faq->{mainEntity} // [];
                $faq_count = scalar(@$entities);
                err("$label: FAQPage needs at least 5 questions") unless $faq_count >= 5;
                for my $i (0 .. $#$entities) {
                    my $q = $entities->[$i];
                    err("$label: FAQ content mismatch at item ".($i+1))
                        unless $visible[$i] && ($q->{name} // '') eq $visible[$i][0]
                            && ($q->{acceptedAnswer}{text} // '') eq $visible[$i][1];
                    err("$label: FAQ question missing name") unless ($q->{name} // '') ne '';
                    err("$label: FAQ answer missing text") unless (($q->{acceptedAnswer}{text} // '') ne '');
                }
            }
        }
    }

    my $details = () = $html =~ /<details>/g;
    err("$label: visible FAQ count ($details) does not match JSON-LD FAQ count ($faq_count)") unless $details == $faq_count;
    err("$label: unsubstituted template placeholder left in page") if $html =~ /\{\{[A-Z_]+\}\}/;
}

if (-f "$dir/robots.txt") {
    my $robots = slurp("$dir/robots.txt");
    err("robots.txt: missing User-agent") unless $robots =~ /^User-agent: \*$/m;
    err("robots.txt: missing Allow: /") unless $robots =~ /^Allow: \/$/m;
    err("robots.txt: missing sitemap URL") unless $robots =~ /^Sitemap: \Q${BASE}sitemap.xml\E$/m;
}

if (-f "$dir/sitemap.xml") {
    my $sitemap = slurp("$dir/sitemap.xml");
    err("sitemap.xml: missing <urlset>") unless $sitemap =~ /<urlset\b/ && $sitemap =~ m{</urlset>};
    my @locs = $sitemap =~ m{<loc>([^<]+)</loc>}g;
    err("sitemap.xml: expected 2 URLs, found " . scalar(@locs)) unless @locs == 2;
    err("sitemap.xml: missing English URL") unless grep { $_ eq $BASE } @locs;
    err("sitemap.xml: missing Indonesian URL") unless grep { $_ eq "${BASE}id/" } @locs;
    my @entries = $sitemap =~ m{<url>(.*?)</url>}sg;
    err("sitemap.xml: expected two entries") unless @entries == 2;
    check_alternates('sitemap.xml', $_) for @entries;
    err("sitemap.xml: missing lastmod") unless $sitemap =~ /<lastmod>\d{4}-\d{2}-\d{2}<\/lastmod>/;
}

if (-f "$dir/llms.txt") {
    my $llms = slurp("$dir/llms.txt");
    err("llms.txt: missing title") unless $llms =~ /^# Project Blueprint$/m;
    err("llms.txt: missing website URL") unless $llms =~ /\Q$BASE\E/;
    err("llms.txt: missing GitHub URL") unless $llms =~ /\Q$REPO\E/;
    err("llms.txt: missing SKILL.md link") unless $llms =~ /SKILL\.md/;
}

if (-f "$dir/404.html") {
    my $nf = slurp("$dir/404.html");
    err("404.html: missing noindex") unless $nf =~ /<meta name="robots" content="noindex">/;
}

for my $verify (glob("$dir/googled*.html")) {
    (my $name = $verify) =~ s{.*/}{};
    my $content = slurp($verify);
    err("$name: Google verification file content mismatch") unless $content =~ /^\Qgoogle-site-verification: $name\E\s*$/;
}

if (@errors) {
    print STDERR "FAIL: $_\n" for @errors;
    exit 1;
}

print "ok: site passes canonical, social, JSON-LD, sitemap, robots, and llms.txt checks\n";
