# host

Look up DNS records and print a short answer.

**Checked on:** macOS 14 with zsh. Results depend on the live network and on the DNS servers, so the tests skip them and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
host [options] name [server]
host -t type name [server]
```

With no type, `host` looks for `A`, `AAAA` and `MX` records and prints what it
finds. The optional server argument asks that server instead of the configured
resolver. An address as the name is a reverse lookup.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-t type` | Ask for this record type, such as `A`, `AAAA`, `MX`, `TXT` or `NS`. |
| `-a` | Ask for all records, which is the same as `ANY`. |
| `-v` | Verbose output, with the query and the server. |
| `-W seconds` | Wait this long for a reply. |
| `-4` | Use IPv4 only. |
| `-6` | Use IPv6 only. |

`host` is a simple wrapper around the resolver. For the full response with
flags and TTLs, use [dig](dig.md).

## Examples

### 1. A name lookup

```sh
host example.com
```

```text
example.com has address 93.184.216.34
example.com has IPv6 address 2606:2800:220:1:248:1893:25c8:1946
example.com mail is handled by 0 .
```

The lines are labels followed by the value. The `mail is handled by` line
appears because `host` asks for `MX` as well. A preference of `0` with a dot
means the domain accepts no mail, which is a valid answer.

### 2. One record type

```sh
host -t MX example.com
```

`-t` limits the query to one type. The output is one line per record, with the
preference number before the mail server name. Use `-t NS` for the name servers
and `-t TXT` for text records.

### 3. Ask a specific server

```sh
host example.com 8.8.8.8
```

The server comes after the name. This is the quick way to compare the local
resolver with a public one. If the two disagree, the local resolver or its
cache is the place to look.

### 4. Reverse lookup

```sh
host 8.8.8.8
```

```text
8.8.8.8 domain name pointer dns.google.
```

An address is converted to a `PTR` query automatically. The word `pointer` is
the record type, not a warning. A missing pointer record is common and does not
mean the address is unused.

### 5. Verbose output

```sh
host -v -t A example.com
```

`-v` adds the query, the server that answered and the response code. It is the
middle ground between the plain `host` line and the full `dig` report, and it
is enough to see whether the answer came from the server you expected.

## Variations

### macOS versus GNU/Linux

`host` is part of BIND on both systems, so the flags are the same where it is
installed. macOS ships it; some Linux systems do not until a DNS package is
added. The resolver configuration differs: macOS keeps it in the system
configuration, while Linux usually reads `/etc/resolv.conf`.

| Task | macOS | Linux |
| --- | --- | --- |
| Name lookup | `host example.com` | `host example.com` |
| MX records | `host -t MX example.com` | `host -t MX example.com` |
| Verbose | `host -v example.com` | `host -v example.com` |
| Show the resolver | `scutil --dns` | `cat /etc/resolv.conf` |

### zsh versus bash

`host` is a program, so the shells run it the same way. The only shell issue is
a name containing square brackets, which zsh treats as a glob. Quote unusual
names and IPv6 addresses.

## Common mistakes and safety

- The `mail is handled by 0 .` line is a real answer, not an error. It means
  the domain has a null MX record and does not accept mail.
- `host` prints the answer in a compact form and leaves out the TTL and the
  response code unless you add `-v`. When something is wrong, use [dig](dig.md)
  for the full report.
- A missing `AAAA` record does not mean the name is broken. IPv6 is optional
  for a host.
- `host` uses the resolver, so a cached answer can differ from the
  authoritative one for as long as the TTL.
- Do not use `host` in a loop against a public server. Public resolvers rate
  limit clients, and a rejected query looks like a missing record.
- The answer is not proof that a service works. Check the service with
  [curl](curl.md) or [nc](nc.md) after the name resolves.

## Related commands

- [dig](dig.md) for the full DNS response and `+trace`.
- [nslookup](nslookup.md) for the interactive form.
- [whois](whois.md) for the domain registration.
- [scutil](scutil.md) for the macOS resolver configuration.
- [ping](ping.md) once the name resolves.
