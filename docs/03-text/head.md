# head

Print the first lines or bytes of a file.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
head [-n count | -c bytes] [file ...]
```

With no file, `head` reads standard input, so it works at the end of a pipe.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-n count` | Print the first `count` lines. The default is 10. |
| `-count` | The old form of `-n count`, for example `-5`. Still accepted. |
| `-c bytes` | Print the first `bytes` bytes instead of lines. |
| `-q` | Never print file name headers. |
| `-v` | Always print a header with the file name. |

Whether `-c` exists on your macOS release is worth checking with `man head`.
Recent releases document it; older ones may not have it. Treat it as unverified
on releases before macOS 13.

## Examples

### 1. The first ten lines

```sh
printf 'one\ntwo\nthree\n' > words.txt
head words.txt
```

Prints all three lines, because the file is shorter than ten. On a longer file
you get exactly the first ten.

### 2. A specific number of lines

```sh
seq 1 100 > numbers.txt
head -n 3 numbers.txt
head -3 numbers.txt
```

Both forms print:

```text
1
2
3
```

The `-n` form is the one to use in scripts, because it is clear and it works on
every version.

### 3. Several files at once

```sh
head -n 2 words.txt numbers.txt
```

```text
==> words.txt <==
one
two

==> numbers.txt <==
1
2
```

The header lines appear only when there is more than one file. Use `-q` to
suppress them when you want a clean stream, or `-v` to force them for a single
file.

### 4. The start of a large log

```sh
head -n 40 /var/log/install.log
```

Reading the start of a log is often how you find what a failed installer was
doing before it stopped. Reading the whole file with `cat` is slower and noisier.

### 5. The first bytes of a binary file

```sh
head -c 16 /bin/ls | od -An -tx1
```

Shows the first sixteen bytes in hex. That is enough to confirm a file type that
`file` reports vaguely, and it does not dump control characters into your
terminal.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| First 20 lines | `head -n 20 file` | `head -n 20 file` |
| First 20 lines, old form | `head -20 file` | `head -20 file` |
| First 64 bytes | `head -c 64 file` | `head -c 64 file` |
| All but the last 5 lines | not supported | `head -n -5 file` |
| First 20 lines of each file, no headers | `head -q -n 20 f1 f2` | `head -q -n 20 f1 f2` |

The negative count is the one that bites. It is a GNU extension: `head -n -5`
means "everything except the last five lines". BSD `head` rejects it with a
usage message. On macOS, get the same result by counting the lines first:

```sh
total=$(wc -l < file)
head -n $((total - 5)) file
```

That is also a good reminder that `-c` support on macOS should be confirmed with
`man head` on your release.

### zsh versus bash

`head` is an external program, so the shell only affects how its arguments are
built. One practical difference: in zsh, `head *.txt` with no matching file
stops at the glob with `no matches found`, while bash passes the literal
`*.txt` and `head` prints an error about a missing file. Quote the pattern or
expect the difference in a script.

## Common mistakes and safety

- `head file > file` empties the file before reading it. As with any command
  that writes into the file it is reading, use a temporary name.
- `head -n` with no number is an error, and the message does not always make
  that obvious. Write the count.
- A count larger than the file is not an error. You get the whole file.
- `head` on a directory reports `Is a directory` and exits non zero.
- The old `-5` form is easy to mistype as `-5n`. Use `-n 5`.

## Related commands

- [tail](tail.md) for the end of a file, and for following a growing log.
- [cat](cat.md) for the whole file.
- [less](less.md) for reading interactively.
- [wc](wc.md) for counting lines before you slice them.
