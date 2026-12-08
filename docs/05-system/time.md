# time

Measure how long a command takes to run.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
time command [argument ...]
/usr/bin/time [-p] [-l] command [argument ...]
```

`time` is a reserved word in both zsh and bash. It times the command that
follows, including a pipeline, and prints the result to standard error.
`/usr/bin/time` is a separate program with its own options.

## Common flags and options

| Form | What it does |
| --- | --- |
| `time command` | Time one command or pipeline with the shell's own format. |
| `/usr/bin/time -p` | Print real, user and system time in a fixed format. |
| `/usr/bin/time -l` | Print a long report with memory and page faults. |
| `TIMEFORMAT` | bash variable that changes the shell's output format. |
| `TIMEFMT` | zsh variable that changes the shell's output format. |

Because `time` is a shell word, `time -p` does not reach the program in the same
way in every shell. Write `/usr/bin/time -p` when you want the program and its
portable format.

## Examples

### 1. Time a command

```sh
time sleep 1
```

```text
real	0m1.003s
user	0m0.001s
sys	0m0.002s
```

`real` is elapsed wall clock time. `user` is time spent running your code, and
`sys` is time spent in the kernel. For a command that waits on the network or
on a person, `real` is much larger than the other two.

### 2. A portable format

```sh
/usr/bin/time -p ls
```

```text
real 0.00
user 0.00
sys 0.00
```

`-p` prints the three values in seconds with two decimals and no unit suffix.
The format is the same on macOS and on Linux, which makes it the form to use in
a script that parses the output.

### 3. Time a pipeline

```sh
time grep -r "error" /var/log > /dev/null
```

The shell times the whole pipeline, not just the last command. To time one part
separately, put it in a subshell or run it on its own. Redirection is outside
the timed command, so writing the output to a file is not counted as part of
the work.

### 4. Compare two runs

```sh
time make clean all
time make clean all
```

Run the same command twice and compare `real`, not `user`. The first run may be
slower because the caches are cold. A single measurement is not enough to claim
that one version is faster than another.

### 5. A long report

```sh
/usr/bin/time -l sleep 1
```

`-l` adds the maximum resident set size, page faults, block input and output,
and context switches. The report is useful when a command is slow because it is
using memory or waiting on disk, not because it is computing.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Portable output | `/usr/bin/time -p` | `/usr/bin/time -p` |
| Long report | `/usr/bin/time -l` | `/usr/bin/time -v` |
| Custom format | not available in the program | `/usr/bin/time -f '%e'` |
| Shell keyword | `time command` | `time command` |

The shell keyword is the same idea on both. The programs differ: macOS follows
the BSD `time` with `-l` and `-p`, while GNU time uses `-v` for the verbose
report and `-f` for a custom format. GNU time may not be installed on a minimal
Linux system, so check before you depend on it.

### zsh versus bash

Both shells have a `time` reserved word, and both print the result to standard
error. The default format differs, and so does the variable that changes it:

```sh
# bash
TIMEFORMAT='%3R seconds'
time sleep 1

# zsh
TIMEFMT='%E seconds'
time sleep 1
```

The bash format uses `%R` for elapsed seconds, while zsh uses `%E` for the
elapsed time in its own notation. A format string written for one shell is
wrong in the other. For output you intend to parse, use `/usr/bin/time -p`.

## Common mistakes and safety

- `time` measures the command, not your typing. If a command waits for input,
  the time includes the wait.
- `real` time of a pipeline is the time until all parts finish, which is the
  slowest stage, not the sum of the stages.
- The first run of a command is often slower because the file system cache is
  cold. Repeat before drawing a conclusion, and say how many runs you made.
- `time` output goes to standard error, so `time command > out.txt` still shows
  the timing on the terminal. Redirect standard error if you want it in a file.
- `time` followed by a pipeline times the whole pipeline. Parentheses change
  what is timed: `time (a; b)` times both commands, while `(time a); b` times
  only `a`.
- In an interactive shell, a `time` prefix can be captured by the shell's
  keyword even when you meant `/usr/bin/time`. Use the full path when the
  difference matters.
- Do not compare timings from two machines or two macOS versions and call the
  difference a code change. The hardware and the release both matter.

## Related commands

- [date](date.md) for timestamps before and after a command.
- [ps](ps.md) and [top](top.md) to see what a slow command is doing.
- [uptime](uptime.md) for the load average during a run.
- [history](history.md) to find the command you timed earlier.
- [bash versus zsh](../bash-vs-zsh.md) for the shell keywords that differ.
