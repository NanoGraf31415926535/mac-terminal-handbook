# bash versus zsh on macOS

macOS has used zsh as the default login shell since Catalina (10.15). Before
that it was bash. Both shells are still installed, and most of what people type
works in either, which is why the difference surprises people at the worst
moment, usually inside a loop or a glob.

You can see which shell you are in:

```sh
echo "$SHELL"
echo "$ZSH_VERSION"
echo "$BASH_VERSION"
```

`$SHELL` is the login shell from your user record, not necessarily the shell in
the window you are typing in. Printing the version variables tells you what is
actually running.

## Which shell runs your script

The `#!` line decides. A script starting with `#!/bin/bash` runs in bash 3.2 on
macOS even when your terminal is zsh. A script starting with `#!/bin/sh` runs in
bash 3.2 in POSIX mode on macOS 14 (unverified on later releases). A script
starting with `#!/bin/zsh` runs in zsh.

That means a loop that works when you paste it into Terminal can fail when you
save it as a bash script, because bash 3.2 is old. It has no associative arrays,
no `mapfile`, no `${var,,}` for lowercasing, and no `globstar` option, so `**`
behaves like a single `*`.

## Startup files

| Shell | Files read for a login shell | Files read for other shells |
| --- | --- | --- |
| zsh | `/etc/zprofile`, `~/.zprofile`, `~/.zshrc`, `~/.zlogin` | `~/.zshrc` |
| bash | `/etc/profile`, `~/.bash_profile`, `~/.bash_login`, `~/.profile` | `~/.bashrc` |

Terminal opens a login shell, so on macOS your aliases and PATH belong in
`~/.zshrc` for zsh and `~/.bash_profile` for bash. A `~/.bashrc` alone is often
not read, which is a common reason an alias "does not work" for someone coming
from Linux. zsh reads `~/.zshrc` for both login and interactive shells, so one
file is enough there.

See the [shell category](10-shell/README.md) for the pages about dotfiles, and
[environment variables and PATH](10-shell/environment-and-path.md) for the PATH
itself.

## Arrays

Bash numbers array elements from 0. zsh numbers them from 1, and a bare `$array`
expands to all elements.

```sh
# bash
names=(ada grace alan)
echo "${names[0]}"     # ada
echo "${names[@]}"     # all three

# zsh
names=(ada grace alan)
echo "$names[1]"       # ada
echo "${names[@]}"     # all three
print -r -- "$names"   # also all three
```

zsh also ties the `path` array to `PATH`, so `path+=(/opt/homebrew/bin)` updates
`PATH` and the other way round. Bash has no such link.

## Word splitting

This is the difference that breaks the most scripts. In bash, an unquoted
variable is split on whitespace and each word is treated as a separate glob
pattern. In zsh, unquoted variables are not split by default.

```sh
files=$(printf 'one two\n')

# bash: two iterations
for name in $files; do echo "$name"; done

# zsh: one iteration, the whole string
for name in $files; do echo "$name"; done

# zsh: split explicitly when you want the bash behaviour
for name in ${(f)files}; do echo "$name"; done
```

The practical advice is the same in both shells: quote your variables, and use
arrays for lists. `for name in "$files"` is one item in both shells, and
`for name in "${files[@]}"` is the array form in both.

## Globbing

Both shells expand `*` and `?`. Recursive `**` differs:

```sh
# zsh: recursive by default
ls **/*.md

# bash 4 and later: needs the option
shopt -s globstar
ls **/*.md
```

Bash 3.2, the version on macOS, has no `globstar` at all, so `**` there means the
same as `*`.

When a pattern matches nothing:

```sh
# bash: passes the literal pattern to the command
echo *.nothing

# zsh: prints an error unless you change the option
echo *.nothing
# zsh: no matches found: *.nothing
```

To get the bash behaviour in zsh, use `setopt nonomatch`. To get a quiet empty
result, use `setopt null_glob`. The option names matter if you copy a script
between shells.

## echo and print

zsh's `echo` interprets backslash escapes by default, while bash's builtin does
not:

```sh
# zsh prints a tab
echo 'a\tb'

# bash prints the backslash and the t
echo 'a\tb'
```

For output you care about, use `printf`. It behaves the same in both shells and
does not depend on options:

```sh
printf '%s\n' 'a\tb'
```

zsh also has `print`, which is its own builtin, and `print -r --` is the way to
print a string without escape processing.

## Reading input

`read` takes different flags:

```sh
# bash
read -r -p 'Name: ' name

# zsh
read -r "?Name: " name
```

`read -r` is the safe form in both, because it stops backslashes from being
treated specially. zsh's `read` also does not split a line into several variables
the same way bash does unless you ask for it, so check any script that reads more
than one value per line.

## Tests and conditionals

`[ ]` and `[[ ]]` work in both, and `[[ ]]` is the safer one for strings. zsh
adds pattern matching inside `[[ ]]`:

```sh
# zsh only
if [[ $file == *.log ]]; then echo log; fi
```

That particular form also works in bash, but zsh accepts richer patterns and
qualifiers. `=~` regular expressions are available in both, with small
differences in quoting rules.

## Options

The two shells name their options differently, and a copied line will fail:

```sh
# bash
set -o pipefail
shopt -s nullglob

# zsh
setopt pipe_fail
setopt null_glob
```

Both have `set -e`, `set -u` and `set -x`, so those carry over.

One trap: in bash 3.2, `set -u` together with an empty `"$@"` reports an error.
Later bash versions and zsh handle it. If you write scripts that must run on
macOS bash 3.2, guard with `"${@:-}"` or avoid `-u` in that spot.

## Time, which and history

- `which` is a normal program in bash, but a builtin in zsh that also knows the
  shell's own hash table. Use `command -v` when you want a portable answer.
- `time` is a keyword in both, with a slightly different output format. For
  machine readable timings, `/usr/bin/time -p` behaves the same.
- `history` prints a numbered list in both, with different formatting. `fc -l` is
  the shared form for listing recent commands.

## Switching shells

```sh
chsh -s /bin/zsh
chsh -s /bin/bash
```

`chsh` asks for your password and changes your login shell. The change takes
effect in a new terminal window. `/etc/shells` lists the shells the system will
accept. This changes your user record, so it is not something to do inside a
script unattended.

## Running the other shell for one command

```sh
bash -c 'for f in *.txt; do echo "$f"; done'
zsh -c 'for f in *.txt; do echo "$f"; done'
```

This is the quickest way to check whether a difference you are seeing comes from
the shell rather than from the command. zsh also has `emulate sh` and
`emulate bash` for a closer match inside an interactive session, which is useful
when testing a script by hand.

## What is unverified on this page

- The exact startup files read by `/bin/sh` and by non standard shell
  invocations on the newest macOS releases.
- The precise `read` splitting rules in zsh for multiple variables. Test the line
  you depend on with both shells.
- Output formatting details of `history` and `time`, which change between
  releases.

For the command side of the same question, read
[BSD versus GNU](bsd-vs-gnu.md). For shell pages, see the
[shell category](10-shell/README.md).
