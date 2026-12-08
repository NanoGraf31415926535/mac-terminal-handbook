# awk

Process text by fields and lines, with patterns, conditions and small programs.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
awk [-F separator] [-v name=value] 'pattern { action }' [file ...]
awk -f script.awk [file ...]
```

A program is a list of `pattern { action }` rules. When the pattern matches a
line, the action runs. With no pattern, the action runs on every line. With no
action, matching lines are printed.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-F separator` | Set the field separator, for example `-F:` for `/etc/passwd`. |
| `-v name=value` | Set a variable before the program starts. |
| `-f file` | Read the program from a file. |

Fields are `$1`, `$2` and so on, with `$0` for the whole line and `$NF` for the
last field. `NF` is the number of fields, `NR` the number of the current line
across all files, and `FNR` the number within the current file.

## Examples

### 1. Print one column

```sh
printf 'alice 30\nbob 25\n' > people.txt
awk '{ print $1 }' people.txt
```

```text
alice
bob
```

The default separator is any run of spaces or tabs, so alignment does not matter.

### 2. Filter lines with a condition

```sh
awk '$2 > 26' people.txt
```

```text
alice 30
```

A bare condition prints the line when it is true. Comparisons are numeric when
both sides look like numbers, which is why `30 > 26` works as expected here.

### 3. Add up a column

```sh
awk '{ total += $2 } END { print total }' people.txt
```

```text
55
```

`END` runs once after the last line. `BEGIN` does the same before the first one,
which is where you initialise counters when you want the code to read clearly.

### 4. Read a file with a custom separator

```sh
awk -F: '{ print $1 }' /etc/passwd
```

Prints the user names from a colon separated file. `-F '\t'` is the tab
separated form, and `-F ','` reads simple comma separated output. Fields that
contain commas inside quotes need a real CSV parser, because awk splits on every
comma.

### 5. Keep the first occurrence of each line

```sh
printf 'one\ntwo\none\nthree\n' > list.txt
awk '!seen[$0]++' list.txt
```

```text
one
two
three
```

This is the awk idiom for removing duplicates while keeping the original order.
`seen` is an associative array; the value is zero the first time a line is seen,
which makes `!seen[$0]` true, and the post increment records that it was seen.
This needs no `sort`, unlike [uniq](uniq.md), and it does not need memory you do
not have for ordinary files.

### 6. Use a shell value inside the program

```sh
limit=26
awk -v min="$limit" '$2 > min { print $1 }' people.txt
```

```text
alice
```

The `-v` form is the safe way to pass a value. Building the program with double
quotes lets the shell expand `$1` and `$2` before awk ever sees them, which is the
most common awk mistake there is.

## Variations

### macOS (BSD) versus GNU/Linux

macOS ships the original awk, the one from Brian Kernighan and friends, kept in
the FreeBSD tree. GNU/Linux usually ships GNU awk, called gawk, or mawk on Debian
based systems. All three handle the POSIX language: fields, `-F`, `-v`, `BEGIN`,
`END`, `printf`, `gsub`, `sub`, `split`, `substr`, `length` and associative
arrays.

gawk adds things the macOS awk does not have:

| Feature | macOS awk | gawk |
| --- | --- | --- |
| `gensub` for replacements with backreferences | no | yes |
| `asort` and `asorti` for sorting arrays | no | yes |
| `BEGINFILE` and `ENDFILE` | no | yes |
| `\s` and `\d` in regular expressions | no | yes |
| `--csv` mode for quoted CSV | no | gawk 5.1 and later |
| `RT`, the matched record terminator | no | yes |

If a script uses one of these, macOS awk stops with a syntax error or an unknown
function message. Stay with POSIX awk, or `brew install gawk` and run `gawk`
explicitly. Do not assume `awk` is gawk on a Mac just because a tutorial says so.

mawk, common on Debian, is faster but has its own gaps and quirks in regular
expressions. A script that works on gawk is not automatically portable to mawk.

### zsh versus bash

Quoting is the whole story here. awk programs belong in single quotes so the
shell does not touch `$1`, `$2` or `NF`. Inside double quotes, bash and zsh both
expand `$1` to the shell's first positional parameter, and the program becomes
something else entirely.

zsh has history expansion in interactive shells, so a `!` inside a double quoted
awk program can expand to an earlier command. Single quotes prevent that as well.
In a script there is no history expansion, but single quotes remain the habit to
keep.

Both shells also run `awk` from `$PATH`, so an installed gawk earlier in `PATH`
can change which awk you get. `command -v awk` and `awk --version` tell you.

## Common mistakes and safety

- `awk "{ print $1 }"` in double quotes is the classic error. Use single quotes.
- Without `-F`, the separator is any run of spaces and tabs, and leading
  whitespace is ignored. A file with meaningful empty fields needs an explicit
  separator.
- `$1` is a field, not a shell variable. Comparing `$1 == "x"` is a string
  comparison, while `$1 == 1` is numeric. Mixing the two gives surprising
  results on values such as `10` and `9`.
- Printing with commas, `print $1, $2`, separates fields with `OFS`, a space by
  default. Printing with no comma, `print $1 $2`, joins them with nothing.
- `NR` counts across all input files, `FNR` restarts for each file. Using `NR == 1`
  to mean "first line of each file" is wrong when there are several files.
- awk can write files with `print > "name"` and run commands with `system()`. A
  typo there can overwrite something. Try the program without redirection first.
- Very large files are fine, but an associative array that stores every line uses
  memory in proportion to the number of distinct lines.

## Related commands

- [sed](sed.md) for line based substitutions.
- [cut](cut.md) for simple field extraction with no conditions.
- [sort](sort.md) and [uniq](uniq.md) for grouping and counting.
- [tr](tr.md) for single character changes.
- [diff](diff.md) for comparing the output of two awk runs.
