# Gatekeeper and quarantine

The first launch check on downloaded software, and the file flag that starts it.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs `sudo`, a signed in keychain, a restart in Recovery mode, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

Two parts work together. The quarantine flag is an extended attribute that a
downloading application, such as a browser or Mail, writes onto the file it
saved. Gatekeeper is the system check that runs when you first open a file that
carries the flag. The flag records where the file came from. Gatekeeper decides
whether the software is signed, whether the signature is valid, and whether the
developer has had it notarised by Apple.

A file with no flag is not checked at all. The flag is a record that something
arrived from the network, and it is only as reliable as the application that
wrote it. Its absence is not a promise that a file is safe.

## Syntax

```sh
xattr -l file
xattr -p com.apple.quarantine file
xattr -d com.apple.quarantine file
ls -l@ file
mdls -name kMDItemWhereFroms file
spctl --status
spctl --assess --type execute --verbose=4 /Applications/Some.app
spctl --assess --type install ~/Downloads/Some.pkg
```

`xattr` reads and writes the flag. `spctl` asks Gatekeeper for its opinion. The
two are separate: removing the flag does not change any Gatekeeper setting, and
changing a Gatekeeper setting does not change the flag.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `xattr -l file` | List every attribute name and value on the file. |
| `xattr -p com.apple.quarantine file` | Print the value of the quarantine flag only. |
| `xattr -d com.apple.quarantine file` | Delete the flag, so the file is never checked. |
| `ls -l@ file` | List the file and the names of its attributes under the entry. |
| `mdls -name kMDItemWhereFroms file` | Print the URL that Spotlight recorded, when it has one. |
| `spctl --status` | Print `assessments enabled` or `assessments disabled`. |
| `spctl --assess` | Assess a bundle, a package or a document. |
| `--type execute` | Assess something you want to run. This is the default. |
| `--type install` | Assess a package installer. |
| `--verbose=4` | Print more detail. Lower levels print less. |

`spctl` reads the policy. It has forms that change the policy, and this page
does not use them. `xattr -d` is the only command here that changes a file.

## Examples

### 1. Ask whether Gatekeeper is on

```sh
spctl --status
```

The answer is one line. `assessments enabled` means the check runs. If it says
`assessments disabled`, the check is off for the whole Mac, and every download
is treated as trusted. The switch lives in System Settings, Privacy and
Security, under "Allow applications from". This page does not recommend turning
it off, and turning it off is not a step in any task on this page.

### 2. Read the flag on a downloaded file

```sh
xattr -p com.apple.quarantine ~/Downloads/Some.dmg
xattr -l ~/Downloads/Some.dmg
```

The value is four fields separated by semicolons, for example:

```text
0081;65f0a1b2;Safari;1A2B3C4D-0000-4000-8000-1A2B3C4D0000
```

The first field is a set of hex flags, the second is a hex timestamp, the third
names the application that downloaded the file, and the fourth is an identifier
for that download. The exact meaning of each field is not documented, and it has
changed between releases, so treat the shape as descriptive and not as an
interface. Unverified: the field layout and the timestamp encoding on macOS 14,
because a real download from a browser is needed.

If `xattr` prints nothing, the file has no flag. That can mean it was made
locally, or downloaded by an application that does not set the flag, or unpacked
from an archive in a way that dropped it.

### 3. Set and remove a test flag inside a temporary directory

```sh
cd "$(mktemp -d)"
printf 'test\n' > sample.txt
xattr -w com.apple.quarantine '0081;00000000;Terminal;0000' sample.txt
xattr -p com.apple.quarantine sample.txt
ls -l@ sample.txt
xattr -d com.apple.quarantine sample.txt
xattr -l sample.txt
```

Every line runs inside a directory made with `mktemp -d`, so nothing outside it
is touched. The third line writes a made up value, which is enough to see how
`-p`, `ls -l@` and `-d` behave. The last line prints nothing, because the flag
is gone. Writing a flag on a file you made yourself teaches the syntax; it does
not make the file trusted, and the value is not a signature.

### 4. See what the file was downloaded from

```sh
mdls -name kMDItemWhereFroms ~/Downloads/Some.dmg
```

Spotlight records the source URL in a separate attribute when the downloading
application provides it, and `mdls` prints it as a short list. This is often more
useful than the quarantine value, because it shows the address the file came
from. Unverified: a real download is needed, and some applications record
nothing.

### 5. Assess an app that ships with macOS

```sh
spctl --assess --type execute --verbose=4 /Applications/Safari.app
```

An app that is already on the Mac is the safe way to learn the output: nothing is
installed or changed. The result is one line with `accepted` or `rejected`, and
with `--verbose=4` a `source` line and an `origin` line follow. Unverified: the
exact lines and whether an Apple app is accepted depend on the release.

### 6. The paths a person can take when an app is blocked

When an app is blocked, there are three routes. Download a signed and notarised
build from the vendor and try again. Open System Settings, Privacy and Security,
read the message about the blocked app, and use Open Anyway for that one app,
which asks for your password or Touch ID. Or, on many releases, Control click
the app, choose Open, and confirm in the dialog, which allows that one app and
does not change the setting for others. Unverified: the exact wording of the
dialog and whether the Control click route is offered on macOS 14.

All three keep the check on for everything else. None of them needs `xattr`,
`sudo`, or a change to a system setting.

## Variations

### macOS (BSD) versus GNU/Linux

Gatekeeper and the quarantine flag are macOS only. Linux distributions put the
trust in the package manager, in repository signatures, and in sandboxing tools
that are configured per application.

| Task | macOS | GNU/Linux |
| --- | --- | --- |
| Is the system check on | `spctl --status` | AppArmor or SELinux status tools |
| Check a package before install | `spctl --assess --type install` | `rpm -K file.rpm`, `dpkg-sig --verify` |
| Mark a download as untrusted | `com.apple.quarantine` attribute | no direct equivalent |
| Where the source URL is recorded | `kMDItemWhereFroms` attribute | the browser's download list |

A Linux desktop can warn about a downloaded file, but the warning comes from the
application, not from a system service with a policy. A copied Linux recipe for
"unblocking" a file does not apply.

### zsh versus bash

`xattr`, `spctl`, `ls` and `mdls` are programs, so both shells call them the
same way. Three details matter:

- Quote the path. Application names and download names can contain spaces, and
  in both shells an unquoted path with a space becomes two arguments.
- The attribute value contains semicolons. Semicolon is a command separator, so
  a value passed to `xattr -w` must be in quotes, as in the example above.
- An unmatched glob differs. `ls -l@ ~/Downloads/*.dmg` stops in zsh with
  `no matches found` and passes the literal pattern to `ls` in bash. Either
  way, check the folder first.

## Common mistakes and safety

- **Removing the flag as a habit.** `xattr -d com.apple.quarantine` skips the
  only check the app would get. Do it only for software you built yourself, or
  for a file whose source and checksum you have already confirmed. See
  [shasum](../12-archives/shasum.md) for the checksum step.
- **`sudo xattr -d` on an app in /Applications.** The flag belongs to your user
  and does not need root to remove. Running it with `sudo` means you did not
  read the path, and a typo can hit an app you did not mean to change. Never
  run a `sudo` line from a forum post without reading it first.
- **Turning assessment off to install one app.** It lowers the check for every
  app on the Mac, now and later. Use Open Anyway for the one app, or ask the
  vendor for a signed build.
- **Reading a rejection as proof of malware.** A rejection says the signature
  or the notarisation record is missing or not accepted. It says nothing about
  what the program does. A program Gatekeeper accepts can still be harmful.
- **Removing the flag from an archive instead of its contents.** The flag is on
  the file you downloaded. If you remove it there and then extract, the app
  inside is written without a flag and is never checked. Unverified: whether
  macOS 14 copies the flag to extracted files, which can differ by the tool
  used.
- **Treating a missing flag as a clean bill of health.** A file made locally, or
  saved by an application that ignores the convention, has no flag. Gatekeeper
  will not look at it. Use a checksum and a known source instead.
- **Assessing the wrong kind of file.** `spctl` is for bundles and packages. A
  shell script, a folder of source code or a document is not what it checks,
  and the answer can mislead.
- **Expecting the check to explain a crash.** If assessment is enabled and an
  app still will not start, the cause can be a crash, a missing permission or a
  damaged download. Gatekeeper is one check, not a diagnosis.

## Related commands

- [spctl](../09-macos-tools/spctl.md) for the assessment command in full.
- [xattr](../02-files/xattr.md) for reading and writing extended attributes.
- [codesign](codesign.md) for the signature that Gatekeeper examines.
- [csrutil](csrutil.md) for the system protection that covers the files
  Gatekeeper itself uses.
- [security](../09-macos-tools/security.md) for certificates and identities in
  the keychain.
- [shasum](../12-archives/shasum.md) to check a download against a published
  checksum.
- [ssh keys](ssh-keys.md) for the other kind of file that must never be shared.
- [manual checks](../manual-checks.md) for the checks that need a real download.
- [Alphabetical index](../index.md) for the rest of the handbook.
