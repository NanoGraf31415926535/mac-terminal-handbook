#!/usr/bin/env bash
# Tests for the packages pages.
#
# Every check runs inside a temporary directory that is removed on exit. The
# checks read versions and build one virtual environment. Installing software,
# opening an installer or writing outside the temporary directory is reported as
# skipped and listed in docs/manual-checks.md.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

# brew
if require_command "brew reports its version" brew; then
  got=$(brew --version 2>&1 | head -n 1)
  check_contains "brew --version names Homebrew" "$got" "Homebrew"

  got=$(brew --prefix 2>/dev/null)
  check_dir "brew --prefix prints a directory" "$got"
fi
skip "brew install, upgrade and cleanup (need Homebrew and a network, checked by hand)"

# xcode-select
if skip_if_macos_only "xcode-select prints the developer directory" "macOS xcode-select"; then
  got=$(xcode-select -p 2>/dev/null)
  if [ -n "$got" ]; then
    pass "xcode-select -p prints a path"
  else
    fail "xcode-select -p prints a path (output was empty)"
  fi
  check_dir "the developer directory exists" "$got"
fi
skip "xcode-select --install, -s and -r (open an installer or need sudo, checked by hand)"

# pip3
if require_command "pip3 reports its version" pip3; then
  got=$(pip3 --version 2>&1)
  check_contains "pip3 --version names pip" "$got" "pip"
fi

if require_command "python3 runs" python3; then
  if python3 -m pip --version >/dev/null 2>&1; then
    got=$(python3 -m pip --version 2>&1)
    check_contains "python3 -m pip names pip" "$got" "pip"
  else
    skip "python3 -m pip reports a version (pip is not installed for this Python)"
  fi
fi
skip "pip3 install and uninstall (write files and need a network, checked by hand)"

# python3 -m venv
if require_command "python3 builds a virtual environment" python3; then
  if python3 -m venv --help >/dev/null 2>&1; then
    python3 -m venv .venv
    check_status "python3 -m venv creates an environment" 0 $?

    check_dir "the environment directory exists" .venv
    check_file "the environment has an interpreter" .venv/bin/python3

    got=$(.venv/bin/python3 -c 'import sys; print(sys.prefix)' 2>/dev/null)
    check_contains "the environment reports its own prefix" "$got" ".venv"
  else
    skip "python3 -m venv creates an environment (the venv module is missing)"
  fi
fi
skip "installing into a virtual environment (needs a network, checked by hand)"

# npm
if require_command "npm reports its version" npm; then
  got=$(npm --version 2>&1)
  check_contains "npm --version prints a version number" "$got" "."

  got=$(npm config get prefix 2>/dev/null)
  if [ -n "$got" ]; then
    pass "npm config get prefix prints the global prefix"
  else
    fail "npm config get prefix prints the global prefix (output was empty)"
  fi
fi
skip "npm install and npm ci (need Node, a lock file and a network, checked by hand)"

summary
