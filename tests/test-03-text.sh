#!/usr/bin/env bash
# Tests for the text pages.
#
# Every check runs inside a temporary directory that is removed on exit, so
# nothing outside it is touched. Interactive programs (less, nano, vim) are
# reported as skipped and checked by hand instead.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

# Fixtures used by more than one check.
printf 'one\ntwo\nthree\n' > words.txt
seq 1 100 > numbers.txt
printf 'alice 30\nbob 25\ncarol 41\n' > people.txt
printf 'alice,30,engineer\nbob,25,designer\n' > people.csv
printf 'one\ntwo\none\nthree\n' > list.txt
mkdir -p before after
printf 'one\n' > before/a.txt
printf 'two\n' > after/a.txt
printf 'new\n' > after/b.txt

# cat
printf 'alpha\n' > part1.txt
printf 'beta\n' > part2.txt
got=$(cat part1.txt part2.txt)
check_equal "cat joins files" "$(printf 'alpha\nbeta')" "$got"

got=$(cat -n part1.txt)
check_contains "cat -n numbers lines" "$got" "     1"

printf 'a\n\n\n\nb\n' > blanks.txt
got=$(cat -s blanks.txt | wc -l | tr -d ' ')
check_equal "cat -s squeezes blank lines" "3" "$got"

cat > heredoc.txt <<'EOF'
written by a heredoc
EOF
check_contains "cat heredoc writes a file" "$(cat heredoc.txt)" "heredoc"

# less
if require_command "less reports a version" less; then
  got=$(less --version 2>&1)
  check_contains "less --version names the program" "$got" "less"
fi
skip "less paging and search keys (interactive program, checked by hand)"

# head
got=$(head -n 3 numbers.txt)
check_equal "head -n 3 prints the first three lines" "$(printf '1\n2\n3')" "$got"

got=$(head -1 numbers.txt)
check_equal "head -1 accepts the old count form" "1" "$got"

got=$(head -n 2 words.txt numbers.txt)
check_contains "head prints headers for several files" "$got" "==> words.txt <=="

# tail
got=$(tail -n 2 numbers.txt)
check_equal "tail -n 2 prints the last two lines" "$(printf '99\n100')" "$got"

got=$(tail -n +99 numbers.txt)
check_equal "tail -n +N starts at a line" "$(printf '99\n100')" "$got"

if skip_if_macos_only "tail -r reverses lines" "BSD tail"; then
  got=$(tail -r words.txt | head -n 1)
  check_equal "tail -r prints the last line first" "three" "$got"
fi
skip "tail -f following a live file (does not exit, checked by hand)"

# wc
got=$(wc -l < numbers.txt | tr -d ' ')
check_equal "wc -l counts lines" "100" "$got"

got=$(printf 'one two three\n' | wc -w | tr -d ' ')
check_equal "wc -w counts words" "3" "$got"

got=$(printf 'abc\n' | wc -c | tr -d ' ')
check_equal "wc -c counts bytes including the newline" "4" "$got"

got=$(printf 'abc\n' | wc -m | tr -d ' ')
check_equal "wc -m counts characters" "4" "$got"

# nano
# On macOS, /usr/bin/nano links to Pico, which uses -version rather than
# --version.
if require_command "nano reports a version" nano; then
  if [ "$(uname -s)" = "Darwin" ]; then
    # Pico prints its version and exits. A terminal type and closed stdin keep
    # it from stopping with a terminal error if that path ever changes.
    got=$(TERM=dumb nano -version 2>&1 </dev/null)
  else
    got=$(nano --version 2>&1)
  fi
  case "$got" in
    *[Nn]ano*|*[Pp]ico*|*[0-9].[0-9]*)
      pass "nano reports a version" ;;
    *)
      fail "nano reports a version (output was [$got])" ;;
  esac
fi
skip "nano editing keys (interactive program, checked by hand)"

# vim
if require_command "vim reports a version" vim; then
  got=$(vim --version 2>&1)
  check_contains "vim --version names the program" "$got" "VIM"
fi
skip "vim modes and keys (interactive program, checked by hand)"

# sed
got=$(sed 's/one/ONE/' words.txt)
check_contains "sed substitutes the first match" "$got" "ONE"

got=$(printf 'one one\n' | sed 's/one/ONE/g')
check_equal "sed with g replaces every match" "ONE ONE" "$got"

got=$(printf 'ok\nERROR bad\nok\n' | sed -n '/ERROR/p')
check_equal "sed -n with p prints only matches" "ERROR bad" "$got"

got=$(seq 1 5 | sed '1d')
check_equal "sed 1d deletes the first line" "$(printf '2\n3\n4\n5')" "$got"

got=$(printf 'x\n' | sed 's/x/[&]/')
check_equal "ampersand means the whole match" "[x]" "$got"

got=$(printf '42.answer\n' | sed -E 's/^([0-9]+)\.(.*)$/\2 is \1/')
check_equal "sed -E captures groups" "answer is 42" "$got"

printf 'colour\n' > spelling.txt
sed -i.bak 's/colour/color/' spelling.txt
check_contains "sed -i.bak edits the file" "$(cat spelling.txt)" "color"
check_file "sed -i.bak keeps the backup" spelling.txt.bak

if [ "$(uname -s)" = "Darwin" ]; then
  printf 'colour\n' > inplace.txt
  sed -i '' 's/colour/color/' inplace.txt
  check_contains "macOS sed -i with an empty suffix edits in place" \
    "$(cat inplace.txt)" "color"
else
  printf 'colour\n' > inplace.txt
  sed -i 's/colour/color/' inplace.txt
  check_contains "GNU sed -i edits in place" "$(cat inplace.txt)" "color"
fi

# awk
got=$(awk '{ print $1 }' people.txt)
check_equal "awk prints a column" "$(printf 'alice\nbob\ncarol')" "$got"

got=$(awk '$2 > 26 { print $1 }' people.txt)
check_equal "awk filters with a numeric condition" "$(printf 'alice\ncarol')" "$got"

got=$(awk '{ total += $2 } END { print total }' people.txt)
check_equal "awk sums a column" "96" "$got"

got=$(printf 'a:1\nb:2\n' | awk -F: '{ print $2 }')
check_equal "awk -F sets the separator" "$(printf '1\n2')" "$got"

got=$(printf 'one\ntwo\none\n' | awk '!seen[$0]++')
check_equal "awk keeps the first occurrence" "$(printf 'one\ntwo')" "$got"

got=$(printf 'a 10\nb 20\n' | awk -v limit=15 '$2 > limit { print $1 }')
check_equal "awk -v takes a shell value" "b" "$got"

# sort
got=$(printf 'banana\napple\ncherry\n' | sort)
check_equal "sort orders lines" "$(printf 'apple\nbanana\ncherry')" "$got"

got=$(printf '10\n9\n100\n1\n' | sort -n)
check_equal "sort -n orders numbers" "$(printf '1\n9\n10\n100')" "$got"

got=$(printf '10\n9\n' | sort -r -n)
check_equal "sort -r reverses the order" "$(printf '10\n9')" "$got"

got=$(printf 'b\na\nb\n' | sort -u)
check_equal "sort -u removes duplicate lines" "$(printf 'a\nb')" "$got"

got=$(printf 'x 3\ny 1\nz 2\n' | sort -k2,2n)
check_equal "sort -k2,2n sorts on a numeric field" "$(printf 'y 1\nz 2\nx 3')" "$got"

got=$(printf 'b:2\na:1\n' | sort -t: -k1,1)
check_equal "sort -t sets the separator" "$(printf 'a:1\nb:2')" "$got"

got=$(printf 'B\na\n' | LC_ALL=C sort)
check_equal "LC_ALL=C sorts by byte order" "$(printf 'B\na')" "$got"

# uniq
got=$(printf 'one\ntwo\ntwo\n' | sort | uniq -c | tr -s ' ' | sed 's/^ //')
check_equal "uniq -c counts adjacent duplicates" "$(printf '1 one\n2 two')" "$got"

got=$(sort list.txt | uniq -d)
check_equal "uniq -d prints a repeated line once" "one" "$got"

got=$(uniq list.txt | wc -l | tr -d ' ')
check_equal "uniq does not collapse unsorted input" "4" "$got"

got=$(printf 'Apple\napple\n' | LC_ALL=C sort | uniq -i | wc -l | tr -d ' ')
check_equal "uniq -i ignores case" "1" "$got"

# cut
got=$(cut -d, -f2 people.csv)
check_equal "cut takes a field" "$(printf '30\n25')" "$got"

got=$(cut -d, -f1,3 people.csv)
check_equal "cut takes two fields in file order" \
  "$(printf 'alice,engineer\nbob,designer')" "$got"

got=$(printf 'ABCDEFGH\n' | cut -c1-4)
check_equal "cut takes character positions" "ABCD" "$got"

got=$(printf 'a,b\nno comma\nc,d\n' | cut -d, -f2 -s)
check_equal "cut -s skips lines without the delimiter" "$(printf 'b\nd')" "$got"

got=$(printf 'a b\n' | cut -f2)
check_equal "cut without -d splits on tabs, so the line survives" "a b" "$got"

# tr
got=$(printf 'Hello\n' | tr '[:lower:]' '[:upper:]')
check_equal "tr translates case" "HELLO" "$got"

got=$(printf 'a1b2\n' | tr -d '[:digit:]')
check_equal "tr -d deletes characters" "ab" "$got"

got=$(printf 'a   b\n' | tr -s ' ')
check_equal "tr -s squeezes repeated characters" "a b" "$got"

got=$(printf 'one\r\n' | tr -d '\r')
check_equal "tr -d removes carriage returns" "one" "$got"

got=$(printf 'a,b\n' | tr ',' '\t')
check_equal "tr replaces a delimiter" "$(printf 'a\tb')" "$got"

printf 'x\n' > tr-file.txt
tr -d 'x' tr-file.txt >/dev/null 2>&1
status=$?
if [ "$status" -ne 0 ]; then
  pass "tr rejects a file argument"
else
  fail "tr rejects a file argument (exited 0)"
fi

# diff
printf 'alpha\nbeta\n' > d1.txt
printf 'alpha\ngamma\n' > d2.txt
diff d1.txt d2.txt >/dev/null 2>&1
check_status "diff exits 1 when files differ" 1 "$?"

diff d1.txt d1.txt >/dev/null 2>&1
check_status "diff exits 0 when files match" 0 "$?"

got=$(diff -u d1.txt d2.txt)
check_contains "diff -u prints a unified header" "$got" "--- d1.txt"

got=$(diff -q d1.txt d2.txt)
check_contains "diff -q reports a difference" "$got" "differ"

got=$(diff -r before after | head -n 1)
check_contains "diff -r walks directories" "$got" "a.txt"

got=$(diff <(printf 'b\na\n' | sort) <(printf 'a\nb\n' | sort))
check_equal "process substitution compares command output" "" "$got"

# tee
got=$(printf 'tee text\n' | tee tee1.log)
check_equal "tee passes text through" "tee text" "$got"
check_contains "tee writes the file" "$(cat tee1.log)" "tee text"

printf 'second\n' | tee -a tee1.log >/dev/null
got=$(wc -l < tee1.log | tr -d ' ')
check_equal "tee -a appends instead of replacing" "2" "$got"

printf 'both\n' | tee tee2.log tee3.log >/dev/null
check_contains "tee writes to two files" "$(cat tee2.log)$(cat tee3.log)" "both"

( set -o pipefail; false | tee fail.log >/dev/null 2>&1 )
check_status "pipefail reports a failure through tee" 1 "$?"

# iconv
if require_command "iconv lists encodings" iconv; then
  got=$(iconv -l)
  check_contains "iconv -l lists UTF-8" "$got" "UTF-8"

  got=$(printf 'caf\303\251\n' | iconv -f UTF-8 -t UTF-8)
  check_equal "iconv round trips UTF-8" "café" "$got"

  got=$(printf 'caf\351\n' | iconv -f ISO-8859-1 -t UTF-8)
  check_equal "iconv converts Latin-1 to UTF-8" "café" "$got"

  printf 'caf\303\251\n' | iconv -f UTF-8 -t ASCII >/dev/null 2>&1
  status=$?
  if [ "$status" -ne 0 ]; then
    pass "iconv fails when the target cannot hold a character"
  else
    fail "iconv fails when the target cannot hold a character (exited 0)"
  fi

  got=$(printf 'caf\303\251\n' | iconv -f UTF-8 -t ASCII -c)
  check_equal "iconv -c drops unconvertible characters" "caf" "$got"
fi

summary
