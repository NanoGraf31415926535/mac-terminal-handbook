# networksetup

Read and change the network services, DNS servers and proxy settings.

**Checked on:** macOS 14 with zsh. The reading commands need no special rights. Every setter needs administrator rights and is marked. Anything that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
networksetup -listallnetworkservices
networksetup -getinfo "service name"
networksetup -setdnsservers "service name" address ...
```

A network service is a named configuration such as `Wi-Fi` or `Ethernet`, not
an interface name such as `en0`. Put the service name in quotes when it
contains a space. Use `-listallnetworkservices` to see the exact names on this
Mac.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-listallnetworkservices` | List the services. An asterisk marks a disabled one. |
| `-listallhardwareports` | Map hardware ports to interface names such as `en0`. |
| `-getinfo service` | Show the address, subnet, router and status for a service. |
| `-getdnsservers service` | Show the DNS servers for a service. |
| `-setdnsservers service address ...` | Set the DNS servers. Needs `sudo`. |
| `-getwebproxy service` | Show the web proxy setting. |
| `-setwebproxy service host port` | Set the web proxy. Needs `sudo`. |
| `-setairportpower device on\|off` | Turn Wi-Fi on or off. Needs `sudo`. |

The setters change the system configuration immediately. `-setdnsservers` with
the word `Empty` clears the list and returns the service to DHCP. The Wi-Fi
specific commands have changed across recent macOS releases; check
`man networksetup` on your release before you use them (unverified for 14.4 and
later).

## Examples

### 1. List the services

```sh
networksetup -listallnetworkservices
```

```text
An asterisk (*) denotes that a network service is disabled.
Wi-Fi
Thunderbolt Bridge
```

The first line is a note, not a service. The names are exactly what the other
commands expect, including the capital letters. `Wi-Fi` is the usual name for
the wireless service on a modern Mac.

### 2. The current address

```sh
networksetup -getinfo "Wi-Fi"
```

Prints the IPv4 address, the subnet mask, the router and the IPv6 address when
there is one. It does not print the interface name; use
`-listallhardwareports` for that. The output is stable enough to read by eye,
but it is not a machine format.

### 3. The DNS servers

```sh
networksetup -getdnsservers "Wi-Fi"
```

With no custom servers, the answer is `There aren't any DNS Servers set on
Wi-Fi.`, which means the servers come from DHCP. That message is a normal
state, not an error.

### 4. Which interface is Wi-Fi

```sh
networksetup -listallhardwareports
```

Each block names the hardware port, the device, such as `en0`, and the Ethernet
address. This is how you connect a service name to the `en0` or `en1` that
[ifconfig](ifconfig.md) uses.

### 5. Set DNS servers for one service

```sh
sudo networksetup -setdnsservers "Wi-Fi" 1.1.1.1 8.8.8.8
```

This needs `sudo` and changes the setting immediately. List every server you
want, in order. To go back to the servers from DHCP, run
`sudo networksetup -setdnsservers "Wi-Fi" Empty`. Write down the old value
first, because there is no undo command.

## Variations

### macOS versus GNU/Linux

`networksetup` exists only on macOS. On Linux, the nearest tools are
`nmcli` for NetworkManager and `resolvectl` for systemd-resolved, and the
configuration files are different. The idea of a named service maps to a
NetworkManager connection, but the commands do not carry over.

| Task | macOS | Linux with NetworkManager |
| --- | --- | --- |
| List connections | `networksetup -listallnetworkservices` | `nmcli connection show` |
| Show an address | `networksetup -getinfo "Wi-Fi"` | `nmcli device show` |
| Show DNS | `networksetup -getdnsservers "Wi-Fi"` | `resolvectl status` |
| Set DNS | `sudo networksetup -setdnsservers "Wi-Fi" 1.1.1.1` | `nmcli connection modify ...` |

### zsh versus bash

`networksetup` is a program, so both shells pass the same arguments. The
service name is the part to quote. In zsh, an unquoted `Wi-Fi` is a plain word,
but an unquoted name with a space is split into two arguments, and the command
fails with a usage message. Quote every service name as a habit.

## Common mistakes and safety

- The service name is not the interface name. `networksetup -getinfo en0`
  fails, because `en0` is a device, not a service.
- The first line of `-listallnetworkservices` is a note. Do not copy it as a
  service name.
- Every setter changes the live configuration and most need `sudo`. There is no
  undo, so record the old value before you change a DNS server or a proxy.
- Changing DNS breaks name resolution if the new servers are unreachable. Keep
  a second way to reach the machine, and be ready to set `Empty`.
- A proxy set here applies to the whole service, not to one application. Check
  `-getwebproxy` before you assume the setting is the one you wanted.
- Wi-Fi power and network selection commands have changed in recent macOS
  releases. A command that worked on an older release can be deprecated or
  removed. Check the manual for your version.
- Do not change network settings on a remote machine unless you have another
  way in. A wrong DNS or proxy setting can lock you out of the very service you
  are using.

## Related commands

- [ifconfig](ifconfig.md) for the interface level view.
- [scutil](scutil.md) for the resolver and the computer name.
- [netstat](netstat.md) and [lsof](lsof.md) for connections.
- [dig](dig.md) and [host](host.md) to test the DNS servers you set.
- [manual checks](../manual-checks.md) for the privileged checks.
