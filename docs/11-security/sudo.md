# sudo

Run one command as the root user, the account that can change anything.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs `sudo`, a signed in keychain, a restart in Recovery mode, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

`sudo` asks for your own password, not the root password, and only an
administrator account may use it. The password is not echoed as you type it and
it is not part of the command. After a correct password, `sudo` runs the one
command you named as root and then returns you to your normal account.

Root is not a stronger version of your account. It is an account with no
permission checks left, so a wrong path, a wrong flag or a command copied from a
web page has nothing left to stop it. Treat every `sudo` line as a line that can
break the Mac, and read it twice before you press Return.

## Syntax

```sh
sudo [options] command
sudo -u user command
```

The options come before the command. Everything after the command name is
passed to that command, not to `sudo`.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-v` | Refresh the cached approval without running a command. |
| `-k` | Ignore the cached approval, so the next `sudo` asks again. |
| `-K` | Remove the cached approval completely. |
| `-l` | List the commands your account may run with `sudo`. |
| `-u user` | Run the command as this user instead of root. |
| `-i` | Start a login shell as root. |
| `-s` | Start a shell as root, without the login files. |
| `--` | End the options, so the next word is the command. |

The cached approval is a timestamp, and the default timeout is short, about five
minutes. Unverified: the exact default and the prompt text on macOS 14, because
both need an administrator password and a person at the keyboard.

## Examples

### 1. See what you may run

```sh
sudo -l
```

The command asks for your password, then prints the rules that apply to your
account. On a normal Mac this is usually "may run any command", because the
`admin` group is allowed to run everything. It changes nothing. Unverified: the
password prompt and the exact rule text, listed in
[manual checks](../manual-checks.md).

### 2. Read something only root can read

```sh
sudo ls /var/root
```

`/var/root` is the home folder of the root user, and your own account cannot
list it. With `sudo`, the listing works, and then your prompt returns to your
normal account. This is a read only example: nothing in `/var/root` is changed.
Do not edit or delete anything here. Unverified: it needs an administrator
password, so it is listed in [manual checks](../manual-checks.md).

### 3. Compare the account before and after

```sh
cd "$(mktemp -d)"
id -un
sudo id -un
```

The first line prints your user name and the second prints `root`. The commands
run inside a temporary directory made with `mktemp -d`, so nothing outside it is
touched, and these two commands write nothing at all. To see the difference
plainly, add `whoami` in the same way. Unverified: the `sudo` line needs your
password.

### 4. Make the next command ask again

```sh
sudo -k
sudo -v
```

`sudo -k` forgets the cached approval for this terminal, and the following
`sudo -v` asks for the password and refreshes it without running anything else.
Use `-k` when you are about to hand the Mac to someone else, or when you want to
be sure that a long sudo line really starts from a fresh check. Unverified: the
prompt and the timeout.

### 5. A root shell, and why it is a bigger step

```sh
sudo -s
```

This starts a shell where every command runs as root until you type `exit`. The
prompt usually changes to `#`, which is the only warning you get. A mistake ten
commands later is still a root mistake, and shell history now records root
commands. Prefer one `sudo` command at a time, and exit a root shell as soon as
the job is done. Unverified: the prompt text.

## Variations

### macOS (BSD) versus GNU/Linux

`sudo` is the same program on both sides, from the same upstream project, so the
flags above work the same way. The accounts around it differ:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Who may use `sudo` | members of the `admin` group | members of `sudo` or `wheel`, from `/etc/sudoers` |
| Root password | the root account is disabled by default | often has a password, sometimes locked |
| Enabling root | Directory Utility, or `dsenableroot` | `sudo passwd root` |
| Config file | `/etc/sudoers`, edited with `visudo` | `/etc/sudoers`, edited with `visudo` |
| Ask for a shell | `sudo -s` or `sudo -i` | `sudo -s` or `sudo -i` |

Do not enable the root account just to avoid typing `sudo`. An enabled root
account with a password is one more account that can be guessed or stolen, and
`sudo` already gives you the same power for one command.

### zsh versus bash

`sudo` is a program, so both shells run it the same way. The shell decides what
`sudo` sees, and that is where mistakes happen:

- A redirection belongs to the shell, not to `sudo`. In both shells,
  `sudo echo line > /etc/hosts` opens `/etc/hosts` as your user and fails, or
  writes as your user. Use `printf '%s\n' line | sudo tee -a /etc/hosts`.
- A glob is expanded before `sudo` runs, by your user. `sudo rm /tmp/*.log`
  expands the list as you, then deletes that list as root, which is the same
  result but a different path to check.
- History expansion in an interactive shell can turn `!` into an earlier
  command. Read the line after expansion, before you press Return.
- `sudo !!` repeats the last command as root. It is a common way to run a
  command a second time that was not safe the first time.

## Common mistakes and safety

- **`sudo rm -rf` with a space in the wrong place.** One space can turn a path
  into two, and one of them can be the whole file system. Root deletes what it
  is given, with no confirmation and no Trash. Check the path with `printf` and
  `ls` first, and never build a root delete from a variable you have not printed.
- **`sudo` on a chmod or chown from a web page.** Changing an owner or a mode as
  root can make a system file or an application folder unusable, and the page
  that gave you the line will not help you undo it. Ask why the file is owned by
  someone else before you change the owner.
- **`sudo` to fix a permission error.** A file you cannot write usually has the
  wrong owner because an earlier command ran as root. Fix the owner, do not
  raise your own rights.
- **Leaving a root shell open.** `sudo -i` and `sudo -s` keep root until you
  exit. A terminal left open on a shared desk is a root session for the next
  person.
- **A password on the command line.** There is no safe `sudo` password option
  for scripts. Any form that feeds the password in puts it in history, in the
  process list and in any log that records the command. This page does not show
  one, and neither should a script. Let `sudo` ask.
- **Editing `/etc/sudoers` by hand.** One syntax error can stop `sudo` from
  working for every account, which is hard to repair without Recovery mode. Use
  `sudo visudo`, which checks the file before it saves.
- **Believing `sudo` is a sandbox.** It does not restrict the command and it
  does not expire while the command runs. It removes the last thing that could
  say no.
- **System Integrity Protection still applies.** Some paths stay read only even
  for root. Turning SIP off to get around that is a separate and larger
  decision, covered on [csrutil](csrutil.md).
- **Unverified: the prompt, the timeout and every command that needs a
  password.** They are listed in [manual checks](../manual-checks.md).

## Related commands

- [chmod](../02-files/chmod.md) for permission bits, and why a `sudo chmod` is
  usually the wrong fix.
- [chown](../02-files/chown.md) for ownership, which is often the real problem.
- [csrutil](csrutil.md) for System Integrity Protection, the layer above root.
- [tccutil](tccutil.md) for the privacy permissions that `sudo` does not grant.
- [security](../09-macos-tools/security.md) for keychain lookups, which do not
  need root.
- [spctl](../09-macos-tools/spctl.md) for the Gatekeeper check on an app.
- [manual checks](../manual-checks.md) for the checks that need a password.
