# Aliases and functions

An alias is a short name for a command line, and a function is a small piece of
shell code with a name.

**Checked on:** written for macOS 14 with zsh. The patterns were run with bash 5 on Linux, and the zsh behaviour comes from the zsh manual; anything that needs a Terminal window, a login session or the macOS default files is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
alias ll='ls -l'
alias
unalias ll
name() {
  command
}
```

An alias is text substitution: when the first word of a command matches an
alias, the shell replaces it with the stored text and reads the line again. A
function is a block of commands that the shell runs with its own arguments. Both
live only in the shell where you define them, so a line in a startup file is
what makes them last.

## Common flags and options

| Form | What it does |
| --- | --- |
| `alias name='command'` | Define an alias. |
| `alias` | List all aliases. |
| `alias name` | Print one alias. |
| `unalias name` | Remove it. |
| `unalias -a` | Remove all of them in this shell. |
| `name() { ...; }` | Define a function. |
| `local name=value` | Keep a variable inside the function. |
| `"$@"` | Pass all arguments on unchanged. |
| `return 1` | End the function with an exit status. |
| `unfunction name` | zsh: remove a function. |
| `unset -f name` | bash: remove a function. |
| `command name` | Run the real command, bypassing an alias or function. |
| `builtin name` | Run the shell builtin of that name, bypassing a function. |
| `type name` | Show what the name means now. |

## Examples

### 1. Define an alias

```sh
alias ll='ls -l'
ll
```

The quotes matter. Without them, the shell splits `ls -l` into two words and
tries to run `-l` as a command. After the alias is defined, `ll` on its own line
runs `ls -l`, and `ll /tmp` runs `ls -l /tmp`.

### 2. List and remove aliases

```sh
alias ll
alias | head -n 5
unalias ll
```

`alias ll` prints one line, in the form `ll='ls -l'`. `alias` with no argument
prints every alias in the shell, including the ones from the system startup
files. `unalias ll` removes yours for this session.

### 3. See what a name means now

```sh
type ll
type ls
command -v ll
```

`type` answers the question directly: `ll is an alias for ls -l`, or
`ls is /bin/ls`. This is the first command to run when a name behaves
differently from what you expect. See [type](../04-search/type.md) for the
details.

### 4. Write a function with arguments

```sh
greet() {
  local name="$1"
  printf 'Hello, %s\n' "$name"
}
greet Ada
```

`local` keeps `name` inside the function, so a variable with the same name in
your shell is not changed. `"$1"` is the first argument. Quoting it keeps spaces
in one piece.

### 5. A function that does two steps

```sh
cd "$(mktemp -d)"
mkcd() {
  mkdir -p "$1" && cd "$1"
}
mkcd demo
pwd
```

`&&` runs `cd` only if `mkdir` succeeded. The function runs in the current
shell, so the directory change stays after it returns. The example makes and
enters a `demo` directory inside a fresh temporary directory, so nothing in
your own folders changes.

### 6. Use all the arguments

```sh
count_files() {
  local dir="${1:-.}"
  find "$dir" -type f | wc -l
}
count_files /tmp
```

`${1:-.}` uses `.` when the first argument is missing. `"$@"` is the form to use
when the function passes its arguments to another command:

```sh
backup() {
  cp "$1" "$1.backup"
}
backup notes.txt
```

### 7. Make it last

Put the definition in `~/.zshrc` for zsh, or `~/.bash_profile` for bash. Copy
the file first:

```sh
cp ~/.zshrc ~/.zshrc.backup
printf '%s\n' "alias ll='ls -l'" >> ~/.zshrc
```

Unverified: the effect in a new Terminal window needs a login session on macOS
14. See [startup files](startup-files.md) for which file to edit.

## Variations

### macOS (BSD) versus GNU/Linux

Aliases and functions are shell features, so the syntax is the same on both
systems. The differences are in the commands people put inside them:

| Task | macOS 14 | GNU/Linux |
| --- | --- | --- |
| Colour for `ls` | `alias ls='ls -G'` | `alias ls='ls --color=auto'` |
| Colour for `grep` | `grep --color=auto` works | `grep --color=auto` |
| Page long output | `alias less='less -R'` | same |
| Default shell | zsh | bash |

`ls -G` is the BSD flag for colour. `ls --color` is the GNU flag and is not the
macOS form. A copied Linux alias can therefore fail on a Mac, or do nothing.

### zsh versus bash

| Task | zsh | bash 3.2 |
| --- | --- | --- |
| Define a function | `name() { ...; }` | `name() { ...; }` |
| Remove a function | `unfunction name` | `unset -f name` |
| List functions | `functions` | `declare -f` |
| Alias in an interactive shell | works | works |
| Alias in a script | works | only with `shopt -s expand_aliases` |
| Alias in the same line as its definition | not expanded | not expanded |

zsh expands aliases in scripts as it reads them, which bash does not do by
default. That difference is a good reason to use a function in anything you save
as a script: a function works the same way in both shells.

## Common mistakes and safety

- **An alias with no quotes.** `alias ll=ls -l` sets `ll` to `ls` and then runs
  `-l` as a command. Use single quotes around the whole command line.
- **Expecting an alias in a script.** bash does not expand aliases in a non
  interactive shell. A script that works in your window can fail when run from
  another script or from `cron`.
- **An alias that hides the real command.** `alias ls='ls -l'` changes the
  output of every use of `ls` in that shell, including commands that parse it.
  Use `command ls` or `\ls` to reach the real program, or give the alias a
  different name such as `ll`.
- **A function with the same name as a command.** If the function needs the
  original, call it with `command`. A function that calls itself without
  `command` recurses until the shell stops it.
- **Forgetting to quote `"$@"`.** Without quotes, arguments with spaces are
  split into several arguments. `"$@"` keeps each one whole.
- **Forgetting `local`.** A function writes into the caller's variables unless
  the variable is local, which can break a loop in the same shell.
- **Putting a function in a script file and calling it from elsewhere.** A
  function exists only in the shell that defined it, and child processes do not
  inherit it. Save the code as a script, or load the file with `. file`.
- **An alias with a trailing space.** A space after the alias value asks the
  shell to expand the next word as an alias too. It is rarely what a beginner
  wants, and the behaviour differs between shells.
- **Copying a function from the internet.** A function runs with your
  permissions. Read it, and check for `rm`, `sudo` or a download that you did
  not expect before you add it to a startup file.
- **Editing a startup file with an error in it.** A broken function in
  `~/.zshrc` prints an error in every new window. Keep a backup, and load the
  file with `. ~/.zshrc` to see the error immediately.

## Related commands

- [Startup files](startup-files.md) for where definitions belong.
- [Quoting and escaping](quoting-and-escaping.md) for the quotes in an alias.
- [Environment variables and PATH](environment-and-path.md) for variables a
  function reads.
- [type](../04-search/type.md) and [which](../04-search/which.md) for finding
  what a name means.
- [What a shell is](what-a-shell-is.md) for builtins and external programs.
- [bash versus zsh](../bash-vs-zsh.md) for the shell differences.
