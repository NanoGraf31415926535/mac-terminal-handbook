# 08. Packages

Installing and managing software: the Homebrew package manager, the Xcode
command line tools, Python packages and virtual environments, and npm.

| Page | What it covers |
| --- | --- |
| [brew](brew.md) | Install, upgrade and remove command line tools and applications. |
| [xcode-select](xcode-select.md) | Choose the developer directory and install the command line tools. |
| [pip3](pip3.md) | Install Python packages, and where they may safely go. |
| [npm](npm.md) | Project dependencies, global tools and lock files. |
| [python3 -m venv](python3-venv.md) | An isolated Python per project. |

## Where to start

The order that works on a new Mac:

1. [xcode-select](xcode-select.md) `--install` adds the command line tools,
   which include `git`, `make`, `python3` and the compilers. Some other
   installers need them before they can build anything.
2. [brew](brew.md) adds the package manager and the tools Apple does not ship,
   such as `jq`, `tree` or a newer Python.
3. [python3 -m venv](python3-venv.md) and [npm](npm.md) `install` keep per
   project dependencies out of the system. Read [pip3](pip3.md) before the first
   `pip3 install`.

## What needs care

This category changes what is installed, so every command here writes to the
disk and most of them need a network. A few need more:

- `xcode-select --install` opens a graphical installer. It needs a desktop
  session and, for the full Xcode, a signed in Apple account and a licence.
- `brew` is not part of macOS. Nothing on this page works until Homebrew is
  installed, and the install itself downloads from the network.
- `pip3 install` and `npm install -g` write outside your project by default.
  The pages describe the per project and per user forms instead.
- `sudo` around any of these tools is the usual cause of a broken system later.
  Each page says why.

Installing software on a real Mac cannot be checked by a script on a build
machine, so the cases above are marked unverified on the page and listed in
[manual checks](../manual-checks.md).

## Going further

- [Packages cheatsheet](../cheatsheets/08-packages.md) for the one screen
  version.
- [Manual checks](../manual-checks.md) for the installer and network checks.
- Previous category: [Disk](../07-disk/README.md).
- Next category: [macOS tools](../09-macos-tools/README.md).
- Back to the [handbook index](../../README.md).
