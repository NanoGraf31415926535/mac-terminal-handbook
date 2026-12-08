# ps

Report a snapshot of the processes running on the machine.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
ps [options]
ps aux
ps -ef
```

`ps` reads the process table once and prints it, then exits. It has two option
styles. The BSD style takes options without a leading dash, as in `ps aux`. The
UNIX style uses single letter options with a dash, as in `ps -ef`. Both work on
macOS. Mixing the two styles in one command reads the arguments differently, so
pick one and stay with it.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-A`, `-e` | Show every process, including those owned by other users. |
| `-x` | Include processes that have no controlling terminal. |
| `-u user` | Show only processes whose effective user is `user`. |
| `-p pid` | Show only the process or processes with these process IDs. |
| `-f` | Print a full listing with user, parent process ID and start time. |
| `-o format` | Print the columns named in `format`, separated by commas. |
| `-l` | Long format, with the state, nice value and resource use. |
| `-m` | Sort by memory use, highest first. |
| `-r` | Sort by current CPU use, highest first. |
| `-ww` | Do not truncate the command line. |

BSD sorting flags are `-m` and `-r`. GNU `ps` uses `--sort` instead, so a
Linux command such as `ps aux --sort=-%mem` fails on macOS.

## Examples

### 1. Your own processes

```sh
ps
```

Prints the processes attached to this terminal, with the process ID in the
`PID` column, the terminal in `TT`, the accumulated CPU time in `TIME`, and the
command in `COMMAND`.

### 2. Every process on the machine

```sh
ps aux | head -n 15
```

`a` shows all users, `u` chooses the user oriented format, and `x` includes
processes without a terminal. The header names each column: `USER`, `PID`,
`%CPU`, `%MEM`, `VSZ`, `RSS`, `TT`, `STAT`, `STARTED` and `TIME`. Piping to
`head` keeps the output to one screen. The `%CPU` value here is an average over
the life of the process, not the current load.

### 3. Choose the columns you want

```sh
ps -o pid,ppid,%cpu,%mem,etime,command -p 1
```

`-p 1` limits the output to launchd. `-o` prints the columns in the order you
name them, which is easier to read and to parse than the fixed formats. `etime`
is the elapsed time since the process started. Add `-ww` when the command line
is long.

### 4. Find the processes using the most memory

```sh
ps aux -m | head -n 10
```

`-m` sorts by resident memory, the `RSS` column, with the largest first. On
macOS this flag is the quick answer to "what is using the memory". For current
CPU use, `ps aux -r` sorts by the `%CPU` column instead. Both sort before
printing, so the first lines are the heaviest processes.

### 5. Find one program by name

```sh
ps -ax -o pid,user,command | grep -i "[S]afari"
```

The bracket around the first letter stops the `grep` process itself from
appearing in the result, because its command line contains `[S]afari` rather
than `Safari`. `pgrep -fl Safari` does the same job without the trick and is the
better choice in a script.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Sort by memory | `ps aux -m` | `ps aux --sort=-%mem` |
| Sort by CPU | `ps aux -r` | `ps aux --sort=-%cpu` |
| Choose columns | `ps -o pid,%cpu,command` | `ps -o pid,%cpu,cmd` |
| Process tree | not available | `ps -ef --forest` |
| Wide output | `ps -ww` | `ps -ww`, and `--cols` |

The `-o` keyword names differ a little. macOS accepts `command`, while GNU also
accepts `cmd`. macOS has no `--forest` and no `--sort`. `ps` on both systems
reads `/proc` on Linux and the kernel process table on macOS, so the column
meanings are close but not identical.

### zsh versus bash

`ps` is a separate program, so the output is the same in both shells. The
difference appears in pipelines. In zsh, an unmatched glob in an argument such
as `ps -p *.pid` stops with `no matches found`, while bash passes the literal
pattern to `ps`. Quote patterns and process names that contain characters the
shell treats specially.

## Common mistakes and safety

- `ps aux | grep Safari` always shows one extra line for the `grep` process
  itself. Filter it out with `grep -v grep`, or use `pgrep`.
- The two option styles are not interchangeable. `ps -aux` on macOS reads the
  arguments differently from Linux and may not do what you expect. Write
  `ps aux` or `ps -ef`.
- `ps` output is a snapshot. A process can exit between the time you read the
  PID and the time you run `kill`, and the PID can then belong to something
  else. Check again before signalling.
- `%CPU` in `ps` is an average over the life of the process. Use [top](top.md)
  when you want current use.
- Long command lines are cut off unless you add `-ww`. Do not conclude that a
  process is running with fewer arguments than it has.
- Naming another user's process needs no special rights, but reading its
  arguments can be limited. Signalling it needs root. Use `sudo` only when you
  mean to act on a process you do not own.

## Related commands

- [top](top.md) for a live view that refreshes.
- [pgrep](pgrep.md) to find a process ID by name or arguments.
- [kill](kill.md) and [killall](killall.md) to signal a process.
- [lsof](../06-networking/lsof.md) to see the files and sockets a process holds.
- [launchctl](launchctl.md) for services started by launchd.
