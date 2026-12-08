# dig

Query DNS servers and print the answer, authority and additional sections.

**Checked on:** macOS 14 with zsh. Results depend on the live network and on the DNS servers, so the tests skip them and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
dig [@server] name [type] [options]
dig -x address
```

With no server, `dig` uses the resolver configured in System Settings. The
type defaults to `A` for a name and `PTR` for `-x`. The output has a header, a
question section, an answer section, an authority section and an additional
section unless you ask for less.

## Common flags and options

| Flag or form | What it does |
| --- | --- |
| `@server` | Ask this server, for example `@8.8.8.8`. |
| `-t type` | Ask for this record type, such as `A`, `AAAA`, `MX` or `TXT`. |
| `-x address` | Reverse lookup: address to name. |
| `+short` | Print only the answer values. |
| `+noall +answer` | Print only the answer section. |
| `+trace` | Follow the delegation from the root servers. |
| `+time=n` | Wait at most n seconds for a reply. |
| `+tries=n` | Try this many times before giving up. |

`dig` is part of BIND, and the same program runs on macOS and on Linux. The
`+` options are `dig`'s own, not shell options, so they are placed after the
name and the type.

## Examples

### 1. The address of a name

```sh
dig example.com
```

The answer section contains the `A` record and a TTL in seconds. The `status:`
line in the header is the outcome: `NOERROR` means the name exists and the
query was answered, while `NXDOMAIN` means the name does not exist. Read the
status before you read the address.

### 2. Only the answer

```sh
dig +short example.com
```

```text
93.184.216.34
```

`+short` prints just the values, one per line, which is the form to use in a
script. It hides the status and the TTL, so use the full output when something
looks wrong.

### 3. A specific record type

```sh
dig example.com MX
dig -t TXT example.com
```

Both forms ask for the same record type. The second is the explicit flag. `MX`
answers include a preference number and a mail server name. `TXT` answers can
contain several quoted strings, and the same name can have more than one.

### 4. Ask a particular server

```sh
dig @8.8.8.8 +noall +answer example.com
```

`@server` bypasses the local resolver and asks that server directly. The
`+noall +answer` pair prints only the answer section, which is easier to read
than the full report. This distinguishes a local resolver problem from a
problem at the server.

### 5. Reverse lookup

```sh
dig -x 8.8.8.8 +short
```

```text
dns.google.
```

`-x` turns the address into the `in-addr.arpa` name and asks for a `PTR`
record. Not every address has one, and a missing answer is normal for many
networks.

### 6. Follow the delegation

```sh
dig +trace example.com
```

`+trace` starts at the root servers and follows each referral to the
authoritative servers. It shows where a delegation breaks, which a single query
to a resolver cannot. It sends several queries, so it is slower and should be
used when you are diagnosing rather than for every lookup.

## Variations

### macOS versus GNU/Linux

`dig` is the same BIND tool on both systems, so the flags are the same. The
difference is availability: macOS ships it, while some minimal Linux systems
do not install it until the `dnsutils` or `bind-utils` package is added. The
`/etc/resolv.conf` that Linux uses is not how macOS configures DNS; macOS uses
the system configuration, which [scutil](scutil.md) can show.

| Task | macOS | Linux |
| --- | --- | --- |
| Query | `dig example.com` | `dig example.com` |
| Short answer | `dig +short example.com` | `dig +short example.com` |
| Show the resolver | `scutil --dns` | `cat /etc/resolv.conf` |
| Install | part of macOS | package `dnsutils` or `bind-utils` |

### zsh versus bash

The `+` and `@` characters are not special to either shell, so `dig +short
example.com` needs no quotes. An IPv6 address in brackets can be a glob in
zsh, so quote it. The `;` at the start of comment lines in `dig` output only
matters when you paste the output, not when you type the command.

## Common mistakes and safety

- `dig` asks a server and prints the answer. It does not flush a cache, change
  a record, or prove that a browser will resolve the same name. Caches at
  several layers can differ.
- `NXDOMAIN` from one server and an answer from another means a delegation or
  cache problem, not a broken local machine. Compare with `@8.8.8.8`.
- A TTL is a number of seconds, not a time. A low TTL is normal for a record
  that changes often.
- `+short` hides errors. If it prints nothing, run the same query without it
  and read the status.
- `+trace` sends queries to the root and the authoritative servers. It is a
  diagnostic, not something to put in a loop.
- The answer for a name can change between queries because of load balancing
  or a short TTL. Do not treat one answer as permanent.
- DNS answers can be spoofed on an untrusted network. `dig` does not validate
  DNSSEC unless you ask it to, and even then the resolver has to support it.

## Related commands

- [host](host.md) and [nslookup](nslookup.md) for the same lookups with a
  simpler output.
- [whois](whois.md) for the registration behind a domain.
- [ping](ping.md) and [curl](curl.md) after the name resolves.
- [scutil](scutil.md) to see the resolver configuration on macOS.
- [tcpdump](tcpdump.md) to watch the DNS packets themselves.
