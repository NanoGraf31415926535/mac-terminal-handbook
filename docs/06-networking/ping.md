# ping

Send ICMP echo requests to a host and report whether replies come back.

**Checked on:** macOS 14 with zsh. The examples need network access, so the tests skip them and the page is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
ping [options] host
ping6 [options] host
```

`ping` resolves the host, sends one echo request per second and prints a line
for each reply until you stop it with `Ctrl+C`. On macOS, `ping` uses IPv4 and
`ping6` uses IPv6. A host name that resolves to both is not tried on both; use
the command for the address family you want to test.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-c count` | Stop after this many requests. |
| `-i seconds` | Wait this long between requests. The default is one second. |
| `-t timeout` | Give up on a reply after this many seconds. |
| `-s size` | Send this many data bytes in each request. |
| `-W milliseconds` | Wait this long for a reply, in milliseconds. |
| `-n` | Do not resolve addresses back to names. |
| `-q` | Quiet summary only, without the per packet lines. |
| `-a` | Make a sound when a reply arrives. |
| `-v` | Verbose output. |

`-W` and `-t` both involve a timeout but are different on macOS: `-W` is the
wait for a reply in milliseconds, and `-t` is the overall timeout in seconds
for a reply. Check `man ping` on the machine you are using, because other
systems have used different meanings for `-W`.

## Examples

### 1. A short check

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

Four requests are enough to see whether the host answers and how stable the
round trip time is. The summary shows packet loss, which a single reply does
not.

### 2. A quiet summary for a script

```sh
ping -c 4 -q example.com
```

`-q` prints only the header and the summary. The exit status is 0 when at least
one reply arrived and non zero when none did, which makes `ping -c 1 -q host`
a simple reachability test in a script.

### 3. Numeric output

```sh
ping -c 4 -n 192.0.2.10
```

`-n` stops the reverse lookup, so the output shows addresses and no names. It
is faster and avoids a DNS problem making a reachability test look like a
failure.

### 4. A larger packet

```sh
ping -c 4 -s 1200 example.com
```

`-s` sets the data size. A larger packet can reveal a path that drops big
packets, which a default small ping does not show. Do not use a large size on
a network you do not control; it is traffic like any other.

### 5. IPv6

```sh
ping6 -c 4 ::1
```

`::1` is the IPv6 loopback. A reply proves the local IPv6 stack works without
leaving the machine. To test a name over IPv6, use `ping6` with the name; the
reply line shows the address that was used.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Stop after N | `ping -c 4 host` | `ping -c 4 host` |
| Interval | `ping -i 0.5 host` | `ping -i 0.5 host` |
| Wait for a reply | `ping -W 1000 host` (milliseconds) | `ping -W 1 host` (seconds) |
| Numeric only | `ping -n host` | `ping -n host` |
| IPv6 | `ping6 host` | `ping -6 host` |
| Flood | not available | `ping -f host` (root only) |

The `-c`, `-i` and `-n` flags agree. `-W` does not: macOS counts milliseconds
and GNU counts seconds, so a copied command can wait a thousand times longer
than intended. GNU `ping` also has `-f` for flood, which macOS does not, and
Linux uses `ping -6` rather than a separate `ping6`.

### zsh versus bash

`ping` takes no shell special characters, so the two shells run it the same
way. The one difference is how you stop it: `Ctrl+C` sends SIGINT in both. In a
script, always pass `-c` so the command ends on its own; a `ping` without a
count runs until it is interrupted, and a script that waits for it waits
forever.

## Common mistakes and safety

- Without `-c`, `ping` runs until you stop it. That is fine at the keyboard and
  wrong in a script, a cron job or a loop.
- ICMP can be blocked while the service itself is up. A failed ping is not
  proof that a web server is down; try the port with [nc](nc.md) or the URL
  with [curl](curl.md).
- A successful ping is not proof that the service works either. It only shows
  that the host answers ICMP.
- `-W` means milliseconds on macOS and seconds on GNU. Copying a command
  between the two can change a one second wait into a very long one.
- Flooding a host or a network you do not own is abusive and may be treated as
  an attack. Keep to a few packets.
- Some networks rate limit or deprioritise ICMP, so timings from `ping` are not
  a reliable measure of throughput.
- `ping` needs no `sudo` on macOS for ordinary use.

## Related commands

- [traceroute](traceroute.md) to see where the path stops responding.
- [nc](nc.md) to test a TCP port when ICMP is blocked.
- [curl](curl.md) to test the actual service.
- [dig](dig.md) and [host](host.md) when the name does not resolve at all.
- [nettop](nettop.md) to see traffic per process on the local machine.
