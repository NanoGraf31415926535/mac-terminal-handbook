# spctl

Ask Gatekeeper what it thinks of an app, a package or a document.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
spctl --status
spctl --assess --verbose /Applications/Some.app
spctl --assess -vv --type execute /Applications/Some.app
spctl --assess --type install ~/Downloads/Some.pkg
```

`spctl` is the command line side of Gatekeeper. Gatekeeper is the macOS check
that runs when you open an app or a package that came from the internet. It
asks three questions: is the app signed, is the signature valid, and has the
developer had it notarised by Apple.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `--status` | Print whether assessment is enabled for the system. |
| `--assess` | Assess a file or bundle and print the result. |
| `-v`, `-vv` | Print more detail in the result. Repeat for more. |
| `--type execute` | Assess something you want to run. This is the default. |
| `--type install` | Assess a package you want to install. |
| `--type open` | Assess a document or a bundle you want to open. |

The result is one line: `accepted` or `rejected`, plus a `source` line with
`-v`. A rejection also prints a reason, such as `no usable signature`.

## Examples

### 1. Is Gatekeeper on

```sh
spctl --status
```

The answer is `assessments enabled` or `assessments disabled`. If it says
disabled, Gatekeeper is off for the whole Mac. The switch is in System
Settings, Privacy and Security, under "Allow applications from". This page does
not recommend turning it off.

### 2. Assess an app that ships with macOS

```sh
spctl --assess --verbose /Applications/Safari.app
```

An app that ships with macOS is the safe way to learn the output format: it is
already on the Mac, so nothing is installed or changed. The answer is one line
plus a source line, and on many releases the source names an Apple signature.
Unverified: the exact lines, and whether an Apple app is accepted, depend on the
release.

### 3. Read the reason for an answer

```sh
spctl --assess -vv /Applications/Some.app
```

`-vv` adds the source and the origin, for example
`source=Notarized Developer ID` and a `origin=Developer ID Application: ...`
line. A rejection with `source=no usable signature` means there is no signature
the check accepts. A rejection with a message about notarisation means the app
is signed but Apple has no record of it. Unverified: the output for a real
third party app.

### 4. Check a package before installing it

```sh
spctl --assess --type install ~/Downloads/Some.pkg
```

A package is assessed as `install`, not as `execute`. Use the path exactly as
it is, and quote it if it contains spaces. Unverified: needs a real package
downloaded from the internet.

### 5. Assess every app in a folder

```sh
for app in ~/Downloads/*.app; do
  spctl --assess --verbose "$app" 2>&1
done
```

The loop prints one result per app. In zsh an unmatched pattern stops the loop
with `no matches found`, and in bash it passes the literal `*.app` to `spctl`.
Add `setopt null_glob` in zsh, or check that the folder contains an app first.

## Variations

### macOS (BSD) versus GNU/Linux

There is no Gatekeeper on Linux, and no command that answers the same question
in the same way. Linux distributions put the trust in the package manager and
in repository signatures.

| Task | macOS | Linux |
| --- | --- | --- |
| Is a system check on | `spctl --status` | AppArmor or SELinux status tools |
| Check a package signature | `spctl --assess --type install` | `rpm -K file.rpm`, `dpkg-sig --verify` |
| Check a signature on a binary | `codesign -dv path` | `gpg --verify file.sig file` |
| Mark a download as untrusted | the quarantine flag, see [xattr](../02-files/xattr.md) | no direct equivalent |

The macOS answer mixes the signature, the notarisation record and the local
policy. A Linux answer is usually only "does this signature match this key".

### zsh versus bash

`spctl` is a program, so both shells call it the same way.

- Quote the path. An application name can contain spaces, and in both shells an
  unquoted path with a space becomes two arguments.
- The assess result may be printed on standard error rather than standard
  output, depending on the release. Add `2>&1` when you send it to a file or a
  pipe. Unverified: which stream macOS 14 uses.
- An unmatched glob differs, as in the loop above: zsh prints an error, bash
  passes the pattern through. That changes whether `spctl` sees a file at all.

## Common mistakes and safety

- **Reading a rejection as "this is malware".** A rejection means the app is
  unsigned, signed with a certificate the check does not accept, or not
  notarised. It says nothing about what the app does. Ask the vendor for a
  signed and notarised build before you decide.
- **Turning Gatekeeper off to install one app.** The command that disables
  assessment exists, and it lowers the check for every app on the Mac. This
  page does not recommend it. The safer path is a build from the vendor, or the
  Open Anyway button in System Settings for one app you trust.
- **Removing the quarantine flag as a habit.** `xattr -d com.apple.quarantine`
  skips the first run check. Do it only for software you built yourself or got
  from a source you trust, and read [xattr](../02-files/xattr.md) first.
- **Assessing the wrong kind of file.** `spctl` is for bundles and packages. A
  shell script, a folder of source code or a plain document is not the thing it
  checks, and the answer can be misleading.
- **Copying `--add` and `--remove` receipts.** These flags exist and their
  meaning has changed between releases. Do not follow an old blog post that
  adds a permanent exception. Unverified: their behaviour on macOS 14.
- **Expecting `spctl` to explain a crash.** If `--status` says enabled and the
  app still will not open, the cause can be a crash, a missing permission or a
  damaged download. `spctl` is one check, not a diagnosis.
- **`sudo` on the assessment.** `--status` and `--assess` do not need it. Only
  the policy changing forms do, and those are not covered here.

## Related commands

- [xattr](../02-files/xattr.md) to read and remove the quarantine flag, and to
  see why a download is treated as untrusted.
- [security](security.md) for certificate and identity lookups in the keychain,
  which is where signing identities live.
- [defaults](defaults.md) for the preferences that some apps read at launch.
- [osascript](osascript.md) to automate an app that Gatekeeper has already
  allowed.
- [sw_vers](../05-system/sw_vers.md) to record the macOS version when a result
  differs from this page.
- [manual checks](../manual-checks.md) for the checks that need real signed
  apps.
- [Alphabetical index](../index.md) for the rest of the handbook.
