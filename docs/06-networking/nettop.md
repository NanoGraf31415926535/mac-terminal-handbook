# nettop

Show network use per process, socket or route, updated as it changes.

**Checked on:** macOS 14 with zsh. The interactive display cannot be driven from a test, so the keys and the live figures are recorded in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
nettop [options]
nettop -P -l 1
```

With no options, `nettop` opens a full screen display that refreshes once a
second. Press `q` to leave it. `-P` collapses the view to one line per process,
and `-l 1` prints one sample and exits, which is the form for a script.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-P` | Show a per process summary only, without the connection detail. |
| `-l samples` | Logging mode: print this many samples and exit. `0` means forever. |
| `-L samples` | Like `-l`, but print comma separated values. |
| `-m mode` | Show `tcp`, `udp` or `route` instead of both socket types. |
| `-t type` | Limit to an interface type: `wifi`, `wired`, `loopback`, `awdl`, `expensive`, `external`. |
| `-p process` | Show one process, by name or PID. Can be repeated. |
| `-n` | Do not resolve addresses to names. |
| `-s seconds` | Seconds between samples. The default is 1. |
| `-J columns` | Show only these columns, comma separated. |

The interactive keys include `d` for delta output, `x` for exact numbers
instead of `MiB`, `e` to expand, `c` to collapse, `j` to choose columns and `h`
for help.

## Examples

### 1. Watch network use

```sh
nettop
```

The default view lists processes and their sockets, with bytes in and out. The
counts are cumulative for the life of the connection. Press `d` to switch to
the change since the last sample, which is easier to read for a busy machine.
Press `q` to quit.

### 2. One snapshot

```sh
nettop -P -l 1
```

`-P` gives one line per process and `-l 1` prints a single sample and exits. The
output is plain text when it is redirected, so it can be saved or filtered. The
figures are for the moment of the sample, not a total since boot.

### 3. Only Wi-Fi

```sh
nettop -t wifi -P -l 1
```

`-t` limits the sample to one interface type. This is useful on a laptop with
both Wi-Fi and a Thunderbolt Ethernet adapter, where the totals otherwise mix
the two. The type names are the ones in the table; `external` means every
defined non loopback interface.

### 4. One process

```sh
nettop -p Safari -P -l 1
```

`-p` takes a process name or a PID. The name must match what `nettop` displays,
which can be a truncated form. Use `ps -ax -o pid,comm` or
[lsof](lsof.md) to find the exact name or PID first.

### 5. The routing table view

```sh
nettop -m route -l 1
```

`-m route` shows traffic per route instead of per socket. This answers a
different question: which destination or interface the bytes are going to,
rather than which process is sending them. The columns change with the mode.

## Variations

### macOS versus GNU/Linux

`nettop` exists only on macOS. Linux has `iftop`, `nethogs` and `ss`, which are
separate programs with different output. `nettop` is the one that ships with
the system, so it needs no installation.

| Task | macOS | Linux |
| --- | --- | --- |
| Per process traffic | `nettop -P` | `nethogs` |
| Per connection traffic | `nettop` | `iftop`, `ss -ti` |
| Per route | `nettop -m route` | `ip -s route` |
| One sample | `nettop -P -l 1` | depends on the tool |

### zsh versus bash

`nettop` is a program, so both shells run it the same way. The arguments are
plain words. In logging mode the output can be piped to `grep` or `awk`, but
the column layout is not a stable machine format; prefer `-J` and `-L` when you
need to parse it.

## Common mistakes and safety

- The byte counts are cumulative for the connection, not a rate. Press `d` or
  take two samples to see what is moving now.
- Plain `nettop` never exits. Use `-l 1` for a script, and remember that `-l 0`
  runs forever.
- The display is redrawn in place, so the output is not in your scrollback.
  Redirect it or use logging mode when you want to keep it.
- A process owned by another user can show less detail. `sudo nettop` shows
  more, but it also runs as root for the whole display; use it only when you
  need to.
- The default view mixes TCP and UDP. Use `-m tcp` or `-m udp` when the
  protocol matters.
- Interface types such as `wifi` and `wired` are not the same as interface
  names such as `en0`. Use [ifconfig](ifconfig.md) when you need the device.
- Do not treat a large total as a fault. A browser with many open connections
  accumulates bytes quickly, and the total is not a measure of current speed.

## Related commands

- [lsof](lsof.md) for the sockets and the owning process.
- [netstat](netstat.md) for the tables and interface counters.
- [tcpdump](tcpdump.md) when you need the packets themselves.
- [ifconfig](ifconfig.md) for the interface names and addresses.
- [scutil](scutil.md) for the system's view of the network.
