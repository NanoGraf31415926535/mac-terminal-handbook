# 11. Security

The parts of macOS that decide who may do what: running a command with more
rights than your account has, checking that code is signed, protecting system
files, recording which app may read which private folder, and keeping an SSH key
private.

This category touches the most dangerous ground in the handbook. Every page here
describes something that can weaken your Mac or leave a secret in the wrong
place, and several commands need an administrator password, a restart in
Recovery mode, or a conversation with a person at the keyboard. Read a page
before you run anything from it, and prefer the reading and checking side of each
page to the changing side.

| Page | What it covers |
| --- | --- |
| [sudo](sudo.md) | Running one command as root, the options worth knowing, and what that power can break. |
| [codesign](codesign.md) | Reading and verifying a code signature, and signing a program you built. |
| [csrutil](csrutil.md) | The System Integrity Protection status, and the Recovery only switch. |
| [tccutil](tccutil.md) | Clearing a privacy permission decision, and what a reset gives up. |
| [Gatekeeper and quarantine](gatekeeper-and-quarantine.md) | The first run check on downloaded software, and the flag that starts it. |
| [setuid and sticky bits](setuid-and-sticky-bits.md) | The permission bits that change who a program runs as, and who may delete a file. |
| [ssh keys](ssh-keys.md) | Making a key with a passphrase, the modes ssh requires, installing the public half, and the agent. |

## Where to start

1. [sudo](sudo.md) first. It is the command a beginner meets earliest, and the
   one whose mistakes are largest.
2. [Gatekeeper and quarantine](gatekeeper-and-quarantine.md), so the first run
   dialog on a downloaded app makes sense.
3. [ssh keys](ssh-keys.md) when you first log in to a server. The permissions
   table is the part to read twice.
4. [setuid and sticky bits](setuid-and-sticky-bits.md) after the
   [chmod](../02-files/chmod.md) page, because it explains the fourth digit that
   page leaves out.
5. [codesign](codesign.md) and [csrutil](csrutil.md) and [tccutil](tccutil.md)
   when a real problem sends you there. None of them is a first week command.

## What needs care

- `sudo` is not a stronger account, it is an account with the checks removed. A
  wrong path after `sudo rm` has no undo, and a root shell from `sudo -i` keeps
  that power until you exit it.
- Turning System Integrity Protection off switches off protection that even root
  cannot get around. It is not a normal step and it is not how you install an
  app. Read the [csrutil](csrutil.md) page before you consider it at all.
- A privacy reset through `tccutil` throws away the record of what you allowed
  and what you denied, so every app asks again. It cannot grant a permission, and
  it is not a fix for a crash.
- Removing the quarantine flag skips the only check a downloaded app would get.
  Do it for software you built yourself, not for software you do not know.
- A setuid root program is a permanent way to become root. One flaw in it is
  enough. The kernel ignores the bit on scripts, and the handbook does not show
  setuid on anything you write.
- An SSH private key is a password in a file. It is never copied to a server,
  never pasted into a chat or an issue, and never printed. Only the `.pub` file
  is shared.
- Anything that needs an administrator password, a restart in Recovery mode, a
  signed in keychain or a real server cannot run in the tests. It is marked
  unverified on the page and listed in [manual checks](../manual-checks.md).

## Going further

- [Security cheatsheet](../cheatsheets/11-security.md) for the one screen version.
- [Manual checks](../manual-checks.md) for the checks that need a person and a
  real Mac.
- [spctl](../09-macos-tools/spctl.md) for the Gatekeeper assessment command, and
  [security](../09-macos-tools/security.md) for keychain lookups that never print
  a secret.
- [ssh](../06-networking/ssh.md) for the connection itself.
- Previous category: [Shell](../10-shell/README.md).
- Next category: [Archives](../12-archives/README.md).
- Back to the [handbook index](../../README.md).
