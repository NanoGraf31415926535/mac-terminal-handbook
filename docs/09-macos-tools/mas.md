# mas

Install and update Mac App Store applications from the command line.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
mas list
mas search text
mas install 123456789
mas outdated
mas upgrade
mas upgrade 123456789
```

`mas` is a separate tool. It is not part of macOS and it is not Apple's
program, so nothing on this page works until it is installed. It talks to the
same App Store service that the App Store application uses, with your signed in
account.

## Common flags and options

| Subcommand or flag | What it does |
| --- | --- |
| `list` | Print the installed App Store apps with their numeric IDs. |
| `search text` | Search the App Store catalogue for a name. |
| `install id` | Install the app with that ID. |
| `outdated` | List installed apps that have an available update. |
| `upgrade` | Install every available update. |
| `upgrade id` | Install the update for one app. |
| `--version` | Print the version of `mas` itself. |
| `--help` | List the subcommands of the installed version. |

The subcommands differ a little between `mas` versions. `mas --help` prints the
ones your version has, and that is the list to trust.

## Examples

### 1. Install mas

```sh
brew install mas
mas --version
```

`mas` comes from Homebrew, which is covered on the [brew](../08-packages/brew.md)
page. Without Homebrew you can install it from its own releases page, which
this handbook does not cover. The version check confirms the program is on your
`PATH`.

### 2. What is installed from the App Store

```sh
mas list
```

Each line is the numeric ID and the app name, for example
`497799835 Xcode`. Apps installed from a disk image or from Homebrew casks are
not in this list, because the App Store does not know about them.

### 3. Find an app

```sh
mas search xcode
```

The output is the ID and the name. The same ID is the number at the end of the
App Store web address for the app, after `id`. Search with more than one word
by quoting the text: `mas search "xcode command line"`.

### 4. Install an app by ID

```sh
mas install 497799835
```

This asks the App Store service to install the app for the signed in account.
Unverified: the install needs a signed in App Store account, a network, and an
app that is free or already owned by that account.

### 5. List and install updates

```sh
mas outdated
mas upgrade
```

`outdated` lists what has an update and `upgrade` installs all of it. This is
the command line version of the Updates tab in the App Store application.
Unverified: needs a signed in account and changes installed applications.

### 6. Update one app only

```sh
mas outdated
mas upgrade 497799835
```

Use the ID from the `outdated` list. One app is less disruptive than all of
them, and it is the safe first try on a machine that someone is using.
Unverified: needs a signed in account.

## Variations

### macOS (BSD) versus GNU/Linux

There is no App Store on Linux, so there is no direct counterpart. The nearest
idea is a graphical application store or a package manager that installs
desktop applications.

| Task | macOS | Linux |
| --- | --- | --- |
| Install a desktop app | `mas install id` | the distribution package manager, Flatpak or Snap |
| List installed apps | `mas list` | `flatpak list`, `snap list`, the package manager |
| Update all apps | `mas upgrade` | `flatpak update`, `snap refresh` |
| Search the catalogue | `mas search text` | `flatpak search text` |

The macOS list only holds App Store applications. A browser installed from a
disk image, or a Homebrew cask, is not updated by `mas`.

### zsh versus bash

`mas` is a program, so both shells call it the same way.

- Quote a search with more than one word. Without quotes, zsh passes one
  argument with a space in it and bash passes several; `mas search` reads the
  first one and ignores the rest in both cases.
- IDs are numbers, so no quoting is needed. Do not build an ID from a variable
  without quotes in bash, where an empty variable would leave `mas install`
  with no argument.
- `mas list | grep Xcode` works in both shells, and is the quick way to find an
  ID you already own.

## Common mistakes and safety

- **Expecting `mas` to update every app.** It only sees App Store installs.
  Use [brew](../08-packages/brew.md) for casks and the app's own updater for
  anything from a website.
- **Not being signed in.** `mas install` and `mas upgrade` fail when the App
  Store has no account. Sign in from the App Store application, not from
  `mas`. Older guides mention `mas signin` and `mas account`, and recent
  versions do not have them. Unverified: the exact version that removed them.
- **Installing an app the account does not own.** A paid app needs the purchase
  first, and `mas` cannot buy. It also cannot install an app that is not on the
  App Store.
- **Guessing an ID.** A wrong number installs a different app. Take the ID from
  `mas search`, from `mas list`, or from the App Store address.
- **`sudo mas`.** Do not. It runs the App Store work as the wrong user and the
  account does not match, so it fails or installs nothing useful.
- **Running `mas upgrade` while someone works.** Applications quit and update.
  Ask first on a shared Mac. Unverified: whether a running app is closed
  without warning.
- **A failure after a macOS update.** `mas` uses an interface that Apple can
  change. If it stops working after an update, update the tool first with
  `brew upgrade mas`, then try again.
- **Unverified entries.** Every install and upgrade on this page is unverified
  here, because it needs a signed in App Store account and changes the
  applications on the Mac. The checks are listed in
  [manual checks](../manual-checks.md).

## Related commands

- [brew](../08-packages/brew.md) to install `mas`, and for the tools and casks
  that the App Store does not carry.
- [softwareupdate](softwareupdate.md) for macOS updates, which `mas` does not
  install.
- [defaults](defaults.md) for the preferences that an installed app writes.
- [sw_vers](../05-system/sw_vers.md) to record the macOS version when an
  install behaves differently from this page.
- [manual checks](../manual-checks.md) for the checks that need a signed in
  account.
- [Alphabetical index](../index.md) for the rest of the handbook.
