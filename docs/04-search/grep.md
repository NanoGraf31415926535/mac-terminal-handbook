# grep

Search text for lines that match a pattern.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
grep [options] pattern [file ...]
```

`grep` reads the named files, or standard input when no file is given, and prints
every line that matches. The exit status is 0 when at least one line matched, 1
when nothing matched, and 2 for an error such as a missing file. Scripts use that
status more often than they use the output.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-i` | Ignore case. |
| `-v` | Invert the match: print lines that do not match. |
| `-n` | Print the line number before each matching line. |
| `-c` | Print only the number of matching lines, per file. |
| `-l` | Print only the names of files that contain a match. |
| `-L` | Print only the names of files that contain no match. |
| `-r` | Recurse into directories. |
| `-R` | Recurse and follow symbolic links. |
| `-E` | Extended regular expressions, so `+`, `?`, alternation and parentheses work without backslashes. |
| `-F` | Fixed strings: treat the pattern as plain text, with no special characters. |
| `-w` | Match whole words only. |
| `-x` | Match whole lines only. |
| `-o` | Print only the matching part of each line, not the whole line. |
| `-A n`, `-B n`, `-C n` | Print n lines after, before, or around each match. |
| `-q` | Quiet: print nothing and report through the exit status. |
| `-I` | Skip files that look binary. |
| `-s` | Suppress error messages about missing or unreadable files. |
| `--` | End of options, so a pattern that starts with a dash is not read as a flag. |

## Examples

### 1. Find a word in one file

```sh
grep error notes.txt
```

Prints every line of `notes.txt` that contains "error" anywhere in it. That
includes "errors" and "error_log", which is sometimes a surprise.

### 2. Ignore case and show line numbers

```sh
grep -in timeout server.log
```

The `-i` makes "Timeout", "TIMEOUT" and "timeout" all match. The `-n` puts the
line number first, so the output looks like `42:connection timeout`.

### 3. Search a whole directory tree

```sh
grep -rn "TODO" .
```

`-r` walks into every directory below the current one and `-n` adds line
numbers. Each result starts with the path, for example
`./src/app.js:12:// TODO: remove this`.

If you only want the file names, use `grep -rl "TODO" .` instead. That is often
the better first step before you open an editor.

### 4. Use an extended regular expression

```sh
grep -E 'error [0-9]+' server.log
```

`-E` gives you `+`, `?`, `{n,m}`, alternation and parentheses without escaping
them. Without `-E`, use `grep 'error [0-9]\{1,\}'` or turn on basic escaping
rules, which is easy to get wrong.

### 5. Count matches instead of printing them

```sh
grep -c warning server.log
```

Prints one number. With several files, each file gets its own line with its
name, so `grep -c warning *.log` is a quick summary of a log directory.

### 6. Match whole words only

```sh
grep -w cat animals.txt
```

Matches `cat` on its own but not `category` or `concatenate`. This is the flag
people reach for after a search returns too much noise.

### 7. Use the exit status in a script

```sh
if grep -q "panic" system.log; then
  echo "found a panic"
fi
```

`-q` prints nothing, which keeps the script output clean. The `if` runs on the
exit status: 0 for a match, 1 for no match.

## Variations

### macOS (BSD) versus GNU/Linux

The common flags above behave the same on both. The differences that matter:

- `grep -P` for Perl regular expressions does not exist in the Apple build. It
  stops with `grep: invalid option -- P`. Use `-E`, or hand the pattern to
  `perl -ne`. For example `perl -ne 'print if /\bword\d+/' file`.
- Long options such as `--include`, `--exclude` and `--color` are the fragile
  part. Some work in the Apple build and some do not, and which ones has changed
  between releases. Unverified for macOS 14 as a complete set. If you need a
  filter by file name, `find . -name '*.log' -exec grep -n pattern {} +` works on
  both.
- `grep -r` and `grep -R` differ in whether symbolic links are followed. The
  exact Apple behaviour is unverified here, so if links matter, test it or use
  `find` with `-L` and pipe the file list in.
- GNU grep prints file names in colour by default on many distributions. The
  Apple build needs `-G` or a `GREP_OPTIONS` style setting, and `GREP_OPTIONS`
  is deprecated on both sides, so do not put it in a script.

### zsh versus bash

`grep` is an external program, so the shell only affects how the arguments reach
it. Two points come up often:

- The pattern must be quoted when it contains characters the shell would expand,
  such as `*`, `?` or `$`. Write `grep 'error.*' file`, not `grep error.* file`,
  or the shell may replace the pattern with matching file names first.
- In an interactive zsh, `!` starts history expansion even inside double quotes.
  A pattern such as `grep '!important' style.css` needs single quotes. Bash has
  the same history expansion in interactive mode and none in scripts.

zsh also raises an error when a glob matches nothing, so `grep pattern *.log` in
a directory without log files stops with `no matches found` instead of passing
the literal `*.log` to grep. That is zsh being helpful, and it is worth knowing
when a command that works in a script fails when typed.

## Common mistakes and safety

- A pattern that starts with a dash is read as a flag. Write `grep -- -x file`,
  or use `grep -e -x file`.
- Recursive grep from `/` reads a very large amount of the disk and prints
  permission errors. Start from the directory you care about, and add `-s` if you
  want the errors quiet.
- `grep` prints `Binary file matches` for binary files instead of the matching
  line. Use `-I` to skip them, or `-a` to treat them as text when you really mean
  it.
- `ps aux | grep python` always shows the `grep` process itself. Filter it out
  with `grep -v grep`, or use `pgrep -fl python`, which is what a process tool is
  for.
- `grep` is read only. The dangerous version of this job is
  `grep -rl pattern . | xargs rm`, which deletes whatever matched. Run the grep
  on its own first and read the list.

## Related commands

- [find](find.md) to select files by name, size or age before searching them
- [xargs](xargs.md) to feed the matching file names into another command
- [mdfind](mdfind.md) for Spotlight searches that are not limited to text
- `sed` and `awk` when you need to change the lines rather than print them
- `less` to page through a long result
