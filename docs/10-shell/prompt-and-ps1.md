# The prompt and PS1

The prompt is the text the shell prints before each command, and `PS1` is the
variable that holds it.

**Checked on:** written for macOS 14 with zsh. The patterns were run with bash 5 on Linux, and the zsh behaviour comes from the zsh manual; anything that needs a Terminal window, a login session or the macOS default files is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
echo "$PS1"
PS1='%~ %# '
PS1='\w \$ '
RPS1='%D{%H:%M}'
```

`PS1` is the primary prompt. In zsh, `PROMPT` is the same variable under its
long name, and `RPS1` and `RPROMPT` are the same for the prompt on the right.
The shell builds the prompt from this string every time it is about to read a
command, which is why an error in the string shows up again and again.

## Common flags and options

| Name or sequence | What it does |
| --- | --- |
| `PS1` | The primary prompt string, in both shells. |
| `PROMPT` | zsh: the same variable as `PS1`. |
| `RPS1`, `RPROMPT` | zsh: text shown at the right edge of the line. |
| `%n`, `%m` | zsh: user name, short host name. |
| `%~` | zsh: current directory, with `~` for your home directory. |
| `%#` | zsh: `#` for root, `%` for everyone else. |
| `%?` | zsh: exit status of the last command. |
| `%F{green}`, `%f` | zsh: start a colour, return to the default colour. |
| `%{...%}` | zsh: mark a literal escape sequence as taking no space. |
| `\u`, `\h` | bash: user name, short host name. |
| `\w`, `\W` | bash: current directory, and its last part. |
| `\$` | bash: `#` for root, `$` for everyone else. |
| `\[`, `\]` | bash: mark a literal escape sequence as taking no space. |

The sequences are different between the shells. A zsh prompt string such as
`%~ %#` is printed literally by bash, and a bash string such as `\w \$` is
printed literally by zsh.

## Examples

### 1. Read the current prompt

```sh
printf '%s\n' "$PS1"
```

This prints the string, not the prompt as it appears. You will see the
sequences, for example `%n@%m %1~ %# ` in zsh. The exact default comes from the
system and user startup files, so it differs between machines. Unverified: the
default in a new Terminal window needs a login session on macOS 14.

### 2. Set a simple prompt for this session

zsh:

```sh
PS1='%~ %# '
```

bash:

```sh
PS1='\w \$ '
```

The directory and then a sign that tells you whether you are root. Type a
command to see it. The change lasts until you close the window, and it affects
only the current shell.

### 3. Keep the prompt in a startup file

Copy the file first, then add one line:

```sh
cp ~/.zshrc ~/.zshrc.backup
printf '%s\n' "PS1='%~ %# '" >> ~/.zshrc
```

Open a new Terminal window to see it, or load the file into the current shell
with `. ~/.zshrc`. Unverified: the new window part needs a login session on
macOS 14. For bash the file is usually `~/.bash_profile`. See
[startup files](startup-files.md).

### 4. A prompt on the right in zsh

```sh
RPS1='%D{%H:%M}'
```

This puts the time at the right edge of the line. The prompt on the right is a
zsh feature. bash has no `RPS1`, and setting it there does nothing visible.
Unverified: where the text lands depends on the width of the Terminal window.

### 5. Add colour

zsh:

```sh
PS1='%F{green}%~%f %# '
```

bash:

```sh
PS1='\[\e[32m\]\w\[\e[0m\] \$ '
```

`%F{green}` and `%f` are zsh sequences. In bash you use the terminal's own escape
sequence, wrapped in `\[` and `\]` so the shell knows it takes no space on the
screen. In zsh, `%{` and `%}` do the same job for a raw escape instead of
`%F`.

### 6. Show the exit status of the last command

zsh:

```sh
PS1='%? %~ %# '
```

The number at the start is the exit status. It is `0` after a command that
worked. The same idea in bash is `PS1='$? \w \$ '`, because bash expands
variables in the prompt each time it draws the line, as long as the `promptvars`
shell option is on, which is the default.

## Variations

### macOS (BSD) versus GNU/Linux

The prompt is built by the shell, not by a BSD or GNU tool. The differences a
reader notices come from the default shell and the default files:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Default shell | zsh | bash |
| System prompt settings | `/etc/zshrc`, `/etc/zprofile` | `/etc/bash.bashrc`, `/etc/profile` |
| User file for the prompt | `~/.zshrc` | `~/.bashrc` |
| Right hand prompt | available in zsh | not available in bash |

A prompt from a Linux guide often assumes bash and uses `\u` and `\w`. On macOS
those are printed as typed, because zsh expects `%n` and `%~` instead.

### zsh versus bash

| Task | zsh | bash |
| --- | --- | --- |
| Primary prompt | `PS1` or `PROMPT` | `PS1` |
| Right prompt | `RPS1` or `RPROMPT` | none |
| User and host | `%n@%m` | `\u@\h` |
| Directory | `%~` | `\w` |
| Root sign | `%#` | `\$` |
| Colour | `%F{green}`, `%f` | `\[\e[32m\]`, `\[\e[0m\]` |
| Literal escape | `%{...%}` | `\[...\]` |

If you switch shells, rewrite the prompt rather than copying it.

## Common mistakes and safety

- **An unclosed colour or escape sequence.** The line looks wrong, the text
  overwrites itself, or the prompt disappears after the first command. Every
  `%F{...}` needs a `%f` in zsh, and every `\[` needs a `\]` in bash.
- **A prompt that runs a slow command.** `PS1='$(git status) %# '` runs `git` for
  every prompt, which makes the shell feel slow in a large repository. Use a
  cheap sequence such as `%~`, or a tool built for the job.
- **A prompt copied from the internet.** A prompt string is code that the shell
  evaluates. A command substitution inside `PS1` runs every time the prompt is
  drawn, so read the string before you use it.
- **Expecting a prompt change in a script.** A script has no prompt to show. The
  variable is harmless there and does nothing.
- **Editing the file with the wrong shell in mind.** A `%` sequence in
  `~/.bash_profile` is printed literally, and a `\w` in `~/.zshrc` is printed
  literally too. Match the file to the shell that reads it.
- **A prompt that prints a variable with a newline.** The prompt then takes more
  than one line, and the cursor moves in a way that is hard to follow. Test the
  change in one window before you keep it.
- **Long prompt text.** A very long prompt leaves little room for the command.
  Keep the working directory and the user name, and leave the rest out.
- **Assuming the prompt proves the shell.** It is just text. Use
  `echo "$ZSH_VERSION"` or `echo "$BASH_VERSION"` to be sure, as described in
  [what a shell is](what-a-shell-is.md).

## Related commands

- [Startup files](startup-files.md) for the file that should hold the prompt.
- [Environment variables and PATH](environment-and-path.md) for the variables
  around it.
- [What a shell is](what-a-shell-is.md) for interactive shells.
- [bash versus zsh](../bash-vs-zsh.md) for the shell differences in more detail.
- [history and completion](history-and-completion.md) for the keys that work at
  the prompt.
