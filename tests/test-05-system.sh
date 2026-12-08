#!/usr/bin/env bash
# Tests for the system pages.
#
# Every check runs inside a temporary directory that is removed on exit, so
# nothing outside it is touched. Checks that need macOS, sudo, an interactive
# shell or a change to system state are reported as skipped and listed in
# docs/manual-checks.md instead.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

# ps
got=$(ps -p $$ -o pid= 2>/dev/null | tr -d ' ')
check_equal "ps -p prints the shell PID" "$$" "$got"

got=$(ps aux | head -n 1)
check_contains "ps aux prints a header with PID" "$got" "PID"

got=$(ps -o pid,comm -p $$ 2>/dev/null)
check_contains "ps -o chooses columns" "$got" "PID"

# kill
sleep 30 &
victim=$!
kill "$victim"
check_status "kill sends TERM to a background job" 0 "$?"
wait "$victim" 2>/dev/null
status=$?
if [ "$status" -ne 0 ]; then
  pass "the job ends after TERM"
elif kill -0 "$victim" 2>/dev/null; then
  fail "the job ends after TERM (the process is still running)"
else
  pass "the job ends after TERM"
fi

got=$(kill -l 2>&1)
check_contains "kill -l lists signal names" "$got" "TERM"

# killall
if require_command "killall -l lists signal names" killall; then
  got=$(killall -l 2>&1 | tr '[:lower:]' '[:upper:]')
  check_contains "killall -l lists signal names" "$got" "TERM"
fi

skip "killall dry run and signalling (may match processes outside the test, checked by hand)"

# pgrep
sleep 30 &
child=$!
got=$(pgrep -P $$ -x sleep | head -n 1)
check_equal "pgrep -P finds the child process" "$child" "$got"

got=$(pgrep -l -P $$ -x sleep | head -n 1)
check_contains "pgrep -l shows the process name" "$got" "sleep"

pgrep -x "mth-no-such-process-$$" >/dev/null 2>&1
check_status "pgrep exits 1 when nothing matches" 1 "$?"

# pkill
pkill -P $$ -x sleep
check_status "pkill signals the child process" 0 "$?"
wait "$child" 2>/dev/null
check_status "the process signalled by pkill exits non zero" 143 "$?"

# sw_vers
if skip_if_macos_only "sw_vers prints the product version" "the sw_vers command"; then
  got=$(sw_vers -productVersion)
  check_contains "sw_vers -productVersion contains a dot" "$got" "."
  got=$(sw_vers -buildVersion)
  if [ -n "$got" ]; then
    pass "sw_vers -buildVersion prints a build"
  else
    fail "sw_vers -buildVersion prints a build (output was empty)"
  fi
fi

# uname
got=$(uname -a)
check_contains "uname -a contains the kernel name" "$got" "$(uname -s)"

got=$(uname -m)
if [ -n "$got" ]; then
  pass "uname -m prints an architecture"
else
  fail "uname -m prints an architecture (output was empty)"
fi

# system_profiler
if skip_if_macos_only "system_profiler prints a software summary" "system_profiler"; then
  got=$(system_profiler SPSoftwareDataType 2>/dev/null | head -n 5)
  check_contains "system_profiler prints a report header" "$got" "System Software Overview"
fi

# uptime
got=$(uptime)
check_contains "uptime prints load averages" "$got" "load average"

# whoami
got=$(whoami)
check_equal "whoami matches id -un" "$(id -un)" "$got"

# id
got=$(id -u)
check_equal "id -u matches the shell UID" "$UID" "$got"

got=$(id -Gn)
groups=$(id -G)
gid=$(id -g)
check_contains "id -G includes the effective group" " $groups " " $gid "

if skip_if_macos_only "id -P prints a password file line" "the BSD id command"; then
  got=$(id -P "$(id -un)")
  check_contains "id -P prints a password file line" "$got" "$(id -un):"
fi

# env
got=$(env MTH_TEST=ok bash -c 'printf %s "$MTH_TEST"')
check_equal "env sets a variable for one command" "ok" "$got"

got=$(env MTH_TEST=ok env -u MTH_TEST bash -c 'printf %s "${MTH_TEST:-unset}"')
check_equal "env -u removes a variable" "unset" "$got"

got=$(env -i PATH="$PATH" bash -c 'printf %s "${MTH_TEST:-unset}"')
check_equal "env -i starts without inherited variables" "unset" "$got"

# printenv
got=$(MTH_TEST=ok printenv MTH_TEST)
check_equal "printenv reads an exported variable" "ok" "$got"

printenv "MTH_NO_SUCH_VARIABLE_$$" >/dev/null 2>&1
check_status "printenv exits 1 for a missing variable" 1 "$?"

# date
got=$(date '+%Y-%m-%d')
check_contains "date prints a formatted date" "$got" "-"

if skip_if_macos_only "date -r reads a Unix timestamp" "BSD date"; then
  got=$(TZ=UTC date -r 0 '+%Y-%m-%d')
  check_equal "date -r 0 is the Unix epoch" "1970-01-01" "$got"

  got=$(date -j -f '%Y-%m-%d' '2026-12-08' '+%A')
  check_equal "date -j -f parses a date" "Tuesday" "$got"

  got=$(date -v+1d '+%Y-%m-%d')
  if [ -n "$got" ]; then
    pass "date -v applies an adjustment"
  else
    fail "date -v applies an adjustment (output was empty)"
  fi
fi

# cal
if require_command "cal prints a named month and year" cal; then
  got=$(cal 12 2026 2>/dev/null)
  check_contains "cal prints a named month and year" "$got" "2026"

  got=$(cal -3 2>/dev/null)
  if [ -n "$got" ]; then
    pass "cal -3 prints several months"
  else
    fail "cal -3 prints several months (output was empty)"
  fi
fi

if skip_if_macos_only "cal -j numbers the day of the year" "BSD cal"; then
  got=$(cal -j 12 2026 2>/dev/null)
  check_contains "cal -j numbers the day of the year" "$got" "365"
fi

# top
if skip_if_macos_only "top -l 1 prints one sample" "macOS top"; then
  got=$(top -l 1 -n 1 2>/dev/null | head -n 5)
  check_contains "top -l 1 prints a process header" "$got" "Processes"
fi
skip "top interactive keys and sorting (interactive program, checked by hand)"

# launchctl
if skip_if_macos_only "launchctl list shows loaded jobs" "launchd"; then
  got=$(launchctl list 2>/dev/null | head -n 5)
  if [ -n "$got" ]; then
    pass "launchctl list prints at least one job"
  else
    fail "launchctl list prints at least one job (output was empty)"
  fi
fi
skip "launchctl bootstrap and bootout (changes running services, checked by hand)"

# history
skip "history lists past commands (needs an interactive shell, checked by hand)"

# jobs
skip "jobs lists shell jobs (needs an interactive shell, checked by hand)"

# fg and bg
skip "fg and bg move jobs (needs an interactive shell, checked by hand)"

# time
if require_command "/usr/bin/time prints a fixed format" /usr/bin/time; then
  got=$(/usr/bin/time -p true 2>&1)
  check_contains "time -p prints the real time" "$got" "real"
fi

got=$( { time true; } 2>&1 )
check_contains "the shell time keyword prints a result" "$got" "real"

summary
