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

# curl
if require_command "curl reports a version" curl; then
  got=$(curl --version 2>&1)
  check_contains "curl --version names the program" "$got" "curl"

  printf 'hello from curl\n' > page.txt
  got=$(curl -s "file://$PWD/page.txt")
  check_equal "curl reads a local file URL" "hello from curl" "$got"

  curl -s -o saved.txt "file://$PWD/page.txt"
  check_file "curl -o writes a file" saved.txt
  check_contains "curl -o saves the body" "$(cat saved.txt)" "hello from curl"

  got=$(curl -s -w '%{http_code}' -o /dev/null "file://$PWD/page.txt")
  check_contains "curl -w prints a status code field" "$got" "000"
fi
skip "curl HTTP requests and redirects (need a live network, checked by hand)"

# ping
skip "ping sends ICMP requests (needs a network and ICMP permission, checked by hand)"

# traceroute
skip "traceroute prints a live path (needs a network, checked by hand)"

# dig
if require_command "dig reports a version" dig; then
  got=$(dig -v 2>&1)
  check_contains "dig -v names the program" "$got" "DiG"
fi
skip "dig queries and +trace (need a live DNS server, checked by hand)"
