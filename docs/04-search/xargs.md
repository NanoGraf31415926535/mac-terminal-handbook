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
| `-J replstr` | Put the input where this marker argument stands, instead of at the end. BSD spelling on macOS, and the marker must be a whole argument. |
| `-I replstr` | Replace `replstr` inside the command arguments, one input line per run. Also on macOS, with a 255 byte limit per replaced argument. |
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
# macOS spelling. The marker must be a separate argument.
find . -name '*.jpg' -print0 | xargs -0 -J % cp % backup/
```

`-J %` moves the input to the place where the `%` argument stands, instead of
appending it at the end. It does not run the command once per item: the whole
list goes to one `cp`, which is why `cp` receives many source files and one
destination directory. The marker has to be a distinct argument; `-J` does not
recognize a `%` that sits inside a quoted word such as `"item %"`.

To run the command once per item with the replacement inside the arguments, use
`-I %`. BSD `-I` limits each replaced argument to 255 bytes, so a very long
path is left unreplaced; `-J` does not have that limit.

On GNU systems the replacement spelling is `-I %`, and `-J` is not available.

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

- `-J` places the input where a distinct marker argument stands, and it does
  not change how many items go into one command. GNU `xargs` has no `-J`.
- `-I` replaces the marker inside the arguments and runs the command once per
  input line. Both macOS and GNU have it, but the BSD version limits each
  replaced argument to 255 bytes.
- `-0` works the same on both, and is the portable answer to spaces in names.
- GNU adds `-d` for an arbitrary delimiter and `-r` to skip running the command
  when the input is empty. The Apple build has neither. Empty input itself is
  not portable: BSD `xargs` runs the command zero times, while GNU runs it once
  with no arguments unless you pass `-r`. Test the empty case before a pipeline
  depends on it.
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
  null separated producer, or `-I` with one item per line.
- A command that expects one argument per run needs `-n 1` as well as `-I` or
  `-J`. `-J` alone still passes the whole batch in one command, and a tool such
  as `mv` then reads the batch as source and target, which silently moves things
  in the wrong direction.
- Empty input is not portable. BSD `xargs` runs nothing, while GNU runs the
  command once with no arguments unless you pass `-r`. A command that deletes
  based on its arguments can then behave unexpectedly.
- `-t` is the safe way to see the exact command lines that will run. Use it while
  building a pipeline, then remove it.

## Related commands

- [find](find.md) to produce the file list, especially with `-print0`
- [grep](grep.md) to filter lines before they reach `xargs`
- [mdfind](mdfind.md) when the list comes from Spotlight rather than the file
  system
- `wc` and `sort` for the common counting and ordering jobs at the end of a
  pipeline
