# pkill

Send a signal to every process whose name or command line matches a pattern.

**Checked on:** macOS 14 with zsh. The examples use patterns that match only processes started for the example. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
pkill [options] pattern
pkill -signal [options] pattern
```

`pkill` uses the same pattern rules as [pgrep](pgrep.md): an extended regular
expression matched against the process name, or against the full command line
with `-f`. The default signal is `TERM`.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-signal` | Send this signal instead of `TERM`, for example `-HUP` or `-9`. |
| `-f` | Match the pattern against the full command line. |
| `-i` | Ignore case. |
| `-x` | Require the pattern to match the whole name. |
| `-u user` | Match only processes whose effective user is `user`. |
| `-n` | Signal only the newest matching process. |

Signal names can be written with or without `SIG`. `pkill -TERM -f pattern` and
`pkill -SIGTERM -f pattern` are the same.

## Examples

### 1. Stop a process by name

```sh
sleep 600 &
pkill -x sleep
```

`-x` requires the whole name to match, so only processes called exactly `sleep`
are signalled. The shell reports that the background job was terminated. This
is the form to prefer over a loose pattern.

### 2. Match the command line

```sh
python3 -c 'import time; time.sleep(600)' &
pkill -f "time.sleep\(600\)"
```

`-f` matches the whole command line, which is how you target one script when
several run under the same interpreter. The backslashes escape the parentheses
so the regular expression matches literal brackets. Run the same pattern with
`pgrep -fl` first to see what it selects.

### 3. Reload a service

```sh
sudo pkill -HUP -f "mDNSResponder"
```

`HUP` asks the process to reload. This one needs `sudo` because the DNS
responder runs as root. The pattern form is convenient, but a slightly wrong
pattern can hit several processes at once, so check the match first.

### 4. Signal only your own processes

```sh
pkill -TERM -u "$USER" -f "backup.py"
```

`-u` limits the match to your user. That prevents the command from reaching a
process owned by another account even if the pattern matches it. It does not
prevent a match inside your own session, so the pattern still has to be
specific.

### 5. Signal the newest match

```sh
pkill -n -x Preview
```

`-n` selects only the most recently started process with that name. This is
useful when several copies are open and you want the last one you launched.
Older copies stay running.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Match the command line | `pkill -f pattern` | `pkill -f pattern` |
| Exact name | `pkill -x name` | `pkill -x name` |
| Signal | `pkill -TERM -f p` | `pkill -TERM -f p`, and `pkill -SIGTERM -f p` |
| Newest match | `pkill -n pattern` | `pkill -n pattern` |
| Oldest match | not available | `pkill -o pattern` |

The common forms match. The main difference is the set of process selection
options around them. GNU has `--ns` and `-o`, which macOS does not. macOS has
`-L` and `-F` for pid files. Neither difference affects the everyday use above.

### zsh versus bash

`pkill` is a separate program, so both shells pass the same arguments. Quoting
matters more here than with `pgrep`, because an unquoted pattern can be
expanded by the shell before `pkill` sees it. In zsh an unmatched glob stops the
command; in bash the literal text arrives and may match more processes than you
intended. Use single quotes around every pattern that contains a regular
expression character.

## Common mistakes and safety

- This is the command most likely to end your own session. A pattern such as
  `pkill -f ssh` matches the `ssh` client and the server, and on a remote
  machine it can cut the connection you are typing in.
- `pkill -f` also matches the shell running the command when the pattern is in
  its command line. A pattern that is too short can kill the script that
  started it.
- Always run `pgrep -fl` with the same options first. If the list contains a
  process you did not expect, make the pattern narrower before you signal.
- `pkill` sends the signal and returns; it does not wait for the process to
  exit. Check with `pgrep` afterwards if the difference matters.
- `-9` skips cleanup. Use `TERM` first, then `KILL` only for a stuck process,
  as described on the [kill](kill.md) page.
- `sudo pkill` can stop a system service. When launchd owns the service, use
  [launchctl](launchctl.md) instead, so the service is stopped through the
  system that manages it.
- A pattern that matches nothing makes `pkill` exit 1. That is normal, but it
  stops a script running under `set -e`.

## Related commands

- [pgrep](pgrep.md) to check a pattern without signalling anything.
- [kill](kill.md) and [killall](killall.md) to signal by PID or exact name.
- [ps](ps.md) and [top](top.md) to see what is running.
- [launchctl](launchctl.md) to stop a service that launchd manages.
- [jobs](jobs.md) and [fg and bg](fg-bg.md) for shell jobs.
