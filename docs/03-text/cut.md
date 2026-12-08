# cut

Take chosen fields or character positions from each line.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
cut -f list [-d delimiter] [-s] [file ...]
cut -c list [file ...]
cut -b list [file ...]
```

`cut` reads standard input when no file is given. Exactly one of `-f`, `-c` or
`-b` chooses what to select, and `-d` says what separates the fields.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-f list` | Select fields, numbered from 1. Ranges use a hyphen, as in `1,3` or `2-4`. |
| `-d delim` | Set the field delimiter. The default is a tab. |
| `-c list` | Select character positions. |
| `-b list` | Select byte positions. |
| `-s` | Suppress lines that contain no delimiter at all. |

The list forms are `2` for one field, `2-4` for a range, `2-` for field 2 to the
end, and `-3` for the start up to field 3.

## Examples

### 1. Take the second field

```sh
printf 'alice,30,engineer\nbob,25,designer\n' > people.csv
cut -d, -f2 people.csv
```

```text
30
25
```

The default delimiter is a tab, not a space, so `-d` is needed for almost every
real file.

### 2. Several fields, in the original order

```sh
cut -d, -f1,3 people.csv
```

```text
alice,engineer
bob,designer
```

`cut` prints fields in the order they appear in the line, not the order you list
them. To reorder, use awk:

```sh
awk -F, '{ print $3 "," $1 }' people.csv
```

### 3. Character positions

```sh
printf 'ABCDEFGH\n' > letters.txt
cut -c1-4 letters.txt
cut -c5- letters.txt
```

The first prints `ABCD`, the second prints `EFGH`. Position ranges are useful for
fixed width files, such as old exports and some system reports.

### 4. Skip lines that have no delimiter

```sh
printf 'a,b\nnot a row\nc,d\n' > mixed.csv
cut -d, -f2 -s mixed.csv
```

```text
b
d
```

Without `-s`, the line with no delimiter is printed whole, which usually means a
header or a broken row slips into your output unnoticed.

### 5. Take the user names from /etc/passwd

```sh
cut -d: -f1 /etc/passwd
```

A colon separated file, so `-d:` and `-f1`. To sort the names, add `| sort`.
Reading `/etc/passwd` does not need `sudo`; writing it does, and you should not.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Fields with a comma | `cut -d, -f2 file` | `cut -d, -f2 file` |
| Characters | `cut -c1-5 file` | `cut -c1-5 file` |
| Bytes | `cut -b1-5 file` | `cut -b1-5 file` |
| All fields except one | not supported | `cut -d, --complement -f2 file` |
| Change the output delimiter | not supported | `cut -d, -f1,2 --output-delimiter=' '` |
| Null separated records | not supported | `cut -z` |

GNU `--complement` is the useful one in the table: it prints everything except
the fields you name. On macOS, `awk` covers both that case and the output
delimiter case.

### Text, bytes and UTF-8

`-b` counts bytes and `-c` is described as character positions. With UTF-8 text,
one character can take several bytes, so the two disagree on accented letters,
Chinese characters and emoji. The BSD `cut` that ships with macOS has treated
positions as bytes in some releases (unverified on macOS 14), which can split a
character in half and produce broken output.

For text with non ASCII characters, `awk -F, '{ print $2 }'` is the safer choice,
because awk works with the characters in the line rather than raw positions.

### zsh versus bash

`cut` is an external program, so the shells only change the arguments. Two
details matter:

- Always quote a delimiter that the shell would treat specially, and quote the
  set in `-d', '` style. zsh also expands an unquoted bracket expression, so an
  unquoted `[[:space:]]` is a glob there.
- `cut -d, -f1 *.csv` stops in zsh when nothing matches, while bash passes the
  literal name and cut reports a missing file.

`cut` uses a single character as the delimiter. A two character string such as
`-d', '` uses only the first character, and the rest is ignored, which is a
common surprise when splitting on a comma and a space.

## Common mistakes and safety

- `cut -f2 file` on a space separated file returns the whole line, because the
  default delimiter is a tab and there is no tab in it. Set `-d ' '`.
- `cut` does not understand quoted CSV. A field containing a comma is split in
  two, and the columns shift. Use a CSV aware tool for real CSV.
- Fields are printed in file order, not list order. Reordering needs awk.
- Multi character delimiters do not work. Only the first character counts.
- `cut -c` on UTF-8 text can split a character in some builds. Use awk or `-f`.
- `cut` writes to standard output, so redirect to a new file. Redirection to the
  same file empties it.
- An empty field is still a field: `a,,c` has three fields, and `-f2` gives an
  empty line rather than skipping it. Add `-s` only when the whole line lacks the
  delimiter.

## Related commands

- [awk](awk.md) for quoting, reordering and multi character separators.
- [sed](sed.md) for replacing the delimiter instead of selecting fields.
- [sort](sort.md) to order by a field you selected.
- [tr](tr.md) to change one delimiter into another.
- `paste` and `join` are not covered in this handbook yet.
