#!/usr/bin/env bash
# Fails when a relative markdown link points at a file that does not exist, or
# at a heading anchor that the target file does not have.
#
# Absolute URLs (http, https, mailto, tel) are not fetched. Links inside fenced
# code blocks are ignored, because they are examples rather than links. Fences
# of four or more backticks are tracked by depth, so the page template example in
# CONTRIBUTING.md does not confuse the checker.
set -u

root=$(cd "$(dirname "$0")/.." && pwd) || exit 1
cd "$root" || exit 1

if ! command -v perl >/dev/null 2>&1; then
  printf 'check-links: perl is required and was not found\n' >&2
  exit 1
fi

perl -CSD - "$root" <<'PERL'
use strict;
use warnings;
use File::Find;
use File::Basename qw(dirname);
use File::Spec;
use Cwd qw(abs_path);

my $root = shift or die "usage: check-links ROOT\n";

my @markdown;
find(
    {   no_chdir => 1,
        wanted   => sub {
            my $path = $File::Find::name;
            return if $path =~ m{/\.git(/|$)};
            push @markdown, $path if $path =~ /\.md$/;
        },
    },
    $root
);

my %anchor_cache;

# Tracks backtick and tilde fences by the length of their marker, so a shorter
# fence inside a longer one stays part of the example. Returns true when the
# line should be skipped.
sub fence_step {
    my ($line, $state) = @_;
    if ($line =~ /^\s*(`{3,}|~{3,})/) {
        my $marker = $1;
        my $char   = substr($marker, 0, 1);
        my $len    = length($marker);
        if (!$state->[0]) {
            $state->[0] = 1;
            $state->[1] = $len;
            $state->[2] = $char;
        } elsif ($char eq $state->[2] && $len >= $state->[1]) {
            $state->[0] = 0;
        }
        return 1;
    }
    return $state->[0] ? 1 : 0;
}

sub slugify {
    my $text = shift;
    $text =~ s/`//g;
    $text =~ s/!?\[([^\]]*)\]\([^)]*\)/$1/g;
    $text =~ s/<[^>]*>//g;
    $text =~ s/[^\p{L}\p{N} _-]//g;
    $text =~ s/ /-/g;
    return lc $text;
}

sub anchors_for {
    my $path = shift;
    return $anchor_cache{$path} if exists $anchor_cache{$path};

    my %found;
    my %seen;
    open my $fh, '<', $path or return \%found;
    my $state = [ 0, 0, '' ];
    while (my $line = <$fh>) {
        next if fence_step($line, $state);
        if ($line =~ /^(#{1,6})\s+(.*?)\s*#*\s*$/) {
            my $slug = slugify($2);
            next if $slug eq '';
            my $count = $seen{$slug}++;
            $found{ $count ? "$slug-$count" : $slug } = 1;
        }
    }
    close $fh;
    return $anchor_cache{$path} = \%found;
}

sub url_decode {
    my $text = shift;
    $text =~ s/%([0-9A-Fa-f]{2})/chr(hex($1))/ge;
    return $text;
}

sub display {
    my $path = shift;
    my $relative = File::Spec->abs2rel($path, $root);
    return $relative;
}

my $broken  = 0;
my $checked = 0;

for my $file (@markdown) {
    my $dir = dirname($file);
    open my $fh, '<', $file or do {
        printf "check-links: cannot read %s: %s\n", display($file), $!;
        $broken++;
        next;
    };

    my $line_no = 0;
    my $state   = [ 0, 0, '' ];

    while (my $line = <$fh>) {
        $line_no++;
        next if fence_step($line, $state);

        # Inline code is not a link, so drop code spans before looking. This
        # keeps examples such as the page template in CONTRIBUTING.md from being
        # reported as links.
        my $scan = $line;
        $scan =~ s/`[^`]*`//g;

        while ($scan =~ /!?\[[^\]]*\]\(\s*([^)\s]*)(?:\s+"[^"]*")?\s*\)/g) {
            my $target = $1;
            next if $target eq '';
            next if $target =~ m{^(https?:|mailto:|tel:|ftp:|//)}i;
            next if $target =~ /</;

            $checked++;
            $target = url_decode($target);

            my ($file_part, $anchor) = split /#/, $target, 2;

            my $resolved;
            if ($file_part eq '') {
                $resolved = $file;
            } elsif ($file_part =~ m{^/}) {
                $resolved = File::Spec->catfile($root, substr($file_part, 1));
            } else {
                $resolved = File::Spec->catfile($dir, $file_part);
            }

            if ($file_part ne '') {
                if (!-e $resolved) {
                    printf "broken link: %s:%d: %s (no such file or directory)\n",
                        display($file), $line_no, $target;
                    $broken++;
                    next;
                }
                if (-d $resolved) {
                    next;
                }
            }

            next if !defined $anchor || $anchor eq '';
            next if $resolved !~ /\.md$/;

            my $absolute = abs_path($resolved);
            next if !defined $absolute;

            my $anchors = anchors_for($absolute);
            if (!$anchors->{$anchor}) {
                printf "broken link: %s:%d: %s (no heading anchor \"%s\")\n",
                    display($file), $line_no, $target, $anchor;
                $broken++;
            }
        }
    }
    close $fh;
}

if ($broken) {
    printf "\ncheck-links: %d broken link(s), %d link(s) checked\n", $broken, $checked;
    exit 1;
}

printf "check-links: ok, %d link(s) checked in %d file(s)\n", $checked, scalar @markdown;
exit 0;
PERL
