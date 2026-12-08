# ping

Send ICMP echo requests to a host and report the replies and round trip times.

**Checked on:** macOS 14 with zsh. Results depend on the live network, so the tests skip them and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
ping [options] host
```

With no count option, `ping` runs until you press `Ctrl+C` and then prints a
summary. `host` can be a name or an address. The command needs no `sudo`; macOS
allows ICMP echo through an unprivileged datagram socket.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-c count` | Stop after this many requests. |
| `-t timeout` | Stop after this many seconds in total. |
| `-i seconds` | Wait this long between requests. The default is one second. |
| `-s bytes` | Send this many data bytes in each packet. |
| `-q` | Quiet output, with only the summary. |
| `-n` | Print addresses as numbers, with no name lookup. |
| `-W milliseconds` | Wait this long for a reply to each request. |

On macOS `-t` is the total time the command may run. On Linux `-t` is the time
to live of the packet, and the total limit is `-w`. A copied Linux command with
`-t` can therefore behave differently.

## Examples

### 1. Check that a host answers

```sh
ping -c 4 example.com
```

```text
PING example.com (93.184.216.34): 56 data bytes
64 bytes from 93.184.216.34: icmp_seq=0 ttl=56 time=11.2 ms
...
--- example.com ping statistics ---
4 packets transmitted, 4 packets received, 0.0% packet loss
```

The summary is the part that matters: the loss percentage and the round trip
times. A single lost packet is common on a wireless network.

### 2. Stop a run after a time limit

```sh
ping -c 10 -t 5 example.com
```

This sends at most ten requests and stops after five seconds, whichever comes
first. It is useful in a script that must not hang when the network is down.
The exit status is 0 when at least one reply arrived, and non zero otherwise.

### 3. Quiet mode for a script

```sh
ping -q -c 3 -W 1000 192.168.1.1
```

`-q` prints only the summary, and `-W 1000` waits one second for each reply.
A router address answers quickly or not at all, so a short wait keeps the check
fast. The address here is a common private one; use the address of your own
gateway.

### 4. A larger packet

```sh
ping -c 3 -s 1200 example.com
```

`-s` sets the number of data bytes. A larger packet can reveal a path that
drops packets above a certain size, which is a sign of an MTU problem. Do not
raise it far beyond the MTU of the path; the packet will simply be lost or
fragmented, and the result is harder to read.

### 5. Numeric output

```sh
ping -n -c 2 8.8.8.8
```

`-n` skips reverse name lookups, so the output appears without waiting for DNS.
It also makes the output easier to compare between runs.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Count | `ping -c 4 host` | `ping -c 4 host` |
| Total time limit | `ping -t 5 host` | `ping -w 5 host` |
| Per packet wait | `ping -W 1000 host` | `ping -W 1 host` |
| Interval | `ping -i 2 host` | `ping -i 2 host`, root for below 0.2 |
| Stop at one reply | `ping -o host` | `ping -c 1 host` |
| Flood | not available | `ping -f host`, root only |

The units of `-W` differ: macOS takes milliseconds, GNU takes seconds. The
total limit is `-t` on macOS and `-w` on Linux. These two are the most common
reason a copied command behaves differently.

### zsh versus bash

`ping` is a program, so both shells run it the same way. The host name is not a
glob, but in zsh a name containing `[` or `?` can be expanded before `ping`
sees it. Quote unusual host names. The command runs until stopped, so in an
interactive shell remember `Ctrl+C`; in a script always add `-c`.

## Common mistakes and safety

- No reply does not prove the host is down. Many networks and hosts drop ICMP
  while still serving web traffic. Try [curl](curl.md) or [nc](nc.md) before
  you conclude anything.
- `ping` without `-c` or `-t` never exits. That is fine in a terminal and
  wrong in a script or a cron job.
- A successful ping only proves that ICMP reached the host. It says nothing
  about a service on a port, a certificate, or a name.
- Do not ping in a tight loop. The default interval is one second, and a flood
  of requests is rude to the network and can be treated as an attack. macOS
  does not offer `-f` at all.
- On a VPN or a firewall, the reply can come from a different address than the
  one you asked for. Read the `from` field rather than assuming it matches.
- The round trip time includes the path to the host and back. A low time to a
  nearby server does not mean your internet connection is fast in general.

## Related commands

- [traceroute](traceroute.md) to see where the path stops.
- [dig](dig.md), [host](host.md) and [nslookup](nslookup.md) to check the name.
- [nc](nc.md) to test a TCP or UDP port.
- [curl](curl.md) to test an HTTP service.
- [netstat](netstat.md) and [ifconfig](ifconfig.md) to inspect the local side.
