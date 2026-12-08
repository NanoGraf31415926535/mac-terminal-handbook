# uniq

Collapse or report repeated adjacent lines, usually after a sort.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
uniq [-c] [-d] [-u] [-i] [file]
```

`uniq` reads standard input when no file is given. It only compares lines that
are next to each other, so on unsorted input the same line in two places is not
found.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-c` | Prefix each line with the number of times it occurred. |
| `-d` | Print only lines that were repeated. |
| `-u` | Print only lines that occurred once. |
| `-i` | Ignore case when comparing. |

## Examples

### 1. Collapse adjacent duplicates

```sh
printf 'one\ntwo\ntwo\nthree\n' > list.txt
uniq list.txt
```

```text
one
two
three
```

The two `two` lines were next to each other, so they collapsed. This is why the
command is usually written as `sort file | uniq`.

### 2. Why sort comes first

```sh
printf 'one\ntwo\none\n' > mixed.txt
sort mixed.txt | uniq
uniq mixed.txt
```

The first pipeline prints `one` and `two`. The second prints all three lines,
because the two `one` lines are not adjacent. `uniq` never looks ahead.

### 3. Count how often each line occurs

```sh
sort list.txt | uniq -c
```

```text
   1 one
   2 two
   1 three
```

To see the most common lines first, add a second sort:

```sh
sort list.txt | uniq -c | sort -rn
```

That is one of the most used pipelines in log analysis, and it is worth
remembering as a single piece.

### 4. Show only duplicates or only singles

```sh
sort list.txt | uniq -d
sort list.txt | uniq -u
```

`-d` prints lines that appear more than once, once each. `-u` prints lines that
appear exactly once. The two outputs together do not always add up to the whole
file, and `uniq -c` is the clearer way to see the full picture.

### 5. Ignore case

```sh
printf 'Apple\napple\nAPPLE\n' | LC_ALL=C sort | uniq -ci
```

```text
      3 APPLE
```

The count is right, and the line printed is the first one in the sorted order,
which is `APPLE` in byte order.
`-i` only affects the comparison; it does not change the text that is printed.

## Variations

### macOS (BSD) versus GNU/Linux

The common flags `-c`, `-d`, `-u` and `-i` exist on both. Two useful differences:

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Count duplicates | `uniq -c` | `uniq -c` |
| Only duplicates | `uniq -d` | `uniq -d` |
| Skip leading fields | `uniq -f 2` | `uniq -f 2` |
| Compare at most N characters | not supported | `uniq -w 8` |
| Print all repeated copies | not supported | `uniq -D` |

GNU `uniq -w` compares only the first N characters, and `-D` prints every copy
rather than one. Neither is in the BSD uniq on macOS 14, so a script that needs
them must use `awk` there.

### zsh versus bash

`uniq` is an external program and takes no globbing of its own. The usual
difference appears when you write `uniq *.txt`: zsh stops with `no matches
found` if nothing matches, while bash passes the literal pattern and uniq fails
to open it. In practice people pass one file or a pipe, so the two shells behave
the same.

## Common mistakes and safety

- Forgetting `sort` is the main one. On unsorted input, `uniq` looks broken when
  it is doing exactly what it promises.
- `uniq file` does not change the file. It writes to standard output. Redirect to
  a new name, or use a temporary file and move it into place.
- `uniq file > file` empties the file first. As with every command that writes
  into its own input, use another name.
- `uniq -c` pads the count with spaces, so the output is meant for reading rather
  than for exact parsing. Use `awk` when you need clean fields.
- `-i` only affects comparison. It does not lowercase the printed line.
- Counting with `uniq -c` and comparing the total with `wc -l` can disagree,
  because the counts only cover adjacent groups.

## Related commands

- [sort](sort.md) for the ordering that `uniq` depends on.
- [wc](wc.md) for counting lines without grouping.
- [cut](cut.md) to take one field before counting.
- [awk](awk.md) for counting without sorting, and for keeping the original order.
