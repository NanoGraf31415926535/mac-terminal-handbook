# launchctl

Control the services that launchd starts and manages.

**Checked on:** macOS 14 with zsh. Commands that touch the system domain need `sudo` and are marked. Anything that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
launchctl list [label]
launchctl print domain-target
launchctl bootstrap domain-target path
launchctl bootout domain-target
launchctl kickstart [-k] service-target
launchctl enable service-target
launchctl disable service-target
```

A domain is a scope such as `system`, `gui/501` or `user/501`. A service target
adds the label, for example `gui/501/com.example.backup`. Use `id -u` to get
your own number instead of typing it.

The older `load` and `unload` subcommands still work, but Apple's manual calls
them legacy forms of `bootstrap` and `bootout`. New instructions use
`bootstrap` and `bootout`.

## Common flags and options

| Subcommand or flag | What it does |
| --- | --- |
| `list` | Print the loaded jobs with PID, last exit status and label. |
| `print target` | Print full details for a domain or a service. |
| `bootstrap domain path` | Load a job from a property list into a domain. |
| `bootout target` | Unload a domain or a service. |
| `kickstart -k target` | Restart the service, killing the running instance first. |
| `enable target` | Clear a persistent disabled state for a service. |
| `disable target` | Stop the service from loading until it is enabled again. |
| `setenv name value` | Set a variable for services started later in this domain. |
| `getenv name` | Print a variable from the domain environment. |
| `unsetenv name` | Remove a variable from the domain environment. |

Property lists live in `~/Library/LaunchAgents` for your own agents, in
`/Library/LaunchAgents` and `/Library/LaunchDaemons` for jobs that belong to the
machine, and in `/System/Library` for Apple's own jobs. Leave the Apple ones
alone. Loading a job into the `system` domain, or into `/Library/LaunchDaemons`,
needs `sudo`.

## Examples

### 1. List what is loaded

```sh
launchctl list | head -n 20
```

The three columns are the PID, the last exit status and the label. A dash in the
PID column means the job is loaded but not running. A negative status is the
negative of the signal that stopped it, so `-15` means `SIGTERM`.

### 2. Inspect your own domain

```sh
launchctl print gui/$(id -u) | head -n 40
```

`print` shows more than `list`: the domain's services, their paths and their
state. `gui/$(id -u)` is the graphical session for the current user. Use
`launchctl print system` with `sudo` for the machine wide domain.

### 3. Load your own agent

```sh
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.example.backup.plist
launchctl print gui/$(id -u)/com.example.backup
```

The first command loads the job. The second shows its state and confirms the
label. If the file is malformed, `bootstrap` prints an error with the path, and
the job does not load. The `RunAtLoad` key in the property list decides whether
it starts immediately.

### 4. Restart a job after changing its program

```sh
launchctl kickstart -k gui/$(id -u)/com.example.backup
```

`-k` kills the running instance and starts it again. Without `-k`, the command
starts the job only if it is not already running. This is the usual way to pick
up a new script or a changed property list without logging out.

### 5. Stop and remove a job

```sh
launchctl bootout gui/$(id -u)/com.example.backup
```

This unloads the service from your session. The property list stays on disk, so
the next login or a fresh `bootstrap` can load it again. To stop it coming back
after a reboot, `disable` it first, then `bootout`.

### 6. Turn a service off across reboots

```sh
launchctl disable gui/$(id -u)/com.example.backup
```

The disabled state is stored by launchd and survives a reboot. It is not the
same as removing the file. Reverse it with `enable`. Changing a system service
needs `sudo`.

## Variations

### macOS versus GNU/Linux

There is no direct GNU counterpart. The nearest tool on Linux is `systemctl`,
which manages systemd units. The ideas map roughly:

| Task | macOS | Linux with systemd |
| --- | --- | --- |
| List services | `launchctl list` | `systemctl list-units` |
| Start now | `launchctl kickstart target` | `systemctl start unit` |
| Stop and unload | `launchctl bootout target` | `systemctl stop unit` |
| Turn off at boot | `launchctl disable target` | `systemctl disable unit` |
| Read the definition | a property list in `~/Library` | a unit file in `/etc/systemd` |

The files, the domains and the commands are all different, so a Linux service
receipt does not carry over.

### zsh versus bash

`launchctl` is a program, so the shells run it the same way. The shell part is
`$(id -u)`, which works in both. In zsh, an unquoted path containing spaces
still needs quotes, and an unmatched glob such as
`launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/*.plist` stops with an
error if no file matches. Name the file explicitly in scripts.

## Common mistakes and safety

- Editing a property list in `/System/Library` is undone by the next system
  update and can break a service. Copy the idea into your own agent instead.
- `bootstrap` and `bootout` want a domain and a path, while `kickstart` and
  `print` want a service target. Mixing the forms gives a usage error that does
  not always explain which argument was wrong.
- `disable` persists across reboots. If a service will not load later, check
  `launchctl print-disabled` before you look for a broken file.
- `launchctl setenv` affects only services started after the command, and it is
  lost at logout. It is not a way to change your shell's environment. Use your
  shell's startup file for that.
- A job that exits immediately is usually a permissions problem or a wrong path
  in `ProgramArguments`. The exit status in `launchctl list` and the log in
  Console are more useful than repeated restarts.
- Do not `bootout` a system service to solve a problem you do not understand.
  Stopping networking or the window server can end your session.
- `sudo launchctl` acts on the whole machine. Read the label twice before you
  press Return.

## Related commands

- [ps](ps.md) and [top](top.md) to see the processes a service started.
- [kill](kill.md) and [killall](killall.md) for one process at a time.
- [sw_vers](sw_vers.md) to record the macOS version when reporting a problem.
- [launchd.plist](https://keith.github.io/xcode-man-pages/launchd.plist.5.html)
  is the reference for the property list keys (external link).
- [index of manual pages](../index.md) for the rest of the system commands.
