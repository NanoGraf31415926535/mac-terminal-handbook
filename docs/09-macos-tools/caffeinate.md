# caffeinate

Stop the Mac, or one process, from going to sleep for a while.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
caffeinate [-d] [-i] [-m] [-s] [-u] [-t seconds] [-w pid]
caffeinate [options] command [arguments...]
```

`caffeinate` creates a power assertion, which is a request to the system not to
sleep for a stated reason, and drops it when the command exits or when the
timeout ends. Without options it holds an assertion until you stop it with
`Ctrl+C`. It changes nothing permanently: the settings come from
[pmset](pmset.md), and this command only asks for an exception for a while.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-d` | Stop the display from sleeping. |
| `-i` | Stop the system from sleeping when it is idle. |
| `-m` | Stop the disk from sleeping when it is idle. |
| `-s` | Stop the system from sleeping. Has an effect only on AC power. |
| `-u` | Declare that the user is active, and turn the display on if it is off. |
| `-t seconds` | Hold the assertion for this many seconds. |
| `-w pid` | Hold the assertion until the process with this PID exits. |

The flags can be combined: `caffeinate -d -i -t 600` stops the display and the
system from sleeping for ten minutes. When a command follows the options, the
assertion lasts as long as that command, and `-t` is ignored.

## Examples

### 1. Keep the Mac awake for ten minutes

```sh
caffeinate -d -t 600
```

The command prints nothing and returns after 600 seconds. `-d` keeps the display
on, which also keeps the rest of the machine busy enough not to sleep. Press
`Ctrl+C` to end it early. This is the form to use before a long download or a
video call, because it ends by itself. Unverified: it changes the power
behaviour of a real Mac, which a build machine does not have.

### 2. Keep the Mac awake while one command runs

```sh
caffeinate -i make
```

The assertion is held only while `make` runs, then released. This is the safer
form: nothing is left running after the job, and you cannot forget to stop it.
Use `-i` for a build or a long copy, and add `-m` when the work writes to an
external disk that would otherwise spin down. Unverified: it needs a real Mac
and a real command to hold the assertion.

### 3. Wait for a process that is already running

```sh
pgrep -x backupd
caffeinate -i -w 4321
```

Use [pgrep](../05-system/pgrep.md) to find the PID, then `-w` to hold the
assertion until that process exits. The number in the example is a PID, not a
window id or a job number, and it changes every time the process starts. A
wrong PID either fails or waits for the wrong process. Unverified: it needs a
real Mac and a process that ends on its own.

### 4. Turn the display on and keep it on briefly

```sh
caffeinate -u -t 60
```

`-u` declares that the user is active, which turns a sleeping display back on
and keeps it on for the timeout. Without `-t` the assertion lasts only five
seconds, which surprises people who expect it to last. Unverified: it needs a
real display and a logged in session.

### 5. See what is keeping the Mac awake

```sh
pmset -g assertions
```

This lists the assertions by process, including ones from `caffeinate`, from a
video player and from the system. It is the command to run when a Mac will not
sleep and you want to know why. The output names the process and the type of
assertion, which is more useful than guessing. Unverified: the list comes from
the power management system of a real Mac.

## Variations

### macOS (BSD) versus GNU/Linux

`caffeinate` is macOS only. Linux uses the inhibitor system from systemd, which
has a different model and different names:

| Task | macOS | Linux with systemd |
| --- | --- | --- |
| Stop idle sleep for ten minutes | `caffeinate -i -t 600` | `systemd-inhibit --what=idle sleep 600` |
| Keep awake while a command runs | `caffeinate -i make` | `systemd-inhibit --what=idle make` |
| Stop the display from sleeping | `caffeinate -d -t 600` | not covered by the same flag; the desktop settings decide |
| See what holds a lock | `pmset -g assertions` | `systemd-inhibit --list` |

The Linux command needs systemd and does not exist on every distribution. Do
not expect a `caffeinate` binary on Linux, and do not expect `pmset` flags to
work there.

### zsh versus bash

`caffeinate` is an external program, so both shells run it the same way. Points
that matter:

- `caffeinate -i make` passes the rest of the line to `caffeinate`, which runs
  it. Shell aliases and functions for `make` are not used in that case, because
  no shell parses the command. Put the full command in a script if you need an
  alias.
- In zsh, an unquoted `$` or `*` in the command part is expanded by the shell
  before `caffeinate` sees it, as it would be without `caffeinate`. Quote what
  you want passed through.
- `caffeinate -t 600 &` works in both shells. Check it with `jobs` before you
  close the window, because closing the terminal can end the process and drop
  the assertion.

## Common mistakes and safety

- **Running it with no timeout.** A bare `caffeinate` holds the assertion until
  it is stopped. A forgotten one keeps the display and the machine awake, which
  drains the battery and can leave a laptop hot in a bag. Always give `-t` or a
  command.
- **Expecting `-s` to work on battery.** It is valid only on AC power. On
  battery the system can still sleep, and the flag does nothing to change that.
  Use `-i` for idle sleep, and accept that a low battery still sleeps the Mac.
- **Closing the lid.** A laptop on battery sleeps when the lid closes, even
  with an assertion held. Do not use `caffeinate` to keep a machine running in a
  closed bag.
- **Thinking it is a permanent setting.** It lasts as long as the process or
  the timeout. For a lasting change, use [pmset](pmset.md), and read
  [pmset](pmset.md) before you write anything, because a wrong value can stop
  the Mac sleeping properly.
- **Adding `sudo`.** It runs as your user and does not need root. A root owned
  assertion is also harder to see and to stop. Run it as yourself.
- **Using `-t` with a command.** The timeout is ignored when a utility follows.
  If you need a limit, use `-t` alone, or wrap the work in a command that ends
  by itself.
- **Leaving it in a script.** A script that starts `caffeinate -d` with no limit
  keeps the display on after the script ends, and the next person cannot tell
  why. Start it with a limit, or stop it in a trap.
- **Expecting it to keep a sleeping Mac awake.** It prevents sleep. It does not
  wake a Mac that is already asleep, and it cannot override a low battery or a
  thermal shutdown.

## Related commands

- [pmset](pmset.md) for the lasting power settings, and for
  `pmset -g assertions`.
- [pgrep](../05-system/pgrep.md) to find a PID for `-w`.
- [ps](../05-system/ps.md) to check that the process you are waiting for is
  still running.
- [softwareupdate](softwareupdate.md), because an update can ask the Mac to
  stay awake and restart.
- [index](../index.md) for the rest of the macOS tools.
- [manual checks](../manual-checks.md) for the power and display checks.
