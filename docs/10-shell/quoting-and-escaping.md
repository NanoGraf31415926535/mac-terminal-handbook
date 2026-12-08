# Quoting and escaping

Quotes tell the shell which characters are text and which are instructions, and
they are the usual reason a command works by hand but fails in a script.

**Checked on:** written for macOS 14 with zsh. The patterns were run with bash 5 on Linux, and the zsh behaviour comes from the zsh manual; anything that needs a Terminal window, a login session or the macOS default files is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
'literal text'
"text with $variables and $(commands)"
word\ with\ spaces
$'text with \t and \n'
for f in *.txt; do printf '%s\n' "$f"; done
```

Single quotes keep everything literal. Double quotes allow variable and command
substitution and treat a backslash specially. A backslash outside quotes removes
the special meaning of the next character. `$'...'` turns escape sequences such
as `\n` into the characters they stand for.

## Common flags and options

| Form | What it does |
| --- | --- |
| `'text'` | Everything literal, including `$` and backslashes. |
| `"text"` | Expands `$name`, `$(command)`, backticks and `\`. |
| `\` | Escape the next character outside quotes. |
| `\ ` | A space that is part of a word, not a separator. |
| `$'text'` | bash and zsh: interpret `\n`, `\t`, `\\`, `\'`, `\xNN`. |
| `"$name"` | One word, even when the value has spaces. |
| `"$@"` | All arguments, each one kept whole. |
| `${name}` | The variable name with a clear end, as in `${name}.txt`. |
| `\<newline>` | Join two lines into one command. |

## Examples

### 1. Single quotes and double quotes

```sh
name=world
printf '%s\n' 'Hello $name'
printf '%s\n' "Hello $name"
```

The first line prints `Hello $name`. The second prints `Hello world`. The
variable is expanded only inside double quotes. Use single quotes when the text
must stay exactly as written, for example a password prompt or a code sample.

### 2. Spaces in a path

```sh
cd "$(mktemp -d)"
mkdir 'my notes'
cd 'my notes'
cd ..
cd my\ notes
```

Both forms work in a temporary directory. The backslash makes the next space
part of the name, and quotes do the same for the whole word. The `cd ..` in the
middle puts you back in the parent so the second form starts from the same
place. Without either, `cd my notes` asks for a directory called `my` and a
second argument that `cd` ignores.

### 3. Loop over names with spaces

```sh
cd "$(mktemp -d)"
touch 'one file.txt' 'another file.txt'
for f in *.txt; do printf '%s\n' "$f"; done
```

The glob `*.txt` is expanded by the shell before the loop starts, and each name
becomes one value of `f`. Quoting `"$f"` keeps each name whole. This is the
pattern to use instead of `for f in $(ls)`, which breaks on spaces and on
newlines in names. The example works in a temporary directory.

### 4. What an unquoted variable does

```sh
files=$(printf 'one.txt\ntwo.txt\n')
printf '%s\n' $files
printf '%s\n' "$files"
```

In bash, the unquoted `$files` is split on spaces, tabs and newlines, so the
first `printf` receives two arguments and prints two lines. In zsh, an unquoted
variable is not split by default, so it stays one word with a newline inside it.
The quoted form is one word in both shells, which is why quoting is the safe
habit. To get the bash behaviour in zsh, set `setopt sh_word_split`.

### 5. Escape sequences with `$'...'`

```sh
printf '%s\n' $'line one\nline two'
printf 'a\tb\n'
```

The first command prints two lines. `$'...'` is available in bash and zsh. It is
not part of POSIX `sh`, so a script that must run under `/bin/sh` on another
system should not use it. `printf` handles `\t` in its format string in both
shells, which is the portable way to print a tab.

### 6. One quote inside another

```sh
printf '%s\n' 'It'\''s fine'
printf '%s\n' "It's fine"
```

A single-quoted string cannot contain a single quote. Close the string, put an
escaped quote, and open it again. Double quotes are easier here, as long as the
text has no `$` or backslash that you want to keep literal.

### 7. A variable followed by more text

```sh
name=report
printf '%s\n' "$nameX"
printf '%s\n' "${name}X"
```

The first line prints an empty line, because the shell looks for a variable
called `nameX`. Braces mark where the name ends, so the second line prints
`reportX`. A dash or a dot already ends the name, so `"$name-final.txt"` does
work as written, but `"$names"` does not mean `report` followed by an `s`.

## Variations

### macOS (BSD) versus GNU/Linux

Quoting is handled by the shell, so the rules are the same on both systems. The
differences come from the shell that reads the line and from the tools that
print text:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Login shell | zsh | bash |
| `/bin/sh` | bash 3.2 in POSIX mode | dash on Debian and Ubuntu |
| `$'...'` under `/bin/sh` | works, because sh is bash | may fail under dash |
| `echo` with backslashes | depends on the shell | depends on the shell |

The portable choice is `printf`, not `echo`, when the text contains a backslash
or starts with `-`. `printf` is in POSIX and behaves the same on both systems.

### zsh versus bash

| Point | zsh | bash |
| --- | --- | --- |
| Unquoted variable | one word, not split | split on whitespace |
| Option to split | `setopt sh_word_split` | default |
| `'...'` and `"..."` | same | same |
| `$'...'` | supported | supported |
| `echo 'a\tb'` | interprets the escape by default | prints a backslash and a `t` |
| Unmatched glob | error, unless `setopt nonomatch` | pattern passed through |

The first row is the difference that breaks the most scripts. Quote variables in
both shells, and the script works in both.

## Common mistakes and safety

- **An unquoted variable with a space in it.** `rm $file` on a file called
  `my notes.txt` asks `rm` to remove `my` and `notes.txt`. Quote it as
  `"$file"`, and read [rm](../02-files/rm.md) before you remove anything.
- **An unquoted command substitution.** `for f in $(ls)` splits on whitespace
  and on newlines. Use a glob, as in example 3.
- **Quoting the glob.** `ls "*.txt"` asks for a file with a literal star in its
  name. Leave the pattern unquoted when you want it expanded.
- **`echo` for text you care about.** `echo` may interpret backslashes, and a
  value that starts with `-n` or `-e` is read as an option. Use
  `printf '%s\n' "$text"`.
- **A backslash in double quotes.** Inside double quotes a backslash keeps its
  special meaning only before `$`, a backtick, a double quote, a backslash and a
  newline. In any other place it stays as a backslash, which surprises people
  who expect it to escape everything.
- **An unclosed quote.** The shell shows a continuation prompt and waits. Press
  `Ctrl+C` to get the prompt back rather than typing more quotes.
- **Windows style paths.** `cd C:\Users\name` turns `\U` and `\n` into escaped
  characters. Use forward slashes, or single quotes around the whole path.
- **A secret in a quoted argument.** Quotes do not hide an argument from `ps` or
  from the shell history. A password passed as an argument is visible to other
  users on the machine.
- **Trusting `"$@"` but writing `$@`.** Without quotes, each argument is split
  again. This matters most when a wrapper script passes arguments to another
  command.

## Related commands

- [What a shell is](what-a-shell-is.md) for the order in which the shell expands
  a line.
- [Redirection and pipes](redirection-and-pipes.md) for the operators that are
  not quoted.
- [Aliases and functions](aliases-and-functions.md) for quotes inside a
  definition.
- [Environment variables and PATH](environment-and-path.md) for reading
  variables safely.
- [bash versus zsh](../bash-vs-zsh.md) for word splitting in more detail.
- [printf](https://keith.github.io/xcode-man-pages/printf.1.html) for the format
  strings used above (external link).
