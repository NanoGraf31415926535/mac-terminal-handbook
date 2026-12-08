# 06. Networking

Talking to other machines and inspecting the network: HTTP requests, name
lookups, routes, interfaces and Wi-Fi settings, open connections, remote shells
and file transfer, and packet capture.

| Page | What it covers |
| --- | --- |
| [curl](curl.md) | Fetch a URL, send headers and a body, and check the status. |
| [ping](ping.md) | Whether a host answers, and the round trip time. |
| [traceroute](traceroute.md) | The path to a host, hop by hop. |
| [dig](dig.md) | Full DNS queries, including `+trace` and reverse lookups. |
| [host](host.md) | Short DNS answers for a name or an address. |
| [nslookup](nslookup.md) | One shot and interactive DNS queries. |
| [whois](whois.md) | The registration record behind a domain or an address. |
| [ifconfig](ifconfig.md) | Interface addresses, netmasks and link state. |
| [networksetup](networksetup.md) | Services, DNS servers and proxy settings. |
| [netstat](netstat.md) | Connections, the routing table and interface counters. |
| [lsof](lsof.md) | The process behind an open socket or file. |
| [nc](nc.md) | Test a port, listen on one, or send raw data. |
| [ssh](ssh.md) | An encrypted shell on a remote host. |
| [scp](scp.md) | Copy files over SSH. |
| [sftp](sftp.md) | Copy files over SSH with a prompt or a batch file. |
| [tcpdump](tcpdump.md) | Capture the packets on an interface. |
| [nettop](nettop.md) | Network use per process, socket or route. |
| [scutil](scutil.md) | Computer name, DNS, proxies and reachability. |

## Where to start

For a web request that fails, work from the name outwards:
[dig](dig.md) or [host](host.md) for the name, [ping](ping.md) for the host,
[nc](nc.md) for the port, and [curl](curl.md) for the HTTP response. That order
tells you which layer is failing instead of guessing.

For a connection that should not be open, [lsof](lsof.md) and
[netstat](netstat.md) show the sockets, and [nettop](nettop.md) shows the
traffic. For a machine you need to reach, [ssh](ssh.md) is the shell and
[scp](scp.md) or [sftp](sftp.md) move the files.

Some commands in this category need `sudo`, and a few need a specific macOS
release or a network you can reach. Each page marks those cases, and the ones
that cannot run in CI are listed in [manual checks](../manual-checks.md).
`tcpdump` needs root or access to the BPF devices, and `lsof` can need Full
Disk Access to see files inside protected folders.

## Going further

- [Networking cheatsheet](../cheatsheets/06-networking.md) for the one screen
  version.
- [Manual checks](../manual-checks.md) for the live network and privileged
  checks.
- Previous category: [System](../05-system/README.md).
- Next category: [Disk](../07-disk/README.md).
- Back to the [handbook index](../../README.md).
