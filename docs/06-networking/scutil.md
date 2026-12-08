# scutil

Read the system configuration: computer name, DNS, proxies and reachability.

**Checked on:** macOS 14 with zsh. Reading needs no special rights. `--set` needs `sudo` and is marked. Anything that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
scutil --get preference
scutil --dns
scutil --proxy
scutil -r host
scutil --set preference value
```

`scutil` talks to the system configuration store, which is the source of the
network and naming settings that the rest of macOS uses. With no arguments it
opens an interactive prompt; the forms below are the non interactive ones.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `--get ComputerName` | The friendly name shown in Finder and System Settings. |
| `--get LocalHostName` | The Bonjour name, usually ending in `.local`. |
| `--get HostName` | The name returned by `hostname`, when one is set. |
| `--dns` | Print the resolver configuration and the search domains. |
| `--proxy` | Print the proxy settings for the current configuration. |
| `-r host` | Report whether the host is reachable and how. |
| `-w key` | Wait for a dynamic store key to appear. |
| `--set preference value` | Change a name. Needs `sudo`. |

The three names are separate settings, and they can differ. `ComputerName` is
what people see, `LocalHostName` is used for Bonjour, and `HostName` is the
Unix host name and is often empty.

## Examples

### 1. The computer name

```sh
scutil --get ComputerName
scutil --get LocalHostName
scutil --get HostName
```

The first prints the name in System Settings, the second the Bonjour name such
as `Alexs-MacBook-Pro`, and the third prints `HostName: not set` when no Unix
host name has been assigned. The empty third value is normal on a default Mac.

### 2. The DNS configuration

```sh
scutil --dns
```

The output lists the resolvers in order of use, the search domains, and the
scoped resolvers for specific interfaces. A resolver shown for one interface
only applies while that interface is active. This is the macOS equivalent of
reading `/etc/resolv.conf`, which is not where macOS keeps this information.

### 3. Proxy settings

```sh
scutil --proxy
```

Prints the proxy dictionary for the current network configuration: whether HTTP,
HTTPS and SOCKS proxies are enabled, and their hosts and ports. It shows what
the system is configured to do, not what one application chooses to do.

### 4. Reachability

```sh
scutil -r example.com
```

```text
Reachable
```

`-r` reports whether the current network configuration can reach the name. The
possible answers include `Reachable`, `Not Reachable`, `Connection Required`
and `Directly Reachable Address`. The last two describe a connection that must
be established first, or a host on a directly attached network. The check does
not send a probe to the host; it asks the system's routing and DNS view.

### 5. Rename the computer

```sh
sudo scutil --set ComputerName "Alex MacBook"
sudo scutil --set LocalHostName alex-macbook
```

Both need `sudo` and change the live system configuration. The local host name
should contain only letters, numbers and hyphens, because it becomes part of a
DNS name. Changing it can interrupt Bonjour services until they reconnect.

## Variations

### macOS versus GNU/Linux

`scutil` exists only on macOS. On Linux, the nearest tools are `resolvectl` for
systemd-resolved, `hostnamectl` for the host name, and the display manager's
settings for the computer name. The configuration store behind `scutil` has no
direct counterpart, so a command from a Linux guide will not work.

| Task | macOS | Linux |
| --- | --- | --- |
| Computer name | `scutil --get ComputerName` | `hostnamectl` |
| DNS configuration | `scutil --dns` | `resolvectl status`, or `cat /etc/resolv.conf` |
| Proxy settings | `scutil --proxy` | environment variables or desktop settings |
| Reachability | `scutil -r host` | `ping`, `ip route get` |

### zsh versus bash

`scutil` is a program, so both shells pass the same arguments. The preference
name is one word with no spaces. A value with a space needs quotes, as in the
rename example. The output is plain text and the same in both shells.

## Common mistakes and safety

- `--set` needs `sudo` and changes the machine immediately. There is no undo
  command. Write down the old value first.
- Changing `LocalHostName` affects Bonjour, AirDrop and other local services
  until they pick up the new name. Use only letters, numbers and hyphens.
- `scutil -r` reports the system's view, not a test packet. A `Reachable`
  answer does not prove that the service on the host is working.
- The `--dns` output is long and can include scoped resolvers that apply only
  on one interface. Read the scope before you change a setting based on it.
- The proxy settings shown by `--proxy` are the system wide ones. An
  application can ignore them, and a shell can use environment variables
  instead.
- `scutil` without arguments is an interactive prompt with its own commands.
  It is not a shell, and shell commands typed there do not work. Use `quit` or
  `Ctrl+D` to leave.
- Do not use `scutil` to change network settings in a script unattended. A
  wrong name or proxy setting can make the machine hard to reach.

## Related commands

- [networksetup](networksetup.md) for services, DNS servers and proxies.
- [ifconfig](ifconfig.md) for the interface addresses.
- [dig](dig.md) and [host](host.md) to test name resolution.
- [netstat](netstat.md) for the routing table and connections.
- [uname](../05-system/uname.md) and [sw_vers](../05-system/sw_vers.md) for
  the host and system details.
