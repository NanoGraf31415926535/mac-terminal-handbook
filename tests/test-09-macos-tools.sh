#!/usr/bin/env bash
# Tests for the macOS tools pages.
#
# Every check runs inside a temporary directory that is removed on exit, and
# every write goes to a file in that directory or to a made up property list.
# No real user preference is changed. Anything that needs a GUI session, audio
# output, sudo or a signed in account is reported as skipped and listed in
# docs/manual-checks.md.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

# defaults
if skip_if_macos_only "defaults reads a global setting" "the defaults command"; then
  got=$(defaults read NSGlobalDomain AppleLocale 2>/dev/null)
  if [ -n "$got" ]; then
    pass "defaults read prints a value"
  else
    fail "defaults read prints a value (output was empty)"
  fi

  got=$(defaults read-type NSGlobalDomain AppleLocale 2>/dev/null)
  check_contains "defaults read-type names the type" "$got" "Type is"
fi
skip "defaults write and delete (change user preferences, checked by hand)"

# plutil
if skip_if_macos_only "plutil lints a property list" "the plutil command"; then
  cat > demo.plist <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.example.demo</string>
</dict>
</plist>
EOF

  got=$(plutil -lint demo.plist 2>&1)
  check_contains "plutil -lint reports OK" "$got" "OK"

  got=$(plutil -p demo.plist 2>&1)
  check_contains "plutil -p prints a key" "$got" "Label"

  plutil -convert json -o demo.json demo.plist
  check_status "plutil -convert writes a JSON copy" 0 $?
  check_file "the converted file exists" demo.json

  got=$(plutil -extract Label xml1 -o - demo.plist 2>&1)
  check_contains "plutil -extract prints one value" "$got" "com.example.demo"
fi
skip "plutil on a real application plist (writes user data, checked by hand)"

# pbcopy and pbpaste
if skip_if_macos_only "pbcopy and pbpaste are installed" "the pasteboard commands"; then
  if command -v pbcopy >/dev/null 2>&1 && command -v pbpaste >/dev/null 2>&1; then
    pass "pbcopy and pbpaste are installed"
  else
    fail "pbcopy and pbpaste are installed (one of them is missing)"
  fi
fi
skip "pbcopy and pbpaste round trip (needs a logged in pasteboard session, checked by hand)"

# say
if skip_if_macos_only "say accepts a voice list request" "the say command"; then
  got=$(say -v '?' 2>&1 | head -n 1)
  if [ -n "$got" ]; then
    pass "say -v '?' prints a voice"
  else
    fail "say -v '?' prints a voice (output was empty)"
  fi
fi
skip "say plays speech and writes an audio file (needs real audio output, checked by hand)"

# sips
if skip_if_macos_only "sips is installed" "the sips command"; then
  if command -v sips >/dev/null 2>&1; then
    pass "sips is installed"
  else
    fail "sips is installed (the command is missing)"
  fi
fi
skip "sips reads and converts an image (changes pixels and needs a real image, checked by hand)"

# qlmanage
if skip_if_macos_only "qlmanage prints its usage" "the Quick Look services"; then
  got=$(qlmanage -h 2>&1 | head -n 3)
  check_contains "qlmanage -h prints the usage" "$got" "qlmanage"
fi
skip "qlmanage previews and thumbnails (needs a desktop session, checked by hand)"

# screencapture
if skip_if_macos_only "screencapture prints its usage" "the window server"; then
  got=$(screencapture -h 2>&1 | head -n 3)
  check_contains "screencapture -h prints the usage" "$got" "screencapture"
fi
skip "screencapture takes a picture (needs Screen Recording permission and a desktop, checked by hand)"

# caffeinate
if skip_if_macos_only "caffeinate is installed" "the caffeinate command"; then
  if command -v caffeinate >/dev/null 2>&1; then
    pass "caffeinate is installed"
  else
    fail "caffeinate is installed (the command is missing)"
  fi
fi
skip "caffeinate holds a power assertion (changes power behaviour, checked by hand)"

# softwareupdate
if skip_if_macos_only "softwareupdate is installed" "the softwareupdate command"; then
  if command -v softwareupdate >/dev/null 2>&1; then
    pass "softwareupdate is installed"
  else
    fail "softwareupdate is installed (the command is missing)"
  fi
fi
skip "softwareupdate --list and --install (need a network and administrator rights, checked by hand)"

# pmset
if skip_if_macos_only "pmset reads the power settings" "the power management system"; then
  got=$(pmset -g 2>&1 | head -n 5)
  check_contains "pmset -g prints the current settings" "$got" "System-wide power settings"
fi
skip "pmset setters and scheduled events (need sudo and change power behaviour, checked by hand)"

# spctl
if skip_if_macos_only "spctl reports the assessment status" "Gatekeeper"; then
  got=$(spctl --status 2>&1)
  check_contains "spctl --status names the assessment state" "$got" "assessments"
fi
skip "spctl --assess on a real app or package (needs signed software, checked by hand)"

# osascript
if skip_if_macos_only "osascript runs a statement" "the osascript command"; then
  got=$(osascript -e 'return 1 + 1' 2>&1)
  check_equal "osascript -e returns a value" "2" "$got"
fi
skip "osascript driving an application (needs the Automation permission, checked by hand)"

# mas
if skip_if_macos_only "mas is installed" "the App Store tool"; then
  if require_command "mas reports its version" mas; then
    got=$(mas --version 2>&1)
    check_contains "mas --version prints a version" "$got" "."
  fi
fi
skip "mas install and upgrade (need a signed in App Store account, checked by hand)"

# textutil
if skip_if_macos_only "textutil reads and converts a file" "the textutil command"; then
  printf 'one\ntwo\n' > notes.txt

  got=$(textutil -info notes.txt 2>&1)
  check_contains "textutil -info names the file" "$got" "notes.txt"

  got=$(textutil -convert txt -stdout notes.txt 2>&1)
  check_contains "textutil -convert -stdout prints the text" "$got" "one"

  textutil -convert html -output notes.html notes.txt
  check_status "textutil -convert -output writes a file" 0 $?
  check_file "the HTML file exists" notes.html
fi
skip "textutil on RTFD and HTML with images (needs the Cocoa text system, checked by hand)"

# security
if skip_if_macos_only "security lists the keychain search list" "the keychain"; then
  got=$(security list-keychains 2>&1 | head -n 3)
  check_contains "security list-keychains prints a keychain" "$got" "keychain"
fi
skip "security certificate and identity lookups (can open a keychain prompt, checked by hand)"

summary
