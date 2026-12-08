# cat

Print the contents of files to standard output, and join several files into one stream.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
cat [options] [file ...]
```

With no file name, `cat` reads standard input. That is how `cat > notes.txt` and
`some-command | cat` work.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-n` | Number every output line, starting at 1. |
| `-b` | Number only the lines that are not blank. Overrides `-n`. |
| `-s` | Squeeze runs of blank lines into a single blank line. |
| `-v` | Show non printing characters in a visible form, except tabs and newlines. |
| `-e` | Show the end of each line as `$`. Implies `-v`. |
| `-t` | Show each tab as `^I`. Implies `-v`. |
| `-u` | Write output without buffering. |

macOS `cat` has no `-A` flag. GNU cat uses `-A` as a shortcut for `-vET`, which
shows tabs, line ends and other non printing characters. On macOS, `cat -vet`
does the same job.

## Examples

### 1. Print a file

```sh
printf 'first line\nsecond line\n' > notes.txt
cat notes.txt
```

Prints the two lines exactly as stored:

```text
first line
second line
```

### 2. Number the lines

```sh
cat -n notes.txt
```

```text
     1\tfirst line
     2\tsecond line
```

`-b` numbers only lines that contain something. The two flags give the same
output for a file with no blank lines, and different output as soon as there is
one.

### 3. Join files into a new one

```sh
printf 'alpha\n' > part1.txt
printf 'beta\n' > part2.txt
cat part1.txt part2.txt > whole.txt
cat whole.txt
```

The order of the file names is the order of the output. If the target file
already exists, `>` empties it before `cat` reads anything, so never list the
target among the sources.

### 4. Write a file from the keyboard

```sh
cat > shopping.txt <<'EOF'
coffee
bread
EOF
```

The quoted `EOF` stops the shell from expanding `$` and backticks inside the
block. Without the quotes, `cat` would receive the expanded text. End the input
with `EOF` on a line of its own. `Ctrl+D` does the same thing when you type
input directly.

### 5. Look at invisible characters

```sh
printf 'a\tb  \n' > odd.txt
cat -vet odd.txt
```

```text
a^Ib  $
```

That is a tab shown as `^I`, two trailing spaces, and the end of the line shown
as `$`. This is the quick way to find stray carriage returns from Windows files
and tabs where you expected spaces.

## Variations

### macOS (BSD) versus GNU/Linux

The output of `cat` is the same on both, and the common flags `-n`, `-b`, `-s`
and `-v` exist on both. The differences are at the edges:

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Show tabs, line ends and control characters | `cat -vet` | `cat -A`, or `cat -vET` |
| Show line ends only | `cat -e` | `cat -E` |
| Show non printing characters | `cat -v` | `cat -v` |
| Number non blank lines | `cat -b` | `cat -b` |

BSD `cat` writes any read error to standard error and exits non zero, which
GNU cat does too. Neither version has a way to read a file backwards; use `tail
-r` on macOS or `tac` on Linux for that.

### zsh versus bash

`cat *` prints every file in the directory in both shells, but when the pattern
matches nothing, zsh stops with `no matches found` and bash passes the literal
`*` to `cat`, which then reports that no such file exists. Neither result is
useful, and the zsh message is the clearer of the two.

`cat > file` and `cat <<'EOF'` behave the same in both shells, because the
redirection is the shell's job, not `cat`'s.

## Common mistakes and safety

- `cat file | grep pattern` works, but `grep pattern file` does the same with
  one less process. The useless `cat` is harmless, just noisy in scripts.
- `cat big.log` floods the terminal with thousands of lines. Use
  [less](less.md), or [tail](tail.md) for the end.
- `cat a.txt b.txt > a.txt` destroys `a.txt`. The shell empties it before `cat`
  opens it, so the first source is already gone when reading starts. Write to a
  new name and move it into place afterwards.
- `cat > existing.txt` truncates the file as soon as the command starts. There is
  no undo. Use `>>` to append, or open the file in an editor.
- A bare `cat` with no file and no pipe waits for input from the keyboard. It
  looks like a hang. Press `Ctrl+D` on an empty line to finish.
- Do not print a binary file with `cat`. The terminal can end up in a strange
  state, and the output is meaningless. Use `file` to identify it and `od -c` to
  look at the bytes.

## Related commands

- [less](less.md) for reading long files one screen at a time.
- [head](head.md) and [tail](tail.md) for the start and end of a file.
- [tee](tee.md) for writing output to a file and the terminal at once.
- [wc](wc.md) for counting lines, words and bytes.
- [nano](nano.md) and [vim](vim.md) for changing a file instead of printing it.
