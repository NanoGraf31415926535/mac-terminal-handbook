# xcode-select

Choose the developer directory, and install the Xcode command line tools.

**Checked on:** macOS 14 with zsh. `xcode-select -p` works on a Mac with the
command line tools. `--install`, `-s` and `-r` are unverified and listed in
[manual checks](../manual-checks.md), because they open an installer or need
`sudo`.

## Syntax

```sh
xcode-select -p
xcode-select --install
sudo xcode-select -s /Applications/Xcode.app
sudo xcode-select --reset
```

Many tools ask `xcode-select -p` where the developer directory is, and then use
the compilers and headers inside it. That is why a wrong answer breaks `git`,
`clang`, `make` and every package that builds from source.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-p` | Print the active developer directory. |
| `--install` | Start the installer for the command line tools. |
| `-s path` | Set the developer directory to this path. Needs `sudo`. |
| `-r` | Reset to the default, which is the command line tools or Xcode. Needs `sudo`. |
| `--version` | Print the version of `xcode-select` itself. |

## Examples

### 1. Where does the toolchain live

```sh
xcode-select -p
```

Two answers are normal:

- `/Library/Developer/CommandLineTools` when only the command line tools are
  installed.
- `/Applications/Xcode.app/Contents/Developer` when the full Xcode is
  installed and selected.

An error saying that the developer directory cannot be found means the path is
stale, which usually happens after Xcode was deleted or moved.

### 2. Install the command line tools

```sh
xcode-select --install
```

This opens a macOS dialog and asks you to agree to the licence before it
downloads the tools. It needs a desktop session, a network and time. If the
tools are already installed, it says so and opens nothing. Unverified: the
dialog cannot be driven from a script.

### 3. Check that the tools work

```sh
xcode-select -p
git --version
clang --version
make --version
```

All three tools come with the command line tools. `git --version` on a Mac with
no developer tools opens the same installer dialog, which is why a fresh Mac
asks about it the first time you run `git`.

### 4. Select the full Xcode

```sh
sudo xcode-select -s /Applications/Xcode.app
xcodebuild -version
```

Use the `.app` path, not the `Contents/Developer` path, in the command. The
`xcodebuild` line is the check: it prints the Xcode version when the selection
is right. Unverified: needs `sudo`, a licensed Xcode and an administrator
account.

### 5. Go back to the command line tools

```sh
sudo xcode-select --reset
xcode-select -p
```

`--reset` restores the default choice, which is the command line tools when
Xcode is not installed. It is the fix for a build that suddenly cannot find
`clang` after you moved Xcode to another folder. Unverified: needs `sudo`.

### 6. Accept the licence after an upgrade

```sh
sudo xcodebuild -license accept
```

A macOS or Xcode upgrade can leave the licence unaccepted, and then every build
fails with a message about the licence rather than about the code. This command
accepts it without opening the window. Unverified: needs `sudo` and a licensed
Xcode.

## Variations

### macOS (BSD) versus GNU/Linux

`xcode-select` is macOS only:

| Task | macOS | Linux |
| --- | --- | --- |
| Developer tools | `xcode-select --install` | `apt install build-essential` or the distribution equivalent |
| Where the toolchain is | `xcode-select -p` | fixed paths under `/usr` |
| Several toolchains | `xcode-select -s` | `update-alternatives`, or a version manager |
| Licence step | `sudo xcodebuild -license accept` | none |

The command line tools also provide `/usr/bin/python3`, `/usr/bin/git` and
`/usr/bin/make` on a Mac. Homebrew and `pip3` both depend on that.

### zsh versus bash

`xcode-select` is an external program, so the command is the same in both
shells. Points that matter:

- `sudo` keeps your `PATH` in both shells on macOS, but it drops other
  variables. Pass a full path to `-s`, not one built from a variable you set in
  your shell.
- A tab completion on `/Applications/Xcode.app` works in zsh and bash. Quote
  the path anyway, because an application name can contain spaces.

## Common mistakes and safety

- **`-s` with the wrong path.** This is the common way to break every build on
  the machine. Point it at the `.app`, then check with `xcode-select -p` and
  `xcodebuild -version` in the same session.
- **A stale path after deleting Xcode.** Tools then fail with
  `xcrun: error: active developer path does not exist`. Run
  `sudo xcode-select --reset`.
- **`--install` in a script.** It opens a GUI dialog and returns at once, so a
  script that runs it and then uses `clang` fails on the next line. Check with
  `xcode-select -p` in a loop, or install the tools before the script runs.
- **Running `--install` twice.** The second run reports that the tools are
  already installed. That is not an error and nothing is duplicated.
- **Assuming Xcode is needed.** Most command line work needs only the command
  line tools, which are much smaller. A full Xcode is for building apps for
  Apple platforms.
- **A licence prompt in CI.** A runner with a new Xcode fails builds until the
  licence is accepted, and the message does not always name the licence step.
  `sudo xcodebuild -license accept` is the fix on a runner you control, not on a
  machine you do not administer.
- **`sudo` on every command.** Only `-s` and `-r` need it. `-p` and `--install`
  do not, and a habit of adding `sudo` to everything is how root owned files
  appear in a home folder.
- **Deleting `/Library/Developer` by hand.** That removes the tools that other
  packages expect. Remove Xcode with its own uninstall steps, then
  `xcode-select --reset`.

## Related commands

- [brew](brew.md), which needs the compiler that this command installs.
- [pip3](pip3.md) for the Python that comes with the command line tools.
- [man](../04-search/man.md), because some manual pages only exist after the
  tools are installed.
- [git](../13-git/README.md) for the version control that the tools provide.
- [sw_vers](../05-system/sw_vers.md) to record the macOS version when you report
  a toolchain problem.
