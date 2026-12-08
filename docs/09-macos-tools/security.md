# security

Look up keychain items and certificates from the shell, without printing any secret.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Read this first

Never use `security` to print a password. The tool can do it, and this page
does not show how. A password printed to a terminal stays in the scrollback,
lands in shell history when it was an argument, and ends up in any log or
screenshot that captures the window. It can also be read by another process
that watches the terminal.

This page covers the two safe jobs: which keychains are in the search list, and
what certificates and identities are installed. A lookup prints attributes such
as an account name, a service name or a certificate name. It does not print the
secret, and the output is still private, because it shows which accounts and
servers you use.

## Syntax

```sh
security list-keychains [-d user | system | common]
security default-keychain
security show-keychain-info
security find-generic-password -s service
security find-internet-password -s host
security find-certificate -c common-name
security find-identity -v -p codesigning
```

The subcommand comes first, then its options. `security` with no arguments, or
`security help`, prints the list of subcommands. `security help find-certificate`
prints the options for one subcommand.

## Common flags and options

| Flag or subcommand | What it does |
| --- | --- |
| `list-keychains` | Print the keychain search list, one quoted path per line. |
| `-d user` | Choose the preference domain: `user`, `system` or `common`. |
| `default-keychain` | Print the keychain that new items go to by default. |
| `show-keychain-info` | Print the lock and timeout settings of a keychain. It does not print items. |
| `find-generic-password -s service` | Print the attributes of a password item that matches the service name. |
| `-a account` | Narrow a lookup to an account name. |
| `find-internet-password -s host` | Print the attributes of an internet password item for a server. |
| `find-certificate -c name` | Print certificate details whose common name contains this string. |
| `-a` | With `find-certificate`, print every match instead of the first one. |
| `-p` | With `find-certificate`, print the certificate in PEM form. |
| `-Z` | With `find-certificate`, print the SHA-256 and SHA-1 hashes. |
| `find-identity -v -p codesigning` | List the identities that are valid for code signing. |

Every `find` subcommand exits non zero when nothing matches. That is a normal
answer, not a broken keychain.

## Examples

### 1. The keychain search list

```sh
security list-keychains
```

The output is a list of quoted paths, usually
`"/Users/you/Library/Keychains/login.keychain-db"` and the System keychain. The
search list is the order macOS tries when an application asks for an item. This
command reads the list only.

### 2. The user and system lists

```sh
security list-keychains -d user
security list-keychains -d system
```

`-d user` reads your own preference domain and `-d system` reads the machine
wide one. Unverified: reading the system list can need administrator rights on
a managed Mac, so the second command is listed in
[manual checks](../manual-checks.md).

### 3. Which keychain is the default

```sh
security default-keychain
security show-keychain-info
```

The first line prints the default keychain, and the second prints its lock
settings and timeout. `show-keychain-info` reads settings only. It does not
list the items in the keychain, and it does not print a password.

### 4. Attributes of a generic password item

```sh
security find-generic-password -s com.example.app
```

This prints the item's keychain, class and attributes, such as the account and
the service name. It does not print the password, because `-g` and `-w` are not
used. If the item does not exist, the command prints `could not be found` and
exits non zero. Unverified: a locked keychain can open an unlock prompt, so the
command is listed in [manual checks](../manual-checks.md).

### 5. Attributes of an internet password item

```sh
security find-internet-password -s example.com
```

The output shows the server, the account, the protocol and the keychain. Use
`-a account` as well when the server has more than one item. As above, the
password stays hidden because the lookup does not ask for it.

### 6. Certificate lookup

```sh
security find-certificate -c "Apple Development"
```

This prints the certificate attributes and the keychain that holds it. `-c`
matches part of the common name, and only the first match is printed. Add `-a`
to print every match, `-Z` to add the fingerprint, or `-p` to get the
certificate itself in PEM form. Unverified: reading a certificate from a
locked keychain can open a prompt, so the check is in
[manual checks](../manual-checks.md).

### 7. Code signing identities

```sh
security find-identity -v -p codesigning
```

This prints one line per valid identity, with the SHA-1 hash and the common
name, then a count. It is the quick way to see whether a signing identity is
installed before a build fails. Unverified: it reads the keychain, so a locked
keychain can open a prompt. The check is in
[manual checks](../manual-checks.md).

## Variations

### macOS (BSD) versus GNU/Linux

`security` is macOS only. The Linux desktops use other stores with other
commands:

| Task | macOS | Linux |
| --- | --- | --- |
| Keychain or secret store | `security` | `secret-tool` with the Secret Service, or a desktop keyring tool |
| Certificate store | the keychain, read with `security find-certificate` | files under `/etc/ssl/certs`, read with `openssl` or `certutil` |
| Code signing identities | `security find-identity -p codesigning` | none built in, each signing tool has its own store |

The names, the options and the output are all different. A Linux command that
looks similar does not read a macOS keychain.

### zsh versus bash

`security` is a program, so the shells run it the same way. Points that matter:

- Quote the service name. An unquoted `com.example.*` is a glob in both shells,
  and zsh stops with `no matches found` when nothing matches.
- In zsh, `!` starts history expansion in an interactive session. A password or
  an account name with `!` in it belongs in single quotes, or better, not on the
  command line at all.
- `security` output uses `=` between a name and a value, and a value can contain
  `=` too. Do not parse it with `cut -d= -f2`. Read the line you need, or use a
  tool that speaks the keychain API.

## Common mistakes and safety

- **Never print a password.** Do not add `-w` or `-g` to a lookup, and do not
  look for another way to make `security` show a secret. If you need a password
  in a program, let the program ask the keychain for it, or use an item that the
  program already owns.
- **Do not paste keychain output into a chat, an issue or a commit.** Even
  without a secret, the output names your accounts, servers and certificates.
  That is private information about you and your work.
- **A password in an argument is exposed.** It appears in the process list and
  in shell history. This is one more reason not to use the password options at
  all.
- **`sudo security` is not a fix.** It reads the system domain instead of your
  own, and root can create files that your user cannot read later. Run the
  lookup as yourself.
- **A prompt is not a failure.** A locked keychain asks for the keychain
  password. If you cancel, the command exits non zero. Nothing is damaged, and
  nothing needs to be repaired.
- **A missing item is normal.** Applications create their keychain items when
  they first save a password. A fresh account has almost nothing in the
  keychain, and that is the expected state.
- **`security` is not a safety check for an app.** It reads certificates and
  identities. To ask whether Gatekeeper will run an app, use
  [spctl](spctl.md).
- **Unverified: every lookup that can unlock a keychain.** Those commands are
  listed in [manual checks](../manual-checks.md), because the prompt needs a
  person.

## Related commands

- [spctl](spctl.md) for the Gatekeeper assessment of an app.
- [defaults](defaults.md) to read preferences, which are not secrets but are
  often confused with the keychain.
- [ssh](../06-networking/ssh.md) for keys, which are files in `~/.ssh` and not
  keychain items.
- [osascript](osascript.md) to ask an application to do a keychain job itself.
- [manual checks](../manual-checks.md) for the prompts that need a person.
