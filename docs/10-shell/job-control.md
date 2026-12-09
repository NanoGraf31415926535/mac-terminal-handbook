# Job control and background processes

Start work in the background, list it, move it between the background and the
foreground, and end it cleanly.

**Checked on:** written for macOS 14 with zsh. The patterns were run with bash 5 on Linux, and the zsh behaviour comes from the zsh manual; anything that needs a Terminal window, a login session or the macOS default files is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
command &                 # start the command in the background
jobs -l                   # job number, state and process ID
fg %1                     # bring job 1 to the foreground
bg %1                     # resume stopped job 1 in the background
wait                      # wait for the shell's background jobs
kill %1                   # signal a job by its job number
```

Job control means the shell keeps a table of the commands it started, gives
each one a number such as `%1`, and lets you move them between the foreground
and the background. The table belongs to one shell, and the foreground is the
job that can read your keyboard.

## Common flags and options

| Form | What it does |
| --- | --- |
| `&` | Run the command in the background and return the prompt. |
| `$!` | The process ID of the last command started with `&`. |
| `jobs -l` | List jobs with their process IDs. |
| `jobs -p` | Print only the process IDs. |
| `%1`, `%+`, `%-` | Select a job by number, the current job, the previous job. |
| `Ctrl+Z` | Suspend the foreground job. |
| `Ctrl+C` | Interrupt the foreground job. |
| `fg %1` | Move job 1 to the foreground. |
| `bg %1` | Continue stopped job 1 in the background. |
| `wait` | Wait for all background jobs. |
| `disown %1` | Remove job 1 from the shell's table. |
| `nohup command &` | Start a command that ignores `SIGHUP`. |
| `ps -p "$!"` | Look at the process, not at the job. |

Job control is on in interactive shells. A shell that runs a script starts with
it off, so `fg`, `bg` and `Ctrl+Z` do not work there. `jobs`, `$!` and `wait`
still work in a script, which is why scripts use them instead of job numbers.

## Examples

### 1. Start a job and keep its process ID

```sh
sleep 60 &
echo "$!"
ps -p "$!" -o pid=,command=
```

`&` starts `sleep` in the background and the shell prints a job number and a
process ID. `$!` holds that process ID, so you can use it before another
background command replaces it. The `ps` line shows the process, which is the
same process the job number points at.

### 2. Track more than one job

```sh
sleep 60 &
sleep 90 &
jobs -l
```

```text
[1]-  4120 Running                 sleep 60 &
[2]+  4121 Running                 sleep 90 &
```

The plus sign marks the current job, which is what `fg` uses when you give no
argument. The minus sign marks the previous one. The numbers after the job
number are process IDs. In an interactive zsh the state column is similar, and
the wording of the state can differ.

### 3. Wait for one job and read its status

```sh
sleep 2 &
pid=$!
wait "$pid"
echo "exit status $?"
```

`wait "$pid"` returns when that process ends and gives its exit status. With no
argument, `wait` waits for every background job the shell knows about. Waiting
for one process is more precise, and it is the form that works in a script.

### 4. Suspend a job and resume it

```sh
sleep 500
```

Press `Ctrl+Z`. The shell prints a line such as `zsh: suspended  sleep 500` and
returns the prompt. The job is stopped, not ended, and it keeps its memory and
open files. Then:

```sh
jobs
bg %1
fg %1
```

`bg %1` continues it in the background. `fg %1` brings it back to the
foreground, where it can read the keyboard again. Unverified: the keys and the
printed messages need a real Terminal window.

### 5. Let a job outlive the window

```sh
nohup sleep 60 > /dev/null 2>&1 &
disown
```

`nohup` starts the command so that it ignores `SIGHUP`, the signal a terminal
sends to its jobs when it closes. `disown` removes the job from the shell's
table, so the shell does not signal it on exit. With the redirections, no
`nohup.out` file is written. This keeps a command alive; it does not make it a
service. For work that must start at login or survive a reboot, use
[launchctl](../05-system/launchctl.md).

### 6. End a job by number and by process ID

```sh
sleep 600 &
kill %1
sleep 600 &
pid=$!
kill "$pid"
```

`kill %1` sends `TERM` to the job's process group. `kill "$pid"` sends it to one
process. The job number is only valid in the shell that printed it, while the
process ID is valid anywhere that can signal the process. After several
background commands, `$!` is the most recent one, so check with `jobs -l`
before you use it.

## Variations

### macOS (BSD) versus GNU/Linux

The job control commands are shell builtins, so the operating system does not
change them. The same zsh behaves the same way on Linux. What differs is the
default shell, which is zsh on macOS and often bash on Linux, and the programs
you put in the background:

- `nohup` is a program. Its output file is `nohup.out` in the current directory
  when standard output is a terminal, on both systems.
- `ps` is a program with different flags. `ps -p PID -o pid=,command=` works on
  macOS and on GNU `ps`, but many GNU forms such as `ps --pid` do not exist on
  macOS.
- A Linux system may have `systemd-run` for detaching work. macOS has
  [launchctl](../05-system/launchctl.md) instead.

### zsh versus bash

| Task | zsh | bash |
| --- | --- | --- |
| Job number | `%1` | `%1` |
| Report when a job ends | `setopt notify` | `set -b` |
| Start and disown in one step | `command &!` | Not supported |
| Leave the job table | `disown %1` | `disown %1` |
| Wait for the next job to finish | `wait` only | `wait -n` in bash 4.3 and later, not in 3.2 |
| List jobs with directory | `jobs -d` | Not supported |

The messages differ as well: zsh prints `suspended`, bash prints `Stopped`, and
the job line format is not the same. Do not parse that text. Use `jobs -p` for
process IDs, or keep `$!` when you start the job.

## Common mistakes and safety

- Background is not detached. Closing the Terminal window sends `SIGHUP` to the
  shell's jobs, so a background command usually dies with the window. Use
  `nohup` or `disown`, or a service manager for anything that must keep
  running.
- `$!` changes with every background command. After `cmd1 & cmd2 &`, `$!` is
  the process ID of `cmd2`. `jobs -l` is the reliable way to tell them apart.
- Job numbers are per shell. `%1` in another window is a different job, or no
  job at all, and the shell refuses it with a message.
- `Ctrl+Z` suspends a job and `Ctrl+C` interrupts it. A suspended job still uses
  memory and still holds open files. Resume it or end it rather than leaving it
  stopped for hours.
- A background job that tries to read from the terminal is stopped by the
  system, because two jobs cannot read the keyboard at once. Redirect its input
  from a file or from `/dev/null`.
- A background job that writes to the terminal mixes its output with your
  prompt. Add `> file 2>&1` or `> /dev/null 2>&1` when you start it.
- `disown` does not stop the process and does not protect it from every signal.
  `nohup` covers `SIGHUP`, and neither one survives a logout that ends the
  process group.
- `kill %1` and `kill "$pid"` are not interchangeable after the job table
  changes. Use the job number while the shell still lists the job, and the
  process ID when you saved it.
- In a script, job control is off, so a background job shares the process group
  of the script. `kill %1` then signals that whole group, the script included.
  Use `kill "$pid"` in a script.
- Signalling another user's process needs `sudo` and is outside the scope of
  this page. Unverified: needs `sudo` and a second user.
- `wait` for a process that has already been reaped returns an error status, so
  save `$!` and wait once.

## Related commands

- [jobs](../05-system/jobs.md) for the list itself.
- [fg and bg](../05-system/fg-bg.md) for moving jobs between foreground and
  background.
- [kill](../05-system/kill.md) for signals and process IDs.
- [ps](../05-system/ps.md) to find a process after the shell has lost the job.
- [launchctl](../05-system/launchctl.md) for work that must run without a
  terminal.
- [redirection and pipes](redirection-and-pipes.md) for keeping a background
  job's output out of your prompt.
- [history and completion](history-and-completion.md) to find the command that
  started a job.
- [manual checks](../manual-checks.md) for the interactive checks.
