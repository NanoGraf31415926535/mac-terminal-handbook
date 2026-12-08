# type

Tell you how the shell would interpret a command name.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

`type` is a shell builtin, so it knows about aliases, functions and builtins as
well as programs in `PATH`. When a command does not do what you expect, `type` is
usually the fastest way to find out why: something earlier in the lookup order is
answering to that name.

## Syntax

```sh
type [-a] [-t] name ...
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-a` | Show every definition, not only the first. |
| `-t` | Print one word: `alias`, `keyword`, `function`, `builtin` or `file`. |
| `-p` | Print only the path of a file, if there is one. Available in bash; zsh support is unverified. |
| `-P` | Force a `PATH` search even if an alias or function exists. Bash only. |

## Examples

### 1. Ask what a name means

```sh
type ls
```

In zsh the answer may be `ls is an alias for ls -G`. In bash it is usually
`ls is hashed (/bin/ls)` or `ls is /bin/ls`. Either way you learn whether a file
runs or something else steps in first.

### 2. See every definition

```sh
type -a echo
```

Prints the shell builtin, then any external `echo` in `PATH`. This is a good
example of a name with more than one meaning, and it explains why `echo` can
behave differently in a script and at the prompt.

### 3. Get a value for a script

```sh
if [ "$(type -t grep)" = "file" ]; then
  echo "grep is an external command"
fi
```

`-t` prints one word instead of a sentence, so it is the form to compare in a
script. In bash and zsh the words are the same, but check on your shell before
depending on this in a portable script.

### 4. Confirm that cd is a builtin

```sh
type cd
```

Prints `cd is a shell builtin`. That is why `cd` changes the directory of your
current shell, while an external program could not do that: a child process
cannot change its parent's working directory.

### 5. Find which definition an alias hides

```sh
type -a python3
```

If the first line says `python3 is an alias for ...`, the alias wins even when a
newer interpreter is later in `PATH`. Removing the alias from your shell startup
file, or calling `/usr/bin/python3` by full path, is the fix.

## Variations

### macOS (BSD) versus GNU/Linux

`type` is a shell builtin on both, so it is not a BSD versus GNU question. The
difference is which shell you are in:

- bash's `type` prints `name is /path`, `name is a shell builtin` and similar
  sentences, and supports `-P`.
- zsh's `type` is a synonym for `whence -v`. It knows about aliases, functions,
  builtins, hashed commands and reserved words, and its output has its own
  wording.

GNU systems have no separate `type` program, and neither does macOS. If you run
`type` from a script with `#!/bin/sh`, you get the builtin of that shell, which on
macOS is bash in POSIX mode.

### zsh versus bash

- zsh resolves names in this order: alias, function, builtin, hashed command,
  then `PATH`. `type -a` shows the whole chain.
- bash resolves aliases first, then functions, builtins, and `PATH`. Its `type -a`
  also shows the chain, but the labels and wording differ.
- zsh's `type` can also report a command that was hashed from an earlier `PATH`,
  which is why the answer can be stale after you edit your startup files. `hash
  -r` clears that.
- Output is for humans. For a machine readable answer that works in both shells,
  `command -v name` prints a path, and `type -t name` prints the kind.

## Common mistakes and safety

- Do not parse the sentence that `type` prints. Use `type -t` or `command -v`.
- In an interactive zsh, an alias from your startup file can be the reason a
  command behaves differently from the same line in a script, where aliases are
  not expanded. `type` makes that visible.
- `type` only reports the current shell. A different shell window, a script with
  a different shebang, and `sudo` can all resolve the same name differently.
- `type` is read only, so there is nothing destructive here.

## Related commands

- [which](which.md) for the path lookup alone
- [whereis](whereis.md) for a fixed search of standard directories
- [man](man.md) to read the documentation of the command you found
- `alias` output, and your shell startup file, for where an alias comes from
- `echo $PATH` for how the search path is built
