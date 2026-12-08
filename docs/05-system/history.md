# history

List the commands you have run in this shell.

**Checked on:** macOS 14 with zsh. The command is a shell builtin and exists only in an interactive shell, so the tests skip it and it is recorded in [manual checks](../manual-checks.md).

## Syntax

```sh
history
fc -l [first [last]]
```

`history` is a shell builtin in both zsh and bash. It prints the numbered list of
commands for the current shell. `fc -l` is the form that works the same way in
both shells and accepts a range.

## Common flags and options

| Command | What it does |
| --- | --- |
| `history` | Print the numbered history. |
| `fc -l -10` | Print the last ten entries in both shells. |
| `fc -l 100 110` | Print entries 100 to 110. |
| `history -c` | Clear the in memory history (bash). |
| `history -w file` | Write the history to a file (bash). |
| `fc -W file` | Write the history to a file (zsh). |
| `!!` | Repeat the previous command. |
| `!$` | Use the last word of the previous command. |

The event number is the number in the first column. `!` followed by a number
runs that event, and `!` followed by a prefix runs the most recent command that
started with it.

## Examples

### 1. List the history

```sh
history
```

The list starts at the oldest entry still in memory. zsh keeps the list from
the current session plus the saved history, depending on its options. bash 3.2
keeps what it has read and written according to `HISTSIZE` and `HISTFILE`.

### 2. The last ten commands

```sh
fc -l -10
```

This form is the same in both shells. `history 10` is not: in bash it prints the
last ten entries, while in zsh the number is treated as an event number and the
output starts there. Use `fc -l -10` when the command has to work in both.

### 3. Repeat and reuse

```sh
sudo !!
ls /very/long/path/to/a/file
cd !$
```

`!!` repeats the previous command, which is handy after forgetting `sudo`.
`!$` is the last word of the previous command, here the path. Both expand
before the command runs, and both are shown in the history as the expanded
line.

### 4. Search backwards

Press `Ctrl+R`, then type part of an earlier command. Press `Ctrl+R` again to
move to the next older match, and `Enter` to run it or `Esc` to edit it first.
The search is interactive and is not available in a script.

### 5. Save the list for reference

```sh
fc -W ~/history-notes.txt
```

zsh writes the current history to the file. In bash the equivalent is
`history -w ~/history-notes.txt`. The file contains the commands as they were
typed, so read it before sharing it: paths, host names and tokens can be in
there.

## Variations

### zsh versus bash on macOS

| Task | zsh | bash 3.2 |
| --- | --- | --- |
| List | `history` | `history` |
| Last ten | `fc -l -10` | `history 10`, or `fc -l -10` |
| Clear in memory | `fc -p` starts a new list | `history -c` |
| Write to a file | `fc -W file` | `history -w file` |
| Read from a file | `fc -R file` | `history -r file` |
| Default file | `~/.zsh_history` | `~/.bash_history` |

The file names differ, and the formats differ: zsh can store timestamps and
multi line commands with escape sequences, which a plain text reader will show
as `: 1700000000:0;command`. bash stores one command per line unless
`cmdhist` and `lithist` are set.

### macOS versus GNU/Linux

The `history` builtin is part of the shell, not of macOS, so the same shell
behaves the same way on both systems. What differs is the default shell: macOS
uses zsh, most Linux distributions use bash. A guide written for bash may use
`history -c` or `history -w`, which are not zsh forms.

## Common mistakes and safety

- A non interactive shell has no history to show. A script that runs
  `history` prints nothing, because the shell was not reading commands from a
  terminal.
- Commands from one terminal window are not visible in another until the shell
  writes its history file. Even then, each shell reads the file at startup, so
  the two lists can differ.
- History records what you typed, including passwords passed as arguments and
  tokens in a URL. Do not paste a full history into an issue. Remove the
  sensitive lines first.
- `history -c` clears the in memory list but does not necessarily rewrite the
  file. The old commands can return in the next session.
- `!` expansion happens before the command runs. A `!` inside double quotes in
  an interactive shell can expand unexpectedly; use single quotes for text that
  contains one.
- Do not rely on event numbers across sessions. They change as the list grows.

## Related commands

- [jobs](jobs.md) and [fg and bg](fg-bg.md) for the current shell's jobs.
- [env](env.md) and [printenv](printenv.md) for variables such as `HISTFILE`.
- [bash versus zsh](../bash-vs-zsh.md) for the shell differences in more
  detail.
- [time](time.md) to measure a command you found in the history.
- [manual checks](../manual-checks.md) for the interactive checks.
