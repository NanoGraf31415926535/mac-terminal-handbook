# uptime

Print the current time, how long the machine has been running, and the load
averages.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
uptime
```

`uptime` takes no options on macOS. It prints one line and exits.

## Common flags and options

| Flag | What it does |
| --- | --- |
| none | The macOS version has no options. |

GNU `uptime` has `-p` for a readable form and `-s` for the boot time. The macOS
version does not accept them. For a readable uptime on macOS, use
`sysctl kern.boottime` or `top -l 1`, or compute the difference yourself.

## Examples

### 1. The one line report

```sh
uptime
```

```text
14:32  up 3 days,  2:11, 4 users, load averages: 1.42 1.61 1.55
```

The fields are the current time, the time since boot, the number of logged in
users, and the load averages over the last 1, 5 and 15 minutes.

### 2. Read the load average

```sh
uptime | sed 's/.*load averages: //'
```

```text
1.42 1.61 1.55
```

A load average counts the processes that are running or waiting for a resource.
As a rough guide, compare it with the number of cores. A value below the core
count means the machine is keeping up; a value above it for a long time means
work is queueing. The one minute figure moves quickly, the fifteen minute
figure tells you about the recent trend.

### 3. Combine it with the date

```sh
printf '%s  %s\n' "$(date '+%Y-%m-%d %H:%M')" "$(uptime | sed 's/.*up //')"
```

This is useful in a log line. The sed expression removes the current time,
which `date` already provides, and keeps the rest.

### 4. Find the boot time

```sh
sysctl -n kern.boottime
```

```text
{ sec = 1702000000, usec = 0 } Mon Dec  4 09:00:00 2023
```

`uptime` does not print the boot time on macOS. `sysctl` does, and the `sec`
value can be converted with `date -r`. This is a different command, listed here
because the two questions are usually asked together.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| One line report | `uptime` | `uptime` |
| Readable form | not available | `uptime -p` |
| Boot time | `sysctl -n kern.boottime` | `uptime -s` |
| Formatted load | `uptime`, then parse | `cat /proc/loadavg` |

The plain output looks similar, but the macOS line includes the word `load
averages:` while GNU prints `load average:` and three numbers. Do not parse the
two with one pattern without allowing for that.

### zsh versus bash

`uptime` is a program, so both shells print the same line. The command has no
arguments to quote. In a pipeline, the output format is the same.

## Common mistakes and safety

- A high load average is not the same as high CPU use. Processes waiting on
  disk or on a lock also count. Check [top](top.md) before you conclude the CPU
  is the problem.
- The load average is not a percentage. Do not compare it with 100.
- The number of users counts login sessions, not people. One person with
  several terminal windows can show as several users.
- `uptime` alone cannot tell you which process caused the load. Use
  [ps](ps.md) or [top](top.md) for that.
- On a laptop that has been asleep, the reported uptime does not match the time
  the machine was awake and working.

## Related commands

- [top](top.md) and [ps](ps.md) to see what is causing the load.
- [date](date.md) for the current date and time in a chosen format.
- [sw_vers](sw_vers.md) for the macOS version.
- [system_profiler](system_profiler.md) for the boot time and software details.
- [whoami](whoami.md) for the current user.
