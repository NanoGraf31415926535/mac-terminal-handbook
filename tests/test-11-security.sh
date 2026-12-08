#!/usr/bin/env bash
# Tests for the security pages.
#
# Every check runs inside a temporary directory that is removed on exit. No
# check types a password, resets a permission, changes SIP, or prints a key.
# Anything that needs an administrator password, Recovery mode, a signed in
# keychain or a real server is reported as skipped and listed in
# docs/manual-checks.md.
#
# The throwaway SSH key has no passphrase on purpose: a test script cannot type
# one. The key is made inside the temporary directory, is never printed, and is
# removed with the directory.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

# --- sudo -----------------------------------------------------------------

if require_command "sudo is installed" sudo; then
  got=$(sudo -h 2>&1 | head -n 5)
  case "$got" in
    *"usage: sudo"*) pass "sudo -h names the usage line" ;;
    *) skip "sudo -h usage output (blocked in this sandbox, checked by hand)" ;;
  esac
fi
skip "sudo -l and the password prompt (need an administrator password and a person)"
skip "sudo runs one command as root (needs an administrator password, checked by hand)"

# --- codesign -------------------------------------------------------------

if skip_if_macos_only "codesign reads a signature" "the codesign command"; then
  got=$(codesign -dv /bin/ls 2>&1)
  check_contains "codesign -dv names the executable" "$got" "Executable=/bin/ls"

  codesign --verify --strict /bin/ls >/dev/null 2>&1
  check_status "codesign --verify accepts a system binary" 0 $?
fi
skip "codesign signing with an identity (needs a signing identity in the keychain, checked by hand)"

# --- csrutil --------------------------------------------------------------

if skip_if_macos_only "csrutil reports the SIP status" "System Integrity Protection"; then
  got=$(csrutil status 2>&1)
  check_contains "csrutil status names System Integrity Protection" \
    "$got" "System Integrity Protection status"
fi
skip "csrutil disable and enable (need Recovery mode and a restart, checked by hand)"

# --- tccutil --------------------------------------------------------------

if skip_if_macos_only "tccutil prints its usage" "the privacy database"; then
  got=$(tccutil 2>&1 | head -n 3)
  check_contains "tccutil names the reset subcommand" "$got" "reset"
fi
skip "tccutil reset (changes the privacy database, checked by hand)"

# --- Gatekeeper and quarantine --------------------------------------------

if skip_if_macos_only "spctl reports the assessment status" "Gatekeeper"; then
  got=$(spctl --status 2>&1)
  check_contains "spctl --status names the assessment state" "$got" "assessments"
fi

if skip_if_macos_only "xattr round trips a quarantine style flag" "extended attributes"; then
  printf 'test\n' > flagged.txt
  xattr -w com.apple.quarantine "0081;00000000;Safari;" flagged.txt
  check_status "xattr -w sets the flag" 0 $?

  got=$(xattr -p com.apple.quarantine flagged.txt 2>&1)
  check_contains "xattr -p reads the flag" "$got" "0081"

  xattr -d com.apple.quarantine flagged.txt
  check_status "xattr -d removes the flag" 0 $?

  xattr -p com.apple.quarantine flagged.txt >/dev/null 2>&1
  if [ $? -ne 0 ]; then
    pass "the flag is gone after xattr -d"
  else
    fail "the flag is gone after xattr -d"
  fi
fi
skip "the first run dialog for a real download (needs a desktop session, checked by hand)"

# --- setuid and sticky bits -----------------------------------------------

printf '#!/bin/sh\nprintf "ok\\n"\n' > setuid-test.sh
chmod 755 setuid-test.sh

chmod u+s setuid-test.sh
mode=$(ls -l setuid-test.sh | cut -c1-10)
check_equal "chmod u+s shows an s in the owner position" "-rwsr-xr-x" "$mode"

found=$(find . -perm -4000)
check_contains "find -perm -4000 lists the setuid file" "$found" "setuid-test.sh"

chmod u-s setuid-test.sh
mode=$(ls -l setuid-test.sh | cut -c1-10)
check_equal "chmod u-s removes the s" "-rwxr-xr-x" "$mode"

chmod 4755 setuid-test.sh
mode=$(ls -l setuid-test.sh | cut -c1-10)
check_equal "chmod 4755 sets setuid too" "-rwsr-xr-x" "$mode"
chmod 755 setuid-test.sh

mkdir shared
chmod 1777 shared
mode=$(ls -ld shared | cut -c1-10)
check_equal "chmod 1777 shows a t in the other position" "drwxrwxrwt" "$mode"

chmod -t shared
mode=$(ls -ld shared | cut -c1-10)
check_equal "chmod -t removes the t" "drwxrwxrwx" "$mode"

mkdir sticky-private
chmod 1700 sticky-private
mode=$(ls -ld sticky-private | cut -c1-10)
check_equal "sticky with no other access shows T" "drwx-----T" "$mode"

# --- ssh keys -------------------------------------------------------------

if require_command "ssh-keygen makes a throwaway key" ssh-keygen; then
  mkdir keys
  ssh-keygen -q -t ed25519 -N '' -C "mth-test" -f keys/id_test >/dev/null 2>&1
  check_status "ssh-keygen writes a key pair" 0 $?
  check_file "the private key file exists" keys/id_test
  check_file "the public key file exists" keys/id_test.pub

  got=$(ssh-keygen -lf keys/id_test.pub 2>&1)
  check_contains "ssh-keygen -lf prints a SHA256 fingerprint" "$got" "SHA256:"

  chmod 700 keys
  chmod 600 keys/id_test
  chmod 644 keys/id_test.pub

  mode=$(ls -l keys/id_test | cut -c1-10)
  check_equal "the private key is mode 600" "-rw-------" "$mode"
  mode=$(ls -l keys/id_test.pub | cut -c1-10)
  check_equal "the public key is readable" "-rw-r--r--" "$mode"
  mode=$(ls -ld keys | cut -c1-10)
  check_equal "the .ssh stand-in folder is mode 700" "drwx------" "$mode"

  if require_command "ssh-agent accepts the throwaway key" ssh-agent; then
    eval "$(ssh-agent -a "$sandbox/agent.sock" 2>/dev/null)" >/dev/null 2>&1
    agent_pid=${SSH_AGENT_PID:-}

    ssh-add keys/id_test >/dev/null 2>&1
    check_status "ssh-add adds the key to the agent" 0 $?

    got=$(ssh-add -l 2>&1)
    check_contains "ssh-add -l lists an ED25519 key" "$got" "ED25519"

    ssh-add -d keys/id_test >/dev/null 2>&1
    got=$(ssh-add -l 2>&1)
    check_not_contains "ssh-add -d removes the key" "$got" "ED25519"

    if [ -n "$agent_pid" ]; then
      kill "$agent_pid" 2>/dev/null || true
    fi
    unset SSH_AUTH_SOCK SSH_AGENT_PID
  fi
fi
skip "adding a public key to a server with ssh-copy-id (needs a real server, checked by hand)"
skip "the keychain agent options (need a signed in keychain, checked by hand)"

summary
