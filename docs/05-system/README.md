# 05. System

What the machine is doing: the processes that are running, the signals that
control them, the services launchd manages, the version and hardware of the
Mac, the account you are using, the environment, the date, and the shell's own
job control.

| Page | What it covers |
| --- | --- |
| [ps](ps.md) | A snapshot of the process table, with columns you choose. |
| [top](top.md) | A live view of processes and their CPU and memory use. |
| [kill](kill.md) | Send a signal to one process by PID. |
| [killall](killall.md) | Signal every process with a given name. |
| [pgrep](pgrep.md) | Find process IDs by name or command line. |
| [pkill](pkill.md) | Signal every process that matches a pattern. |
| [launchctl](launchctl.md) | Load, inspect and stop the services launchd manages. |
| [sw_vers](sw_vers.md) | The macOS product version and build. |
| [uname](uname.md) | The kernel name, release and architecture. |
| [system_profiler](system_profiler.md) | The hardware and software configuration. |
| [uptime](uptime.md) | How long the machine has run, and the load averages. |
| [whoami](whoami.md) | The user name the current process runs as. |
| [id](id.md) | User and group IDs, and the group list. |
| [env](env.md) | Print the environment or run a command with changes. |
| [printenv](printenv.md) | Print one environment variable or all of them. |
| [date](date.md) | Print, format, parse and calculate with dates. |
| [cal](cal.md) | A calendar for a month, a year or the months around today. |
| [history](history.md) | The commands you have run in this shell. |
| [jobs](jobs.md) | The jobs the current shell is tracking. |
| [fg and bg](fg-bg.md) | Move jobs between the foreground and the background. |
| [time](time.md) | Measure how long a command takes. |

## Where to start

If you are looking for something that is using the CPU, start with
[top](top.md) and [ps](ps.md). If you already have a process ID, [kill](kill.md)
sends it a signal; if you only have a name, use [pgrep](pgrep.md) first and
[pkill](pkill.md) or [killall](killall.md) after that.

The version and identity pages, [sw_vers](sw_vers.md), [uname](uname.md),
[whoami](whoami.md) and [id](id.md), are the ones to read before you report a
bug, because they answer the questions a maintainer will ask first.

Signals can end work that was not saved, and `sudo` extends that to the whole
machine. Each page marks the commands that need it. None of the pages in this
category need Full Disk Access; reading other users' open files is covered by
[lsof](../06-networking/lsof.md) in the networking category.

## Going further

- [System cheatsheet](../cheatsheets/05-system.md) for the one screen version.
- [Manual checks](../manual-checks.md) for the interactive and privileged
  checks that need a person on a real Mac.
- Previous category: [Search](../04-search/README.md).
- Next category: [Networking](../06-networking/README.md).
- Back to the [handbook index](../../README.md).
