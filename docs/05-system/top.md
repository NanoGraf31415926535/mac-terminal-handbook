# top

Show a live, refreshing view of the processes and their resource use.

**Checked on:** macOS 14 with zsh. The interactive display cannot be driven from a test, so the keys are listed for a person to check and recorded in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
top [options]
```

With no options, `top` opens a full screen display that refreshes about once a
second. Press `q` to leave it. Every option below can be combined with `-l 1` to
print a single sample and exit, which is the form to use in a script.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-l samples` | Print this many samples and exit. `-l 1` is one snapshot. |
| `-o key` | Sort by this key, for example `cpu`, `mem`, `pid` or `command`. |
| `-n nprocs` | Show at most this many processes. |
| `-s delay` | Seconds between samples in logging mode. |
| `-u user` | Show only processes owned by this user. |
| `-pid pid` | Show only the process with this PID. |
| `-stats keys` | Choose and order the columns, for example `pid,command,cpu,mem`. |

The `-o` keys are the column names in lowercase, such as `cpu`, `mem`, `rsize`
and `time`. They are not the same as GNU top's sort keys, and GNU top has no
`-l`, `-n` or `-stats` options with these meanings.

## Examples

### 1. Watch the machine

```sh
top
```

The header shows the number of processes, the load averages, the CPU time split
between user, system and idle, and the memory summary. Below it, one line per
process. Press `q` to quit. The display is redrawn in place, so it does not fill
your scrollback.

### 2. One snapshot in a script

```sh
top -l 1 | head -n 12
```

`-l 1` prints one sample and exits instead of refreshing. In a pipe or a
redirect, `top` also stops drawing the full screen, so the output is plain text.
This is the safe form for a log or a test.

### 3. The ten heaviest memory users

```sh
top -l 1 -o mem -n 10
```

`-o mem` sorts by resident memory and `-n 10` keeps the first ten rows. Use
`-o cpu` for current CPU use. Unlike [ps](ps.md), these figures are measured
over the last sample, so a process that just woke up is visible here.

### 4. A narrow table for one user

```sh
top -l 1 -u "$USER" -stats pid,command,cpu,mem
```

`-stats` prints only the columns you name, in that order. The command column can
still be wide; add `-n 20` to keep the table short.

### 5. Watch a single process

```sh
top -pid 1
```

`-pid` takes one process ID and follows it until you press `q`. This is a
convenient way to watch a build or a server that you already found with
[pgrep](pgrep.md).

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| One sample | `top -l 1` | `top -b -n 1` |
| Sort by memory | `top -o mem` | `top -o %MEM` |
| Limit rows | `top -n 10` | `top -n 10` means ten iterations, not ten rows |
| Choose columns | `top -stats pid,cpu,mem` | not available |
| Watch one PID | `top -pid 1234` | `top -p 1234` |

The same letter can mean different things. In GNU top, `-n` sets the number of
refreshes, while on macOS it sets the number of processes shown. Check
`man top` on the machine you are using before copying a command.

### zsh versus bash

`top` is a program, not a shell builtin, so the two shells run it the same way.
The one difference is quoting: service and process names that contain spaces
need quotes in both shells, and in zsh an unmatched glob in `-u` arguments is an
error rather than a literal string. `top -u "$USER"` is the portable form.

## Common mistakes and safety

- `top` in a script without `-l` never exits and keeps drawing the screen. Use
  `top -l 1` for a snapshot.
- `top -l 1` still prints a header and a summary. Parse the columns with
  `awk`, or choose a narrower tool such as `ps -o`.
- The CPU percentage in `top` is a share of one core. A process can report more
  than 100 percent when it uses several cores, which is not a fault.
- Sorting by CPU and reading the first line gives the busiest process at that
  moment, not the one that has used the most CPU over time. For the long view,
  use `ps aux -r` or `ps aux -m`.
- `top` needs no `sudo` to list processes, but a process owned by another user
  can show less detail. Do not run `top` under `sudo` just to see more columns
  unless you need to.
- The interactive keys differ between macOS and Linux. `q` quits on both, but
  sorting and display keys are not portable.

## Related commands

- [ps](ps.md) for a single snapshot with fixed columns.
- [kill](kill.md) and [killall](killall.md) to stop a process you found here.
- [uptime](uptime.md) for the load averages without the process list.
- [nettop](../06-networking/nettop.md) for per process network use.
- [system_profiler](system_profiler.md) for the hardware and memory details
  behind the summary at the top of the display.
