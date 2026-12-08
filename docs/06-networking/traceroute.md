# traceroute

Print the path that packets take to a host, hop by hop.

**Checked on:** macOS 14 with zsh. Results depend on the live network, so the tests skip them and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
traceroute [options] host [packet size]
```

`traceroute` sends probes with an increasing time to live, starting at 1. Each
router that drops a probe replies with an ICMP time exceeded message, which
prints one hop. The run ends when the destination answers or the maximum hop
count is reached.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-n` | Print addresses as numbers, with no name lookup. |
| `-m max_ttl` | Stop after this many hops. The default is 30. |
| `-w seconds` | Wait this long for each reply. The default is 3. |
| `-q nqueries` | Send this many probes per hop. The default is 3. |
| `-I` | Use ICMP echo probes instead of UDP datagrams. |
| `-d` | Enable socket level debugging, which adds detail. |
| `-f first_ttl` | Start at this hop instead of 1. |

`-I` usually needs `sudo`, because it opens a raw socket. The other examples
run as a normal user. The default probes are UDP datagrams to a high port,
which some firewalls drop.

## Examples

### 1. Trace a route

```sh
traceroute example.com
```

```text
traceroute to example.com (93.184.216.34), 30 hops max, 52 byte packets
 1  192.168.1.1 (192.168.1.1)  2.114 ms  1.982 ms  1.870 ms
 2  ...
```

Each line is one hop, with three round trip times, one per probe. A `*` in a
column means no reply arrived within the wait time. A row of three stars means
that router does not answer, which is common and not necessarily a fault.

### 2. Skip name lookups

```sh
traceroute -n example.com
```

`-n` prints addresses only. A reverse lookup at every hop can add several
seconds to the run when DNS is slow, so `-n` is the faster form. It is also
easier to copy into a report.

### 3. A short, fast trace

```sh
traceroute -n -m 15 -w 1 -q 1 example.com
```

This stops after 15 hops, waits one second per probe and sends one probe per
hop. It is much quicker than the default and still shows where the path stops.
Use it when the default run takes too long.

### 4. Try ICMP when UDP is blocked

```sh
sudo traceroute -I -n example.com
```

Some networks drop the default UDP probes but pass ICMP echo. `-I` changes the
probe type. It usually needs `sudo` to open a raw socket. If this works while
the default does not, the difference is in the filtering, not in the route.

### 5. Start further along the path

```sh
traceroute -n -f 5 example.com
```

`-f` sets the first time to live, so the output begins at hop 5. This is a way
to recheck a later part of a path without repeating the first hops. It only
works when the earlier hops are known to be stable.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Numeric output | `traceroute -n` | `traceroute -n` |
| Maximum hops | `traceroute -m 15` | `traceroute -m 15` |
| Wait per probe | `traceroute -w 1` | `traceroute -w 1` |
| ICMP probes | `traceroute -I` | `traceroute -I` |
| TCP probes | `traceroute -P tcp` | `traceroute -T` |
| Default probe | UDP to a high port | UDP to a high port |

The shared flags are the same. The TCP probe flag differs, and GNU `traceroute`
is not installed on every Linux system. macOS ships its own version, so the
command is present on a fresh install.

### zsh versus bash

`traceroute` is a program, so both shells run it the same way. A host name with
a bracketed IPv6 address such as `[2001:db8::1]` needs quotes in zsh, where an
unmatched bracket is a glob error. Quote any address you paste.

## Common mistakes and safety

- Three stars at a hop do not prove the host is down. Many routers are
  configured not to answer probes. Later hops that do answer show the path is
  still working.
- The path is not symmetric. `traceroute` shows the route out, while replies
  can take a different route back. The times are for the round trip.
- A change in latency at one hop is not always that router's fault. Queueing
  and the return path both affect the number.
- `-I` and `-d` can need `sudo`. Do not run the whole command under `sudo`
  unless the extra privilege is needed.
- Tracing to a host that does not answer can take 30 hops times 3 seconds.
  Limit the run with `-m` and `-w` before you assume it has hung.
- Do not use `traceroute` as a load test. It sends a small number of probes on
  purpose.
- IPv6 paths are traced with `traceroute6`, which is a separate command on
  macOS.

## Related commands

- [ping](ping.md) to check whether the host answers at all.
- [dig](dig.md) and [host](host.md) to check the name resolution.
- [netstat](netstat.md) for the local routing table.
- [scutil](scutil.md) for reachability from the system's point of view.
- [nc](nc.md) to test a specific TCP port along the way.
