#!/usr/bin/env bash
# Shared helpers for the test scripts in this folder.
#
# Every test script sources this file, works inside a temporary directory and
# calls summary as its last command. The counters below are global on purpose:
# the scripts run as one process, one check after another.

TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_SKIPPED=0

# pass LABEL
pass() {
  TESTS_RUN=$((TESTS_RUN + 1))
  TESTS_PASSED=$((TESTS_PASSED + 1))
  printf 'pass  %s\n' "$1"
}

# fail LABEL
fail() {
  TESTS_RUN=$((TESTS_RUN + 1))
  TESTS_FAILED=$((TESTS_FAILED + 1))
  printf 'FAIL  %s\n' "$1"
}

# skip LABEL
skip() {
  TESTS_RUN=$((TESTS_RUN + 1))
  TESTS_SKIPPED=$((TESTS_SKIPPED + 1))
  printf 'skip  %s\n' "$1"
}

# check_status LABEL EXPECTED ACTUAL
check_status() {
  if [ "$2" = "$3" ]; then
    pass "$1"
  else
    fail "$1 (expected exit $2, got $3)"
  fi
}

# check_equal LABEL EXPECTED ACTUAL
check_equal() {
  if [ "$2" = "$3" ]; then
    pass "$1"
  else
    fail "$1 (expected [$2], got [$3])"
  fi
}

# check_contains LABEL TEXT NEEDLE
check_contains() {
  case "$2" in
    *"$3"*) pass "$1" ;;
    *) fail "$1 (output did not contain [$3])" ;;
  esac
}

# check_not_contains LABEL TEXT NEEDLE
check_not_contains() {
  case "$2" in
    *"$3"*) fail "$1 (output did contain [$3])" ;;
    *) pass "$1" ;;
  esac
}

# check_file LABEL PATH
check_file() {
  if [ -f "$2" ]; then
    pass "$1"
  else
    fail "$1 (no file at $2)"
  fi
}

# check_dir LABEL PATH
check_dir() {
  if [ -d "$2" ]; then
    pass "$1"
  else
    fail "$1 (no directory at $2)"
  fi
}

# check_absent LABEL PATH
check_absent() {
  if [ -e "$2" ]; then
    fail "$1 (path still exists: $2)"
  else
    pass "$1"
  fi
}

# require_command LABEL COMMAND
# Returns 1 after reporting a skip when the command is missing.
require_command() {
  if command -v "$2" >/dev/null 2>&1; then
    return 0
  fi
  skip "$1 ($2 is not installed)"
  return 1
}

# skip_if_macos_only LABEL WHAT_NEEDS_MACOS
# Returns 1 after reporting a skip when not running on macOS.
skip_if_macos_only() {
  if [ "$(uname -s)" = "Darwin" ]; then
    return 0
  fi
  skip "$1 (macOS only, needs $2)"
  return 1
}

# start_sandbox
# Creates a temporary directory, moves into it and arranges for it to be
# removed when the script exits. Nothing outside this directory is touched.
start_sandbox() {
  # TMPDIR ends with a slash on macOS, and mktemp keeps it, so the path would
  # have two slashes in a row. A shell prints $PWD with one slash, and the
  # checks compare the two, so trim the trailing slash first.
  tmp_root=${TMPDIR:-/tmp}
  tmp_root=${tmp_root%/}
  sandbox=$(mktemp -d "$tmp_root/mth-test.XXXXXX") || exit 1
  trap 'cd /; rm -rf "$sandbox"' EXIT INT TERM HUP
  cd "$sandbox" || exit 1
  printf 'sandbox: %s\n' "$sandbox"
}

# summary
# Prints the totals and returns non zero when anything failed.
summary() {
  printf '\n%s: %d checks, %d passed, %d failed, %d skipped\n' \
    "$(basename "$0")" "$TESTS_RUN" "$TESTS_PASSED" "$TESTS_FAILED" "$TESTS_SKIPPED"
  [ "$TESTS_FAILED" -eq 0 ]
}
