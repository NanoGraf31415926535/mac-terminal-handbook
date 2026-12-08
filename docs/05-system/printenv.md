# printenv

Print the value of one environment variable, or of all of them.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
printenv
printenv name
```

With no argument, `printenv` prints every variable in the environment. With a
name, it prints that variable's value and exits 0, or prints nothing and exits 1
when the variable is not set.

## Common flags and options

| Flag | What it does |
| --- | --- |
| none | The macOS version takes only variable names, no options. |

Some shells provide a builtin with the same name. The macOS program is
`/usr/bin/printenv`, and it reads the environment it was given, not the shell's
own variables.

## Examples

### 1. One variable

```sh
printenv HOME
```

```text
/Users/alex
```

The value is printed with no label. That makes the command easy to use in a
command substitution: `home=$(printenv HOME)`.

### 2. A variable that may be missing

```sh
if printenv EDITOR >/dev/null; then
  echo "EDITOR is set to $(printenv EDITOR)"
else
  echo "EDITOR is not set"
fi
```

The output is discarded for the test and the status is what matters. This is
the clean way to check for a variable without `[ -z "$EDITOR" ]`, which also
returns true for an empty value.

### 3. All of them, sorted

```sh
printenv | sort
```

`printenv` on its own prints the environment, but the order is not sorted and
can change between runs. Piping to `sort` gives a stable list, which is easier
to compare between two machines.

### 4. Look at PATH one entry per line

```sh
printenv PATH | tr ':' '\n'
```

`PATH` is a single string with a colon between directories. Replacing the
colons with newlines turns it into a list, which is much easier to read when a
command is being found in the wrong place. The same trick works in bash and
zsh.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Print all | `printenv` | `printenv` |
| Print one | `printenv NAME` | `printenv NAME` |
| Null separated | not available | `printenv -0` |
| Exit status for a missing name | 1 | 1 |

The macOS version takes no options. GNU adds `-0` for null separated output and
`--help`, `--version` and the usual long forms. Do not use `printenv -0` in a
script that must run on macOS (unverified for any Apple build that adds it).

### zsh versus bash

`printenv` is a program, so both shells see the same environment. It cannot
print a shell variable that was never exported, a shell function, or an alias.
For those, use `echo "$name"`, `typeset -f` or `alias`. zsh also has its own
`printenv` builtin in some configurations; `command printenv` forces the
program if you need to be certain.

## Common mistakes and safety

- `printenv NAME` prints nothing and exits 1 when the variable is unset. An
  empty value exits 0 and prints a blank line. Those are different results, and
  a script that only looks at the output cannot tell them apart.
- A variable set in your shell but not exported is invisible to `printenv`.
  Add `export` when you want child processes to see it.
- `printenv PATH` is a string, not a list. Do not split it on spaces; the
  separator is a colon.
- `printenv` can print tokens and other secrets that were placed in the
  environment. Look before you share the output.
- The program is `/usr/bin/printenv`; a shell function with the same name can
  take precedence. Use `command printenv` or the full path when it matters.

## Related commands

- [env](env.md) to print the environment and to run a command with changes.
- [id](id.md) and [whoami](whoami.md) for the account identity.
- [date](date.md) and [cal](cal.md) for the time and calendar.
- [bash versus zsh](../bash-vs-zsh.md) for exported and unexported variables.
- [manual checks](../manual-checks.md) for checks that need a real Mac.
