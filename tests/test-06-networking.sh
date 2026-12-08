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

# host
if require_command "host reports a version" host; then
  got=$(host -V 2>&1 | head -n 1)
  check_contains "host -V names the program" "$got" "host"
fi
skip "host lookups (need a live DNS server, checked by hand)"

# nslookup
if require_command "nslookup is installed" nslookup; then
  pass "nslookup is installed"
fi
skip "nslookup queries and the interactive prompt (need DNS and a terminal, checked by hand)"

# whois
if require_command "whois is installed" whois; then
  pass "whois is installed"
fi
skip "whois queries (need a live registry and are rate limited, checked by hand)"

# ifconfig
if skip_if_macos_only "ifconfig lists the interfaces" "macOS ifconfig"; then
  got=$(ifconfig -l)
  if [ -n "$got" ]; then
    pass "ifconfig -l prints at least one interface"
  else
    fail "ifconfig -l prints at least one interface (output was empty)"
  fi

  got=$(ifconfig lo0 2>/dev/null)
  check_contains "ifconfig shows the loopback interface" "$got" "lo0"
fi
skip "ifconfig down, up and address changes (need sudo and cut connectivity, checked by hand)"

# networksetup
if skip_if_macos_only "networksetup lists services" "macOS networksetup"; then
  got=$(networksetup -listallnetworkservices 2>/dev/null)
  check_contains "networksetup prints its note line" "$got" "denotes"
fi
skip "networksetup setters (need sudo and change network settings, checked by hand)"

# netstat
if require_command "netstat prints connections" netstat; then
  got=$(netstat -an 2>/dev/null | head -n 3)
  check_contains "netstat -an prints a table" "$got" "Active"
fi
skip "netstat statistics with root (need sudo for TCP counters, checked by hand)"

# lsof
if require_command "lsof lists open files" lsof; then
  got=$(lsof -p $$ 2>/dev/null | head -n 2)
  check_contains "lsof -p prints a header" "$got" "COMMAND"
fi
skip "lsof for other users and protected folders (need sudo or Full Disk Access, checked by hand)"

# nc
if require_command "nc reports usage" nc; then
  got=$(nc -h 2>&1 | head -n 3)
  check_contains "nc -h prints a usage line" "$got" "usage"
fi
skip "nc listening and port scans (need a live network and a free port, checked by hand)"

# ssh
if require_command "ssh reports a version" ssh; then
  got=$(ssh -V 2>&1)
  check_contains "ssh -V names the program" "$got" "OpenSSH"
fi
skip "ssh connections and port forwarding (need a remote host, checked by hand)"

# scp
if require_command "scp reports usage" scp; then
  got=$(scp 2>&1 | head -n 3)
  check_contains "scp prints a usage line without arguments" "$got" "usage"
fi
skip "scp transfers (need a remote host, checked by hand)"

# sftp
if require_command "sftp reports usage" sftp; then
  got=$(sftp 2>&1 | head -n 3)
  check_contains "sftp prints a usage line without arguments" "$got" "usage"
fi
skip "sftp transfers and batch mode (need a remote host, checked by hand)"

# tcpdump
if require_command "tcpdump reports a version" tcpdump; then
  got=$(tcpdump --version 2>&1 | head -n 1)
  check_contains "tcpdump --version names the program" "$got" "tcpdump"
fi
skip "tcpdump capture (needs sudo or BPF access and live traffic, checked by hand)"

# nettop
skip "nettop shows live per process traffic (needs a macOS network session, checked by hand)"

# scutil
if skip_if_macos_only "scutil reads the computer name" "macOS scutil"; then
  got=$(scutil --get ComputerName 2>/dev/null)
  if [ -n "$got" ]; then
    pass "scutil --get ComputerName prints a name"
  else
    fail "scutil --get ComputerName prints a name (output was empty)"
  fi

  got=$(scutil --dns 2>/dev/null | head -n 5)
  check_contains "scutil --dns prints a resolver section" "$got" "resolver"
fi
skip "scutil --set and reachability (need sudo or live routes, checked by hand)"

summary
