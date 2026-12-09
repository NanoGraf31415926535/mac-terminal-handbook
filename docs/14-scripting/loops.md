# Loops

Run the same block of commands once for each item, or until a test says stop.

**Checked on:** written for macOS 14 (Sonoma) with zsh 5.9 and the bash 3.2 that ships as /bin/bash. The examples were run with bash and zsh on Linux in a temporary directory; the macOS specific behaviour comes from the macOS 14 manual pages and is marked unverified where it could not be confirmed, and anything that needs the macOS default files is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
for name in one two three; do
  printf '%s\n' "$name"
done

for file in *.txt; do
  printf '%s\n' "$file"
done

while IFS= read -r line; do
  printf '%s\n' "$line"
done < list.txt

until [ -f ready ]; do
  sleep 1
done
```

`for` takes a list and runs the body once per item. The list can be words you
write, a glob the shell expands, or the output of a command. `while` runs the
body while its test succeeds, and `until` runs it while the test fails. Both
read their input from a file or a pipe unless you send the loop elsewhere.

## Common flags and options

| Form | What it does |
| --- | --- |
| `for x in a b c; do ...; done` | Once per word in the list. |
| `for f in *.txt; do ...; done` | Once per file the glob matches. |
| `for ((i = 0; i < 3; i++)); do ...; done` | Counts, in bash and in zsh. |
| `while read -r line; do ...; done < file` | Once per line, with the file opened once. |
| `while IFS= read -r line` | Keep the leading and trailing whitespace of each line. |
| `until test; do ...; done` | Until the test succeeds. |
| `break` | Leave the loop now. |
| `continue` | Skip to the next item. |
| `shift` | Drop the first argument, which is how a loop walks `"$@"`. |

`read -r` stops the shell from treating a backslash as an escape, and `IFS=`
stops it from trimming leading and trailing spaces. Both belong in almost every
line loop: a path can start with a space, and a line can end with a backslash.

## Examples

### 1. Loop over a list you write

```sh
cd "$(mktemp -d)"
for step in one two three; do
  printf 'step %s\n' "$step"
done
```

This runs in a temporary directory. The list is split into three words before
the loop starts, and the body runs three times. The quotes around `"$step"` keep
each value whole. A list you write in the script is the safest kind of loop,
because you know how many items it has.

### 2. Loop over the files a glob matches

```sh
cd "$(mktemp -d)"
touch 'one file.txt' two.txt notes.md
for file in *.txt; do
  printf 'text file: %s\n' "$file"
done
```

This runs in a temporary directory. The shell expands `*.txt` before `for` runs,
so the loop sees two items, one of which has a space in its name. This is the
form to use instead of `for file in $(ls)`, which breaks on spaces and on
newlines in names. A glob also skips hidden files, so `*.txt` does not match
`.hidden.txt`.

### 3. Count with a C style loop

```sh
cd "$(mktemp -d)"
for ((i = 1; i <= 3; i++)); do
  printf 'round %s\n' "$i"
done
```

The three parts inside `(( ))` are start, condition and step, and the body runs
for `1`, `2` and `3`. bash 3.2 and zsh both accept this form, and POSIX `sh`
does not, so a script with `#!/bin/sh` should use `while` with a counter instead.
For a simple range, `for n in 1 2 3` or `for n in {1..3}` is easier to read.

### 4. Read a file line by line

```sh
cd "$(mktemp -d)"
printf '  indented\nplain line\n' > list.txt
count=0
while IFS= read -r line; do
  count=$((count + 1))
  printf '%s: [%s]\n' "$count" "$line"
done < list.txt
printf 'total: %s\n' "$count"
```

This runs in a temporary directory. The redirect `< list.txt` opens the file once
and feeds the loop, and the loop itself runs in the current shell, so `count`
still has its value after `done`. The first line keeps its two leading spaces
because of `IFS=`, and the last line prints `total: 2`. A file whose final line
has no newline is still read, but the loop body sees that last line once, as you
would expect.

### 5. The pipe that loses the count

```sh
cd "$(mktemp -d)"
printf 'a\nb\n' > list.txt
count=0
printf 'a\nb\n' | while IFS= read -r line; do
  count=$((count + 1))
done
printf 'after the pipe: %s\n' "$count"
```

This runs in a temporary directory and prints `after the pipe: 0`. The right hand
side of a pipeline runs in a subshell, so the `count` it changes is a copy, and
the copy is gone when the pipe ends. bash behaves this way, and zsh 5.9 is
expected to as well. Unverified: the zsh case could not be run here, because zsh
is not installed in this environment. The fix is a redirect from a file or a here
string:

```sh
cd "$(mktemp -d)"
printf 'a\nb\n' > list.txt
count=0
while IFS= read -r line; do
  count=$((count + 1))
done < list.txt
printf 'from a file: %s\n' "$count"

count=0
while IFS= read -r line; do
  count=$((count + 1))
done <<< "$(printf 'a\nb\n')"
printf 'from a here string: %s\n' "$count"
```

Both print `2`. A here string, `<<<`, hands the text to the loop without a pipe,
so the loop stays in the current shell. It is a bash and zsh feature, not POSIX
`sh`.

### 6. Stop early, and skip one item

```sh
cd "$(mktemp -d)"
mkdir keep skip
for dir in keep skip stop; do
  if [ "$dir" = "skip" ]; then
    continue
  fi
  if [ ! -d "$dir" ]; then
    printf 'stopping at %s\n' "$dir"
    break
  fi
  printf 'visiting %s\n' "$dir"
done
```

This runs in a temporary directory and prints `visiting keep` and `stopping at
stop`. `continue` jumps to the next item, and `break` leaves the loop entirely.
Inside two nested loops, `break` ends only the inner one. To leave both, set a
flag and test it in the outer loop, or put the loops in a function and use
`return`.

## Variations

### macOS (BSD) versus GNU/Linux

The loop syntax belongs to the shell, so the rules do not come from a BSD or GNU
tool. What changes is the shell that reads the loop and the commands the loop
calls:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| `/bin/sh` | bash 3.2 in POSIX mode, so `(( ))` is accepted | dash on Debian and Ubuntu, where it fails |
| `/bin/bash` | 3.2.57 | 4 or 5 |
| `read -d` to set a delimiter | not in bash 3.2 | bash 4 and later |
| `mapfile` and `readarray` | not in bash 3.2 | bash 4 and later |
| A command in the body, such as `sed -i ''` | needs the empty argument | `sed -i` without it |

A loop that uses `sed -i` inside its body is the most common way a working Linux
script fails on macOS, and the failure looks like a missing file rather than a
flag problem.

### zsh versus bash

| Point | zsh 5.9 | bash 3.2 |
| --- | --- | --- |
| `for ((i = 0; i < 3; i++))` | supported | supported |
| An unmatched glob in `for f in *.txt` | stops with `no matches found` | passes the pattern through, so the body runs once with the literal name |
| Quiet behaviour for a glob | `setopt null_glob` | default |
| Numbering of `for f in $array` | 1 based arrays, `$f` is each element | splits on whitespace unless quoted |
| `<<<` here string | supported | supported |
| A variable set inside a piped loop | expected to be lost, unverified here | lost |

The second row is the difference that changes behaviour without an error. A bash
loop over `*.txt` in an empty folder runs once with the text `*.txt`, and a zsh
loop in the same folder stops the script. Test for the match first, or set
`null_glob` in zsh, or use `find` when the list comes from a search.

## Common mistakes and safety

- **`for f in $(ls)`.** The output is split on spaces, so a file called `my
  notes.txt` becomes two items. Use `for f in *` or a `find` command with
  `-print0`, as [find](../04-search/find.md) explains.
- **`while read line` without `-r` and `IFS=`.** Backslashes are eaten and the
  leading spaces of each line are trimmed. The values look right in a short test
  and wrong on real data.
- **Changing a counter inside a piped loop.** The value is lost, as example 5
  shows, and the loop appears to do nothing. Read from a file or a here string.
- **A loop that removes files as it goes.** If the body deletes files, the glob
  was already expanded, so the list stays valid, but a loop that re-reads a
  directory with `ls` on each round can skip an entry. Build the list first.
- **`rm -rf` inside a loop with an empty variable.** When the value is empty,
  the command becomes `rm -rf` with no target at best, and a wrong path at worst.
  Test the value with `[ -n "$dir" ]` before you use it in a delete, and see
  [rm](../02-files/rm.md).
- **A `while` loop that never ends.** Nothing in the body changes the test, so
  the script runs until you press `Ctrl+C`. Add a limit or a counter while you
  are writing it.
- **Weakening `set -e` to make a loop work.** A failing command inside a loop
  stops the script under `-e`, and the wrong fix is to remove `-e`. Handle the
  expected failure with `if`, or add `|| true` to the one command that may fail.
- **A loop variable used after the loop.** The name still holds the last value,
  in both shells. Set it to empty before the loop if the value after the loop
  matters.
- **An unbounded `until` waiting for a file.** `until [ -f ready ]; do sleep 1;
  done` waits forever when the file never arrives. Add a count, and print what
  it is waiting for.

## Related commands

- [conditionals](conditionals.md) for the tests inside a loop.
- [variables and quoting](variables-and-quoting.md) for the counter and the
  value the loop keeps.
- [functions](functions.md) for moving a loop body into a reusable block.
- [arguments and getopts](arguments-and-getopts.md) for walking the arguments of
  a script with `shift`.
- [reading input](reading-input.md) for a loop that asks a person for a value.
- [find](../04-search/find.md) and [xargs](../04-search/xargs.md) for lists that
  come from a search.
- [14. Scripting](README.md) for the rest of this category.
