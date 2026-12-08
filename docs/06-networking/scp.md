# scp

Copy files between this Mac and a remote host over SSH.

**Checked on:** macOS 14 with zsh. A copy needs a remote host and credentials,
so the tests skip it and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
scp [options] source ... target
scp [options] user@host:path localpath
```

A remote path is written as `user@host:path`. Without the colon, the path is
local. The target can be a directory, in which case the last part of the source
name is kept.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-r` | Copy a directory and its contents. |
| `-P port` | Connect to this port on the remote host. |
| `-i keyfile` | Use this private key. |
| `-C` | Compress the data during transfer. |
| `-p` | Keep the modification times and permissions. |
| `-v` | Verbose: show the connection and copy details. |
| `-q` | Quiet: no progress meter. |

`scp` uses uppercase `-P` for the port, while `ssh` uses lowercase `-p`. This is
the single most common mistake with the two commands. Recent OpenSSH versions
transfer over the SFTP protocol internally, but the command line is unchanged.

## Examples

### 1. Copy one file to a host

```sh
scp report.pdf user@example.com:/Users/user/Documents/
```

The trailing slash on the target means "into this directory". Without it, the
name is treated as a file name, and an existing directory with that name is
replaced only if the protocol allows it. The remote directory must already
exist and be writable.

### 2. Copy a file back

```sh
scp user@example.com:/var/log/system.log ./system.log
```

The remote path comes first, the local target second. A remote absolute path is
read from the remote machine's root, not from your home directory. Use `~/` for
a path relative to the remote home directory.

### 3. Copy a directory

```sh
scp -r user@example.com:/Users/user/project ./project
```

`-r` copies the directory and everything under it. Hidden files are included.
Symbolic links are followed, which can copy more than you expect or loop on a
link that points to a parent. Check the size before you start a large copy.

### 4. A non standard port and a key

```sh
scp -P 2222 -i ~/.ssh/id_ed25519 notes.txt user@example.com:notes.txt
```

`-P` changes the port for scp, and `-i` selects the key. The remote path has no
directory part, so the file is written relative to the remote home directory.
The key must be readable only by you, or `scp` refuses to use it.

### 5. Copy between two remote hosts

```sh
scp user@host1:/data/file.txt user@host2:/data/
```

`scp` connects to both hosts and relays the data through your machine. The
traffic is encrypted on each leg but is decrypted in between, and the command
needs credentials for both hosts. For a large transfer, log in to one host and
copy directly, or use `rsync`.

## Variations

### macOS versus GNU/Linux

`scp` is OpenSSH on both systems, so the flags are the same. The paths and the
account names differ, and the server has to be enabled on the target. On macOS,
Remote Login is in System Settings under General, Sharing. A Linux host usually
has `sshd` running already.

| Task | macOS | Linux |
| --- | --- | --- |
| Remote home path | `~/file` or `user@host:file` | `user@host:file` |
| Enable the server | System Settings, Sharing, Remote Login | start `sshd` |
| Alternative copy tool | `rsync` | `rsync` |

### zsh versus bash

`scp` is a program, so both shells pass the same arguments. The colon in
`host:path` is not special to either shell. A local file name with a colon is
the exception: `scp notes:2026.txt host:` is read as a remote host. Prefix the
path with `./` to make it local. In zsh, an unmatched glob in a local source
stops the command; quote the pattern or let `scp` see it.

## Common mistakes and safety

- `-P` with `scp` and `-p` with `ssh` are not interchangeable. A port in the
  wrong case is read as a different option and the copy fails.
- A remote path with a space needs quoting twice: once for your shell and once
  for the remote side. `scp "user@host:'My File.txt'" .` is one working form,
  but nested quoting is easy to get wrong. Rename the file or use `sftp`.
- `scp -r` follows symbolic links. A link to a large directory, or a loop, can
  copy far more than intended.
- The target directory has to exist. `scp` does not create it, and a missing
  directory produces an error that does not always name the path.
- Copying to a path without a trailing slash when the directory exists with the
  same name can replace a file or fail, depending on the target. Use the slash
  when you mean "into".
- Do not copy private keys or credential files to a host you do not control.
  The connection is encrypted, but the file stays on the other machine.
- Check the free space on the target before a large copy. A full disk can leave
  a partial file and an error.
- `scp` overwrites without asking. Keep a backup, or check the target first.

## Related commands

- [sftp](sftp.md) for an interactive session and for resuming work.
- [ssh](ssh.md) for the connection and the port options.
- [rsync](../02-files/rsync.md) for incremental and resumable copies.
- [nc](nc.md) to test the port before a large transfer.
- [manual checks](../manual-checks.md) for the checks that need a remote host.
