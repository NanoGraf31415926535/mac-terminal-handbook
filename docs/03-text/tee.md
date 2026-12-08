# tee

Send output to a file and to the terminal at the same time.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
command | tee [options] [file ...]
```

`tee` copies its standard input to standard output and to each named file. It is
almost always used in the middle of a pipeline.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-a` | Append to the files instead of replacing them. |

That is the only flag most people need. BSD `tee` also accepts `-i`, which
ignores interrupts while writing, and GNU `tee` adds `--output-error` and `-p`.
Those are rare and are not needed for normal use.

## Examples

### 1. Watch output while saving it

```sh
printf 'building\n' | tee build.log
```

The line appears on screen and lands in `build.log`. Without `tee`, `>` would
send it only to the file.

### 2. Keep a log of a long run

```sh
./build.sh 2>&1 | tee build.log
```

`2>&1` sends error messages into the same stream, so the log holds both normal
output and errors in the order they happened. This is the standard way to keep a
record of a command whose output you also want to watch.

### 3. Append to a log

```sh
printf 'run one\n' | tee -a runs.log
printf 'run two\n' | tee -a runs.log
cat runs.log
```

```text
run one
run two
```

Without `-a`, the second command would empty the file before writing. That is
the same behaviour as `>`, and it catches people who expect tee to append by
default.

### 4. Write to two files at once

```sh
printf 'same text\n' | tee copy1.txt copy2.txt
```

Both files get the line, and the terminal shows it. This is handy when a tool
should leave an audit copy and a working copy, or when you are comparing two
downstream pipelines.

### 5. Write a root owned file without a root shell

```sh
printf '127.0.0.1 api.local\n' | sudo tee -a /etc/hosts
```

The redirection `>> /etc/hosts` runs as your user, so it fails before `sudo`
gets a chance to help. `tee` runs as root, so it can write the file while the
text comes through the pipe. This needs `sudo` and an administrator account.
Change `/etc/hosts` only if you know why; it is a system file.

### 6. Send a copy to standard error

```sh
printf 'progress\n' | tee /dev/stderr | grep -c progress
```

On macOS and Linux, `/dev/stderr` is a path to the already open standard error,
so `tee` writes a copy there while the pipeline continues. Log collectors that
read standard error see the line as well.

## Variations

### macOS (BSD) versus GNU/Linux

`tee` is nearly identical on both. The two flags that matter behave the same way:

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Write and show | `cmd \| tee file` | `cmd \| tee file` |
| Append | `cmd \| tee -a file` | `cmd \| tee -a file` |
| Two files | `cmd \| tee a b` | `cmd \| tee a b` |
| Keep going after a write error | `tee -i` ignores interrupts, not write errors | `tee -p` and `--output-error` |

GNU tee can be told what to do when one of several output files fails, with
`--output-error`, which BSD tee does not have. For ordinary use the difference
does not matter.

### zsh versus bash

The pipeline status is where the shells differ, and it matters more with `tee`
than with most commands. The exit status of a pipeline is the status of the last
command, and `tee` usually succeeds even when the command before it failed.

```sh
# bash
set -o pipefail
false | tee out.log
echo $?          # 1, because pipefail looks at false

# zsh
setopt pipe_fail
false | tee out.log
echo $?          # 1
```

Without those options, the same pipeline reports 0, because `tee` succeeded.
That is how a failing build gets recorded as a success in a script. Shorter
lived forms exist too: bash has `PIPESTATUS`, and zsh has `pipestatus`, but the
option is easier to remember.

The other shell detail is buffering. When the previous program writes to a pipe
rather than a terminal, many programs buffer a block of output before sending it,
so the screen shows nothing for a while. GNU systems have `stdbuf` to change
that; macOS does not ship it, so the fix there is a program option such as
`python3 -u` or `grep --line-buffered`.

## Common mistakes and safety

- `tee` replaces the file unless you pass `-a`. A run that was meant to append
  quietly deletes the earlier log.
- `cmd | tee file | grep x` runs `grep` on the same text, and the exit status is
  grep's, not cmd's. Use `pipefail` if the script depends on cmd succeeding.
- `sudo cat > /etc/file` does not work, because the redirection is done by your
  shell, not by sudo. Use `... | sudo tee /etc/file` instead.
- `tee` writes with your permissions. A file that root owns still needs `sudo tee`
  even when the command producing the text runs as you.
- Teeing a very large stream to several files doubles or triples the writes. That
  is usually fine and occasionally the reason a job is slow.
- `tee` does not create directories. A missing parent directory is an error for
  that output file, and the pipeline can still report success.

## Related commands

- [cat](cat.md) for writing output to one file with no copy on screen.
- [less](less.md) to read the log that tee just wrote.
- `grep` to filter the stream tee passes along.
- [tail](tail.md) to follow a log while it grows.
