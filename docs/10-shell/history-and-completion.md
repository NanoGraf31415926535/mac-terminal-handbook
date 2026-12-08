# History and completion

Recall commands you have already run, search them, and let Tab finish names for
you.

**Checked on:** written for macOS 14 with zsh. The patterns were run with bash 5 on Linux, and the zsh behaviour comes from the zsh manual; anything that needs a Terminal window, a login session or the macOS default files is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
history
fc -l [first [last]]
```

Both commands are shell builtins, and both need an interactive shell. A script
that runs `history` prints nothing, because the shell running the script is not
reading commands from a terminal.

## Common flags and options

| Command or variable | What it does |
| --- | --- |
| `history` | Print the numbered list for this shell. |
| `fc -l -10` | Print the last ten entries. Works in both shells. |
| `fc -l 100 110` | Print entries 100 to 110. |
| `!!` | Run the previous command again. |
| `!$` | The last word of the previous command. |
| `!prefix` | Run the most recent command that starts with `prefix`. |
| `Ctrl+R` | Search backwards through the history. |
| `HISTSIZE` | How many entries are kept in memory. |
| `HISTFILE` | The file that survives a closed window. |
| `SAVEHIST` | zsh only: how many entries are saved to the file. |
| `setopt hist_ignore_dups` | zsh: do not store a repeat of the previous command. |
| `setopt share_history` | zsh: write each command as it runs, and read new ones. |
| `history -c`, `history -w` | bash: clear in memory, write the file. |
| `autoload -Uz compinit && compinit` | zsh: start the completion system. |
| `set -o vi`, `set -o emacs` | Choose the key bindings for the prompt. |

The event number in the first column is what `!` uses. `!` followed by a number
runs that event, and `!` followed by a prefix runs the newest event that starts
with it.

## Examples

### 1. The last ten commands

```sh
fc -l -10
```

The output is numbered, with the most recent entry last. `fc -l -10` is the form
that works the same way in zsh and bash. `history 10` is not portable: bash
prints the last ten entries, while zsh treats the number as an event number and
starts there. Unverified: needs an interactive shell.

### 2. Repeat and reuse parts of a command

```sh
sudo !!
cd !$
!grep
```

`!!` repeats the previous command, which is the usual fix after forgetting
`sudo`. `!$` is the last word of the previous command, here a path. `!grep`
runs the most recent command that started with `grep`. The shell prints the
expanded line before it runs, so read it once before you press Return.

### 3. Search backwards

Press `Ctrl+R`, then type part of an earlier command. Press `Ctrl+R` again for
the next older match, and press `Return` to run it or `Esc` to put it on the
prompt for editing. Unverified: this needs a real Terminal window, since the
search is interactive. In bash 3.2 and zsh it works with the default emacs key
bindings; after `set -o vi`, the search key is `Ctrl+R` only in insert mode.

### 4. Read the sizes and the file

```sh
echo "$HISTFILE"
echo "${HISTSIZE:-unset}"
echo "${SAVEHIST:-unset}"
```

The first line prints the history file, which is `~/.zsh_history` for zsh and
`~/.bash_history` for bash by default. The other two print the settings for
this shell. `SAVEHIST` is a zsh variable and prints `unset` in bash. The values
in a new window come from the shell's defaults and from the startup files.

### 5. Keep more history, by hand

```sh
cp ~/.zshrc ~/.zshrc.backup
$EDITOR ~/.zshrc
```

Add these lines to `~/.zshrc` by hand, then save and run `source ~/.zshrc`:

```sh
HISTSIZE=10000
SAVEHIST=10000
setopt hist_ignore_dups
setopt share_history
```

`SAVEHIST` is what makes the file useful; `HISTSIZE` alone only covers the
current window. `hist_ignore_dups` keeps the list short when you repeat a
command. `share_history` writes each command as it runs and picks up lines from
other windows, so two windows stop overwriting each other at exit.

For bash, the same idea uses different names:

```sh
HISTCONTROL=ignoredups
shopt -s histappend
```

`histappend` makes bash add to the file rather than replace it. In bash, a
command such as `history -a` writes the current session to the file, and
`history -n` reads new lines in.

### 6. Turn on completion and refresh it

```sh
autoload -Uz compinit && compinit
```

This starts zsh's completion system. It usually lives in `~/.zshrc`, after the
backup and by hand, like the settings above. Many setups already call it, so add
it once and check that the file does not contain it twice. If Tab only finishes
file names, the completion system is probably not running; start a `zsh -f`
shell to compare. Unverified: the effect is visible only in an interactive
window.

When a newly installed command does not complete or is not found, the shell is
using a cached list of commands. In zsh, run `rehash`. In bash, run `hash -r`.
Both rebuild the table from the current `PATH` without starting a new window.

### 7. Choose the editing keys

```sh
set -o vi
set -o emacs
```

The default key bindings are emacs style, which is where `Ctrl+R`, `Ctrl+A` and
`Ctrl+E` come from. `set -o vi` switches to vi style, where `Esc` enters normal
mode and `k` goes back in the history. Both shells accept these two options. In
zsh, `bindkey -v` and `bindkey -e` do the same thing for the line editor.

## Variations

### macOS (BSD) versus GNU/Linux

`history` and `fc` are shell builtins, so the operating system does not change
them. The same zsh behaves the same way on Linux. What differs:

- macOS uses zsh as the login shell, and many Linux systems use bash. The file
  name and the settings are those of the shell, not of the system.
- macOS ships bash 3.2. Settings and options that need bash 4 are not available
  there, so check `bash --version` before you copy a bash recipe. The history
  commands shown above work in 3.2.
- On Linux, a distribution often installs bash completion files under
  `/etc/bash_completion.d`. macOS does not, so a recipe that sources
  `/etc/bash_completion` finds nothing to read. zsh's `compinit` is part of zsh
  on both systems.
- The history file can be read by any process running as you, on both systems.
  The default location is `~/.zsh_history` or `~/.bash_history`, next to your
  home directory.

### zsh versus bash

| Task | zsh | bash |
| --- | --- | --- |
| Default file | `~/.zsh_history` | `~/.bash_history` |
| Entries in memory | `HISTSIZE` | `HISTSIZE` |
| Entries in the file | `SAVEHIST` | `HISTFILESIZE` |
| Ignore repeats | `setopt hist_ignore_dups` | `HISTCONTROL=ignoredups` |
| Append instead of replace | `setopt share_history` | `shopt -s histappend` |
| Last ten | `fc -l -10` | `history 10`, or `fc -l -10` |
| Write to a file | `fc -W file` | `history -w file` |
| Clear in memory | start a new list with `fc -p` | `history -c` |
| Completion setup | `autoload -Uz compinit && compinit` | `complete` rules, or a package |
| Completion warning | `compaudit` lists insecure directories | no equivalent |

zsh numbers array elements and some other things from 1, but history event
numbers behave like bash's for the forms above. The file formats differ: zsh
can store timestamps and multi line commands, which a plain text reader shows
as `: 1700000000:0;command`.

## Common mistakes and safety

- History records every argument you typed, including passwords, tokens and
  full URLs. Pass a secret through a prompt or a file with the right
  permissions, not on the command line. Read your history before you paste it
  into an issue.
- `history -c` clears the list in memory and does not rewrite the file. Older
  commands return in the next window, and they remain in the file, in backups
  and in Time Machine snapshots.
- `!!` runs the previous command with no confirmation. If the previous command
  deleted something, `sudo !!` does it again with more rights. Check the
  expanded line, which the shell prints before running it.
- `!` expands inside double quotes in an interactive shell. Use single quotes
  for text that contains one, for example in a commit message.
- Two windows that each write the file at exit can lose one window's commands.
  `share_history` in zsh and `histappend` in bash reduce that, but neither is a
  log you can rely on.
- Completion is a convenience, not a check. A completed path can still be the
  wrong path. Read the command before you press Return, especially after `Tab`
  on `rm` or on a redirection.
- Do not add a completion plugin or a framework that you cannot test. The
  explanation of what to type lives in that plugin's documentation, not in the
  shell.
- If `compinit` prints a warning about insecure directories, run `compaudit` to
  see which ones and fix their permissions. Do not silence the warning with an
  option you do not understand.
- `zsh -f` starts a shell without the user startup files, which is the quickest
  way to tell whether a problem comes from your `~/.zshrc` or from the shell
  itself.
- Deleting the history file is destructive and is not a way to remove a secret
  that is already in a backup. If you must test a history setting, do it on a
  copy inside a temporary directory.

## Related commands

- [history](../05-system/history.md) for the command page with more examples.
- [what a shell is](what-a-shell-is.md) for interactive against login shells.
- [startup files](startup-files.md) for where the settings above belong.
- [aliases and functions](aliases-and-functions.md) for names you type often.
- [bash versus zsh](../bash-vs-zsh.md) for the wider comparison.
- [prompt and PS1](prompt-and-ps1.md) for the other part of a usable prompt.
- [manual checks](../manual-checks.md) for the interactive checks.
