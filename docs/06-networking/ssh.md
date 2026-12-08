# ssh

Open an encrypted shell session on another machine.

**Checked on:** macOS 14 with zsh. A connection needs a remote host and credentials, so the tests skip it and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
ssh [options] [user@]host [command]
```

With no command, `ssh` opens an interactive shell. With a command, it runs that
command on the remote machine and returns, which is the form to use in a
script. The first connection to a host asks you to confirm its host key
fingerprint.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-p port` | Connect to this port instead of 22. |
| `-i keyfile` | Use this private key for authentication. |
| `-v` | Verbose: print the connection and authentication steps. |
| `-L local:host:port` | Forward a local port to a remote address. |
| `-R remote:host:port` | Forward a remote port back to a local address. |
| `-D port` | Start a SOCKS proxy on this local port. |
| `-N` | Do not run a remote command, only set up forwarding. |
| `-T` | Do not allocate a terminal. |
| `-J host` | Jump through this host to reach the target. |
| `-o option` | Set an option, for example `-o ConnectTimeout=5`. |

The target Mac must have Remote Login turned on in System Settings, under
General, Sharing. It is off by default. The account you connect to must be
allowed to log in, and the firewall must allow the port.

## Examples

### 1. A basic session

```sh
ssh user@example.com
```

The first time, `ssh` prints the host key fingerprint and asks whether to
continue. Compare the fingerprint with one the server's administrator can
confirm before you type `yes`. After that, the key is stored in
`~/.ssh/known_hosts` and the question does not appear again unless the key
changes.

### 2. A non standard port

```sh
ssh -p 2222 user@example.com
```

`-P` is the scp flag; `ssh` uses lowercase `-p`. Mixing the two is a common
error when copying a command from one tool to the other. The port must also be
allowed by the server's firewall.

### 3. A key instead of a password

```sh
ssh -i ~/.ssh/id_ed25519 user@example.com
```

`-i` names the private key. The matching public key must be in the remote
account's `~/.ssh/authorized_keys`. Keys with a passphrase ask for it on first
use; the agent can remember it for the session. Protect the private key with
file permissions of 600, because `ssh` refuses a key that others can read.

### 4. Forward a local port

```sh
ssh -N -L 8080:localhost:80 user@example.com
```

This opens port 8080 on your machine and forwards it to port 80 on the remote
machine, through the encrypted connection. `-N` keeps the session open without
a shell. Leave the command running in one terminal and use
`http://localhost:8080` in another. Stop it with `Ctrl+C`.

### 5. Run one command

```sh
ssh user@example.com 'sw_vers -productVersion'
```

The remote shell runs the command and its output comes back. Quote the command
so your local shell passes it as one argument. This is how a script checks a
remote machine without opening an interactive session, and it is the safer
form for automation.

## Variations

### macOS versus GNU/Linux

`ssh` is OpenSSH on both systems, so the flags are the same. The versions
differ, and the server side is configured differently: macOS manages Remote
Login in System Settings and in `launchd`, while Linux uses `sshd` and its own
service manager. A key that works on one side works on the other, but the
account names and the home directories are different.

| Task | macOS | Linux |
| --- | --- | --- |
| Enable the server | System Settings, Sharing, Remote Login | `sudo systemctl start sshd` |
| Server config | `/etc/ssh/sshd_config` | `/etc/ssh/sshd_config` |
| Authorised keys | `~/.ssh/authorized_keys` | `~/.ssh/authorized_keys` |
| Version | `ssh -V` | `ssh -V` |

### zsh versus bash

`ssh` is a program, so the shells pass the same arguments. Two shell points
matter. First, quote the remote command: `ssh host 'ls -l'` sends `ls -l` as one
argument, while `ssh host ls -l` also works because `ssh` joins the remaining
arguments, but the quoting rules differ for anything with a pipe or a glob.
Second, a local glob is expanded by your shell before `ssh` runs; to expand it
on the remote side, quote it and let the remote shell do the work.

## Common mistakes and safety

- Typing `yes` to an unknown host key without checking the fingerprint defeats
  the protection it exists for. Verify it once per host.
- A changed host key warning is serious. It can mean the machine was rebuilt,
  or it can mean an interception. Find out which before you remove the old key
  with `ssh-keygen -R host`.
- `-L` forwards a port to a remote address from the remote machine's point of
  view. `localhost:80` in `-L 8080:localhost:80` means the remote localhost,
  not yours.
- Opening `-R` or `-D` on a shared machine can expose your local network to
  others. Read what the forward does before you leave it running.
- Do not put passwords on the `ssh` command line. There is no password flag,
  and a password in a script is visible to every process on the machine.
- Disabling host key checking with `StrictHostKeyChecking=no` removes a real
  protection. Do not put it in a script that handles credentials.
- Keep private keys out of a repository and out of a backup that others can
  read. A key without a passphrase is a password in a file.
- Closing the terminal ends the session, and a long command started without
  `nohup` or `tmux` can be killed with it.

## Related commands

- [scp](scp.md) and [sftp](sftp.md) to copy files over the same connection.
- [nc](nc.md) to test whether the port is reachable at all.
- [ping](ping.md) and [traceroute](traceroute.md) for the path to the host.
- [dig](dig.md) to check the name before you connect.
- [manual checks](../manual-checks.md) for the checks that need a remote host.
