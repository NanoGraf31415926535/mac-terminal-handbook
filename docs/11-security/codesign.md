# codesign

Read, check and create the signature on a program or an application bundle.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs `sudo`, a signed in keychain, a restart in Recovery mode, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

A code signature is a record, made with a private key, that names who built a
program and proves the program has not changed since it was signed. macOS reads
that record before it runs downloaded software. This page is mostly about
reading and checking a signature, which needs no special rights. Creating a
signature needs an identity in your keychain, and that is marked unverified.

The one rule for the whole page: sign software you built. Do not re-sign an
application from another developer, because the signature is what lets the
vendor send updates and what tells macOS who is responsible.

## Syntax

```sh
codesign -d [options] path
codesign --verify [options] path
codesign -s identity [options] path
```

There are three jobs: display the signature, verify it, and create it. The
display form is the safe one to start with.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-d` | Display the signature instead of signing. |
| `--verbose=4` | Print more of the signature. `-v` is the short form, and more `v`s add detail. |
| `--verify` | Check the signature on the path. |
| `--deep` | With `--verify`, check nested code too. Verification only. |
| `--strict` | Apply stricter checks during verification. |
| `-s identity` | Sign with this identity, as listed by `security find-identity`. |
| `-s -` | Sign ad hoc, with no identity at all. |
| `-f` | Replace an existing signature. |
| `--options runtime` | Enable the hardened runtime when signing. |
| `--timestamp` | Add a secure timestamp from Apple when signing. |
| `--entitlements :-` | With `-d`, print the entitlements to standard output. |

Unverified: whether the version of `codesign` on your release still accepts the
flags that Apple has deprecated, and the exact wording of its output.

## Examples

### 1. Read the signature of an app that ships with macOS

```sh
codesign -dv --verbose=4 /Applications/Safari.app
```

This is a read only lookup on an app that is already on the Mac, so it is the
safe way to learn the output shape. Expect lines such as `Identifier`, `Format`,
`CodeDirectory`, `Signature size`, `Authority` and `TeamIdentifier`, and, for a
notarised app, a timestamp. Unverified: the exact lines, which change between
releases and between apps.

### 2. Verify a signature

```sh
codesign --verify --deep --strict --verbose=2 /Applications/Some.app
```

A valid signature exits with status 0 and prints lines such as `valid on disk`
and `satisfies its Designated Requirement`. A broken signature exits non zero
with a message naming what failed, for example `code object is not signed at
all` or `resource envelope is obsolete`. The exit status is the part to trust in
a script:

```sh
if codesign --verify --deep --strict /Applications/Some.app; then
  printf 'signature ok\n'
else
  printf 'signature failed\n'
fi
```

`--deep` is for verification only. Apple deprecated it for signing in macOS 13,
because it signs nested code in the wrong order for notarisation. Unverified:
the exact release where that deprecation starts.

### 3. Read the entitlements

```sh
codesign -d --entitlements :- /Applications/Some.app
```

Entitlements are the extra permissions a signed program may ask for, such as
access to the camera or to another app. The output is an XML property list and
it can be long, so send it to `less` when you want to read it. With no
entitlements the command prints nothing. Unverified: the output for a real third
party app.

### 4. Sign and check a small program you built

```sh
cd "$(mktemp -d)"
printf '#!/bin/sh\nprintf "hello\\n"\n' > hello
chmod +x hello
codesign -s - hello
codesign -dv --verbose=2 hello
codesign --verify --verbose=2 hello
```

Every file here is created inside a temporary directory made with `mktemp -d`,
and nothing outside it is touched. `-s -` makes an ad hoc signature: it records
that the file was signed on this Mac, with no name and no team behind it. It is
enough for a local test and for some developer tools. It is not a substitute for
a Developer ID signature: another Mac will not trust it, and Gatekeeper will not
accept it for downloaded software.

### 5. Sign with a real identity

```sh
codesign -s "Developer ID Application: Example Ltd (TEAMID1234)" \
  --options runtime --timestamp MyApp.app
```

This is the form a release build uses: the identity comes from the keychain, the
hardened runtime is on, and Apple adds a secure timestamp so the signature stays
valid after the certificate expires. The identity must be listed by
`security find-identity -v -p codesigning`. Unverified: it needs a signing
identity and its private key in the keychain, so it is listed in
[manual checks](../manual-checks.md). Signing an app also breaks any earlier
signature, so do this on a copy you built, never on an installed app.

## Variations

### macOS (BSD) versus GNU/Linux

`codesign` is macOS only. Linux has no single signature system for programs, and
each distribution or tool has its own:

| Task | macOS | Linux |
| --- | --- | --- |
| Read a signature | `codesign -dv path` | `gpg --verify file.sig file`, or `rpm -K`, or `dpkg-sig --verify` |
| Check an app bundle | `codesign --verify --deep path` | no bundle format, so no equivalent step |
| Sign a program | `codesign -s identity path` | `gpg --detach-sign`, or a repository signature |
| Extra permissions | entitlements, read with `-d --entitlements` | sandbox profiles, capabilities, and the service manager |

The two sides answer different questions. A Linux signature usually says "this
file matches this key". A macOS signature also names the developer, covers the
whole bundle, and is tied to the notarisation record that Gatekeeper reads.

### zsh versus bash

`codesign` is a program, so both shells call it the same way. Points that matter:

- Quote the path and the identity. Application names contain spaces, and an
  identity contains spaces and brackets.
- A glob that matches nothing stops zsh with `no matches found` and passes the
  pattern through in bash. Check the path with `ls` rather than leaning on a
  glob.
- `codesign` writes some of its display output to standard error. Add `2>&1`
  when you send it to a file or a pipe. Unverified: which stream each line uses
  on macOS 14.
- A backslash at the end of a line continues it in both shells. Keep the
  identity on one line if you are not sure.

## Common mistakes and safety

- **Signing software you did not build.** Re-signing an app from another
  developer replaces the signature that identifies them. Updates may stop
  working, the vendor cannot help you, and you have hidden who is responsible
  for the code.
- **Editing inside a signed bundle.** Adding, removing or changing any file in
  `Contents` breaks the signature, even a text edit to `Info.plist`. Verification
  then fails with a message about a modified resource, and the app may refuse to
  start.
- **Signing in `/Applications` or `/System`.** Those paths hold software you did
  not build, and SIP protects the system ones. Work on a copy in a temporary
  directory or in your build folder.
- **Using `--deep` when signing.** It is a verification flag. For signing,
  nested code such as helpers and frameworks must be signed first, in order,
  which is what Xcode and the notarisation steps do.
- **Reading a valid signature as "this app is safe".** The signature proves who
  signed the code and that it has not changed. It says nothing about what the
  code does. A signed app can still be harmful.
- **Re-signing to get past Gatekeeper.** That removes the check the user was
  shown and does not make the software trustworthy. Use a signed and notarised
  build from the vendor, as described on
  [spctl](../09-macos-tools/spctl.md).
- **Losing the identity or its private key.** Without it you cannot sign an
  update that macOS accepts as the same app, and every user has to start again.
  Keep the key in the keychain and back it up as carefully as any other secret.
- **Unverified: anything that needs an identity.** That includes every signing
  command, and the keychain prompt it can open. They are listed in
  [manual checks](../manual-checks.md).

## Related commands

- [spctl](../09-macos-tools/spctl.md) for the Gatekeeper assessment that reads
  the signature and the notarisation record.
- [Gatekeeper and quarantine](gatekeeper-and-quarantine.md) for the flag that
  starts the check on a download.
- [security](../09-macos-tools/security.md) for listing code signing identities
  in the keychain, without printing a secret.
- [sudo](sudo.md) for when root is needed, which signing never is.
- [sw_vers](../05-system/sw_vers.md) for the version to quote when output
  differs from this page.
- [manual checks](../manual-checks.md) for the checks that need a real identity.
