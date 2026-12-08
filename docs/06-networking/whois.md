# whois

Look up the registration record for a domain name or an IP address.

**Checked on:** macOS 14 with zsh. Results depend on the registry, its rate limits and its redaction rules, so the tests skip them and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
whois [-h host] [-p port] name
```

`whois` chooses a server from its built in list, sends the query and prints the
reply. For a domain it asks the registry; for an address it asks the regional
registry that holds that range. A referral line in the reply can point to the
registrar, which holds the more detailed record.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-h host` | Ask this whois server. |
| `-p port` | Use this port instead of 43. |
| `name` | A domain name, an IP address or a network. |

There is no flag for the record type. The server decides what to return, and a
query such as `domain example.com` is server specific. The macOS command is a
thin client; it does not validate or format the reply.

## Examples

### 1. A domain record

```sh
whois example.com
```

The reply starts with the registry record: the registrar, the creation and
expiry dates, the status codes and the name servers. Further down, the
registrar may include the registrant details, or a notice that they are
redacted for privacy. The field names and order differ between registries.

### 2. Find the registrar

```sh
whois example.com | grep -i '^ *registrar:'
```

Registry replies use lines such as `Registrar:` or `registrar:`. The `grep`
picks the line out of a long record. The exact field name varies by registry,
so a pattern that works for one top level domain can miss another.

### 3. Ask a specific server

```sh
whois -h whois.nic.google example.app
```

Some registries answer only on their own server. `-h` sends the query there
instead of the default. Use this when the default reply is a referral or a
message that the query is not supported.

### 4. An IP address

```sh
whois 8.8.8.8
```

An address query goes to the regional internet registry for that range. The
reply shows the network, the organisation and the abuse contact. It does not
show the customer who was assigned a single address, because that information
is not public.

### 5. Keep the important lines

```sh
whois example.com | sed -n '/Domain Name:/p;/Registry Expiry Date:/p;/Name Server:/p'
```

This prints the name, the expiry date and each name server from a registry
record. The labels differ between registries, so check the full reply once
before you rely on a filter.

## Variations

### macOS versus GNU/Linux

The macOS `whois` is a small BSD client. Linux systems usually have the same
program from `whois` package, with the same `-h` and `-p` options, but the
default server list and the handling of a query with no dot can differ. The
registry side is the same for both, because the reply comes from the server.

| Task | macOS | Linux |
| --- | --- | --- |
| Domain query | `whois example.com` | `whois example.com` |
| Choose server | `whois -h host name` | `whois -h host name` |
| Address query | `whois 8.8.8.8` | `whois 8.8.8.8` |
| Port | `whois -p 43 name` | `whois -p 43 name` |

### zsh versus bash

`whois` is a program, so the shells run it the same way. A domain name is not a
glob, but a query with a leading `!` or a bracket can be expanded by zsh. Quote
anything unusual. The output is plain text, so pipe it through `less` when it
is long.

## Common mistakes and safety

- Registrant details are often redacted for privacy, especially for personal
  domains in regions with data protection law. An empty registrant field is
  not a broken query.
- The registry record and the registrar record are different. The registry
  holds the domain's existence and name servers; the registrar holds the
  customer details and the billing contact.
- Public whois servers rate limit and sometimes block clients that send many
  queries. Do not loop over a list of domains.
- The reply can be long and can contain fields you did not ask for. Read the
  whole record before you quote one line.
- Dates are in the registry's own format and time zone. Do not assume they are
  local time.
- A `whois` query is public. The domain you ask about is visible to the server,
  so do not use it to check a name you consider private.
- The record is a snapshot. A recent transfer or renewal can take time to
  appear at the registry.

## Related commands

- [dig](dig.md) and [host](host.md) for the DNS records of the same name.
- [curl](curl.md) to test the web service after the lookup.
- [nc](nc.md) to check whether the whois port is reachable.
- [netstat](netstat.md) for the local connections.
- [manual checks](../manual-checks.md) for the checks that need a live network.
