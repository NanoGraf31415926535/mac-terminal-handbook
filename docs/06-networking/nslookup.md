# nslookup

Query DNS servers in a one shot command or in an interactive session.

**Checked on:** macOS 14 with zsh. Results depend on the live network and on the DNS servers, so the tests skip them and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
nslookup [name]
nslookup [name] [server]
nslookup -type=type name [server]
```

With no argument, `nslookup` starts an interactive prompt. With a name, it
queries the resolver once and prints the answer. The optional server argument
asks that server instead.

## Common flags and options

| Flag or command | What it does |
| --- | --- |
| `-type=type` | Ask for this record type, such as `A`, `MX` or `TXT`. |
| `-query=type` | Another name for `-type`. |
| `server name` | In interactive mode, use this server for later queries. |
| `set type=type` | In interactive mode, change the record type. |
| `exit` | Leave the interactive prompt. |
| `-debug` | Show the query and the response in more detail. |

The `set` commands are typed at the `>` prompt, not on the shell command line.
The one shot form is usually enough for a single question.

## Examples

### 1. A one shot lookup

```sh
nslookup example.com
```

```text
Server:		192.168.1.1
Address:	192.168.1.1#53

Non-authoritative answer:
Name:	example.com
Address: 93.184.216.34
```

`Server` is the resolver that answered, not the authoritative server for the
domain. `Non-authoritative` means the answer came from a cache. Neither word is
an error.

### 2. A record type

```sh
nslookup -type=MX example.com
```

The answer lists the mail exchangers with their preference numbers. `-type=NS`
shows the name servers and `-type=TXT` shows text records. The type name is not
case sensitive.

### 3. Ask a specific server

```sh
nslookup example.com 8.8.8.8
```

The server is the second argument. This is the same comparison as with
[host](host.md): if the local resolver and the public one disagree, the local
cache or configuration is the place to look. The port is 53 unless you use
`-port`.

### 4. Interactive mode

```sh
nslookup
```

```text
> server 8.8.8.8
> set type=MX
> example.com
> exit
```

The prompt runs queries until you type `exit`. It keeps the server and the type
between questions, which saves retyping when you are comparing several names.
`Ctrl+D` also leaves the prompt.

### 5. Reverse lookup

```sh
nslookup 8.8.8.8
```

An address is queried for a `PTR` record and the answer is printed as a name.
Not every address has one, and a `NXDOMAIN` answer for a private address is
normal.

## Variations

### macOS versus GNU/Linux

`nslookup` is part of BIND on both systems, so the behaviour is close. On
macOS it is in `/usr/bin`, and on Linux it is often in a package such as
`dnsutils` or `bind-utils`. The output formats can differ slightly between BIND
versions, and the resolver configuration is in a different place. For scripted
output, prefer [dig](dig.md) with `+short`.

| Task | macOS | Linux |
| --- | --- | --- |
| One query | `nslookup example.com` | `nslookup example.com` |
| Type | `nslookup -type=MX example.com` | `nslookup -type=MX example.com` |
| Server | `nslookup example.com 8.8.8.8` | `nslookup example.com 8.8.8.8` |
| Resolver file | system configuration | `/etc/resolv.conf` |

### zsh versus bash

`nslookup` is a program, so the shells run it the same way. In interactive
mode, the prompt reads from the terminal, so it does not work in a script.
Quote a name that contains a `?` or a bracket, because zsh can expand it as a
glob.

## Common mistakes and safety

- The `Server` line names the resolver that answered, which is usually your
  router or your provider. It is not the domain's authoritative server.
- `Non-authoritative answer` is normal for a cached answer. It does not mean
  the answer is wrong, only that it did not come directly from the domain.
- The interactive prompt is easy to mistake for a shell prompt. Commands such
  as `ls` do not work there. Type `exit` to return.
- An address in the command line is a reverse lookup, not a query for an `A`
  record. That is expected, but it surprises people who expect a forward lookup.
- `nslookup` is older than `dig` and its output is harder to parse. Use `dig`
  when the result goes into a script.
- Do not use a public resolver for confidential internal names. The query, and
  sometimes the answer, leaves your network.
- A resolver that refuses the query can look like a missing record. Check the
  server with a query you know should succeed.

## Related commands

- [dig](dig.md) for full output and tracing.
- [host](host.md) for the shortest form.
- [whois](whois.md) for the domain registration.
- [scutil](scutil.md) for the macOS resolver configuration.
- [curl](curl.md) to test the service after the name resolves.
