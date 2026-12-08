# jobs

List the jobs that belong to the current shell.

**Checked on:** macOS 14 with zsh. Job control exists only in an interactive shell, so the tests skip it and the page is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
jobs [-l] [-p] [job ...]
```

A job is a command or pipeline that the shell started and is still tracking.
Each job has a job number, written with a percent sign, such as `%1`. The same
number is used by [fg and bg](fg-bg.md) and by `kill`.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-l` | Print the process ID as well as the job number and state. |
| `-p` | Print only the process ID of the job's process group. |
| `%1` | Select job number 1. |
| `%+` | The current job, the one `fg` uses by default. |
| `%-` | The previous job. |
| `%name` | The job whose command starts with `name`. |

`-l` and `-p` are the portable flags. bash also has `-r` and `-s` for running
and stopped jobs; zsh accepts `-r`, `-s` and `-d` as well. The job state is
shown in the third column as `Running`, `Stopped`, `Done` or `Exit`.

## Examples

### 1. Start some jobs and list them

```sh
sleep 300 &
sleep 400 &
jobs
```

```text
[1]-  Running                 sleep 300 &
[2]+  Running                 sleep 400 &
```

The plus sign marks the current job and the minus sign the previous one. The
`&` at the end of the command is what made the job run in the background.

### 2. Show the process IDs

```sh
jobs -l
```

```text
[1]-  4321 Running                 sleep 300 &
[2]+  4322 Running                 sleep 400 &
```

The numbers after the job number are process IDs. Use one with [kill](kill.md)
or with `wait` when a script needs to act on the job.

### 3. Stop a job and check it

```sh
sleep 500
```

Press `Ctrl+Z` at the prompt to suspend it, then run `jobs`. The job is listed
as `Stopped` and gets a job number. `Ctrl+Z` suspends the process; it does not
end it. Use [fg](fg-bg.md) to bring it back or `kill %1` to stop it for good.

### 4. Select a job by name

```sh
jobs %sleep
```

`%sleep` selects the job whose command begins with `sleep`. If two jobs begin
with the same text, the shell reports an ambiguous job and prints the
candidates. Use the job number when that happens.

### 5. Wait for the jobs to finish

```sh
wait
```

`wait` with no arguments waits for all the shell's background jobs and returns
when they have finished. In a script, `wait "$pid"` waits for one process and
returns its exit status, which is more precise than waiting for everything.

## Variations

### macOS versus GNU/Linux

`jobs` is a shell builtin, not a program, so its behaviour follows the shell
rather than the operating system. The same zsh on Linux prints the same list.
On both systems, a script started with `#!/bin/sh` has job control off, and
`jobs` there is either empty or unavailable.

### zsh versus bash

| Task | zsh | bash |
| --- | --- | --- |
| List with PIDs | `jobs -l` | `jobs -l` |
| Running jobs only | `jobs -r` | `jobs -r` |
| Stopped jobs only | `jobs -s` | `jobs -s` |
| Job number format | `%1` | `%1` |
| Notify on finish | `setopt notify` | `set -b` |

The list format is similar but not identical. zsh shows the job state in a
column and can include the directory with `jobs -d`; bash prints a shorter
line. Do not parse the output in a script. Use `jobs -p` for PIDs or keep the
PID from `$!` when you start the job.

## Common mistakes and safety

- `jobs` in a script prints nothing useful. Non interactive shells have job
  control off. Use `$!` and `wait` instead.
- Closing the terminal window sends `SIGHUP` to the shell's jobs. Background
  does not mean detached. Use `nohup`, or a service manager such as
  [launchctl](launchctl.md), for work that must survive the window.
- The job number is local to the shell. `%1` in one terminal is not the same
  job as `%1` in another.
- A stopped job still holds its memory and any files it had open. Stopping a
  job is not a way to save resources; end it or let it run.
- A background job that reads from the terminal is stopped by the system when
  it tries to read. That is why some commands seem to freeze when started with
  `&`. Redirect its input from a file or from `/dev/null`.
- `jobs` output changes between shells and versions. Do not write a script that
  depends on its exact text.

## Related commands

- [fg and bg](fg-bg.md) to move jobs between the foreground and background.
- [kill](kill.md) to signal a job by PID or by job number.
- [ps](ps.md) and [top](top.md) to see jobs after the shell has lost track.
- [launchctl](launchctl.md) for work that must keep running after logout.
- [history](history.md) for the commands that started the jobs.
