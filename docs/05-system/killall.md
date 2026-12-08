# killall

Send a signal to every process with a given name.

**Checked on:** macOS 14 with zsh. The dry run and listing examples are safe; the signalling examples target applications a person chooses. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
killall [-delmsvz] [-help] [-u user] [-t tty] [-c name] [-signal] [name ...]
```

The name is matched against the process name exactly, unless `-m` is used to
make it a regular expression. With no name and no option, `killall` prints a
usage message and exits.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-l` | List the signal names and exit. |
| `-signal` | Send this signal instead of `TERM`, for example `-HUP` or `-9`. |
| `-s` | Show what would be done without sending a signal. |
| `-v` | Report each process that is signalled. |
| `-u user` | Limit matches to processes owned by this user. |
| `-t tty` | Limit matches to processes on this terminal. |
| `-c name` | With `-u` or `-t`, also require this process name. |
| `-m` | Treat the name as a case sensitive regular expression. |
| `-help` | Print usage and exit. |

`-s` is a dry run and is worth using before any command that signals many
processes. It needs no special rights. Signalling processes owned by another
user, or by root, needs `sudo`.

## Examples

### 1. Check what would be matched

```sh
killall -s Safari
```

`s` prints the processes that would receive the signal and sends nothing. If
the name is wrong, the message says that no matching processes were found. In
that case nothing would have happened, so it is safe to run again without `-s`.

### 2. Ask an application to quit

```sh
killall Safari
```

Sends `TERM` to every process named `Safari`. A well behaved application saves
what it can and exits. Unsaved work can still be lost, so save before you run
this. Closing the window or choosing Quit in the menu is gentler and gives the
application a chance to ask about unsaved documents.

### 3. Signal only your own processes

```sh
killall -u "$USER" -v Finder
```

`-u` limits the match to your user and `-v` prints each process that was
signalled. Without `-u`, `killall` already matches only processes you own
unless you run it with `sudo`, but being explicit makes the intent clear in a
script.

### 4. Flush the DNS cache

```sh
sudo killall -HUP mDNSResponder
```

This sends `HUP` to the DNS responder, which makes it reload its cache. It is a
common answer to a stale name lookup. The command needs `sudo` and briefly
interrupts name resolution on the machine, so do not run it in a loop.

### 5. Use a regular expression

```sh
killall -m 'Google Chrome Helper.*'
```

`-m` makes the argument a case sensitive regular expression. A single dot
matches any character, so a careless pattern can match processes you did not
intend. Run the same command with `-s` first and read the list.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Dry run | `killall -s name` | `killall -s name` prints nothing and is not a dry run |
| List signals | `killall -l` | `killall -l` |
| Match a regular expression | `killall -m pattern` | no `-m`; use `pkill -f` |
| Only this user | `killall -u user name` | `killall -u user name` |
| Ask for confirmation | not available | `killall -i name` |

The `-s` flag is the dangerous difference. On macOS it means "show only", while
GNU `killall` uses it for "signal" with a following argument and prints
nothing. Never copy a macOS dry run command to Linux and expect a dry run.
GNU `killall` also has no `-m`, so use `pkill` for pattern matching there.

### zsh versus bash

`killall` is a separate program on macOS, so the shells run it the same way.
The one thing to watch is the name: in zsh, an unmatched glob such as
`killall *.app` stops the command before it runs, and in bash the literal
pattern reaches `killall`. Quote names with spaces and avoid globs.

## Common mistakes and safety

- `killall` matches a process name, not a window or a document. Closing one
  Safari window and then running `killall Safari` still quits every Safari
  process, including downloads and other windows.
- The default `TERM` can still lose unsaved work. Save first, or quit through
  the application's own menu.
- `-m` with a broad pattern such as `.*` matches every process you own. Always
  run the same command with `-s` first and read the count.
- Names are truncated in some listings. If `killall` reports no match for a
  long name, check the exact name with `ps -ax -o comm` or `pgrep -l`.
- `sudo killall` can stop a system service and interrupt the session. Use
  [launchctl](launchctl.md) for services, so launchd knows the service was
  stopped on purpose.
- `killall` returns non zero when nothing matched. In a script that is useful,
  but do not treat it as a crash.
- Do not run `killall` for a process that launchd restarts automatically. The
  process will come back, often within seconds, and the real problem remains.

## Related commands

- [kill](kill.md) to signal one process by PID.
- [pkill](pkill.md) to match processes by a pattern in their arguments.
- [pgrep](pgrep.md) to check what a pattern matches before signalling.
- [ps](ps.md) and [top](top.md) to find process names.
- [launchctl](launchctl.md) for services that should be stopped through launchd.
