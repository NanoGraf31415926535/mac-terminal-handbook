#!/usr/bin/env bash
# Tests for the archives pages.
#
# Every archive, folder and extracted file is made inside a temporary directory
# that is removed on exit. The overwrite checks exist to show the danger the
# pages describe: they replace a file with the same name, inside the temporary
# directory only. Anything that needs Finder, a real Mac or a real download is
# reported as skipped and listed in docs/manual-checks.md.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

# --- tar ------------------------------------------------------------------

mkdir -p tree/sub
printf 'one\n' > tree/one.txt
printf 'two\n' > tree/sub/two.txt

tar -czf tree.tar.gz tree
check_status "tar -czf creates an archive" 0 $?
check_file "the archive file exists" tree.tar.gz

listed=$(tar -tf tree.tar.gz)
check_contains "tar -tf lists the top folder" "$listed" "tree/"
check_contains "tar -tf lists a nested file" "$listed" "tree/sub/two.txt"

mkdir fresh
tar -xzf tree.tar.gz -C fresh
check_equal "extracting keeps the content" "one" "$(cat fresh/tree/one.txt)"
check_file "extracting keeps the nested file" fresh/tree/sub/two.txt

mkdir stripped
tar -xzf tree.tar.gz -C stripped --strip-components 1
check_file "strip-components drops the top folder" stripped/one.txt

mkdir plain
printf 'skip\n' > plain/.DS_Store
tar -czf no-ds.tar.gz --exclude '.DS_Store' plain
listed=$(tar -tf no-ds.tar.gz)
check_not_contains "tar --exclude leaves the pattern out" "$listed" ".DS_Store"

mkdir -p over/tree
printf 'local\n' > over/tree/one.txt
printf 'extra\n' > over/tree/local-only.txt
tar -xzf tree.tar.gz -C over
check_equal "extraction over a tree replaces a file with the same name" \
  "one" "$(cat over/tree/one.txt)"
check_file "extraction leaves a file that is not in the archive" \
  over/tree/local-only.txt

mkdir -p kept/tree
printf 'original\n' > kept/tree/one.txt
tar -xkf tree.tar.gz -C kept 2>/dev/null
check_equal "tar -k keeps the existing file" "original" "$(cat kept/tree/one.txt)"

# --- zip and unzip --------------------------------------------------------

if require_command "zip builds an archive" zip; then
  mkdir -p ztree/sub
  printf 'a\n' > ztree/a.txt
  printf 'b\n' > ztree/sub/b.txt

  zip -qr ztree.zip ztree
  check_status "zip -r creates an archive" 0 $?
  check_file "the zip file exists" ztree.zip

  listed=$(zip -sf ztree.zip)
  check_contains "zip -sf lists a file" "$listed" "ztree/a.txt"

  zip -T ztree.zip >/dev/null 2>&1
  check_status "zip -T finds no error" 0 $?

  mkdir zfresh
  unzip -q ztree.zip -d zfresh
  check_status "unzip -d extracts the archive" 0 $?
  check_equal "unzip -d keeps the content" "a" "$(cat zfresh/ztree/a.txt)"
  check_file "unzip -d keeps the nested file" zfresh/ztree/sub/b.txt

  listed=$(unzip -l ztree.zip)
  check_contains "unzip -l lists a file" "$listed" "ztree/sub/b.txt"

  tested=$(unzip -t ztree.zip 2>&1)
  check_contains "unzip -t reports no error" "$tested" "No errors detected"

  mkdir -p ex
  printf 'keep\n' > ex/keep.txt
  printf 'drop\n' > ex/drop.log
  zip -qr ex.zip ex -x '*.log'
  listed=$(unzip -l ex.zip)
  check_not_contains "zip -x leaves a pattern out" "$listed" "drop.log"
  check_contains "zip -x keeps the other files" "$listed" "ex/keep.txt"

  mkdir -p overzip/ztree
  printf 'local\n' > overzip/ztree/a.txt
  unzip -oq ztree.zip -d overzip
  check_equal "unzip -o replaces a file with the same name" \
    "a" "$(cat overzip/ztree/a.txt)"

  mkdir -p keepzip/ztree
  printf 'local\n' > keepzip/ztree/a.txt
  unzip -nq ztree.zip -d keepzip
  check_equal "unzip -n keeps the existing file" "local" "$(cat keepzip/ztree/a.txt)"
fi
skip "the overwrite prompt from plain unzip (needs a person to answer, checked by hand)"

# --- gzip -----------------------------------------------------------------

if require_command "gzip compresses one file" gzip; then
  printf 'text\n' > g.txt
  gzip -k g.txt
  check_status "gzip -k succeeds" 0 $?
  check_file "gzip -k writes the .gz file" g.txt.gz
  check_file "gzip -k keeps the original" g.txt

  listed=$(gzip -l g.txt.gz)
  check_contains "gzip -l names the file" "$listed" "g.txt"

  gzip -t g.txt.gz
  check_status "gzip -t finds no error" 0 $?

  gzip -c g.txt > copy.txt.gz
  check_file "gzip -c writes through a redirect" copy.txt.gz

  gzip -dc copy.txt.gz > restored.txt
  check_equal "gzip -dc decompresses to standard output" "text" "$(cat restored.txt)"

  gzip -d copy.txt.gz
  check_file "gzip -d restores the name" copy.txt
  check_absent "gzip -d removes the .gz file" copy.txt.gz

  printf 'plain\n' > notgz.txt
  gzip -d notgz.txt >/dev/null 2>&1
  if [ $? -ne 0 ]; then
    pass "gzip -d refuses a file without the .gz suffix"
  else
    fail "gzip -d refuses a file without the .gz suffix"
  fi
fi

# --- bzip2 ----------------------------------------------------------------

if require_command "bzip2 compresses one file" bzip2; then
  printf 'text\n' > b.txt
  cp b.txt b-keep.txt
  bzip2 b.txt
  check_status "bzip2 compresses the file" 0 $?
  check_file "bzip2 writes the .bz2 file" b.txt.bz2
  check_absent "bzip2 removes the original by default" b.txt

  bzip2 -t b.txt.bz2
  check_status "bzip2 -t finds no error" 0 $?

  got=$(bzcat b.txt.bz2)
  check_equal "bzcat reads the file" "text" "$got"

  bunzip2 b.txt.bz2
  check_status "bunzip2 restores the file" 0 $?
  check_equal "bunzip2 brings the content back" "text" "$(cat b.txt)"
  check_absent "bunzip2 removes the .bz2 file" b.txt.bz2

  bzip2 -k b-keep.txt
  check_file "bzip2 -k keeps the original" b-keep.txt
  check_file "bzip2 -k writes the .bz2 file" b-keep.txt.bz2
fi

# --- ditto ----------------------------------------------------------------

if skip_if_macos_only "ditto makes and unpacks a zip" "the ditto command"; then
  mkdir -p dtree
  printf 'd\n' > dtree/d.txt

  ditto -c -k --keepParent dtree dtree.zip
  check_status "ditto -c -k creates a zip" 0 $?
  check_file "the ditto archive exists" dtree.zip

  listed=$(unzip -l dtree.zip 2>/dev/null)
  check_contains "the archive keeps the top folder" "$listed" "dtree/d.txt"

  mkdir dfresh
  ditto -x -k dtree.zip dfresh
  check_status "ditto -x unpacks the archive" 0 $?
  check_equal "ditto -x keeps the content" "d" "$(cat dfresh/dtree/d.txt)"
fi
skip "a Finder made archive with resource forks (needs Finder and a real Mac, checked by hand)"

# --- shasum ---------------------------------------------------------------

if require_command "shasum prints a SHA-256 digest" shasum; then
  : > empty.txt
  digest=$(shasum -a 256 empty.txt | awk '{print $1}')
  check_equal "the SHA-256 of an empty file is the known value" \
    "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855" "$digest"

  printf 'hello\n' > h.txt
  digest=$(shasum -a 256 h.txt | awk '{print $1}')
  check_equal "a SHA-256 digest is 64 hex characters" 64 \
    "$(printf '%s' "$digest" | wc -c | tr -d ' ')"

  shasum -a 256 h.txt > h.sha256
  check_file "the checksum file is written" h.sha256

  checked=$(shasum -a 256 -c h.sha256 2>&1)
  check_contains "shasum -c reports OK" "$checked" ": OK"

  printf 'changed\n' > h.txt
  checked=$(shasum -a 256 -c h.sha256 2>&1)
  check_contains "shasum -c reports a mismatch" "$checked" "FAILED"
fi

# --- md5 ------------------------------------------------------------------

if skip_if_macos_only "md5 prints a digest" "the md5 command"; then
  if require_command "md5 is installed" md5; then
    printf 'hello\n' > m.txt

    digest=$(md5 -q m.txt)
    check_equal "md5 -q prints 32 hex characters" 32 \
      "$(printf '%s' "$digest" | wc -c | tr -d ' ')"

    reversed=$(md5 -r m.txt)
    check_contains "md5 -r puts the name after the hash" "$reversed" "m.txt"
    check_not_contains "md5 -r drops the labelled form" "$reversed" "MD5 ("

    string_hash=$(md5 -s 'hello' | awk '{print $NF}')
    check_equal "md5 -s hashes the string, not a file" \
      "5d41402abc4b2a76b9719d911017c592" "$string_hash"
  fi
fi
skip "comparing a real download with a vendor checksum (needs a real download, checked by hand)"

summary
