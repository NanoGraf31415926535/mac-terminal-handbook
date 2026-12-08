# fg and bg

Move a stopped or background job to the foreground, or resume it in the
background.

**Checked on:** macOS 14 with zsh. Both commands are shell builtins that need an interactive terminal, so the tests skip them and the page is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
fg [job]
bg [job ...]
```

With no argument, `fg` brings the current job to the foreground and `bg` resumes
the current stopped job in the background. A job is written with a percent
sign, such as `%1`, or by a prefix of its command, such as `%sleep`.

## Common flags and options

These are job specifications rather than flags. They are accepted by `fg`,
`bg`, `jobs` and `kill`.

| Form | What it selects |
| --- | --- |
| `%1` | Job number 1 in this shell. |
| `%+` | The current job, the default for `fg`. |
| `%-` | The previous job. |
| `%name` | The job whose command starts with `name`. |
| `%%` | The current job, the same as `%+`. |

## Examples

### 1. Suspend and resume

```sh
sleep 500
```

Press `Ctrl+Z`. The shell prints a line such as `[1]  + suspended  sleep 500`
and returns to the prompt. Then:

```sh
bg %1
```

The job continues in the background and the shell reports its job number and
PID. `fg %1` would bring it back to the foreground instead.

### 2. Bring the last job forward

```sh
fg
```

With no argument, `fg` selects the current job, which is the one marked with a
plus sign in [jobs](jobs.md). This is the fastest way back to an editor you
suspended with `Ctrl+Z`.

### 3. Start a job in the background directly

```sh
sleep 300 &
```

The `&` starts the job in the background and prints its job number and PID. The
job keeps running while you type other commands. Its output still goes to the
terminal, which can mix with what you are doing; redirect it to a file if that
is a problem.

### 4. Resume several stopped jobs

```sh
bg %1 %2
```

`bg` accepts more than one job and resumes each in the background. Check with
`jobs` first, because the numbers change as jobs finish.

### 5. Stop a job for good

```sh
kill %1
```

Sending `TERM` to the job number is the same as sending it to the job's process
group. This is cleaner than closing the terminal window, which sends `HUP` to
every job the shell is tracking.

## Variations

### zsh versus bash

| Task | zsh | bash |
| --- | --- | --- |
| Current job | `%+` or `%%` | `%+` or `%%` |
| Previous job | `%-` | `%-` |
| Resume in background | `bg %1` | `bg %1` |
| Resume all stopped | `bg` with no job, when one is stopped | `bg` with no job |
| Report job changes | `setopt notify` | `set -b` |

The job syntax is shared. The messages differ: zsh says `suspended` and bash
says `Stopped`, and the format of the job line is not the same. In a script,
none of this applies, because job control is off.

### macOS versus GNU/Linux

`fg` and `bg` are shell builtins, so the operating system does not change them.
The same zsh behaves the same way on Linux. What differs is the default shell:
macOS uses zsh and many Linux systems use bash, so the examples in a Linux
guide may show bash's messages and options.

## Common mistakes and safety

- `Ctrl+Z` suspends a process, it does not stop it. A suspended job still holds
  memory and open files until you resume or end it.
- `Ctrl+C` sends `INT`, which ends most foreground jobs. `Ctrl+Z` is the one
  that suspends.
- Closing the terminal window sends `SIGHUP` to the shell's jobs, including the
  ones in the background. Use `nohup command &` or a service manager for work
  that must continue after logout.
- A background job that writes to the terminal will interleave its output with
  yours. Redirect standard output and standard error to a file.
- `bg` needs a stopped job. Running it with no stopped job prints `bg: no
  current job` or a similar message and does nothing.
- Job numbers are per shell. `%1` in a new window refers to a different job, or
  to none.
- Do not suspend a job that is halfway through writing a file and leave it for
  a long time. Its locks can block other programs.

## Related commands

- [jobs](jobs.md) to list jobs and their numbers.
- [kill](kill.md) to end a job by PID or job number.
- [ps](ps.md) and [top](top.md) to find a job after the shell has lost it.
- [launchctl](launchctl.md) for long running work outside the shell.
- [history](history.md) to find the command that started the job.
