#!/usr/bin/env bash
# Tests for the shell pages.
#
# Every check runs inside a temporary directory that is removed on exit. The
# patterns are exercised in bash, which is the shell that runs this script.
# Checks that need zsh, an interactive shell or the macOS startup files are
# reported as skipped and listed in docs/manual-checks.md.
#
# The job control checks come last on purpose: they start background jobs, and
# the temporary directory is removed when the script exits, so no later check
# should depend on a file.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

# quoting and escaping
name=world

got=$(printf '%s' 'Hello $name')
check_equal "single quotes keep a variable literal" 'Hello $name' "$got"

got=$(printf '%s' "Hello $name")
check_equal "double quotes expand a variable" 'Hello world' "$got"

mkdir 'my notes'
cd 'my notes'
check_equal "a quoted directory name works" "$sandbox/my notes" "$PWD"
cd ..
cd my\ notes
check_equal "a backslash escapes a space" "$sandbox/my notes" "$PWD"
cd ..

touch 'one file.txt' 'another file.txt'
count=0
for f in *.txt; do
  count=$((count + 1))
done
check_equal "a glob gives one item per file" 2 "$count"

files=$(printf 'one.txt\ntwo.txt\n')
got=$( set -- $files; printf '%s' $# )
check_equal "an unquoted variable splits in bash" 2 "$got"

got=$( set -- "$files"; printf '%s' $# )
check_equal "a quoted variable stays one word" 1 "$got"

got=$(printf '%s' $'a\tb' | wc -c | tr -d ' ')
check_equal "a control character from the dollar quote" 3 "$got"

got=$(printf '%s' 'It'\''s fine')
check_equal "a quote inside single quotes" "It's fine" "$got"

name=report
got="${name}X"
check_equal "braces mark where a name ends" "reportX" "$got"

# environment variables and PATH
got=$(MTH_TEST=ok printenv MTH_TEST)
check_equal "a variable for one command reaches the child" "ok" "$got"

MTH_TEST=ok
got=$(printenv MTH_TEST)
check_contains "a shell variable is not exported yet" "${got:-unset}" "unset"
export MTH_TEST
got=$(printenv MTH_TEST)
check_equal "export passes the variable to a child" "ok" "$got"
unset MTH_TEST

got=$(PATH="$PATH:/opt/example/bin"; printf '%s' "$PATH")
check_contains "a PATH change appends a directory" "$got" "/opt/example/bin"

got=$(command -v sh)
check_contains "command -v finds a program in PATH" "$got" "sh"

# aliases and functions
alias mthll='ls -l'
got=$(alias mthll)
check_contains "alias lists the definition" "$got" "mthll="
unalias mthll

greet() {
  local who="$1"
  printf 'Hello, %s' "$who"
}
got=$(greet Ada)
check_equal "a function takes an argument" "Hello, Ada" "$got"
unset -f greet

passthrough() {
  printf '%s\n' "$#"
  printf '%s\n' "$@"
}
got=$(passthrough one 'two words')
check_contains "quoted dollar at keeps arguments whole" "$got" "two words"

# redirection and pipes
printf 'banana\napple\ncherry\n' > fruit.txt
sort fruit.txt > sorted.txt
check_equal "a redirect writes the sorted result" "apple" "$(head -n 1 sorted.txt)"

printf 'first\n' > append.txt
printf 'second\n' >> append.txt
check_equal "append keeps the earlier line" 2 "$(wc -l < append.txt | tr -d ' ')"

ls /no/such/place > out.txt 2> err.txt || true
check_equal "standard output stays empty" 0 "$(wc -c < out.txt | tr -d ' ')"
if [ -s err.txt ]; then
  pass "standard error goes to its own file"
else
  fail "standard error goes to its own file (the file is empty)"
fi

ls /no/such/place > both.txt 2>&1 || true
if [ -s both.txt ]; then
  pass "two and greater than one sends both streams to the file"
else
  fail "two and greater than one sends both streams to the file (the file is empty)"
fi

cat > note.txt <<'EOF'
HOME is $HOME
EOF
check_equal "a quoted heredoc keeps a variable literal" 'HOME is $HOME' "$(cat note.txt)"

check_equal "a here string feeds one line" 1 "$(wc -l <<< 'one line' | tr -d ' ')"

got=$(printf 'b\na\nb\n' | sort | uniq -c | sort -rn | head -n 1 | awk '{print $1, $2}')
check_equal "a pipeline counts the repeated line first" "2 b" "$got"

printf 'first\n' | tee copy.txt > /dev/null
check_file "tee writes the file" copy.txt

printf 'kept\n' > keep.txt
( set -o noclobber; printf 'lost\n' > keep.txt ) 2>/dev/null
check_status "noclobber refuses to overwrite" 1 $?
check_equal "the old content survives noclobber" "kept" "$(cat keep.txt)"

# history and completion
got=$(history)
check_equal "a non interactive shell has no history" "" "$got"

skip "Ctrl+R and Tab completion (need an interactive shell, checked by hand)"

# prompt and PS1
got=$(bash --norc -c 'PS1="mth-prompt"; printf "%s" "$PS1"')
check_equal "a prompt string can be set by hand" "mth-prompt" "$got"
skip "the prompt as it is drawn (needs a Terminal window, checked by hand)"

# startup files
bash --noprofile --norc -c 'exit 0'
check_status "a shell without startup files runs" 0 $?

printf 'if [ ; then\n' > broken.sh
bash -n broken.sh 2>/dev/null
check_status "bash -n reports a syntax error" 2 $?

printf 'name=ok\n' > good.sh
bash -n good.sh
check_status "bash -n accepts a good file" 0 $?

if require_command "zsh starts without user files" zsh; then
  got=$(zsh -f -c 'printf "%s" "$ZSH_VERSION"')
  check_contains "zsh -f prints a version" "$got" "."

  zsh -n good.sh
  check_status "zsh -n accepts a good file" 0 $?
fi
skip "the startup file order in a real login shell (needs macOS, checked by hand)"

# job control and background processes
#
# These checks use process IDs, which is what the page tells a script to do.
# A job number such as %1 belongs to an interactive shell: in a script job
# control is off, so the job shares the process group of this script and
# `kill %1` signals that whole group, this script included. That form is a
# manual check.
sleep 30 &
first=$!
jobs -p > joblist.txt
check_contains "jobs -p lists the process ID" "$(cat joblist.txt)" "$first"

jobs > jobtable.txt
if grep -q '^\[1\]' jobtable.txt; then
  pass "jobs numbers each job"
else
  fail "jobs numbers each job"
fi

kill "$first"
wait "$first" 2>/dev/null
check_status "wait returns the status of the job" 143 $?

sleep 30 &
second=$!
jobs -l > joblist.txt
check_contains "jobs -l shows the process ID" "$(cat joblist.txt)" "$second"
if grep -q '^\[[0-9][0-9]*\]' joblist.txt; then
  pass "jobs -l numbers the job"
else
  fail "jobs -l numbers the job"
fi

kill "$second"
wait "$second" 2>/dev/null
check_status "kill by the process ID from jobs -l ends the job" 143 $?

skip "kill %1 in an interactive shell (needs a Terminal window, checked by hand)"

summary
