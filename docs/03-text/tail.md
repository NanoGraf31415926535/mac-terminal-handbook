# tail

Print the last lines of a file, or follow a file as it grows.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
tail [-n count | -c bytes] [-f | -F | -r] [file ...]
```

With no file, `tail` reads standard input.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-n count` | Print the last `count` lines. The default is 10. |
| `-n +count` | Start at line `count` and print to the end. |
| `-count` | The old form of `-n count`, for example `-20`. |
| `-c bytes` | Print the last `bytes` bytes. Unverified on older macOS releases. |
| `-f` | Follow the file: keep printing lines as they are added. |
| `-F` | Follow by name, and reopen the file if it is replaced or rotated. |
| `-r` | Print the lines in reverse order. macOS only. |
| `-q` | Never print file name headers. |
| `-v` | Always print a header with the file name. |

`-f` and `-F` do not exit on their own. Press `Ctrl+C` to stop them.

## Examples

### 1. The last ten lines

```sh
printf 'one\ntwo\nthree\n' > words.txt
tail words.txt
```

Prints the three lines, because the file is shorter than ten. On a longer file
you get the last ten, in their original order.

### 2. A specific number of lines

```sh
seq 1 100 > numbers.txt
tail -n 3 numbers.txt
```

```text
98
99
100
```

`tail -n +90 numbers.txt` starts at line 90 and prints to the end, which is the
way to skip a header or resume after a point you noted earlier.

### 3. Follow a log while it is written

```sh
tail -f /var/log/system.log
```

Prints the last ten lines, then waits and prints new lines as they are appended.
Press `Ctrl+C` to return to the prompt. If another program rotates the log,
`tail -f` keeps the old file open and stops showing new entries; `-F` notices the
new file and keeps going.

### 4. Watch two logs at once

```sh
tail -f server.log error.log
```

With more than one file, `tail` prints a header before each block of lines so you
can tell them apart. Use `-q` to suppress the headers.

### 5. Read a file backwards

```sh
tail -r notes.txt
```

Prints the last line first. GNU `tail` has no `-r`, so this is a macOS only
example. On Linux the equivalent is `tac notes.txt`. This is useful for finding
the most recent entry in a file that is only appended to, where the newest line
is at the bottom.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Last 20 lines | `tail -n 20 file` | `tail -n 20 file` |
| Start at line 20 | `tail -n +20 file` | `tail -n +20 file` |
| Follow a file | `tail -f file` | `tail -f file` |
| Follow through rotation | `tail -F file` | `tail -F file` |
| Follow and stop when a process exits | not supported | `tail --pid=1234 -f file` |
| Reverse the lines | `tail -r file` | `tac file` |

GNU tail adds `--pid`, which watches a process ID and exits when it goes away.
That is handy for watching a log only while a job runs. BSD tail has no
equivalent.

The reverse order flag `-r` is the other way round: it is in the BSD family and
absent from GNU. If your script has to run on both, use `tac` where it exists and
`tail -r` on macOS, or reverse the output with `awk` instead.

### zsh versus bash

`tail` is an external program, so the shells only affect the arguments. In zsh,
`tail -f *.log` with no matching file fails at the glob with `no matches found`;
in bash the literal `*.log` is passed to `tail`, which cannot open it. When the
list of logs is built by a variable, quote it or use an array, since zsh does not
split unquoted variables and bash does.

## Common mistakes and safety

- `tail -f` never returns on its own. In a script, run it in the background and
  kill it, or use a bounded option such as GNU `--pid`. On macOS, the simplest
  safe pattern is `tail -f log &` followed by `sleep` and `kill $!`.
- `tail -f` follows the file descriptor. When a log is rotated by moving the old
  file aside, the followed file is the old one. Use `-F` if that matters.
- `tail file > file` empties the file first. Do not use the same name for input
  and output.
- `tail -n 0 -f log` is a common way to watch only new lines, and it is not an
  error. Without `-f`, `tail -n 0` prints nothing.
- On a file with no trailing newline, the last line is still printed, but `wc -l`
  counts one fewer line than you see. That mismatch confuses people who compare
  the two tools.

## Related commands

- [head](head.md) for the start of a file.
- [cat](cat.md) for the whole file.
- [less](less.md), which has its own follow mode with `+F`.
- `grep` to filter the lines that `tail` prints.
- [wc](wc.md) to count the lines in the file.
