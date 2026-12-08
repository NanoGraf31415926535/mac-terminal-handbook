# which

Print the path of the program that a command name would run.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

`which` searches the directories in your `PATH`, in order, and prints the first
match. It is a small external program, not part of the shell, so it knows nothing
about aliases, functions or builtins.

## Syntax

```sh
which [-a] [-s] name ...
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-a` | Print every match in `PATH`, not only the first. |
| `-s` | Print nothing and report through the exit status. Useful in a script. |

## Examples

### 1. Find where a command lives

```sh
which git
```

Prints something like `/usr/bin/git`. If git came from Homebrew, you may instead
see `/opt/homebrew/bin/git` on Apple silicon or `/usr/local/bin/git` on Intel.
That difference alone explains many "wrong version" problems.

### 2. See every copy in PATH

```sh
which -a python3
```

Prints every `python3` found in `PATH`, in the order the shell would try them.
The first line is the one that runs. Comparing this list with `python3
--version` is the quickest way to understand which install you are using.

### 3. Use the exit status in a script

```sh
if which -s brew; then
  echo "Homebrew is installed"
fi
```

`-s` keeps the output clean. The command returns 0 when at least one match was
found and 1 when none was.

### 4. Check several commands at once

```sh
which -a sh bash zsh
```

Prints one block per name. A missing name prints `name not found` on standard
error and does not stop the others, which makes this a fast inventory of a
machine.

### 5. Catch an alias that hides the real command

```sh
which ls
type ls
```

In zsh, `which ls` may answer `ls: aliased to ls -G`, because zsh has a builtin
`which` that knows about aliases. In bash, `which` is the external program and
prints `/bin/ls`, even when an alias is in effect. Running `type ls` as well
shows the full picture.

## Variations

### macOS (BSD) versus GNU/Linux

The Apple `which` is a very small program with `-a` and `-s` only. GNU which,
which many Linux distributions install, adds long options such as `--version`,
`--skip-alias` and `--read-alias`, and some distributions ship a shell function
or an alias instead of the program. Do not build a script on the GNU long
options if the script should run on macOS.

The portable answer to "where is this command" is `command -v name`. It is a
shell builtin, it exists in sh, bash and zsh, and it follows the shell's own rules
for aliases and functions.

### zsh versus bash

- In zsh, `which` is a builtin that reports aliases and functions as well as
  files. In bash, `which` is `/usr/bin/which` and only looks at `PATH` and the
  files there.
- In zsh, `which -a` lists all matches including aliases; in bash, `which -a`
  calls the external program and lists files only.
- The shell keeps a hash table of command locations. After you install a new
  version, `which` can still print the old path until you run `hash -r` or open a
  new shell.

## Common mistakes and safety

- `which` does not see aliases in bash and does not see shell functions in
  either shell, so "which says /usr/bin/foo" does not mean that typing `foo`
  runs that file. Use `type foo` for the full answer.
- `which` follows `PATH` order, not your intent. Two installs of the same tool
  is the normal reason a command runs an old version.
- In zsh, the builtin `which` output is meant for people. Parsing it in a script
  works until it does not; use `type -t` or `command -v` when you need a value.
- `which` is read only, so there is nothing destructive here.

## Related commands

- [type](type.md) for the shell's own view, including aliases and functions
- [whereis](whereis.md) for a search of the standard directories rather than
  `PATH`
- [man](man.md) to read the page of the command you found
- `echo $PATH` for the directories that `which` searches
