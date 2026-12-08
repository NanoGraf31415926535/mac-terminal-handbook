#!/usr/bin/env bash
# Fails when the repository text contains an emoji, an em dash, an en dash or
# one of the marketing words this project avoids.
#
# The file list is every tracked file plus new files that git is not ignoring,
# limited to markdown, shell and workflow files. The checker itself is skipped,
# because it has to contain the patterns it looks for.
set -u

root=$(cd "$(dirname "$0")/.." && pwd) || exit 1
cd "$root" || exit 1

if ! command -v perl >/dev/null 2>&1; then
  printf 'check-style: perl is required for the Unicode checks and was not found\n' >&2
  exit 1
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/mth-style.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT

{
  git ls-files 2>/dev/null
  git ls-files --others --exclude-standard 2>/dev/null
} | sort -u | grep -E '\.(md|sh|yml|yaml)$' | grep -v -x 'scripts/check-style.sh' > "$tmp/targets" || true

if [ ! -s "$tmp/targets" ]; then
  printf 'check-style: no files to check, which looks wrong\n' >&2
  exit 1
fi

perl -CSD - "$tmp/targets" <<'PERL'
use strict;
use warnings;

my $list_path = shift or die "check-style: no file list given\n";
open my $list_fh, '<', $list_path or die "check-style: cannot read the file list: $!\n";
my @files = map { chomp; $_ } <$list_fh>;
close $list_fh;

my @banned = (
    'powerful',       'seamless',      'seamlessly',    'dive into',
    'unleash',        'effortless',    'game changer',  'game-changer',
    'revolutionary',  'supercharge',   'cutting edge',  'cutting-edge',
    'best in class',  'best-in-class', 'blazing fast',  'world class',
    'world-class',    'next level',    'next-level',    'must-have',
);

my $problems = 0;

sub report {
    my ($file, $line_no, $reason, $line) = @_;
    $line =~ s/^\s+//;
    $line =~ s/\s+$//;
    $line = substr($line, 0, 100) . '...' if length($line) > 103;
    printf "%s:%d: %s: %s\n", $file, $line_no, $reason, $line;
    $problems++;
}

for my $file (@files) {
    open my $fh, '<', $file or do {
        printf "check-style: cannot read %s: %s\n", $file, $!;
        $problems++;
        next;
    };
    my $line_no = 0;
    while (my $line = <$fh>) {
        $line_no++;
        chomp $line;

        if ($line =~ /\x{2014}/) {
            report($file, $line_no, 'em dash', $line);
        }
        if ($line =~ /\x{2013}/) {
            report($file, $line_no, 'en dash', $line);
        }

        # Emoji, allowing the copyright, registered and trademark signs, and
        # the joiners and variation selectors that go with them.
        my $scan = $line;
        $scan =~ s/[\x{00A9}\x{00AE}\x{2122}\x{200D}\x{FE0F}\x{20E3}]//g;
        if ($scan =~ /\p{Extended_Pictographic}/) {
            report($file, $line_no, 'emoji', $line);
        }

        my $lower = lc $line;
        for my $word (@banned) {
            if (index($lower, $word) >= 0) {
                report($file, $line_no, "marketing word \"$word\"", $line);
            }
        }
    }
    close $fh;
}

if ($problems) {
    printf "\ncheck-style: %d problem(s) in %d file(s)\n", $problems, scalar @files;
    exit 1;
}

printf "check-style: ok, %d file(s) checked\n", scalar @files;
exit 0;
PERL
