# xargs

Build and run commands from a list of arguments read on standard input.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
xargs [options] [command [initial-arguments]]
```

`xargs` reads items from standard input, splits them into arguments, and runs the
command with as many of them as fit. With no command, it runs `echo`, which is
handy for seeing what it would do. The input is split on whitespace and newlines
unless you choose another separator, and that default is the source of the
classic bug with file names that contain spaces.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-0` | Read null separated items, which is what `find -print0` produces. Handles spaces and newlines in names. |
| `-n n` | Pass at most n arguments per command. |
| `-J replstr` | Replace `replstr` in the command with the argument. The BSD spelling on macOS. |
| `-I replstr` | The GNU spelling of the same idea. Some macOS releases also accept it, unverified here. |
| `-p` | Print the command and ask before running it. |
| `-t` | Print the command before running it, without asking. |
| `-L n` | Pass at most n input lines per command. |
| `-s n` | Limit the command line to n bytes. |
| `-E eof` | Treat a line equal to `eof` as the end of input. |
| `-x` | Stop if the arguments do not fit in the size limit instead of splitting. |

## Examples

### 1. See what xargs would pass

```sh
printf 'one\ntwo\nthree\n' | xargs echo
```

Prints `one two three` on one line. This is the quickest way to check the
splitting before you put a real command at the end.

### 2. Run a command once per item

```sh
printf 'a.txt\nb.txt\n' | xargs -n 1 basename
```

`-n 1` starts `basename` once for each item, so you get one result per line
instead of everything on one line.

### 3. Handle file names with spaces

```sh
# Work in a temporary directory for this example.
find . -name '*.txt' -print0 | xargs -0 wc -l
```

`-print0` writes a null byte after each path, and `xargs -0` reads null separated
items. This is the combination that survives spaces, quotes and newlines in file
names. Without the two null flags, a file called `with space.txt` arrives as two
arguments and the command fails or, worse, acts on the wrong file.

### 4. Put each name in the middle of a command

```sh
# macOS spelling, one command per file.
find . -name '*.jpg' -print0 | xargs -0 -J % cp % backup/
```

`-J %` replaces every `%` in the command with the argument. Each file gets its
own `cp` run, which is slower than `-exec ... +` but easy to read and safe with
odd names.

On GNU systems the same idea is written `xargs -0 -I % cp % backup/`, and on
Linux the command below does the same job.

### 5. Confirm before running

```sh
printf 'old.log\n' | xargs -p rm
```

`-p` prints `rm old.log ?...` and waits for `y` or `n`. It is a reasonable last
check before a command that deletes, though it still runs whatever follows the
`?` if you answer `y`.

### 6. Limit the batch size

```sh
find . -type f -name '*.log' -print0 | xargs -0 -n 20 gzip
```

Compresses logs twenty at a time instead of all at once. Useful when a single
command with thousands of arguments would exceed the system limit.

## Variations

### macOS (BSD) versus GNU/Linux

- `-J` is the documented BSD way to replace a string in the command. GNU `xargs`
  uses `-I`. Prefer `-J` in scripts that must run on macOS, and check whether
  `-I` works on your release before relying on it there.
- `-0` works the same on both, and is the portable answer to spaces in names.
- GNU adds `-d` for an arbitrary delimiter and `-r` to skip running the command
  when the input is empty. The Apple build has neither. Note that both versions
  run the command once, with no arguments, when the input is empty; `echo` then
  prints a blank line, and a command that needs at least one argument may fail.
- The maximum command line length is set by the system and is large on both, so
  running into it usually means a very large tree rather than a normal one.

### zsh versus bash

`xargs` is an external program, so the shell only affects the input:

- zsh does not split unquoted variables into words. A loop over `$files` in zsh
  treats the whole value as one item, and piping it into `xargs` may be
  unnecessary or may send one long line. Use an array and `print -r` per element,
  or keep the list in a file and use `-0`.
- A null byte cannot be stored in a shell variable reliably in either shell.
  Generate the list with `find -print0` or `printf 'name\0'` straight into the
  pipe, rather than through a variable.
- `-p` prompts on standard error, so `xargs -p` inside a script with redirected
  output can appear to hang. It is meant for a person at a terminal.

## Common mistakes and safety

- The dangerous pattern is `... | xargs rm`. If the input is wrong, the wrong
  files are deleted, and there is no undo. Print the list first, then delete in a
  temporary directory, then delete for real.
- Names with spaces, quotes or newlines break default splitting. Use `-0` with a
  null separated producer, or `-J` with one item per line and `-L 1`.
- A command that expects one argument per run needs `-n 1` or `-J`. Otherwise it
  gets a batch, and a tool such as `mv` reads the batch as source and target,
  which silently moves things in the wrong direction.
- `xargs` runs the command even when the input is empty, unless you are on a GNU
  system and pass `-r`. A command that deletes based on its arguments can then
  behave unexpectedly.
- `-t` is the safe way to see the exact command lines that will run. Use it while
  building a pipeline, then remove it.

## Related commands

- [find](find.md) to produce the file list, especially with `-print0`
- [grep](grep.md) to filter lines before they reach `xargs`
- [mdfind](mdfind.md) when the list comes from Spotlight rather than the file
  system
- `wc` and `sort` for the common counting and ordering jobs at the end of a
  pipeline
