#!/usr/bin/env bash
# Tests for the navigation pages.
#
# Everything runs inside a temporary directory that is removed on exit. The
# macOS only commands are reported as skipped when this runs on Linux.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

mkdir -p one/two project/src "space dir"
printf 'hello\n' > hello.txt
printf 'hidden\n' > .hidden
printf 'x\n' > one/one.txt
printf 'old\n' > older.txt
printf 'new\n' > newer.txt
touch -t 202001010000 older.txt
touch -t 203001010000 newer.txt
: > empty.txt
ln -s project/src shortcut

# cd

check_equal "cd enters a subdirectory" "$(pwd -P)/one" "$(cd one && pwd -P)"
check_equal "cd .. returns to the parent" "$(pwd -P)" "$(cd one && cd .. && pwd -P)"
check_equal "cd accepts a quoted path with a space" "$(pwd -P)/space dir" "$(cd "space dir" && pwd -P)"

( cd missing-directory ) >/dev/null 2>&1
check_status "cd to a missing directory fails" 1 $?

check_equal "cd with no argument goes home" "${HOME:-/}" "$(cd && pwd)"
check_equal "cd - returns to the previous directory" "$(pwd -P)/one" "$(cd one && cd two && cd - >/dev/null && pwd -P)"

# pwd

check_equal "pwd prints the directory the shell is in" "$PWD" "$(pwd)"
check_contains "pwd keeps the symlink name by default" "$(cd shortcut && pwd)" "shortcut"
check_equal "pwd -P resolves a symlink" "$(pwd -P)/project/src" "$(cd shortcut && pwd -P)"

# ls

check_contains "ls shows a file" "$(ls)" "hello.txt"
check_not_contains "ls hides dot files" "$(ls)" ".hidden"
check_contains "ls -a shows dot files" "$(ls -a)" ".hidden"
check_contains "ls -l shows permissions" "$(ls -l hello.txt)" "-rw"
check_equal "ls -d lists the directory itself" "one" "$(ls -d one)"
check_contains "ls -F marks directories" "$(ls -F)" "one/"
check_equal "ls -t puts the newest file first" "newer.txt" "$(ls -t | head -n 1)"
check_equal "ls -S puts the largest text file first" "hello.txt" "$(ls -S *.txt | head -n 1)"

if skip_if_macos_only "ls -l@ shows extended attributes" "the macOS ls"; then
  out=$(ls -l@ hello.txt 2>&1)
  status=$?
  check_status "ls -l@ accepts a file" 0 "$status"
  check_contains "ls -l@ still prints the name" "$out" "hello.txt"
fi

# tree

if require_command "tree draws a directory" tree; then
  check_contains "tree shows a subdirectory" "$(tree -L 1)" "one"
  check_contains "tree -d shows directories" "$(tree -d)" "project"
  check_not_contains "tree -d leaves out files" "$(tree -d)" "hello.txt"
fi

# open

if skip_if_macos_only "open is installed" "a desktop session"; then
  if command -v open >/dev/null 2>&1; then
    pass "open is installed"
  else
    fail "open is installed"
  fi
  skip "open launches an application (manual check, see docs/manual-checks.md)"
fi

# pushd, popd and dirs

check_equal "pushd enters the directory" "$(pwd -P)/one" "$(pushd one >/dev/null && pwd -P)"
check_contains "dirs lists the stack" "$(pushd one >/dev/null && dirs)" "one"
check_equal "popd returns to the previous directory" "$(pwd -P)" "$(pushd one >/dev/null && popd >/dev/null && pwd -P)"
check_contains "dirs -v numbers the stack" "$(pushd one >/dev/null && dirs -v)" "0"
check_equal "pushd with no argument swaps the top two" "$(pwd -P)" "$(pushd one >/dev/null && pushd >/dev/null && pwd -P)"
check_contains "dirs shows both remembered directories" "$(pushd one >/dev/null && pushd two >/dev/null && dirs)" "two"

# realpath

if require_command "realpath resolves a symlink" realpath; then
  check_equal "realpath resolves a symlink" "$(pwd -P)/project/src" "$(realpath shortcut)"
  check_equal "realpath . prints the physical path" "$(pwd -P)" "$(realpath .)"

  out=$(realpath missing-directory/child 2>&1)
  status=$?
  check_status "realpath fails when a parent directory is missing" 1 "$status"
fi

# basename

check_equal "basename keeps the last component" "notes.txt" "$(basename /Users/you/notes.txt)"
check_equal "basename strips one suffix" "report.tar" "$(basename report.tar.gz .gz)"
check_equal "basename ignores a trailing slash" "src" "$(basename /a/b/src/)"
check_equal "basename handles a path with a space" "my notes.txt" "$(basename "/tmp/my notes.txt")"
check_equal "basename of a directory name" "handbook" "$(basename /Users/you/handbook/)"

if out=$(basename -a /a/x.txt /b/y.txt 2>/dev/null); then
  expected=$(printf 'x.txt\ny.txt')
  check_equal "basename -a handles several paths" "$expected" "$out"
else
  skip "basename -a handles several paths (flag not available here)"
fi

# dirname

check_equal "dirname keeps the directory part" "/a/b" "$(dirname /a/b/c.txt)"
check_equal "dirname of a plain name is the current directory" "." "$(dirname notes.txt)"
check_equal "dirname of the root is the root" "/" "$(dirname /)"
check_equal "dirname handles a path with a space" "/tmp/my dir" "$(dirname "/tmp/my dir/notes.txt")"
check_equal "dirname ignores a trailing slash" "/a" "$(dirname /a/b/)"

# file

check_contains "file reports text" "$(file -b hello.txt)" "ASCII text"
check_contains "file recognises a directory" "$(file -b one)" "directory"
check_contains "file reports an empty file" "$(file -b empty.txt)" "empty"
check_contains "file -L follows a symlink" "$(file -bL shortcut)" "directory"

mime=$(file -I hello.txt 2>/dev/null) || mime=$(file --mime-type hello.txt 2>/dev/null) || mime=""
if [ -n "$mime" ]; then
  check_contains "file -I reports a MIME type" "$mime" "text/plain"
else
  skip "file -I reports a MIME type (flag not available here)"
fi

# stat

if [ "$(uname -s)" = "Darwin" ]; then
  check_equal "stat -f %z prints the size in bytes" "6" "$(stat -f '%z' hello.txt)"
  check_contains "stat -f %N prints the name" "$(stat -f '%N' hello.txt)" "hello.txt"
  check_contains "stat -f %Sp reports permissions" "$(stat -f '%Sp' hello.txt)" "rw"
  check_contains "stat -x prints a labelled block" "$(stat -x hello.txt)" "File:"
else
  check_equal "stat -c %s prints the size in bytes" "6" "$(stat -c '%s' hello.txt)"
  check_contains "stat -c %n prints the name" "$(stat -c '%n' hello.txt)" "hello.txt"
  check_contains "stat -c %A reports permissions" "$(stat -c '%A' hello.txt)" "rw"
fi

check_contains "stat prints the file name by default" "$(stat hello.txt 2>&1)" "hello.txt"

summary
