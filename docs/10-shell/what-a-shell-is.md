# What a shell is and how zsh differs from bash on macOS

The shell is the program that reads a line in Terminal, expands it, and runs the
command you asked for.

**Checked on:** written for macOS 14 with zsh. The patterns were run with bash 5 on Linux, and the zsh behaviour comes from the zsh manual; anything that needs a Terminal window, a login session or the macOS default files is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
command
command argument argument
name=value
command | command
command > file
```

The shell does more than pass text to a program. It splits the line into words,
expands variables and globs, removes quotes, sets up redirections, and only then
runs the program. A command word can be three things:

- A shell builtin, such as `cd`, `echo` or `set`, which runs inside the shell
  process.
- A function or an alias that you defined, which the shell expands itself.
- An external program, such as `ls` or `sort`, which the shell starts as a new
  process after it finds it in `PATH`.

## Common flags and options

| Flag or form | What it does |
| --- | --- |
| `zsh` | Start an interactive zsh. |
| `bash` | Start an interactive bash. |
| `zsh -c 'command'` | Run one command line in a new zsh and exit. |
| `bash -c 'command'` | Run one command line in a new bash and exit. |
| `zsh -l` | Start zsh as a login shell. |
| `bash -l` | Start bash as a login shell. |
| `zsh -i` | Start zsh as an interactive shell even if not on a terminal. |
| `type name` | Say what a name means: alias, function, builtin or program. |
| `command -v name` | Print the path or the kind of thing a name resolves to. |
| `whence -v name` | The zsh form of the same question. |

The flags above are the ones a beginner needs. `-c`, `-l` and `-i` exist in both
shells, and `-s` reads commands from standard input in both.

## Examples

### 1. Which shell am I in

```sh
echo "$SHELL"
echo "$ZSH_VERSION"
echo "$BASH_VERSION"
```

`$SHELL` is the login shell recorded for your user, not proof of what is running
in this window. The version variables are proof: one is set and the other is
empty. On macOS 14 a new Terminal window runs zsh, so `$ZSH_VERSION` is set and
`$BASH_VERSION` prints an empty line.

### 2. Is a name a builtin or a program

```sh
type cd
type ls
command -v ls
```

`type cd` says `cd is a shell builtin`. `type ls` says `ls is /bin/ls`, or
`ls is an alias for ...` if you have an alias. `command -v` prints just the
answer, which is easier to use in a script.

To see every match, use the form for your shell:

```sh
whence -a ls          # zsh
type -a ls            # bash
```

### 3. Run one line in a named shell

```sh
zsh -c 'printf "%s\n" "$ZSH_VERSION"'
bash -c 'printf "%s\n" "$BASH_VERSION"'
```

This is the quickest way to find out whether a difference comes from the shell
or from the program. The command inside the quotes is expanded by the new shell,
not by the one you are typing in.

### 4. Check whether this is a login shell

```sh
[[ -o login ]] && echo login || echo not-login       # zsh
shopt -q login_shell && echo login || echo not-login # bash
```

A login shell reads the login startup files, and an interactive shell that is
not a login shell reads a smaller set. Terminal opens a login shell for each new
window by default. Unverified: the default setting is part of Terminal, so it
needs a Terminal window on macOS 14 rather than a script.

### 5. Write and run a small script

```sh
cd "$(mktemp -d)"
printf '%s\n' '#!/bin/zsh' 'printf "shell: %s\n" "$0"' > hello.sh
chmod +x hello.sh
./hello.sh
zsh hello.sh
```

The `#!` line chooses the shell that runs the file, so `./hello.sh` uses zsh
whatever your login shell is. This script runs in a temporary directory, so
nothing outside it is touched.

## Variations

### macOS (BSD) versus GNU/Linux

The shell is not a BSD or GNU program in the usual sense, but the default shell
differs between the systems:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Login shell for new users | zsh | bash |
| Second shell installed | bash 3.2 at `/bin/bash` | often zsh, sometimes not |
| `/bin/sh` | bash 3.2 in POSIX mode | dash, or bash in POSIX mode |
| Shell options command | `setopt` in zsh, `shopt` in bash | `shopt` in bash, `setopt` in zsh |

A guide written for Linux assumes bash and often uses `shopt`, `[[ ]]` features
from bash 4 or later, or `$'...'` strings. Most of that works in zsh, but the
option names do not, and bash 4 features are missing from the bash that macOS
ships.

### zsh versus bash

The differences that change what you type are covered in
[bash versus zsh](../bash-vs-zsh.md). The short version:

- bash splits an unquoted variable on spaces; zsh does not split it by default.
- zsh numbers arrays from 1, bash from 0.
- an unmatched glob is an error in zsh and passed through literally in bash.
- options are named differently: `setopt null_glob` in zsh, `shopt -s nullglob`
  in bash.

## Common mistakes and safety

- **Reading `$SHELL` instead of the version.** It tells you the login shell in
  your user record. Use `$ZSH_VERSION` or `$BASH_VERSION` for the shell that is
  running the line.
- **Forgetting that the shell expands first.** Quotes, `$`, globs and `>` are
  handled before the program starts. A file named `*.txt` that is passed to a
  program has already been replaced by the matching names.
- **Writing a bash script for macOS without checking the version.** `/bin/bash`
  is 3.2. Features from bash 4 and later, such as `mapfile`, associative arrays
  and `globstar`, are not there.
- **Assuming an alias exists in a script.** bash does not expand aliases in a
  non interactive shell unless `shopt -s expand_aliases` is set. Use a function
  instead, in both shells.
- **Copying a bash option into zsh.** `shopt -s nullglob` fails in zsh, and
  `setopt null_glob` fails in bash. The error message names the command, not the
  shell, which makes it look like the option itself is wrong.
- **Pasting a long line that starts with `sudo`.** Read it first. The shell runs
  the expanded line, and a command substitution inside it runs before you see
  what the command will be.
- **Changing your login shell in a script.** Use `chsh` by hand, as described in
  [bash versus zsh](../bash-vs-zsh.md). A script that changes the login shell
  affects every future window.

## Related commands

- [bash versus zsh](../bash-vs-zsh.md) for the differences in more detail.
- [Quoting and escaping](quoting-and-escaping.md) for how the shell reads a
  line.
- [Startup files](startup-files.md) for the files a login shell reads.
- [Aliases and functions](aliases-and-functions.md) for names the shell defines
  itself.
- [type](../04-search/type.md) and [which](../04-search/which.md) for finding
  what a name resolves to.
- [BSD versus GNU](../bsd-vs-gnu.md) for the tools the shell starts.
