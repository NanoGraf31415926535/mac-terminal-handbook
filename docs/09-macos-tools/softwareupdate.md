# softwareupdate

List the macOS updates that are available, and install them.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
softwareupdate --list
softwareupdate --install --all
softwareupdate --install --recommended
softwareupdate --install --all --restart
softwareupdate --install "Command Line Tools for Xcode-14.2"
```

`softwareupdate` talks to Apple's update server. It handles system updates and
the updates that come with them. It does not update App Store applications or
Homebrew packages.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `--list` | Ask the server what is available and print the list. |
| `--install` | Install the updates named after the flag. |
| `--all` | With `--install`, install everything in the list. |
| `--recommended` | With `--install`, install only the recommended updates. |
| `--restart` | Restart or shut down afterwards if an update needs it. |

The name you pass to `--install` is the label that `--list` prints, not a
package name. Labels contain spaces, so quote them.

## Examples

### 1. See what is available

```sh
softwareupdate --list
```

The command prints a header, then `Finding available software`, and then one
block per update with `Label`, `Title`, `Version`, `Size` and
`Recommended: YES` or `NO`. It makes a network request, so it takes a few
seconds and sometimes longer. When everything is current it prints
`No new software available.`

### 2. Install everything

```sh
sudo softwareupdate --install --all
```

This is the form most people mean by "install the updates". It needs an
administrator account, and the usual form adds `sudo`. Some updates restart the
Mac at the end, and some only after you ask. Unverified: installing needs
administrator rights and changes the system, so it is not run in this
environment.

### 3. Install only the recommended updates

```sh
sudo softwareupdate --install --recommended
```

Recommended updates are the ones Apple marks as suitable for everyone. This
form skips optional items such as a beta or a separate command line tools
update. Run `--list` first and read the `Recommended` line for each item.
Unverified: needs an administrator account.

### 4. Install one named update

```sh
softwareupdate --list
sudo softwareupdate --install "Command Line Tools for Xcode-14.2"
```

Use the exact label from the list. The quotes matter because the label has
spaces. If the label does not match, the command reports that it found nothing
to install rather than guessing. Unverified: needs an administrator account.

### 5. Restart when the update asks for it

```sh
sudo softwareupdate --install --all --restart
```

Without `--restart`, an update that needs a restart waits for you to restart.
With it, the Mac restarts as part of the install. Save your work first and tell
anyone else who is using the machine. Unverified: restarts the Mac.

## Variations

### macOS (BSD) versus GNU/Linux

`softwareupdate` is macOS only. Linux distributions use the package manager of
the distribution, and the tools are not interchangeable.

| Task | macOS | Linux |
| --- | --- | --- |
| List updates | `softwareupdate --list` | `apt list --upgradable`, `dnf check-update` |
| Install all updates | `sudo softwareupdate --install --all` | `sudo apt upgrade`, `sudo dnf upgrade` |
| Restart afterwards | `--restart` | the update tool, or a manual restart |
| Install one named update | install by label | install by package name |

A label is not a package name. There is no `softwareupdate` equivalent of
`apt install` for an arbitrary program, and no way to remove an update with it.

### zsh versus bash

`softwareupdate` is a program, so both shells run it the same way. Two points
matter when you write it in a script:

- Quote the label. In bash an unquoted variable is split on spaces; in zsh it
  is not. `label="Command Line Tools for Xcode-14.2"` followed by
  `softwareupdate --install $label` is one argument in zsh and five in bash.
  `"$label"` is correct in both.
- The list is plain text, so `softwareupdate --list | grep Label` works in both
  shells. Add `2>&1` if you want the progress lines in the same stream.

## Common mistakes and safety

- **Interrupting an install.** Do not close the lid, force a restart or cut the
  power while an update installs. A half installed update can leave the system
  in a state that needs a recovery boot. Let the command finish.
- **Installing without reading the list.** `--all` can include a large update
  and a restart. Run `--list` first, note the sizes, and decide.
- **Expecting App Store and Homebrew updates.** `softwareupdate` does not touch
  them. App Store applications update in the App Store app, and Homebrew tools
  update with [brew](../08-packages/brew.md) `upgrade`.
- **Forgetting the administrator step.** Without `sudo`, an install stops with
  a message about root or about permission. That message is normal, not a
  broken update.
- **`--restart` on a remote or shared Mac.** The restart ends your session and
  anyone else's. Use it when you are at the machine, or when you have said so.
- **Assuming a major upgrade appears in the list.** `--list` lists updates for
  the macOS version you have installed. A new major release is normally
  installed from System Settings or the App Store. Unverified: whether a major
  upgrade appears in `--list` on macOS 14.
- **Running it twice at once.** Two installers competing for the same packages
  can fail in confusing ways. Let the first one finish.

## Related commands

- [sw_vers](../05-system/sw_vers.md) to record the version before and after an
  update.
- [mas](mas.md) for App Store updates, which this command does not install.
- [brew](../08-packages/brew.md) for Homebrew packages.
- [pmset](pmset.md) for the sleep settings that a restart resets nothing of,
  and for scheduled wake events.
- [manual checks](../manual-checks.md) for the install and restart checks.
- [Alphabetical index](../index.md) for the rest of the handbook.
