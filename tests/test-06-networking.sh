#!/usr/bin/env bash
# Tests for the networking pages.
#
# Every check runs inside a temporary directory that is removed on exit. The
# checks use the local file system, version output and loopback only. Anything
# that needs a real network, a remote host, sudo or an interactive program is
# reported as skipped and listed in docs/manual-checks.md.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

# host
if require_command "host reports a version" host; then
  got=$(host -V 2>&1 | head -n 1)
  check_contains "host -V names the program" "$got" "host"
fi
skip "host lookups (need a live DNS server, checked by hand)"

# nslookup placeholder
