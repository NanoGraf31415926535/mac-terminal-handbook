# pmset

Read the power and sleep settings of the Mac, and change them.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
pmset -g
pmset -g custom
pmset -g sched
sudo pmset -a sleep 10
sudo pmset -b displaysleep 5
sudo pmset schedule sleep "12/08/26 23:00:00"
sudo pmset schedule cancelall
```

The reading forms need no special rights. The writing forms need `sudo`,
because they change how the whole machine behaves.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-g` | Print the current settings. |
| `-g custom` | Print the settings for battery and charger separately. |
| `-g live` | Print the settings in force right now. |
| `-g sched` | Print the scheduled sleep, wake and power on events. |
| `-g cap` | Print the sleep settings this Mac supports. |
| `-g batt` | Print the battery state when the Mac has one. |
| `-a` | Apply the change to all power sources. |
| `-b` | Apply the change to battery power only. |
| `-c` | Apply the change to the charger only. |
| `schedule` | Add a one time sleep, wake or power on event. |
| `schedule cancelall` | Remove all scheduled events. |
| `repeat` | Add a repeating event for chosen weekdays. |

The settings you can write are the names printed by `pmset -g`:

| Setting | What it controls |
| --- | --- |
| `sleep` | Minutes of inactivity before the whole system sleeps. `0` means never. |
| `displaysleep` | Minutes before the display sleeps. |
| `disksleep` | Minutes before disks sleep. |
| `womp` | Wake on network access, `1` on and `0` off. |
| `powernap` | Power Nap, `1` on and `0` off. |
| `standby` | Deep standby after a period of sleep, `1` on and `0` off. |

## Examples

### 1. Read the current settings before you change anything

```sh
pmset -g
```

The output starts with `System-wide power settings:` and `Currently in use:`,
then one line per setting with its current value. Copy it into a file before
you change one, so you can put the old value back:

```sh
pmset -g > ~/pmset-settings-before.txt
```

A wrong value can stop the Mac sleeping properly, or keep a laptop awake until
the battery is flat, so always read first and write the old value down.

### 2. Compare battery and charger settings

```sh
pmset -g custom
```

A laptop has a `Battery Power:` block and an `AC Power:` block, and the two can
have different values. `-b` and `-c` write to one block each, and `-a` writes
to both. On a desktop Mac the two blocks are usually the same.

### 3. Change the display sleep time on battery

```sh
pmset -g custom
sudo pmset -b displaysleep 5
pmset -g custom
```

This sets the display to sleep after 5 minutes on battery, then reads the
settings back to confirm. The value is in minutes, not seconds. Unverified: the
setters need `sudo` and change power behaviour, so they are not run here.

### 4. Schedule a sleep and a wake

```sh
pmset -g sched
sudo pmset schedule sleep "12/08/26 23:00:00"
sudo pmset schedule wakeorpoweron "12/09/26 07:00:00"
pmset -g sched
```

The date is month, day, then the two digit year, then a 24 hour time, in quotes
because of the space. `pmset -g sched` prints the events so you can confirm the
time before it happens. Unverified: needs `sudo`.

### 5. Cancel the scheduled events

```sh
pmset -g sched
sudo pmset schedule cancelall
pmset -g sched
```

`cancelall` removes every scheduled sleep, wake and power on event, including
ones you added weeks ago and forgot about. Read the list first. Unverified:
needs `sudo`.

### 6. Change a setting for every power source

```sh
pmset -g
sudo pmset -a powernap 0
pmset -g
```

`-a` applies one change to battery and charger together. Use it when you mean
"on this Mac", and `-b` or `-c` when you mean one of them. Unverified: needs
`sudo`.

## Variations

### macOS (BSD) versus GNU/Linux

`pmset` is macOS only. Linux has no single command with the same scope, and the
files are different.

| Task | macOS | Linux |
| --- | --- | --- |
| Read sleep settings | `pmset -g` | desktop settings, `upower -d`, `/sys/power/state` |
| Change sleep settings | `sudo pmset -a sleep 10` | desktop settings, `systemd` configuration files |
| Prevent sleep for a while | [caffeinate](caffeinate.md) | `systemd-inhibit` |
| Schedule a wake | `sudo pmset schedule wakeorpoweron` | `rtcwake`, or firmware settings |
| Suspend now | none in `pmset` | `systemctl suspend` |

`pmset` reads and writes the macOS power management settings. It does not put
the Mac to sleep immediately; that is the Apple menu, or the power button.

### zsh versus bash

`pmset` is a program, so both shells run it the same way. The shell part is
quoting:

- The date and time in a `schedule` command contains a space, so quote it in
  both shells. `"12/08/26 23:00:00"` is one argument; without the quotes it is
  two.
- In zsh an unquoted variable is not split into words, and in bash it is.
  `when="12/08/26 23:00:00"` then `sudo pmset schedule sleep $when` works in
  zsh and fails in bash. Use `"$when"`.

## Common mistakes and safety

- **Writing before reading.** A wrong value can stop the Mac sleeping properly.
  Run `pmset -g` or `pmset -g custom`, write the old values down, change one
  setting, then read it back. Keep to one change at a time so you know what
  caused a problem.
- **`sleep 0` on a laptop.** This means never sleep. The Mac stays awake until
  the battery is empty, and it can get hot in a bag. Do not use it as a way to
  keep a long job running; use [caffeinate](caffeinate.md) with `-t` for a set
  time instead.
- **Minutes, not seconds.** `sleep 10` is ten minutes. A value meant as ten
  seconds makes the Mac sleep while you are reading the screen.
- **`-a` overwrites both blocks.** After `sudo pmset -a sleep 0`, the battery
  setting is gone too. If you only meant the charger, use `-c`.
- **A scheduled event outlives the session.** It survives restarts and logouts
  until you cancel it. Check with `pmset -g sched` before you wonder why the
  Mac woke at 3 am.
- **The wrong date format.** The date is month, day, year. A day first date can
  schedule the event for a different month, or fail. Read the list after
  writing it.
- **Settings that a macOS update resets.** Some updates change or reset power
  settings. Read them again after a major update rather than assuming your
  values are still there. Unverified: which settings a macOS 14 update keeps.
- **Settings that may not exist on every Mac.** `womp`, `disksleep` and
  `standby` are not present or not meaningful on every model, and Apple
  silicon Macs differ from Intel ones here. Unverified: the exact set on your
  model. `pmset -g cap` prints the supported values.
- **`sudo` on the reading forms.** Not needed and not useful. Only the writing
  forms need it.

## Related commands

- [caffeinate](caffeinate.md) to keep the Mac awake for a set time or a set
  process, which is safer than changing `sleep`.
- [softwareupdate](softwareupdate.md), because an update may restart the Mac
  and change power settings.
- [sw_vers](../05-system/sw_vers.md) to record the macOS version when a setting
  behaves differently from this page.
- [top](../05-system/top.md) to see whether a process is keeping the Mac busy
  enough that it will not sleep.
- [manual checks](../manual-checks.md) for the settings that need `sudo`.
- [Alphabetical index](../index.md) for the rest of the handbook.
