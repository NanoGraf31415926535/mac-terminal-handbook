# brew

Install, upgrade and remove command line tools and applications with Homebrew.

**Checked on:** macOS 14 with zsh, against the Homebrew documentation. Homebrew
is not part of macOS and is not installed on the build machine, so every command
on this page is unverified and listed in
[manual checks](../manual-checks.md). Run `brew --version` first and compare the
output with the examples here.

## Syntax

```sh
brew install formula
brew install --cask application
brew uninstall formula
brew list
```

A formula is a recipe for software built from source or poured from a bottle
(a prebuilt binary). A cask is a recipe for a macOS application that Homebrew
downloads and installs into `/Applications`.

## Common commands and options

| Command | What it does |
| --- | --- |
| `brew --version` | The Homebrew version and the last update date. |
| `brew --prefix` | The install prefix: `/opt/homebrew` on Apple silicon, `/usr/local` on Intel. |
| `brew install name` | Install a formula. |
| `brew install --cask name` | Install an application. |
| `brew uninstall name` | Remove a formula, keeping its dependencies. |
| `brew list` | The formulas you installed. |
| `brew list --cask` | The applications you installed with a cask. |
| `brew search text` | Formulas whose name or description matches. |
| `brew info name` | Version, dependencies, install size and caveats. |
| `brew update` | Update Homebrew itself, and its formula list. |
| `brew upgrade` | Upgrade the installed formulas that have a newer version. |
| `brew outdated` | What `brew upgrade` would change. |
| `brew doctor` | Check the setup for common problems. |
| `brew cleanup` | Remove old versions and download caches. |
| `brew services list` | Background services that formulas can register. |
| `brew deps --tree name` | The dependency tree of a formula. |

## Examples

### 1. Check what you have

```sh
brew --version
brew --prefix
```

The prefix is the detail that matters later. On Apple silicon it is
`/opt/homebrew`, and on an Intel Mac it is `/usr/local`. A path in a tutorial
that starts with one of those is usually the other person's machine, not a
fixed location. Unverified: needs Homebrew.

### 2. Install a command line tool

```sh
brew install jq
brew info jq
jq --version
```

`install` also installs the dependencies that the formula names. `info` prints
the version, the dependencies and any caveats, which sometimes say that a step
is still needed. Unverified: needs Homebrew and a network.

### 3. See what changed before an upgrade

```sh
brew update
brew outdated
brew upgrade
```

`update` refreshes Homebrew and its list of formulas; it does not upgrade the
software you installed. `outdated` shows what an upgrade would do, and it is
worth reading before `upgrade`, because a major version jump can change
behaviour in a script. Add `--dry-run` to `upgrade` to see the list without
changing anything. Unverified: needs Homebrew and a network.

### 4. Remove something

```sh
brew uninstall jq
brew cleanup
```

`uninstall` removes the formula and leaves the dependencies that other formulas
also use. `cleanup` then removes old versions and the download cache, which is
where several gigabytes usually sit on a Mac that has been used for a while.
Check the list `cleanup` prints before you agree to it. Unverified: needs
Homebrew.

### 5. Install an application

```sh
brew install --cask firefox
```

The cask installs the `.app` into `/Applications`, and some casks need `sudo`
for the first run or a permission prompt for the install folder. Homebrew asks
before it uses `sudo`. Unverified: needs Homebrew and a network.

### 6. Keep the GNU versions apart from the BSD ones

```sh
brew install coreutils
ls --version
gls --version
```

macOS ships BSD `ls`, `sed` and `grep`. `coreutils` installs the GNU versions
with a `g` prefix, so `gls` is GNU `ls` and `ls` is still the BSD one. That
prefix is deliberate: it lets you keep both. Do not put the GNU names in front
of the BSD ones in `PATH` on a Mac without knowing which scripts expect which.
Unverified: needs Homebrew.

### 7. See the services a formula can run

```sh
brew services list
brew services start postgresql
```

`services` manages background jobs through `launchd`. `start` runs the service
now and at login. This is convenient and it is a change to the machine that
survives a reboot, so read `brew services list` before you start something.
Unverified: needs Homebrew and a formula that provides a service.

## Variations

### macOS (BSD) versus GNU/Linux

Homebrew runs on Linux too, and the commands are the same. The difference that
matters on a Mac is that Homebrew does not replace the tools Apple ships:

| Task | macOS with Homebrew | Notes |
| --- | --- | --- |
| GNU tools | `brew install coreutils`, then `gls`, `gsed`, `gcat` | The `g` prefix keeps the BSD tools working. |
| GNU names on `PATH` | Add `$(brew --prefix)/opt/coreutils/libexec/gnubin` | Then `ls` is GNU `ls` in that shell only. |
| GNU sed | `brew install gnu-sed`, then `gsed` | `brew install sed` is not the formula name. |
| Default prefix | `/opt/homebrew` on Apple silicon, `/usr/local` on Intel | Linux uses `/home/linuxbrew/.linuxbrew`. |
| System package manager | none, Homebrew is the usual choice | Linux distributions have `apt`, `dnf` or `pacman`. |

Apple's tools live in `/usr/bin` and `/bin` and are protected by System
Integrity Protection. Homebrew never writes there, and a `sudo brew` command
will not change that; Homebrew refuses to run as root.

### zsh versus bash

The Homebrew installer adds its `bin` directory to `PATH` in a startup file. It
picks the file for the shell it finds:

- zsh reads `~/.zprofile` for login shells, so the line is written there.
- bash reads `~/.bash_profile` or `~/.profile`.

If you switch shell later, the `PATH` line stays in the old file and `brew`
stops being found in a new terminal. `brew --prefix` still works by full path,
and `brew shellenv` prints the lines to add to the new file.

## Common mistakes and safety

- **`sudo brew`.** Homebrew refuses to run as root, and forcing it around that
  leaves root owned files in the prefix. Fix permissions with
  `sudo chown -R "$(whoami)" "$(brew --prefix)"` only if you already broke them.
  Read [chown](../02-files/chown.md) first.
- **Two Homebrew installations.** A Mac that was migrated from Intel can have
  `/usr/local` and `/opt/homebrew` at the same time. `which -a brew` shows both,
  and packages installed under one are invisible to the other.
- **`brew upgrade` without looking.** It upgrades everything at once, and a
  major version change in a language runtime can break a project that pinned an
  older one. Run `brew outdated` first.
- **`brew cleanup` after a downgrade.** Cleanup removes old versions, so a
  formula you deliberately kept back is gone. Check the list it prints.
- **Confusing `install` and `--cask`.** `brew install firefox` and
  `brew install --cask firefox` are different packages, and the first one may
  not exist at all.
- **A container or a CI runner.** Homebrew is not in the standard macOS runner
  image in a form you can rely on, and installing it takes minutes. Scripts that
  depend on it should check for it first.
- **GNU tools in a script.** A script that runs `sed -i` works with BSD `sed`
  only in the `sed -i ''` form. Adding GNU `sed` to `PATH` changes which form
  works, and the same script then fails on the other Mac. Keep the two apart.
- **`brew doctor` warnings as errors.** A warning about an unlinked keg is
  common and often harmless. Read what it says before you run a fix command.
- **Deleting the prefix by hand.** `rm -rf /opt/homebrew` removes the package
  manager and every tool under it. The supported way is the uninstall script
  that the Homebrew documentation publishes, and it is still a large delete.

## Related commands

- [xcode-select](xcode-select.md) for the compiler and `git` that Homebrew
  expects to find.
- [pip3](pip3.md) for the Python that Homebrew installs, and why it refuses a
  system wide install.
- [npm](npm.md) for Node from Homebrew and where global packages go.
- [which](../04-search/which.md) to see which copy of a tool runs.
- [df](../07-disk/df.md) before a large install, because a cask can be a
  gigabyte.
