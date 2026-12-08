# whoami

Print the user name that the current process is running as.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
whoami
```

`whoami` takes no options on macOS. It prints one name and exits. It is
equivalent to `id -un`.

## Common flags and options

| Flag | What it does |
| --- | --- |
| none | The macOS version has no options. |

GNU `whoami` also takes no options. If you need the numeric user ID, use
[id](id.md). For the full name, read it from the directory service with
`dscl . -read /Users/$(id -un) RealName`.

## Examples

### 1. The current user

```sh
whoami
```

```text
alex
```

This is the account name, the short name, not the display name in the menu bar.

### 2. After sudo

```sh
whoami
sudo whoami
```

The first prints your own account. The second prints `root`, because `sudo`
runs the command as the superuser. The shell's `$USER` variable does not change
under `sudo`, which is why the two answers can differ in one session.

### 3. In a script that must not run as root

```sh
if [ "$(whoami)" = "root" ]; then
  echo "do not run this as root" >&2
  exit 1
fi
```

Comparing the name is simple and readable. A numeric check with `id -u` and
`-eq 0` is more robust if the account name could be different, but `root` is
always `0` on macOS.

### 4. Check the identity that a command will use

```sh
sudo -u _www whoami
```

`sudo -u` runs the command as another account. `_www` is the web server user on
macOS. This needs `sudo` and is a way to confirm which account a service will
use without changing anything.

## Variations

### macOS (BSD) versus GNU/Linux

`whoami` behaves the same on both: it prints the effective user name. The
difference is in what surrounds it. On macOS the short name comes from the
local directory service, and on Linux from `/etc/passwd` or another name
service. The output is a name in both cases.

| Task | macOS | Linux |
| --- | --- | --- |
| Effective user name | `whoami` | `whoami` |
| Numeric user ID | `id -u` | `id -u` |
| Full name | `dscl . -read /Users/$(id -un) RealName` | `getent passwd $(id -u)` |
| All groups | `id -Gn` | `id -Gn` |

### zsh versus bash

`whoami` is a program, so both shells run it the same way. Do not confuse it
with the shell variable `$USER`, which is set when the shell starts and is not
changed by `sudo`. `whoami` reports the process identity; `$USER` reports what
the shell was told at login.

## Common mistakes and safety

- `whoami` prints the effective user, not the real user. A setuid program can
  see a different answer from the account that launched it.
- `$USER` and `whoami` can disagree after `sudo`, `su`, or a script that changes
  its user. Use `whoami` or `id -u` when the answer has to be the process
  identity.
- The name is the short account name. It is not the display name, the email
  address, or the Apple ID.
- `whoami` is read only and needs no special rights.
- Checking for `root` by name fails if the account has been renamed or if the
  check runs in a context where the name is localised. Check the ID instead.

## Related commands

- [id](id.md) for the user and group IDs and the group list.
- [env](env.md) and [printenv](printenv.md) for the environment, including
  `$USER`.
- [ps](ps.md) for the user column of running processes.
- [sudo](https://ss64.com/mac/sudo.html) for running a command as another user
  (external link).
- [who](https://ss64.com/mac/who.html) for the users logged in to the machine
  (external link).
