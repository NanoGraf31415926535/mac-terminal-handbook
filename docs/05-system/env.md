# env

Print the environment, or run a command with a changed environment.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
env
env name=value [name=value ...] command [argument ...]
env [-i] [-u name] [-P path] [-S string] [name=value ...] command
```

With no arguments, `env` prints every variable in the environment, one
`name=value` pair per line. With a command, it sets the assignments for that
command only and then runs it.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `name=value` | Set a variable for the command that follows. |
| `-i` | Start with an empty environment. |
| `-u name` | Remove this variable before running the command. |
| `-P path` | Search this path for the command instead of `PATH`. |
| `-S string` | Split one string into several arguments. |
| `-v` | Print what `env` is doing. |

Options are recognised only before the first `name=value` assignment. After
that, everything is passed to the command.

## Examples

### 1. Print the environment

```sh
env
```

Prints the variables this process received. The order is not sorted, and it can
differ between runs. `env | sort` gives a stable order, and
[printenv](printenv.md) prints the same list.

### 2. Run one command with a variable

```sh
env EDITOR=nano git commit
```

The assignment applies to `git` and to anything it starts. It does not change
the parent shell, so the next command sees the old value. This is the clean way
to override a setting for one run without editing a startup file.

### 3. Start from an empty environment

```sh
env -i PATH=/usr/bin:/bin HOME="$HOME" /bin/sh -c 'echo "$PATH"'
```

`-i` drops every inherited variable, including `PATH`, so the command can fail
to find ordinary programs unless you set `PATH` yourself. The explicit `HOME`
is needed by many tools that write to a home directory. Use this in a test when
you want to be sure the result does not depend on your own environment.

### 4. Remove one variable

```sh
env -u http_proxy curl -s -o /dev/null -w '%{http_code}\n' https://example.com
```

`-u` removes the variable for this command only. This is how you test a request
without a proxy setting that is in your shell, without unsetting it and
forgetting to set it again. The request needs network access.

### 5. Split a string into arguments

```sh
env -S '/bin/echo one two three'
```

`-S` splits its argument into words before it looks for the command, so this
runs `/bin/echo` with three arguments. It is useful when a command line has
been stored as one string. In everyday use it is easier to write the command
directly, because the splitting rules are `env`'s own and not the shell's.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Print the environment | `env` | `env` |
| Empty environment | `env -i` | `env -i` |
| Remove a variable | `env -u name` | `env -u name` |
| Split a string | `env -S string` | `env -S string` |
| Verbose | `env -v` | `env -v` |
| Unbuffered output | not available | `env --unset=name` and long options |

The common forms are the same. GNU `env` also accepts long options such as
`--ignore-environment` and `--chdir`, which macOS does not. A script that runs
on both should use the short forms.

### zsh versus bash

`env` is a program, so both shells run it the same way. The assignment syntax is
the part to watch. In zsh, `VAR=value` on its own line sets a shell variable,
and `export VAR=value` puts it in the environment. In bash the same is true.
`env VAR=value command` bypasses the shell variable entirely and works in both.

zsh's `path` array is tied to `PATH`, so changing one changes the other. Bash
has no such link. That matters if you set `PATH` in a zsh startup file and then
wonder why `path` also changed.

## Common mistakes and safety

- `env VAR=value` without a command prints the environment and ignores the
  assignment for your shell. The assignment is only for the command that
  follows, and with no command there is nothing to run.
- `env -i` without a `PATH` makes most commands fail with "command not found".
  Set `PATH` explicitly if you use `-i`.
- `env` shows only exported variables. A shell variable that was never exported
  is invisible to `env`, even though `echo "$name"` works in the shell.
- Environment values are plain strings. Do not put secrets in a variable you
  expect to be private: any process you start can read it, and it can appear in
  a crash report or a log.
- Changing `PATH` for one command with `env PATH=...` is not the same as adding
  a directory to the front of `PATH`. Write the whole value, including the old
  one, or use `PATH="$PATH:/new/dir"` in the shell.
- `env` with no command can print values you would rather not share, such as
  tokens placed in the environment. Read the output before pasting it.

## Related commands

- [printenv](printenv.md) for printing one variable or all of them.
- [id](id.md) and [whoami](whoami.md) for the account identity.
- [date](date.md) for the time, which is often set through the environment.
- [history](history.md) and [jobs](jobs.md) for the shell's own state.
- [bash versus zsh](../bash-vs-zsh.md) for the shell variables that are not
  exported.
