# pgrep

Find process IDs by matching a pattern against the process name.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
pgrep [options] pattern
```

`pattern` is an extended regular expression matched against the process name.
With `-f` it is matched against the full command line instead. `pgrep` prints
one PID per line and exits 0 when at least one process matched, 1 when none
did.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-l` | Print the process name next to each PID. |
| `-f` | Match the pattern against the full command line. |
| `-i` | Ignore case. |
| `-x` | Require the pattern to match the whole name. |
| `-n` | Print only the newest matching process. |
| `-u user` | Match only processes whose effective user is `user`. |
| `-d delim` | Separate the PIDs with this string instead of a newline. |

The pattern is not anchored, so `pgrep ssh` also matches `sshd` and
`ssh-agent`. Add `-x` when you want exactly one name.

## Examples

### 1. Find a process by name

```sh
pgrep -l sshd
```

Prints the PID and the name of every process whose name contains `sshd`. With
no match, the command prints nothing and exits 1. That exit status is the usual
way to test for a running process in a script.

### 2. Match the whole name

```sh
pgrep -x Finder
```

`-x` anchors the pattern, so `Finder` matches only `Finder` and not a helper
whose name happens to contain it. Use `-l` with it when you want to see what was
matched.

### 3. Find a script by its arguments

```sh
pgrep -fl "python3 .*backup.py"
```

`-f` matches the full command line, which is how you find a script running
under a shared interpreter. The pattern is an extended regular expression;
`.*` matches any characters. Quote the pattern so the shell does not expand it.

### 4. List a user's processes

```sh
pgrep -u "$USER" -l
```

With `-u` and no pattern, the user filter is the whole query and every process
for that user is printed. This is a quick inventory, but [ps](ps.md) gives
better columns.

### 5. Use the result in a script

```sh
if pgrep -x sleep >/dev/null; then
  echo "a sleep process is running"
else
  echo "no sleep process"
fi
```

The output is discarded because only the exit status matters. Do not use
`pgrep ... | wc -l` to test for a match when a plain status test will do.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Match the command line | `pgrep -f pattern` | `pgrep -f pattern` |
| Whole name | `pgrep -x name` | `pgrep -x name` |
| Newest match | `pgrep -n pattern` | `pgrep -n pattern` |
| Oldest match | not available | `pgrep -o pattern` |
| Delimiter | `pgrep -d , pattern` | `pgrep -d , pattern` |

The common forms are the same. macOS `pgrep` has no `-o` for the oldest match,
and its `-L` and `-F` options relate to pid files. GNU `pgrep` can also match
by parent PID with `-P`, which macOS supports too, and has a `--ns` option that
macOS does not.

### zsh versus bash

`pgrep` is a standalone program, so both shells run it the same way. The
pattern quoting is the part that differs in practice. In zsh, an unquoted `*`
in the pattern can be expanded against file names before `pgrep` sees it, and
an unmatched glob stops the command with an error. In bash the literal pattern
usually reaches `pgrep`, which is not what you want either. Always quote the
pattern.

## Common mistakes and safety

- `pgrep -f` can match your own shell, your editor, or the command that is
  running `pgrep` itself, because the pattern appears in their command lines.
  Read the list with `-l` before feeding the PIDs to `kill`.
- A short pattern matches more than you expect. `pgrep ssh` matches `sshd`,
  `ssh-agent` and every `ssh` session. Use `-x` for an exact name.
- `pgrep` exits 1 when nothing matched. That is a normal result, not an error,
  but a script with `set -e` will stop on it unless the call is guarded.
- PIDs are reused. A PID from an earlier `pgrep` run can belong to another
  process by the time you signal it. Run `pgrep` and `kill` close together, or
  use [pkill](pkill.md).
- Process names on macOS are short. A long interpreter command line is easier
  to find with `-f` than with the name alone.
- `pgrep` only reads the process table. It needs no `sudo` to list your own
  processes, but processes owned by other users can be hidden or limited. Use
  `sudo pgrep` only when you have a reason.

## Related commands

- [pkill](pkill.md) to signal the processes a pattern matches.
- [ps](ps.md) for a full listing with columns you choose.
- [kill](kill.md) and [killall](killall.md) to signal by PID or name.
- [top](top.md) to watch a process after you find it.
- [jobs](jobs.md) for jobs started from the current shell.
