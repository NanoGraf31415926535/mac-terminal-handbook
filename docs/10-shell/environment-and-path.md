# Environment variables and PATH

Environment variables are named values that programs read, and `PATH` is the one
that decides where the shell looks for a command.

**Checked on:** written for macOS 14 with zsh. The patterns were run with bash 5 on Linux, and the zsh behaviour comes from the zsh manual; anything that needs a Terminal window, a login session or the macOS default files is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
name=value
export name=value
unset name
PATH="$PATH:/new/directory"
path+=(/new/directory)
name=value command
```

An assignment with no command sets a shell variable. `export` marks it so that
programs started from this shell receive a copy. `name=value command` sets the
variable for that one command only.

## Common flags and options

| Form | What it does |
| --- | --- |
| `name=value` | Set a shell variable in this session. |
| `export name` | Mark an existing variable for child processes. |
| `export name=value` | Set and mark it in one step. |
| `unset name` | Remove it from this session. |
| `printenv name` | Print one exported variable. |
| `env` | Print all exported variables. |
| `env name=value command` | Run one command with that variable set. |
| `env -u name command` | Run one command without that variable. |
| `PATH=...` | Replace the search path. |
| `path+=(...)` | zsh only: append to the `path` array, which is tied to `PATH`. |

`PATH` holds directories separated by colons. The shell tries them from left to
right and runs the first program with the requested name.

## Examples

### 1. Read a variable

```sh
echo "$HOME"
printenv HOME
```

`echo` reads a shell variable. `printenv` reads only exported variables, which
are the ones child programs see. `HOME` is exported, so both print the same
path.

### 2. Set one for this session

```sh
EDITOR=nano
echo "$EDITOR"
printenv EDITOR
```

The `echo` prints `nano`, and `printenv` prints nothing, because the variable is
not exported yet. Then:

```sh
export EDITOR=nano
printenv EDITOR
```

Now programs started from this shell receive `EDITOR`. The value is gone when
you close the window.

### 3. Read PATH as a list

```sh
echo "$PATH"
echo "$PATH" | tr ':' '\n'
```

The first form prints one long line. The second replaces each colon with a
newline so you can see the order. The first directory that holds a program wins.

### 4. Find every copy of a program

```sh
command -v python3
which -a python3
```

`command -v` prints the one the shell would run. `which -a` prints every copy it
can find in `PATH`. That difference is the usual explanation for a tool that
runs an older version than the one you installed.

### 5. Add a directory for this session

```sh
PATH="$PATH:/opt/homebrew/bin"
echo "$PATH" | tr ':' '\n'
```

This appends the directory, so existing entries keep their place. To put a
directory first, put it before `$PATH`:

```sh
PATH="/opt/homebrew/bin:$PATH"
```

On Apple silicon, Homebrew installs into `/opt/homebrew`. On Intel Macs the
prefix is `/usr/local`. Check with `brew --prefix` rather than guessing.

The zsh array form does the same thing, since `path` and `PATH` are linked:

```sh
path+=(/opt/homebrew/bin)
print -l $path
```

`path+=` appends to the end. Use `path=(/opt/homebrew/bin $path)` to put it
first.

### 6. Make it last

Add the line to `~/.zshrc` so a new shell starts with it. Copy the file first, so
there is something to go back to:

```sh
cp ~/.zshrc ~/.zshrc.backup
printf '%s\n' 'export PATH="/opt/homebrew/bin:$PATH"' >> ~/.zshrc
```

Then open a new Terminal window, or read the file into the current shell with
`. ~/.zshrc`. Unverified: the startup order and the effect in a new Terminal
window need a login session on macOS 14. See
[startup files](startup-files.md) for which file to edit.

## Variations

### macOS (BSD) versus GNU/Linux

The shell owns these variables, so the syntax is the same on both systems. What
differs is the default content:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Default shell | zsh | bash |
| System wide list of path entries | `/etc/paths` and `/etc/paths.d` | `/etc/environment`, `/etc/profile` |
| Homebrew prefix | `/opt/homebrew` on Apple silicon, `/usr/local` on Intel | `/home/linuxbrew/.linuxbrew` |
| Read the system list | `cat /etc/paths` | `cat /etc/environment` |

`/etc/paths` is a macOS file, read by the login machinery rather than by zsh
itself. Unverified: the exact order on your Mac depends on `/etc/paths` and
`/etc/paths.d`, which were not read on macOS 14 in this environment. Use
`cat /etc/paths` to see yours.

### zsh versus bash

Both shells use `export` and both keep `PATH` as a colon separated string. The
differences:

- zsh ties the `path` array to `PATH`, so `path+=(...)` is enough. bash has no
  such link, so use `PATH="$PATH:..."` and `export PATH` is not needed because
  `PATH` is already exported.
- zsh reads `~/.zshrc` for every interactive shell. bash reads
  `~/.bash_profile` for a login shell and `~/.bashrc` only for other interactive
  shells, which is why a `PATH` line in `~/.bashrc` often seems to do nothing on
  macOS.
- `~/.zprofile` is read before `~/.zshrc` in a login shell, so a variable that
  must exist for the whole session belongs there. A graphical application
  started from Finder or the Dock reads neither file: it gets the environment
  that macOS gives every application, not the one in your Terminal window.

## Common mistakes and safety

- **Replacing PATH instead of extending it.** `PATH=/opt/homebrew/bin` removes
  `/usr/bin`, and then `ls`, `grep` and almost everything else stops being
  found. Always include `$PATH`.
- **Spaces around the equals sign.** `PATH = "$PATH:/new"` runs a command called
  `PATH` with two arguments. The shell reports `command not found`, not a syntax
  error about the assignment.
- **Expecting the change to persist.** An assignment lasts for the session. Only
  a line in a startup file survives a new window.
- **Putting the current directory in PATH.** An entry of `.` means a program in
  whatever directory you are in can run instead of the real one. Do not add it.
- **Prepending an untrusted directory.** The first match wins, so a directory
  you do not control can shadow `ls`, `git` or `sudo`. Append when you can, and
  check with `command -v` afterwards.
- **Exporting secrets.** Every child process inherits exported variables, and
  some programs print their environment in error reports. Do not put tokens in
  `~/.zshrc`.
- **Editing the wrong startup file.** On macOS, zsh reads `~/.zshrc` for
  interactive shells. Put shell settings there, and use `~/.zprofile` for things
  that must run once at login.
- **`sudo` and the environment.** `sudo` keeps `PATH` on macOS but drops most
  other variables. A command that works in your shell can fail under `sudo`
  because its variable is gone.
- **A PATH entry that does not exist.** It is harmless but hides a typo. A
  missing directory in `PATH` never causes an error, only a command that is not
  found later.

## Related commands

- [env](../05-system/env.md) and [printenv](../05-system/printenv.md) for
  reading variables.
- [which](../04-search/which.md) for the first match in `PATH`.
- [Startup files](startup-files.md) for where to put these lines.
- [Aliases and functions](aliases-and-functions.md) for names defined by the
  shell.
- [What a shell is](what-a-shell-is.md) for how a command line is expanded.
- [bash versus zsh](../bash-vs-zsh.md) for the shell differences.
