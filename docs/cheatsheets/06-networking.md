# Networking cheatsheet

The network commands people reach for most, grouped by what you are trying to
do. Each command links to the page with the full explanation.

## HTTP

| Task | Command |
| --- | --- |
| Headers only | [`curl`](../06-networking/curl.md) `-I https://example.com` |
| Fetch quietly | `curl -s https://example.com` |
| Save with a chosen name | `curl -o page.html https://example.com` |
| Save with the remote name | `curl -O https://example.com/file.zip` |
| Follow redirects | `curl -L https://example.com` |
| Fail on an HTTP error | `curl --fail https://example.com` |
| Status and time | `curl -sS -o /dev/null -w '%{http_code} %{time_total}\n' URL` |
| POST JSON | `curl -X POST -H 'Content-Type: application/json' -d '{}' URL` |

## Names

| Task | Command |
| --- | --- |
| Full DNS answer | [`dig`](../06-networking/dig.md) `example.com` |
| Answer only | `dig +short example.com` |
| A record type | `dig example.com MX` |
| Ask a server | `dig @8.8.8.8 example.com` |
| Reverse lookup | `dig -x 8.8.8.8` |
| Short lookup | [`host`](../06-networking/host.md) `example.com` |
| Interactive lookup | [`nslookup`](../06-networking/nslookup.md) |
| Domain registration | [`whois`](../06-networking/whois.md) `example.com` |

## Reachability

| Task | Command |
| --- | --- |
| Four pings | [`ping`](../06-networking/ping.md) `-c 4 example.com` |
| Stop after a time | `ping -c 10 -t 5 example.com` |
| Quiet summary | `ping -q -c 3 example.com` |
| Path to a host | [`traceroute`](../06-networking/traceroute.md) `example.com` |
| Numeric path | `traceroute -n example.com` |
| Test a TCP port | [`nc`](../06-networking/nc.md) `-vz -w 3 host 443` |
| Listen on a port | `nc -l 8080` |
| Keep listening | `nc -k -l 8080` |

## Interfaces and settings

| Task | Command |
| --- | --- |
| All interfaces | [`ifconfig`](../06-networking/ifconfig.md) |
| One interface | `ifconfig en0` |
| Interface names | `ifconfig -l` |
| Service names | [`networksetup`](../06-networking/networksetup.md) `-listallnetworkservices` |
| Address and router | `networksetup -getinfo "Wi-Fi"` |
| DNS servers | `networksetup -getdnsservers "Wi-Fi"` |
| Resolver configuration | [`scutil`](../06-networking/scutil.md) `--dns` |
| Reachability | `scutil -r example.com` |
| Computer name | `scutil --get ComputerName` |

## Connections

| Task | Command |
| --- | --- |
| Listening ports | [`netstat`](../06-networking/netstat.md) `-an \| grep LISTEN` |
| Routing table | `netstat -rn` |
| Interface counters | `netstat -i` |
| Sockets per process | [`lsof`](../06-networking/lsof.md) `-i` |
| What holds a port | `sudo lsof -nP -i :8080` |
| Listening TCP per process | `lsof -nP -iTCP -sTCP:LISTEN` |
| Per process traffic | [`nettop`](../06-networking/nettop.md) `-P -l 1` |
| Capture with a filter | [`tcpdump`](../06-networking/tcpdump.md) `-i en0 -n -c 20 port 443` |

## Remote hosts

| Task | Command |
| --- | --- |
| Shell on a host | [`ssh`](../06-networking/ssh.md) `user@example.com` |
| Another port | `ssh -p 2222 user@example.com` |
| Run one command | `ssh user@example.com 'sw_vers -productVersion'` |
| Forward a local port | `ssh -N -L 8080:localhost:80 user@example.com` |
| Copy a file | [`scp`](../06-networking/scp.md) `file user@host:path` |
| Copy a directory | `scp -r dir user@host:path` |
| Download with scp | `scp user@host:file .` |
| Interactive transfer | [`sftp`](../06-networking/sftp.md) `user@example.com` |

## Remember

- `ssh -p` is lowercase for the port, `scp -P` and `sftp -P` are uppercase.
- `nc -l 8080` is the macOS listen form. `nc -l -p 8080` is a Linux habit and
  fails here.
- `ping -t` is a total time limit on macOS, not the packet time to live.
- `ifconfig`, `networksetup`, `nettop` and `scutil` are macOS tools. Linux uses
  `ip`, `nmcli`, `nethogs` and `resolvectl`.
- `tcpdump` needs `sudo` or BPF access. Limit a capture with a filter and `-c`.
- Add `-n` to `netstat`, `lsof` and `tcpdump` when DNS is slow or broken.
- A failed ping does not prove the host is down. Test the port and the service.
