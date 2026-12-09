#!/usr/bin/env bash
# Tests for the scripting pages.
#
# Every script is written and run inside a temporary directory that is removed
# on exit. The checks use bash, which is the shell that runs this script and the
# shell most of the pages declare. Checks that need zsh, an interactive Terminal
# window or a tool that is not part of macOS are reported as skipped and listed
# in docs/manual-checks.md.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

if ! require_command "bash runs the scripts" bash; then
  summary
  exit $?
fi

# --- the shebang line -----------------------------------------------------

cat > hello.sh <<'EOF'
#!/bin/bash
printf 'hello %s\n' "$1"
EOF
chmod +x hello.sh
got=$(./hello.sh world)
check_equal "the shebang line runs the script" "hello world" "$got"

printf '#!/bin/sh\nprintf "sh ran\\n"\n' > as-sh.sh
chmod +x as-sh.sh
check_equal "a POSIX sh script runs" "sh ran" "$(./as-sh.sh)"

printf '#!/bin/bash\r\nprintf "crlf ran\\n"\n' > crlf.sh
chmod +x crlf.sh
./crlf.sh > crlf.out 2>&1
if [ $? -ne 0 ]; then
  pass "a CRLF shebang stops the script"
else
  fail "a CRLF shebang stops the script (it ran)"
fi
if [ -s crlf.out ]; then
  pass "the CRLF shebang prints an error message"
else
  fail "the CRLF shebang prints an error message (nothing was printed)"
fi

# --- variables and quoting -----------------------------------------------

cat > vars.sh <<'EOF'
#!/bin/bash
name=world
printf '%s|%s|%s\n' 'Hello $name' "Hello $name" "${name}X"
EOF
got=$(bash vars.sh)
check_equal "quotes decide what expands" 'Hello $name|Hello world|worldX' "$got"

got=$(bash -c 'names=(ada grace); printf "%s" "${names[0]}"')
check_equal "a bash array starts at zero" "ada" "$got"

bash -c 'name=ok; readonly name; name=changed' >/dev/null 2>&1
if [ $? -ne 0 ]; then
  pass "readonly refuses a second assignment"
else
  fail "readonly refuses a second assignment (the assignment went through)"
fi

got=$(bash -c 'unset missing_name; printf "%s" "${missing_name:-default}"')
check_equal "the default form fills an empty value" "default" "$got"

# --- conditionals ---------------------------------------------------------

touch exists.txt
bash -c 'if [ -f exists.txt ]; then exit 0; else exit 1; fi'
check_status "[ -f ] finds a file" 0 $?

bash -c 'if [ -d exists.txt ]; then exit 0; else exit 1; fi'
check_status "[ -d ] refuses a file" 1 $?

bash -c '[[ "notes.txt" == *.txt ]]'
check_status "[[ ]] matches a pattern" 0 $?

bash -c '[ "notes.txt" == *.txt ]' 2>/dev/null
if [ $? -ne 0 ]; then
  pass "[ ] does not match a pattern"
else
  fail "[ ] does not match a pattern (it matched)"
fi

bash -c 'name=; if [ -z "$name" ]; then exit 0; else exit 1; fi'
check_status "[ -z ] finds an empty value" 0 $?

bash -c 'case "start" in start) exit 0 ;; *) exit 1 ;; esac'
check_status "case selects a branch" 0 $?

# --- loops ----------------------------------------------------------------

mkdir loop
touch loop/one.txt loop/two.txt
got=$(bash -c 'cd loop; n=0; for f in *.txt; do n=$((n + 1)); done; printf "%s" "$n"')
check_equal "a glob loop visits each file" 2 "$got"

got=$(bash -c 'n=0; for ((i = 1; i <= 3; i++)); do n=$((n + i)); done; printf "%s" "$n"')
check_equal "the counted loop adds up" 6 "$got"

printf 'one\ntwo\nthree\n' > list.txt
got=$(bash -c 'n=0; while IFS= read -r line; do n=$((n + 1)); done < list.txt; printf "%s" "$n"')
check_equal "while read counts the lines" 3 "$got"

got=$(bash -c 'printf "a\nb\n" | while read -r line; do :; done; n=1; printf "%s" "$n"')
check_equal "a loop on the right of a pipe keeps its own variables" 1 "$got"

got=$(bash -c 'n=0; printf "a\nb\n" | while read -r line; do n=$((n + 1)); done; printf "%s" "$n"')
check_equal "the piped loop loses the count" 0 "$got"

got=$(bash -c 'for i in 1 2 3 4; do [ "$i" = "2" ] && continue; [ "$i" = "4" ] && break; printf "%s" "$i"; done')
check_equal "continue and break control the loop" "13" "$got"

# --- functions ------------------------------------------------------------

got=$(bash -c 'greet() { local who="$1"; printf "hi %s" "$who"; }; greet Ada')
check_equal "a function takes an argument" "hi Ada" "$got"

bash -c 'is_even() { [ $(($1 % 2)) -eq 0 ]; }; is_even 4'
check_status "a function returns the status of its last command" 0 $?

bash -c 'is_even() { [ $(($1 % 2)) -eq 0 ]; }; is_even 3'
check_status "a non zero status comes back from the function" 1 $?

got=$(bash -c 'show() { printf "%s" "$#"; }; show one "two words" three')
check_equal "dollar hash counts the function arguments" 3 "$got"

# --- arguments and getopts -----------------------------------------------

got=$(bash -c 'set -- a b c d e f g h i j; printf "%s %s %s" "$#" "$1" "${10}"')
check_equal "positional parameters past nine need braces" "10 a j" "$got"

got=$(bash -c 'set -- one two; shift; printf "%s" "$1"')
check_equal "shift drops the first argument" "two" "$got"

cat > opts.sh <<'EOF'
#!/bin/bash
while getopts "n:v" opt; do
  case "$opt" in
    n) name="$OPTARG" ;;
    v) verbose=1 ;;
    *) exit 2 ;;
  esac
done
printf '%s %s\n' "${name:-none}" "${verbose:-0}"
EOF
got=$(bash opts.sh -n Ada -v)
check_equal "getopts reads a value and a flag" "Ada 1" "$got"

bash opts.sh -z >/dev/null 2>&1
check_status "getopts handles an unknown option" 2 $?

# --- exit codes -----------------------------------------------------------

bash -c 'exit 3'
check_status "exit sets the status" 3 $?

bash -c 'no_such_command_for_the_test' >/dev/null 2>&1
check_status "a missing command returns 127" 127 $?

printf '#!/bin/bash\nprintf "never\\n"\n' > noexec.sh
./noexec.sh >/dev/null 2>&1
check_status "a script without the execute bit returns 126" 126 $?

cat > last.sh <<'EOF'
#!/bin/bash
printf 'one\n'
false
EOF
chmod +x last.sh
./last.sh >/dev/null 2>&1
check_status "a script without exit returns its last status" 1 $?

cat > second.sh <<'EOF'
#!/bin/bash
exit 4
EOF
chmod +x second.sh
./second.sh
got=$?
check_equal "a script returns the code it chose" 4 "$got"

# --- strict mode ----------------------------------------------------------

got=$(bash -c 'set -e; false; printf after' 2>/dev/null)
check_equal "set -e stops at a failed command" "" "$got"

got=$(bash -c 'set -e; if false; then :; fi; printf ran')
check_equal "set -e does not stop inside a condition" "ran" "$got"

got=$(bash -c 'false | true; printf after')
check_equal "a pipeline returns its last status without pipefail" "after" "$got"

got=$(bash -c 'set -e; false | true; printf after' 2>/dev/null)
check_equal "set -e alone does not see inside a pipeline" "after" "$got"

got=$(bash -c 'set -eo pipefail; false | true; printf after' 2>/dev/null)
check_equal "pipefail with set -e stops the pipeline" "" "$got"


bash -c 'set -u; printf "%s" "$never_set_here"' >/dev/null 2>&1
if [ $? -ne 0 ]; then
  pass "set -u stops at an unset variable"
else
  fail "set -u stops at an unset variable (the script ran)"
fi

got=$(bash -c 'set -u; printf "%s" "${never_set_here:-fallback}"')
check_equal "set -u allows the default form" "fallback" "$got"

got=$(bash -c 'x=1; set -x; y=2; set +x; printf done' 2>&1)
check_contains "set -x prints the commands" "$got" "+ y=2"
check_status "set +x stops the trace" 0 $?

# --- reading input --------------------------------------------------------

got=$(printf 'Ada\n' | bash -c 'read -r name; printf "hi %s" "$name"')
check_equal "read takes one line" "hi Ada" "$got"

got=$(bash -c 'read -r first second <<< "one two"; printf "%s|%s" "$first" "$second"')
check_equal "read splits one line into two words" "one|two" "$got"

got=$(printf 'a b\n' | bash -c 'IFS= read -r line; printf "[%s]" "$line"')
check_equal "IFS= keeps the spaces" "[a b]" "$got"

got=$(printf 'secret\n' | bash -c 'read -r -s value; printf "got %s" "$value"')
check_equal "read -s still stores the value" "got secret" "$got"

# --- checking and debugging ----------------------------------------------

printf 'if [ ; then\n' > broken.sh
bash -n broken.sh 2>/dev/null
check_status "bash -n reports a syntax error" 2 $?

printf 'name=ok\n' > good.sh
bash -n good.sh
check_status "bash -n accepts a good file" 0 $?

printf '#!/bin/bash\nfile=$1\nprintf "%%s\\n" $file\n' > quoting.sh
got=$(bash -c 'set -x; source quoting.sh one 2>&1' 2>&1)
check_contains "a trace shows the expanded command" "$got" "printf"

bash -c 'PS4="trace "; set -x; : ' 2>&1 >/dev/null | grep -q 'trace '
check_status "PS4 changes the trace prefix" 0 $?

if require_command "shellcheck reports an unquoted variable" shellcheck; then
  printf '#!/bin/bash\nfile=$1\nrm $file\n' > sc.sh
  out=$(shellcheck -S warning sc.sh 2>&1)
  check_contains "shellcheck names the unquoted variable" "$out" "SC2086"
  printf '#!/bin/bash\nfile="$1"\nrm -- "$file"\n' > sc-fixed.sh
  out=$(shellcheck -S warning sc-fixed.sh 2>&1)
  check_not_contains "the quoted version has no SC2086" "$out" "SC2086"
fi
skip "shellcheck on macOS after brew install (Homebrew is not part of a build machine)"

if require_command "zsh checks the syntax" zsh; then
  zsh -n good.sh
  check_status "zsh -n accepts a good file" 0 $?

  got=$(zsh -f -c 'name=world; printf "%s" "${name}"')
  check_equal "zsh expands a quoted variable" "world" "$got"

  mkdir zloop
  touch zloop/a.txt zloop/b.txt
  got=$(cd zloop && zsh -f -c 'n=0; for f in *.txt; do n=$((n + 1)); done; printf "%s" "$n"')
  check_equal "zsh runs a glob loop" 2 "$got"

  got=$(zsh -f -c 'set -eo pipefail; false | true; printf after' 2>/dev/null)
  check_equal "pipefail with set -e works in zsh" "" "$got"
fi
skip "the zsh prompt form read \"name?prompt\" in a Terminal window (needs macOS, checked by hand)"

summary
