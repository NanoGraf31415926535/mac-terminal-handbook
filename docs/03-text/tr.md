# tr

Translate, delete or squeeze single characters in a stream.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
tr [-c] [-d] [-s] set1 [set2]
```

`tr` reads standard input and writes standard output. It takes no file names, so
it always appears in a pipe or with a redirect.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-d` | Delete the characters in `set1` instead of translating them. |
| `-s` | Squeeze repeated characters down to one. |
| `-c` | Use the complement of `set1`, meaning every character not in it. |

Sets can name ranges such as `a-z`, and classes such as `[:lower:]`,
`[:upper:]`, `[:digit:]`, `[:space:]`, `[:punct:]` and `[:alnum:]`. Always quote
a set containing brackets, because the shell and zsh in particular treat square
brackets as a glob.

## Examples

### 1. Change case

```sh
printf 'Hello World\n' | tr '[:lower:]' '[:upper:]'
```

```text
HELLO WORLD
```

The two sets are matched position by position, so the first character of set1 is
replaced by the first of set2, and so on. Classes keep that mapping consistent
across alphabets.

### 2. Delete characters

```sh
printf 'a1b2c3\n' | tr -d '[:digit:]'
printf 'one\r\ntwo\r\n' | tr -d '\r'
```

The first prints `abc`. The second removes the carriage returns from Windows
style line endings, which is a common fix before running a file through tools
that treat `\r` as part of the line.

### 3. Squeeze repeated characters

```sh
printf 'too   many    spaces\n' | tr -s ' '
```

```text
too many spaces
```

`-s` collapses runs of a character into one. Moving whitespace into spaces and
then squeezing them, `tr -s '[:space:]' ' '`, turns every run of whitespace into
a single space.

### 4. Replace a delimiter

```sh
printf 'a,b,c\n' | tr ',' '\t'
```

```text
a\tb\tc
```

The backslash forms `\t`, `\n` and `\r` are understood by `tr` itself, so they
work inside single quotes. This is a quick way to convert a simple comma
separated file to tabs, though it also changes commas inside quoted fields,
which is the same limitation [cut](cut.md) has.

### 5. Split a line into words

```sh
printf 'one, two;three\n' | tr -c '[:alnum:]' '\n'
```

```text
one

 two
three

```

`-c` complements the set, so every character that is not a letter or digit
becomes a newline. Note the spaces and the empty lines: the space before `two`
and the newline at the end both become newlines. Add `tr -s '\n'` in a second
stage if the empty lines matter.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Translate | `tr 'a-z' 'A-Z'` | `tr 'a-z' 'A-Z'` |
| Delete | `tr -d '[:digit:]'` | `tr -d '[:digit:]'` |
| Squeeze | `tr -s ' '` | `tr -s ' '` |
| Complement | `tr -c '[:alnum:]' '\n'` | `tr -c '[:alnum:]' '\n'`, and also `-C` |
| Truncate set2 to the length of set1 | not available | `tr -t` |

GNU `tr` has `-t`, which shortens `set2` to the length of `set1`, and a `-C`
variant that complements using the locale's character set. BSD `tr` on macOS has
`-c` and documents the same behaviour for the common cases. If a script depends
on `-t`, it needs a different approach on macOS, usually a check with `awk`.

Both versions work on bytes rather than characters for multi byte text. A set
containing `\u00e9` does not match the two bytes of `\u00e9` in UTF-8 as one unit, so
translation of non ASCII characters is unreliable. Use `iconv`, `sed` or `awk`
for that.

### zsh versus bash

The important difference here is quoting. In zsh, an unquoted bracket
expression such as `[[:lower:]]` is a glob pattern, and with no matching file the
command fails with `no matches found`. Bash passes it through, but only by
accident of its globbing rules. Quote every set:

```sh
tr '[:lower:]' '[:upper:]'
```

Both shells also treat a backslash inside double quotes differently from a
backslash inside single quotes, so single quotes are the safe choice for sets
containing `\n`, `\t` or `\\`.

## Common mistakes and safety

- `tr -d 'x' file` is an error: `tr` takes no file arguments. Use
  `tr -d 'x' < file`, or `cat file | tr -d 'x'`.
- `tr` replaces characters, not strings. `tr 'cat' 'dog'` maps `c` to `d`, `a` to
  `o` and `t` to `g`, so `cat` becomes `dog` but `cot` becomes `dot`. It is not a
  search and replace.
- Set2 shorter than set1: the last character of set2 is repeated for the rest,
  which surprises people who expected the extra characters to be left alone.
- `tr -d '\n'` removes every newline and turns the file into one long line. That
  is sometimes what you want for `wc -c`, and usually not for anything else.
- Ranges are byte ranges. `a-z` depends on the locale's collation and on ASCII
  order. Use the classes when you mean letters.
- `tr` cannot read a file in place. Redirect to a new file and move it when the
  result is right.

## Related commands

- [sed](sed.md) for replacing strings rather than single characters.
- [awk](awk.md) for field work with multi character separators.
- [iconv](iconv.md) for real character encoding conversion.
- [cut](cut.md) to select fields after a delimiter change.
- [sort](sort.md) and [uniq](uniq.md) for the usual pipeline after normalising.
