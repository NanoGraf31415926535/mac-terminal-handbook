# sort

Sort lines of text alphabetically, numerically, or by a chosen field.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
sort [options] [file ...]
```

With no file, `sort` reads standard input. It writes to standard output, so the
original file is unchanged unless you use `-o` or a redirect.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-n` | Compare as numbers, so 9 comes before 10. |
| `-r` | Reverse the order. |
| `-u` | Drop duplicate lines, keeping one of each. |
| `-f` | Fold case, so `Apple` and `apple` compare as the same word. |
| `-b` | Ignore leading blanks when comparing. |
| `-k field` | Sort by a field, for example `-k2`. |
| `-t separator` | Set the field separator, for example `-t:`. |
| `-o file` | Write the result to `file`, which may be one of the inputs. |
| `-c` | Check whether the input is already sorted, and report the first problem. |

## Examples

### 1. Sort lines alphabetically

```sh
printf 'banana\napple\ncherry\n' > fruit.txt
sort fruit.txt
```

```text
apple
banana
cherry
```

The default comparison is by the collation order of your locale, not by byte
value. That is why uppercase and accented characters can land where you do not
expect them.

### 2. Sort numbers as numbers

```sh
printf '10\n9\n100\n1\n' > sizes.txt
sort sizes.txt
sort -n sizes.txt
```

The plain sort gives `1`, `10`, `100`, `9`, because it compares text. With `-n`
the order is `1`, `9`, `10`, `100`. This is the single most common mistake with
sort.

### 3. Sort by a field

```sh
printf 'alice 30\nbob 25\ncarol 41\n' > people.txt
sort -k2,2n people.txt
```

```text
bob 25
alice 30
carol 41
```

`-k2,2n` means "use field 2 as the key, and compare it numerically". Without the
`,2`, the rest of the line is used as a tie breaker. When the separator is not
whitespace, add `-t`, for example `sort -t: -k3,3n /etc/passwd`.

### 4. Remove duplicates while sorting

```sh
printf 'one\ntwo\none\n' > list.txt
sort -u list.txt
```

```text
one
two
```

`-u` removes lines whose sort keys compare equal. With a field key that means
one line per key, not one line per distinct whole line, which is why `-u` and
`sort | uniq` can differ when you sort by a field.

### 5. Sort in a stable, predictable order

```sh
LC_ALL=C sort fruit.txt
LC_ALL=C sort -t: -k1,1 /etc/passwd
```

`LC_ALL=C` forces byte order and turns off locale specific collation, which makes
the output the same on every machine. Use it in scripts whose output is compared
or hashed, and use the default locale when the output is for a person reading
names.

### 6. Sort and write back to the same file

```sh
sort -o fruit.txt fruit.txt
```

`-o` writes through a temporary file, so it is safe to name the input as the
output. `sort fruit.txt > fruit.txt` is not safe: the shell empties the file
before `sort` reads it, and you end up with an empty file.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Numeric sort | `sort -n` | `sort -n` |
| Reverse | `sort -r` | `sort -r` |
| Unique lines | `sort -u` | `sort -u` |
| Key and separator | `sort -t: -k3,3n` | `sort -t: -k3,3n` |
| Human sizes | `sort -h`, unverified on older releases | `sort -h` |
| Version strings | `sort -V`, unverified on older releases | `sort -V` |
| Random order | `sort -R`, unverified | `sort -R` |
| Parallel sort | not available | `sort --parallel=4` |

The `-h` and `-V` flags are the ones to check on your release with `man sort`
before relying on them. The BSD sort has changed over time, and older releases do
not have every flag that GNU sort does.

BSD sort also handles `-k` slightly differently from GNU sort in edge cases with
empty fields. If a key based sort gives a surprising order, compare the output
of `sort -k2,2` with `sort -k2` and read the `man` page section on keys, which
explains how the start and end fields are chosen.

### zsh versus bash

`LC_ALL=C sort file` works in both shells, and both pass it as an environment
variable for that one command only. In zsh, `sort *.txt` with no match stops at
the glob with `no matches found`; bash passes the literal pattern and sort
reports a missing file.

When you build the file list in a variable, quote it or use an array. zsh does not
split unquoted variables, so a variable holding `a.txt b.txt` reaches sort as one
argument and fails, while bash splits it into two.

## Common mistakes and safety

- Sorting numbers without `-n` is the classic error. It looks fine until a file
  has a line with a different number of digits.
- `sort file > file` destroys the file. Use `-o file`, or write to a new name.
- The default separator is any run of blanks, so a line with several spaces has
  the same fields as one with a single space. Use `-t` when the exact separator
  matters, as with `/etc/passwd`.
- Locale changes the order. A sort that looks right in one terminal can differ in
  a script with a different `LC_ALL`. Set it explicitly when the order has to be
  reproducible.
- Sorting is line based. A file without a trailing newline still sorts, but the
  last line is compared as if it ended normally, and `wc -l` counts it one short.
- `sort -u` keeps the first line of each group in the sorted order, not the first
  one in the original file. If the original order matters, sort with a stable
  flag or use awk.

## Related commands

- [uniq](uniq.md) for counting and filtering duplicate lines.
- [cut](cut.md) for taking the field you want to sort by.
- [awk](awk.md) for grouping and summing after a sort.
- [wc](wc.md) for counting the lines in the result.
- [diff](diff.md) for comparing two sorted files.
