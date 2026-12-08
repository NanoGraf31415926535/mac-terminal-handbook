# netstat

Show network connections, the routing table and interface statistics.

**Checked on:** macOS 14 with zsh. Reading the tables needs no special rights. Some statistics need `sudo` and are marked. Anything that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
netstat [-an] [-f family] [-p protocol]
netstat -r [-an]
netstat -i [-b] [-d]
netstat -s [-p protocol]
```

With no option, `netstat` shows the active sockets for the protocols it knows.
The options select a different table: `-r` for routes, `-i` for interfaces and
`-s` for statistics.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-a` | Show all sockets, including the ones waiting for a connection. |
| `-n` | Print addresses and ports as numbers, with no name lookup. |
| `-r` | Show the routing table. |
| `-i` | Show interface statistics. |
| `-s` | Show per protocol statistics. |
| `-p protocol` | Limit statistics to a protocol such as `tcp` or `udp`. |
| `-f family` | Limit to an address family such as `inet` or `inet6`. |
| `-l` | Show only listening sockets. |
| `-b` | With `-i`, include bytes in and out. |
| `-v` | More verbose output. |

The `-s` TCP counters are reported as zero without root, because the kernel
restricts them. Run `sudo netstat -s -p tcp` when the numbers matter.

## Examples

### 1. Listening ports

```sh
netstat -an | grep LISTEN
```

```text
tcp4       0      0  127.0.0.1.631          *.*                    LISTEN
tcp6       0      0  ::1.631                *.*                    LISTEN
```

`-a` includes the listening sockets and `-n` keeps the ports as numbers, so no
name lookup slows the output. The local address and port are in the fourth
column. A service on `127.0.0.1` accepts only local connections; `*.*` or
`0.0.0.0` accepts from the network.

### 2. The routing table

```sh
netstat -rn
```

`-r` prints the routes and `-n` prints the addresses as numbers. The `default`
line is the gateway used when no more specific route matches. The `Flags`
column uses letters: `U` for up, `G` for a gateway, `H` for a host route. Read
the manual for the full set.

### 3. Interface statistics

```sh
netstat -i
```

One row per interface, with the maximum transmission unit, the number of
packets in and out, and the error and collision counts. The counters are
cumulative since the interface came up, so compare two samples rather than
reading one number on its own.

### 4. A specific protocol

```sh
netstat -an -p tcp
```

`-p` limits the output to TCP sockets. Use `-p udp` for UDP. On macOS, `-p` in
the statistics form selects a protocol too, and the two uses are easy to
confuse.

### 5. Watch one interface over time

```sh
netstat -i -I en0 -w 2
```

`-I` selects the interface and `-w 2` prints a new sample every two seconds
until you stop it with `Ctrl+C`. `-b` adds bytes in and out. This is a quick way
to see whether traffic is moving, though [nettop](nettop.md) gives per process
detail.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Listening sockets | `netstat -an \| grep LISTEN` | `ss -ltn`, or `netstat -ltnp` |
| Routing table | `netstat -rn` | `ip route`, or `netstat -rn` |
| Interface counters | `netstat -i` | `ip -s link`, or `netstat -i` |
| Which process owns a port | [lsof](lsof.md) | `ss -ltnp` shows the PID |

macOS keeps `netstat` as the documented tool. Linux has largely replaced it
with `ss` from iproute2, and many distributions no longer install it. The
column layout and the flags are similar but not identical, so a parsed line
from one system can be wrong on the other.

### zsh versus bash

`netstat` is a program, so both shells run it the same way. The pipeline with
`grep` is where the shells differ: in zsh an unmatched glob in the pattern is
an error, while bash passes it through. Quote the pattern and the address
family. `grep LISTEN` is a plain word, so it needs no quotes.

## Common mistakes and safety

- Without `-n`, `netstat` looks up every address and port, which can be slow
  and can hang when DNS is broken. `-n` is the faster and more predictable form.
- `netstat` does not show which process owns a socket on macOS. Use
  [lsof](lsof.md) `-i` for that.
- The counters are cumulative and wrap on a busy interface. A single number is
  not a rate; take two samples and divide by the interval.
- A listening socket on `127.0.0.1` is not reachable from another machine, even
  when the port number looks the same as a public one.
- The routing table is the kernel's current view. A VPN or a second interface
  can add routes that change which gateway is used.
- `-s` TCP counters need root. A zero without `sudo` is a permission result,
  not an idle machine.
- Do not parse `netstat` output in a long lived script. The format is not a
  stable interface, and it differs between releases.

## Related commands

- [lsof](lsof.md) to map a socket to a process.
- [nettop](nettop.md) for per process network use.
- [ifconfig](ifconfig.md) for the addresses themselves.
- [scutil](scutil.md) for reachability and the resolver.
- [nc](nc.md) to test a port that `netstat` shows as listening.
