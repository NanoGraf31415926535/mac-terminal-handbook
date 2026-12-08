# kill

Send a signal to a process, most often a request to stop.

**Checked on:** macOS 14 with zsh. The examples signal processes that the page starts, and nothing else. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
kill [-s signal] pid ...
kill -signal pid ...
kill -l
```

`pid` is a process ID, the number in the `PID` column of [ps](ps.md). The
default signal is `TERM`, a polite request to shut down. A process can catch
`TERM`, clean up and exit, or ignore it.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-l` | List the signal names and numbers. |
| `-s signal` | Send the named signal, for example `-s HUP`. |
| `-signal` | The short form, for example `-TERM`, `-HUP` or `-9`. |
| `-TERM` | Ask the process to exit. This is the default. |
| `-HUP` | Hang up. Many daemons reload their configuration instead of exiting. |
| `-INT` | Interrupt, the same signal as `Ctrl+C`. |
| `-KILL` | Stop the process immediately, with no cleanup and no chance to save. |

Signal names can be written with or without the `SIG` prefix: `-TERM` and
`-SIGTERM` are the same. A numeric signal such as `-9` also works, but the name
is easier to read later.

## Examples

### 1. Ask a process to stop

```sh
sleep 600 &
kill $!
```

`$!` is the process ID of the last command started in the background, here the
`sleep`. The shell reports `Terminated` when the process exits. `kill` sends
`TERM` and returns as soon as the signal is delivered; it does not wait for the
process to finish.

### 2. Find the PID first

```sh
pgrep -l -x sleep
kill 4321
```

Replace `4321` with the number `pgrep` printed. Check the name and the PID
together before signalling. A PID can be reused by a different process after
the original one exits.

### 3. Reload a daemon with HUP

```sh
sudo kill -HUP 1234
```

Many long running services reload their configuration on `HUP` without dropping
connections. This example needs `sudo` because the process belongs to root.
Whether a particular service reloads or exits is up to that service; check its
documentation rather than assuming.

### 4. Use KILL only after TERM fails

```sh
kill 4321
sleep 2
ps -p 4321
kill -9 4321
```

If the process is still listed after a short wait, `-9` removes it without
cleanup. Files it was writing may be left half written, and temporary files may
remain. Use it when a process is stuck, not as the first choice.

### 5. See the signal names

```sh
kill -l
```

Prints the names and numbers this Mac knows. The list is long and includes
signals you will never send by hand.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| List signals | `kill -l` | `kill -l`, and `kill -L` |
| Named signal | `kill -TERM 1234` | `kill -TERM 1234` |
| Signal by number | `kill -15 1234` | `kill -15 1234` |
| All processes for a user | `kill -TERM -1` as that user | `pkill -u user` |

The basic forms are the same. The difference is in the extra output: GNU
`kill -l` prints a table, and GNU `kill` also accepts `--signal` and
`--list`. macOS has no long options for `kill`. The shell may also have its own
`kill` builtin, which accepts the same common forms.

### zsh versus bash

`kill` is a builtin in both shells and also exists as `/bin/kill`. The builtin
handles job numbers, so `kill %1` works in an interactive shell in both. In a
script, use PIDs, because job control is off by default. zsh and bash both
accept `kill -TERM` and `kill -s TERM`. One difference is error output: zsh
reports an unknown job with its own message, while bash reports `no such job`.
The exit status is non zero in both when the process does not exist.

## Common mistakes and safety

- `kill -9` is not a stronger `kill`. It skips the cleanup that lets a program
  save its state and remove lock files. Try `TERM` first and give the process a
  few seconds.
- Signalling the wrong PID is easy when the number comes from an old `ps`
  listing. Look the process up again immediately before you send the signal.
- `kill 0` sends the signal to every process in the current process group,
  which can include your shell, your editor and the command you are typing in.
  Avoid it unless you mean exactly that.
- Never signal a system daemon or another user's process without a reason and
  without `sudo`. A root owned process cannot be signalled by your user
  account, and the error message is a permission denial, not proof that the
  process is gone.
- `kill` only delivers a signal. It does not confirm that the process exited.
  Run `ps -p pid` afterwards when it matters.
- If a parent process restarts a child automatically, killing the child does
  nothing useful. Find the parent, or the service in [launchctl](launchctl.md).

## Related commands

- [killall](killall.md) to signal every process with a given name.
- [pgrep](pgrep.md) and [pkill](pkill.md) to find and signal by pattern.
- [ps](ps.md) and [top](top.md) to find the PID.
- [launchctl](launchctl.md) to stop a service that launchd keeps restarting.
- [jobs](jobs.md) and [fg and bg](fg-bg.md) for processes started from the shell.
