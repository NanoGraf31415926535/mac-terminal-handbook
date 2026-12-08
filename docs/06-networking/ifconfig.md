# ifconfig

Show and change the configuration of the network interfaces.

**Checked on:** macOS 14 with zsh. Reading the configuration needs no special rights. Every command that changes an interface needs `sudo` and is marked. Anything that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
ifconfig [-a] [interface]
ifconfig interface [address_family] [address] [parameters]
```

With no arguments, `ifconfig` prints every configured interface. Naming an
interface, such as `en0`, prints only that one. The changing forms take
parameters after the interface name and need `sudo`.

## Common flags and options

| Flag or parameter | What it does |
| --- | --- |
| `-a` | Show all interfaces, including the ones that are down. |
| `-l` | List the interface names only. |
| `-u` | With `-a`, show only interfaces that are up. |
| `-d` | With `-a`, show only interfaces that are down. |
| `up`, `down` | Mark the interface up or down. Needs `sudo`. |
| `inet address` | Set the IPv4 address. Needs `sudo`. |
| `netmask mask` | Set the IPv4 netmask. Needs `sudo`. |
| `mtu n` | Set the maximum transmission unit. Needs `sudo`. |
| `ether address` | Set the link level address. Needs `sudo`. |

Changing an address with `ifconfig` is a temporary change. The next reboot, or
the next DHCP lease, can replace it. For a lasting change, use
[networksetup](networksetup.md) or System Settings.

## Examples

### 1. Every interface

```sh
ifconfig
```

Each block starts with the interface name and its flags, then the `inet` line
with the IPv4 address and netmask, the `inet6` lines, the `ether` line with the
MAC address, and the counters. `lo0` is the loopback interface, and `en0` is
usually the primary network interface.

### 2. One interface

```sh
ifconfig en0
```

This prints only the block for `en0`, which is easier to read than the full
list. On a Mac with both Wi-Fi and Ethernet, the names can be `en0` and `en1`
and the assignment is not fixed across models. Check which one has the address
you expect.

### 3. The interface names only

```sh
ifconfig -l
```

Prints a space separated list such as `lo0 gif0 stf0 en0 en1 ...`. The names
are what the other commands take. `networksetup -listallhardwareports` maps the
names to the hardware, which is more useful when you are not sure which is
Wi-Fi.

### 4. The IPv4 address in a script

```sh
ifconfig en0 | awk '/inet / { print $2 }'
```

`ifconfig` output is not a stable machine format, but the `inet` line is
consistent enough for this common filter. The `awk` prints the second field,
which is the address. For a supported way to read the configuration, see
[scutil](scutil.md) or `networksetup -getinfo`.

### 5. Take an interface down and up

```sh
sudo ifconfig en0 down
sudo ifconfig en0 up
```

This needs `sudo` and it cuts every connection on that interface, including
the terminal session if you are connected over it. Only do it on a machine you
can reach physically, or in a virtual machine, and be ready to bring the
interface back up. On Wi-Fi, turning the interface down can also turn the radio
off.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| All interfaces | `ifconfig`, or `ifconfig -a` | `ip addr`, or `ifconfig -a` |
| One interface | `ifconfig en0` | `ip addr show eth0` |
| Names only | `ifconfig -l` | `ip -brief link` |
| Set an address | `sudo ifconfig en0 inet 192.0.2.10 netmask 255.255.255.0` | `sudo ip addr add 192.0.2.10/24 dev eth0` |
| Interface names | `en0`, `en1` | `eth0`, `wlan0` |

`ifconfig` is still present on macOS and is the documented tool there. Linux
has moved to the `ip` command from iproute2, and many distributions no longer
install `ifconfig` by default. The interface naming schemes are completely
different.

### zsh versus bash

`ifconfig` is a program, so both shells run it the same way. The shell part is
the quoting of an interface name, which is a plain word in both. If you build
the name in a variable, quote it: `ifconfig "$iface"`.

## Common mistakes and safety

- `sudo ifconfig en0 down` can end your remote session, disable Wi-Fi and leave
  the machine without a network until someone brings it up. Treat it as a
  physical action.
- Setting an address with `ifconfig` does not update the DNS settings or the
  router. Use [networksetup](networksetup.md) for a configuration that
  survives a restart.
- The interface name for Wi-Fi is not always `en0`. On a desktop with Ethernet
  it can be `en1`. Check `networksetup -listallhardwareports` first.
- `ifconfig` counters reset when the interface goes down, so a comparison
  before and after a restart is not meaningful.
- An address that duplicates another device on the network causes intermittent
  failures that are hard to diagnose. Check the range before you assign one.
- Changing the MTU can break connections that worked. Test on a machine you can
  reach, and note the original value first.
- Do not change the MAC address of an interface you do not own or on a network
  that forbids it.

## Related commands

- [networksetup](networksetup.md) for services, DNS and lasting changes.
- [netstat](netstat.md) for connections and the routing table.
- [scutil](scutil.md) for the resolver and reachability.
- [lsof](lsof.md) for the processes using a connection.
- [ping](ping.md) to test the address you configured.
