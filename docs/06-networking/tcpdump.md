# tcpdump

Capture and print the packets that cross a network interface.

**Checked on:** macOS 14 with zsh. Capturing needs `sudo` or access to the BPF devices, so the tests skip it and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
sudo tcpdump [-i interface] [-n] [-c count] [expression]
sudo tcpdump -r file [-n]
```

With no interface, `tcpdump` picks one, which may not be the one you want. The
expression is a BPF filter such as `port 443` or `host example.com`. The filter
goes last, after the options.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-i interface` | Capture on this interface, for example `en0`. |
| `-n` | Do not resolve addresses to names. |
| `-nn` | Do not resolve addresses or port numbers. |
| `-c count` | Stop after this many packets. |
| `-w file` | Write the raw packets to a capture file. |
| `-r file` | Read a capture file instead of an interface. |
| `-A` | Print each packet as ASCII, without the link layer. |
| `-X` | Print each packet in hex and ASCII. |
| `-v` | More detail per packet. Repeat for more. |
| `-s bytes` | Capture at most this many bytes per packet. |
| `-D` | List the interfaces it can capture on. |

Capturing normally needs root. macOS also lets an administrator join the
`access_bpf` group, which some tools create, so capture can run without `sudo`
for that account. The group is not present on a fresh install (unverified on
macOS 14).

## Examples

### 1. Watch traffic on one interface

```sh
sudo tcpdump -i en0 -n
```

`-i en0` names the interface and `-n` skips name lookups. The output is one
line per packet, with the time, the addresses, the ports, the flags and the
length. Stop it with `Ctrl+C`. The count of captured packets is printed at the
end.

### 2. Limit the capture

```sh
sudo tcpdump -i en0 -n -c 20 port 443
```

`-c 20` stops after twenty packets, and `port 443` filters to HTTPS traffic.
A limited capture is easier to read and does not fill the terminal. The filter
can be any BPF expression, such as `host 192.0.2.10` or `tcp and not port 22`.

### 3. Save a capture for later

```sh
sudo tcpdump -i en0 -w capture.pcap
```

`-w` writes the raw packets to a file that Wireshark and `tcpdump -r` can read.
The capture can grow quickly, so stop it when you have what you need. The file
can contain personal data; treat it like a log of everything on the interface.

### 4. Read a capture back

```sh
tcpdump -r capture.pcap -nn
```

`-r` reads a file and needs no `sudo`. `-nn` keeps addresses and ports as
numbers, so the output matches the filter you used. Add `-A` to see the payload
as text, which works for unencrypted protocols and is noise for TLS.

### 5. Watch DNS queries

```sh
sudo tcpdump -i en0 -n port 53
```

This shows the DNS packets without decoding them. To see the query name, use
`-A` and read the ASCII, or capture to a file and open it in Wireshark. Port 53
covers both UDP and TCP unless you add `udp` or `tcp` to the filter.

## Variations

### macOS (BSD) versus GNU/Linux

`tcpdump` is the same upstream program on both systems, so the flags above
work on Linux too. The interface names are the main difference: `en0` on macOS,
`eth0` or `wlan0` on Linux. Permissions also differ. Linux uses capabilities or
root, while macOS uses the BPF device permissions and the optional `access_bpf`
group.

| Task | macOS | Linux |
| --- | --- | --- |
| Interface names | `en0`, `en1` | `eth0`, `wlan0`, `lo` |
| List interfaces | `sudo tcpdump -D` | `tcpdump -D` |
| Run without root | `access_bpf` group | `setcap` on the binary |
| Read a file | `tcpdump -r file` | `tcpdump -r file` |

### zsh versus bash

The BPF filter is a set of words joined by `and`, `or` and `not`, and the shell
sees them as separate arguments. That is fine, because `tcpdump` joins them.
Parentheses in a filter are special to zsh and bash, so quote the whole
expression when you use them:

```sh
sudo tcpdump -i en0 -n 'tcp and (port 80 or port 443)'
```

Without the quotes, the shell tries to interpret the brackets and the command
fails.

## Common mistakes and safety

- Capturing everything on a busy interface can produce thousands of lines a
  second and slow the machine. Always add a filter or a packet count.
- A capture file can contain passwords, cookies and personal messages. Store it
  securely, keep it only as long as you need it, and delete it when you are
  done.
- `-w` writes raw packets, not text. Use `-r` or Wireshark to read it; `cat`
  shows binary noise.
- `-A` prints the payload of every packet in the filter, which includes any
  credentials sent over an unencrypted protocol.
- The capture is not a complete record. The kernel can drop packets under load,
  and wireless captures may miss frames.
- On macOS, capturing on the wrong interface is common. `en0` is usually Wi-Fi,
  but check `ifconfig` or `tcpdump -D` before you trust that.
- Do not capture on a network you do not administer or have permission to
  monitor. The content belongs to other people.

## Related commands

- [nettop](nettop.md) for a per process summary instead of packets.
- [netstat](netstat.md) and [lsof](lsof.md) for the sockets behind the traffic.
- [ifconfig](ifconfig.md) to find the interface name.
- [nc](nc.md) to generate a test connection.
- [dig](dig.md) to make a DNS query you can watch in the capture.
