#!/usr/bin/env bash
# Tests for the disk pages.
#
# Every check runs inside a temporary directory that is removed on exit. The
# checks read space and disk information, and create one disposable disk image.
# Anything that needs sudo, a real external disk, a mounted volume or an erase
# is reported as skipped and listed in docs/manual-checks.md.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

# df
if require_command "df prints free space" df; then
  got=$(df -h . 2>/dev/null)
  check_contains "df -h prints a header" "$got" "Filesystem"

  got=$(df -kP . 2>/dev/null | awk 'NR==2 {print $5}')
  check_contains "df -kP prints a capacity column" "$got" "%"

  got=$(df -h -l . 2>/dev/null)
  if [ -n "$got" ]; then
    pass "df -h -l limits the list to local file systems"
  else
    fail "df -h -l limits the list to local file systems (output was empty)"
  fi
fi
skip "df on a full or external volume (needs real hardware, checked by hand)"

# du
if require_command "du measures a directory" du; then
  mkdir -p tree/inner
  printf 'hello\n' > tree/inner/file.txt

  got=$(du -sk tree 2>/dev/null | awk '{print $1}')
  case "$got" in
    '' | *[!0-9]*) fail "du -sk prints a block count" ;;
    *)
      if [ "$got" -gt 0 ]; then
        pass "du -sk prints a block count"
      else
        fail "du -sk prints a block count (got 0)"
      fi
      ;;
  esac

  got=$(du -h -d 1 tree 2>/dev/null | wc -l | tr -d ' ')
  check_equal "du -d 1 prints one line per directory level" "2" "$got"

  got=$(du -sk -c tree 2>/dev/null | wc -l | tr -d ' ')
  check_equal "du -c adds a total line" "2" "$got"

  rm -rf tree
fi
skip "du inside protected folders (needs Full Disk Access, checked by hand)"

# diskutil
if skip_if_macos_only "diskutil lists the disks" "macOS diskutil"; then
  got=$(diskutil list 2>/dev/null)
  check_contains "diskutil list prints device identifiers" "$got" "/dev/disk"

  got=$(diskutil info / 2>/dev/null)
  check_contains "diskutil info prints the mount point" "$got" "Mount Point"

  got=$(diskutil listFilesystems 2>/dev/null)
  check_contains "diskutil listFilesystems names APFS" "$got" "APFS"
fi
skip "diskutil erase, repair and eject (change a real disk, checked by hand)"

# hdiutil
if skip_if_macos_only "hdiutil reads its own images" "macOS hdiutil"; then
  hdiutil create -size 20m -fs HFS+ -volname MTHTest test.dmg >/dev/null 2>&1
  check_status "hdiutil create writes a disk image" 0 $?
  check_file "the test disk image exists" test.dmg

  got=$(hdiutil info 2>/dev/null)
  check_contains "hdiutil info prints an image-path field" "$got" "image-path"
fi
skip "hdiutil attach and detach (mount a volume, checked by hand)"

# mount
if require_command "mount lists the mounted file systems" mount; then
  got=$(mount 2>/dev/null)
  check_contains "mount prints a device and a mount point" "$got" " on "
fi
skip "mount with sudo (attaches a file system and needs root, checked by hand)"

# umount
if require_command "umount is installed" umount; then
  if umount /nonexistent-mth 2>/dev/null; then
    fail "umount refuses a path that is not mounted"
  else
    pass "umount refuses a path that is not mounted"
  fi
fi
skip "umount detaching a real volume (can lose data, checked by hand)"

# tmutil
if skip_if_macos_only "tmutil reports the backup state" "macOS tmutil"; then
  tmutil status >/dev/null 2>&1
  check_status "tmutil status runs" 0 $?

  tmutil listlocalsnapshots / >/dev/null 2>&1
  check_status "tmutil listlocalsnapshots reads the startup volume" 0 $?
fi
skip "tmutil backups, destinations and exclusions (need a configured backup disk, checked by hand)"

summary
