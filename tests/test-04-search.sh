#!/usr/bin/env bash
# Tests for the search pages. Everything runs inside a temporary directory that
# is removed on exit. macOS only commands report as skipped elsewhere.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

mkdir -p src/sub
printf 'alpha\nbeta\nerror 42\n' > src/one.txt
printf 'beta\ngamma\n' > src/two.md
printf 'error 7\n' > src/sub/three.txt
printf 'x\n' > 'src/with space.txt'
printf -- '-x mark\n' > dash.txt
printf 'cat\ncategory\n' > words.txt

printf '\n== grep ==\n'

out=$(grep beta src/one.txt)
check_contains "grep prints a matching line" "$out" "beta"

out=$(grep -c beta src/one.txt)
check_equal "grep -c counts matching lines" "1" "$out"

out=$(grep -n error src/one.txt)
check_contains "grep -n prints the line number" "$out" "3:error 42"

out=$(grep -v beta src/one.txt)
check_not_contains "grep -v drops matching lines" "$out" "beta"

out=$(grep -il ALPHA src/one.txt)
check_equal "grep -i ignores case with -l" "src/one.txt" "$out"

out=$(grep -l error src/one.txt src/two.md src/sub/three.txt)
check_contains "grep -l lists files with a match" "$out" "src/sub/three.txt"
check_not_contains "grep -l leaves out files without a match" "$out" "src/two.md"

out=$(grep -rl error src)
check_contains "grep -r searches a directory tree" "$out" "src/sub/three.txt"

out=$(grep -E 'error [0-9]+' src/one.txt)
check_contains "grep -E accepts an extended expression" "$out" "error 42"

grep -q alpha src/one.txt
check_status "grep -q returns 0 for a match" 0 $?

grep -q missing src/one.txt
check_status "grep -q returns 1 for no match" 1 $?

out=$(grep -- '-x' dash.txt)
check_contains "grep -- reads a pattern starting with a dash" "$out" "-x mark"

out=$(grep -w cat words.txt)
check_equal "grep -w matches whole words only" "cat" "$out"

printf '\n== find ==\n'

out=$(find . -name '*.md' -type f)
check_contains "find -name selects by name" "$out" "./src/two.md"

count=$(find . -type f | wc -l | tr -d ' ')
check_equal "find -type f counts the regular files" "6" "$count"

out=$(find . -maxdepth 1 -type f -name 'words.txt')
check_equal "find -maxdepth 1 stays at the top level" "./words.txt" "$out"

out=$(find . -name 'nothing.here')
check_equal "find prints nothing when nothing matches" "" "$out"

count=$(find . -type f -size +1c | wc -l | tr -d ' ')
check_equal "find -size +1c matches every file" "6" "$count"

out=$(find . -name 'two.md' -exec basename {} \;)
check_equal "find -exec runs a command per file" "two.md" "$out"

out=$(find . -name '*.txt' -print0 | xargs -0 -n 1 basename)
check_contains "find -print0 with xargs -0 keeps a name with a space" "$out" "with space.txt"
count=$(printf '%s\n' "$out" | wc -l | tr -d ' ')
check_equal "find -print0 and xargs -0 handle every text file" "5" "$count"

out=$(find . -name sub -prune -o -type f -name '*.txt' -print)
check_not_contains "find -prune skips a directory" "$out" "sub"

printf '\n== xargs ==\n'

count=$(printf 'a\nb\n' | xargs -n 1 echo | wc -l | tr -d ' ')
check_equal "xargs -n 1 runs once per item" "2" "$count"

out=$(printf 'one\ntwo\n' | xargs echo)
check_equal "xargs joins items on one line" "one two" "$out"

out=$(printf 'with space.txt\000' | xargs -0 echo)
check_equal "xargs -0 keeps spaces inside an item" "with space.txt" "$out"

if [ "$(uname -s)" = "Darwin" ]; then
  out=$(printf 'a\nb\n' | xargs -J % echo item %)
  check_equal "xargs -J places the input at the marker argument" "item a b" "$out"
  out=$(printf 'a\nb\n' | xargs -I % echo "item %")
  check_equal "xargs -I runs once per line on macOS" "$(printf 'item a\nitem b')" "$out"
else
  out=$(printf 'a\nb\n' | xargs -I % echo "item %")
  check_contains "xargs -I replaces the marker on GNU xargs" "$out" "item a"
fi

count=$(printf '' | xargs echo | wc -l | tr -d ' ')
if [ "$(uname -s)" = "Darwin" ]; then
  empty_runs=0
else
  empty_runs=1
fi
check_equal "xargs handles empty input the way this system does" "$empty_runs" "$count"

printf '\n== which and type ==\n'

out=$(which sh)
check_contains "which finds sh" "$out" "sh"

out=$(which -a sh)
case "$out" in
  */*) pass "which -a prints at least one path" ;;
  *) fail "which -a prints at least one path (output was [$out])" ;;
esac

if skip_if_macos_only "which -s reports through the status" "the Apple which"; then
  which -s sh
  check_status "which -s returns 0 for a known command" 0 $?
  which -s mth-command-that-does-not-exist
  check_status "which -s returns 1 for an unknown command" 1 $?
fi

out=$(type grep)
check_contains "type reports the external command" "$out" "grep"

out=$(type -t grep)
check_equal "type -t reports file for an external command" "file" "$out"

out=$(type -t cd)
check_equal "type -t reports builtin for cd" "builtin" "$out"

out=$(type -a grep)
check_contains "type -a lists a definition" "$out" "grep"

printf '\n== manual pages ==\n'

if require_command "man is available" man; then
  out=$(man -w ls 2>/dev/null)
  case "$out" in
    */man/*|*.1|*.1.gz)
      pass "man -w prints the path of a page" ;;
    *)
      skip "man -w prints the path of a page (no manual pages installed here)" ;;
  esac

  out=$(MANPAGER=cat man 1 man 2>/dev/null | head -3)
  case "$out" in
    ""|*minimized*)
      skip "man writes a page through cat (no manual pages installed here)" ;;
    *)
      pass "man writes a page through cat" ;;
  esac
fi

if require_command "apropos is available" apropos; then
  out=$(apropos copy 2>/dev/null)
  if [ -z "$out" ]; then
    skip "apropos returns results (the whatis database is empty here)"
  else
    check_contains "apropos prints page lines" "$out" "("
  fi

  out=$(apropos . 2>/dev/null | head -1)
  if [ -n "$out" ]; then
    pass "apropos has a populated database"
  else
    skip "apropos has a populated database (it is missing here)"
  fi
fi

if require_command "whereis is available" whereis; then
  out=$(whereis sh 2>/dev/null)
  if [ -z "$out" ]; then
    skip "whereis finds sh (it printed nothing on this system)"
  else
    check_contains "whereis prints a path for sh" "$out" "/"
  fi
fi

printf '\n== Spotlight, macOS only ==\n'

if skip_if_macos_only "mdfind runs a name query" "Spotlight"; then
  mdfind -onlyin . -name 'mth-no-such-file-xyz' >/dev/null 2>&1
  check_status "mdfind exits 0 when nothing matches" 0 $?
fi

if skip_if_macos_only "mdls reads attributes" "Spotlight metadata"; then
  out=$(mdls "$sandbox/src/one.txt" 2>/dev/null)
  check_status "mdls exits successfully on a regular file" 0 $?
  if [ -n "$out" ]; then
    pass "mdls prints attribute lines"
  else
    skip "mdls prints attribute lines (Spotlight may not index the temporary directory)"
  fi
fi

if skip_if_macos_only "mdutil reports indexing status" "the Spotlight index"; then
  out=$(mdutil -s / 2>&1)
  if [ -n "$out" ]; then
    pass "mdutil -s prints a status line"
  else
    fail "mdutil -s prints a status line (no output)"
  fi
fi

summary
