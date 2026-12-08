# sftp

Copy files over SSH with an interactive prompt or a batch file.

**Checked on:** macOS 14 with zsh. A session needs a remote host and
credentials, so the tests skip it and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
sftp [options] [user@]host
sftp -b batchfile [user@]host
```

With no batch file, `sftp` opens a prompt where you type commands. The prompt
is not a shell: it understands a fixed set of file commands, and `ls` there
lists the remote directory.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-P port` | Connect to this port on the remote host. |
| `-i keyfile` | Use this private key. |
| `-b file` | Read commands from this batch file and exit. |
| `-C` | Compress the data during transfer. |
| `-v` | Verbose: show the connection details. |

Inside the prompt, the common commands are `ls`, `lls`, `cd`, `lcd`, `pwd`,
`get`, `put`, `mkdir`, `rm` and `bye`. The `l` prefix means the local side:
`lls` lists local files and `lcd` changes the local directory.

## Examples

### 1. Start a session

```sh
sftp user@example.com
```

```text
Connected to example.com.
sftp> pwd
Remote working directory: /Users/user
```

The prompt starts in the remote home directory. `pwd` reports the remote
directory, not the local one. `bye` or `exit` closes the session.

### 2. Download and upload

```sh
sftp> get report.pdf
sftp> lcd ~/Downloads
sftp> get report.pdf
sftp> put notes.txt
```

`get` copies from the remote side to the local working directory. `lcd` changes
the local directory, which is how you choose where the file lands. `put` copies
from the local side to the remote working directory. The two sides have
separate current directories.

### 3. Use another port and key

```sh
sftp -P 2222 -i ~/.ssh/id_ed25519 user@example.com
```

`-P` is the port and `-i` the key, as with [scp](scp.md). The key must have safe
permissions. A passphrase prompt appears before the session starts.

### 4. A batch file

```sh
printf 'cd /var/log\nget system.log\n' > fetch.txt
sftp -b fetch.txt user@example.com
```

`-b` runs the commands and exits, which makes it usable in a script. The file
needs one command per line. A failed command normally stops the batch, and the
exit status is non zero, so check it. `-b` reads from a file or from standard
input with `-`.

### 5. Copy a directory

```sh
sftp> get -r project
sftp> put -r project
```

`get -r` and `put -r` copy a directory tree. The recursive form follows the same
rules as [scp](scp.md) `-r`: symbolic links can make the copy larger than
expected, and existing files are overwritten.

## Variations

### macOS versus GNU/Linux

`sftp` is OpenSSH on both systems, so the commands and flags are the same. The
remote side has to run an SFTP server, which OpenSSH provides by default. On
macOS, Remote Login must be enabled before a connection can succeed. The home
directory paths differ, so `pwd` at the start of a session is a good habit.

| Task | macOS | Linux |
| --- | --- | --- |
| Remote home | `/Users/user` | `/home/user` |
| Enable the server | System Settings, Sharing, Remote Login | start `sshd` |
| Port flag | `sftp -P 2222` | `sftp -P 2222` |

### zsh versus bash

`sftp` is a program with its own prompt, so your shell only handles the command
that starts it. The batch file is read by `sftp`, not by the shell, so shell
quoting inside it does not apply. In the prompt, a file name with a space can
be written with quotes, but the prompt's parser is simpler than a shell's. When
a name is awkward, rename it locally first.

## Common mistakes and safety

- The prompt's `ls` lists the remote side, and `lls` lists the local side. A
  file that "is not there" is often on the other side of that distinction.
- `get` and `put` use the current directory of their own side. Run `pwd` and
  `lpwd` before a copy if you are not sure.
- Without `-b`, a failed command leaves you at the prompt rather than exiting.
  In a script, use `-b` and check the exit status.
- `-r` can copy much more than expected when symbolic links point upward. Look
  at the tree before you start.
- `sftp` overwrites existing files without a confirmation by default. Check the
  target directory first.
- Do not leave a session open on a shared machine. Anyone at the keyboard can
  use the connection you started.
- A password typed at the prompt is not echoed, but it still travels through
  the same encrypted channel. Prefer keys for automation, and never put a
  password in a batch file.

## Related commands

- [scp](scp.md) for a single command copy.
- [ssh](ssh.md) for a shell on the remote host.
- [rsync](../02-files/rsync.md) for resumable and incremental copies.
- [nc](nc.md) to test the port before you connect.
- [manual checks](../manual-checks.md) for the checks that need a remote host.
