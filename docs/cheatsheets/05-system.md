# System cheatsheet

The system commands people reach for most, grouped by what you are trying to do.
Each command links to the page with the full explanation.

## Processes

| Task | Command |
| --- | --- |
| Your own processes | [`ps`](../05-system/ps.md) |
| Every process | `ps aux`, or `ps -ef` |
| Choose columns | `ps -o pid,%cpu,%mem,command` |
| Most memory first | `ps aux -m` |
| Most CPU first | `ps aux -r` |
| Live view | [`top`](../05-system/top.md) |
| One sample for a script | `top -l 1 -o cpu -n 10` |
| Find by name | [`pgrep`](../05-system/pgrep.md) `-l name` |
| Find by arguments | `pgrep -fl "pattern"` |
| Watch one process | `top -pid 1234` |

## Signals

| Task | Command |
| --- | --- |
| Ask to stop | [`kill`](../05-system/kill.md) `1234` |
| Reload a daemon | `kill -HUP 1234` |
| Force stop | `kill -9 1234` |
| List signal names | `kill -l` |
| Signal by name | [`killall`](../05-system/killall.md) `name` |
| Dry run first | `killall -s name` |
| Signal by pattern | [`pkill`](../05-system/pkill.md) `-f "pattern"` |
| Signal your own only | `pkill -u "$USER" -f "pattern"` |

## Services

| Task | Command |
| --- | --- |
| List loaded jobs | [`launchctl`](../05-system/launchctl.md) `list` |
| Inspect your session | `launchctl print gui/$(id -u)` |
| Load your agent | `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.example.job.plist` |
| Restart a job | `launchctl kickstart -k gui/$(id -u)/com.example.job` |
| Unload a job | `launchctl bootout gui/$(id -u)/com.example.job` |
| Keep it off | `launchctl disable gui/$(id -u)/com.example.job` |

## This Mac

| Task | Command |
| --- | --- |
| macOS version | [`sw_vers`](../05-system/sw_vers.md) |
| Version only | `sw_vers -productVersion` |
| Build only | `sw_vers -buildVersion` |
| Architecture | [`uname`](../05-system/uname.md) `-m` |
| Kernel release | `uname -r` |
| Hardware summary | [`system_profiler`](../05-system/system_profiler.md) `SPHardwareDataType` |
| Software summary | `system_profiler SPSoftwareDataType` |
| Short shareable report | `system_profiler -detailLevel mini` |
| Uptime and load | [`uptime`](../05-system/uptime.md) |

## Identity and environment

| Task | Command |
| --- | --- |
| Current user | [`whoami`](../05-system/whoami.md) |
| User and groups | [`id`](../05-system/id.md) |
| User name only | `id -un` |
| Group names | `id -Gn` |
| All variables | [`env`](../05-system/env.md), or `printenv` |
| One variable | [`printenv`](../05-system/printenv.md) `HOME` |
| Variable for one command | `env EDITOR=nano git commit` |
| Empty environment | `env -i PATH=/usr/bin:/bin sh` |

## Date and time

| Task | Command |
| --- | --- |
| Date in your format | [`date`](../05-system/date.md) `'+%Y-%m-%d %H:%M'` |
| UTC | `date -u` |
| From a Unix timestamp | `date -r 1700000000` |
| Tomorrow | `date -v+1d` |
| Parse a date | `date -j -f '%Y-%m-%d' '2026-12-08' '+%A'` |
| This month | [`cal`](../05-system/cal.md) |
| Three months | `cal -3` |
| Day of year | `cal -j -y` |

## The shell's own state

| Task | Command |
| --- | --- |
| Recent commands | [`history`](../05-system/history.md) |
| Last ten | `fc -l -10` |
| Repeat last command | `!!` |
| List jobs | [`jobs`](../05-system/jobs.md) `-l` |
| Suspend a job | `Ctrl+Z` |
| Resume in background | [`bg`](../05-system/fg-bg.md) `%1` |
| Bring it back | `fg %1` |
| Time a command | [`time`](../05-system/time.md) `command` |
| Fixed timing format | `/usr/bin/time -p command` |

## Remember

- `kill` sends `TERM` by default. Try that before `-9`, which skips cleanup.
- `killall -s` is a dry run on macOS. On GNU `killall` the same flag means
  something else.
- `ps aux -m` and `ps aux -r` are the macOS sort flags. GNU uses `--sort`.
- `pgrep` and `pkill` match patterns, not exact names, unless you add `-x`.
- `top -l 1` is the form that exits. Plain `top` refreshes until you press `q`.
- `launchctl` system commands need `sudo`; your own agents do not.
- `date -d` is GNU and does not exist on macOS. Use `-v` and `-j`.
- `history` and `jobs` need an interactive shell. In a script, use `$!` and
  `wait`.
