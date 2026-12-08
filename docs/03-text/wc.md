# wc

Count lines, words, characters and bytes in files or in standard input.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
wc [-l] [-w] [-c] [-m] [file ...]
```

With no flag, `wc` prints lines, words and bytes. With no file, it reads
standard input.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-l` | Count lines, which means newline characters. |
| `-w` | Count words, separated by whitespace. |
| `-c` | Count bytes. |
| `-m` | Count characters. |

`-c` and `-m` give the same number for plain ASCII and different numbers for text
with accented letters, Chinese characters or emoji, because one character can
take several bytes in UTF-8.

## Examples

### 1. Count everything

```sh
printf 'one two\nthree\n' > words.txt
wc words.txt
```

```text
       2       3      14 words.txt
```

That is 2 lines, 3 words and 14 bytes. The columns are right aligned, and the
file name comes last.

### 2. Count one thing

```sh
wc -l words.txt
wc -w words.txt
```

```text
       2 words.txt
       3 words.txt
```

### 3. Count lines from a pipe, with no file name

```sh
ls /usr/bin | wc -l
printf 'one\ntwo\n' | wc -l
```

Only the number appears, because there is no file name to print. That makes the
output easy to compare or store:

```sh
count=$(ls /usr/bin | wc -l)
printf 'there are %s entries\n' "$count"
```

### 4. Count several files and get a total

```sh
seq 1 10 > a.txt
seq 1 20 > b.txt
wc -l a.txt b.txt
```

```text
      10 a.txt
      20 b.txt
      30 total
```

The total line appears only when there is more than one file.

### 5. Bytes against characters

```sh
printf 'caf\u00e9\n' > accent.txt
wc -c accent.txt
wc -m accent.txt
```

The `\u00e9` takes two bytes in UTF-8, so `-c` reports one more than `-m`. If you are
checking a limit that is measured in bytes, such as an HTTP header or a database
column, `-c` is the number that matters.

## Variations

### macOS (BSD) versus GNU/Linux

The flags `-l`, `-w`, `-c` and `-m` exist on both, and the default output is the
same shape. Two differences are worth knowing:

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Count lines, words, bytes | `wc file` | `wc file` |
| Count characters | `wc -m file` | `wc -m file` |
| Longest line length | not documented | `wc -L file` |
| NUL separated file names | `wc -l` after `find -print0` is awkward | same |

GNU `wc` adds `-L`, which reports the length of the longest line. The macOS `wc`
on macOS 14 does not document it, and treating it as unavailable is the safe
choice. If you need it on a Mac, `awk '{ if (length($0) > max) max = length($0) } END { print max }' file`
does the job, with the caveat that `length` counts characters in some awks and
bytes in others.

### zsh versus bash

`wc` is an external program, so the shells only change how arguments are built.
Two shell details matter more than usual here:

- `wc -l *.txt` in zsh stops with `no matches found` when nothing matches, while
  bash passes the literal pattern and `wc` reports an error for a file named
  `*.txt`.
- In bash, `wc -l < file` prints only a number, because the redirection removes
  the file name. In zsh the same line behaves the same way. It is the usual way
  to get a clean count for arithmetic.

## Common mistakes and safety

- `wc -l` counts newline characters, not lines. A file whose last line has no
  trailing newline reports one fewer than the number of lines you see in an
  editor. Many editors add the final newline; some tools do not.
- `wc -c` counts bytes, not characters. For UTF-8 text the two differ, and using
  the wrong one breaks length limits.
- `wc -w` splits on whitespace, not on what a reader would call a word. Hyphens
  and apostrophes stay inside a word, and punctuation attaches to it.
- Counting a directory gives an error on both platforms; pipe the output of a
  command instead.
- `ls | wc -l` counts visible entries only, so hidden files are missing. Use
  `find . -maxdepth 1 | wc -l` when the count has to include everything, and
  remember that `find` lists `.` itself as well.

## Related commands

- [cat](cat.md) to print the file you are counting.
- [head](head.md) and [tail](tail.md) to slice it.
- [sort](sort.md) and [uniq](uniq.md) to count repeated lines.
- `grep`, whose `-c` flag counts matching lines directly.
