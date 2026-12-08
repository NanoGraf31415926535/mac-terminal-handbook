# nc

Open a TCP or UDP connection, listen on a port, or test whether a port is
reachable.

**Checked on:** macOS 14 with zsh. The tests skip anything that needs a real
network or a listening port that the machine does not already have. Anything
that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
nc [options] host port
nc -l [options] port
```

`nc` reads from standard input and writes to the connection, or the other way
round when it listens. It exits when the connection closes or the input ends.
The macOS version is the OpenBSD netcat, which is not identical to the
traditional netcat or to ncat.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-l` | Listen for a connection instead of starting one. |
| `-v` | Verbose: report the connection on standard error. |
| `-z` | Scan mode: connect, send nothing, and report whether the port is open. |
| `-w seconds` | Give up after this many seconds. |
| `-u` | Use UDP instead of TCP. |
| `-k` | With `-l`, keep listening after a connection ends. |
| `-n` | Do not resolve addresses or service names. |
| `-p port` | Use this local port. It cannot be combined with `-l`. |

The macOS manual states that `-l` cannot be used with `-p`, `-s` or `-z`. To
listen, put the port after `-l`: `nc -l 8080`. A Linux habit of
`nc -l -p 8080` does not work here.

## Examples

### 1. Test a TCP port

```sh
nc -vz -w 3 example.com 443
```

```text
Connection to example.com port 443 [tcp/https] succeeded!
```

`-z` makes `nc` connect and close without sending data, `-v` prints the result
and `-w 3` caps the wait at three seconds. The exit status is 0 for a
successful connection and non zero otherwise, which makes it usable in a
script. The test needs network access.

### 2. Listen on a port

```sh
nc -l 8080
```

`nc` waits for one connection and prints whatever the client sends. Type a
reply and press Return to send it. `Ctrl+D` closes your side. The macOS
firewall may ask whether to allow incoming connections the first time. Use a
port above 1024, because lower ports need `sudo`.

### 3. Send a line to a listener

```sh
printf 'hello\n' | nc -l 8080
```

The pipe sends the line as soon as a client connects, then closes. In another
terminal, `nc 127.0.0.1 8080` receives it. This is a quick way to check that a
port is reachable without a real server.

### 4. Keep listening for more connections

```sh
nc -k -l 8080
```

`-k` keeps the listener open after each connection ends, until you stop it with
`Ctrl+C`. Without `-k`, `nc` exits after the first client, which surprises
people testing a service by hand. `-k` is only valid with `-l`.

### 5. A UDP check

```sh
nc -u -w 3 -v 192.168.1.1 53
```

`-u` selects UDP. A UDP port has no handshake, so a successful connection here
only means the packet was sent. A reply, or the lack of an ICMP port
unreachable message, is the only evidence that something is listening. Use a
DNS query or [dig](dig.md) for a real test of port 53.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (OpenBSD nc) | GNU/Linux (often OpenBSD nc too) |
| --- | --- | --- |
| Listen on a port | `nc -l 8080` | `nc -l 8080`, or `nc -l -p 8080` in some builds |
| Listen and keep open | `nc -k -l 8080` | `nc -k -l 8080` |
| Scan a port | `nc -z host port` | `nc -z host port` |
| Run a command on connect | not supported | `nc -e`, in some builds |
| UDP | `nc -u host port` | `nc -u host port` |

The `-e` flag is absent from the macOS build, which is a security decision. The
listen syntax differs between netcat implementations, so `nc -l -p 8080` from a
Linux guide fails on macOS with a usage message.

### zsh versus bash

`nc` is a program, so both shells pass the same arguments. The pipe into `nc` is
the shell part: `printf` in both shells produces the same bytes. In zsh, an
unquoted glob in a host argument is an error, so quote anything unusual. The
`-w` value is in seconds in both.

## Common mistakes and safety

- `nc -l 8080` accepts one connection and then exits. Use `-k` to keep it open,
  and remember that it stops when you press `Ctrl+C`.
- A listening `nc` is reachable by anyone who can reach the port. Do not leave
  one open on an untrusted network, and do not use it to transfer sensitive
  data without encryption.
- The macOS firewall can block incoming connections. If a test from another
  machine fails, check the firewall before you assume `nc` is broken.
- `-z` only proves that a TCP handshake completed. It does not prove that the
  service is healthy or that it speaks the protocol you expect.
- A UDP test is not a connection test. There is no handshake, so a silent
  result is ambiguous.
- `-p` sets the local port for an outgoing connection and cannot be combined
  with `-l` on macOS. The listening port goes after `-l`.
- Do not use `nc` as a file server on a shared network. It has no
  authentication and no access control.

## Related commands

- [curl](curl.md) to test an HTTP service properly.
- [ping](ping.md) to check that the host answers at all.
- [netstat](netstat.md) and [lsof](lsof.md) to see the listening socket.
- [ssh](ssh.md) for an encrypted connection to a remote shell.
- [tcpdump](tcpdump.md) to see what actually crossed the interface.
