# lsof

List the files, sockets and pipes that processes have open.

**Checked on:** macOS 14 with zsh. Reading your own processes needs no special rights. Other users' processes need `sudo`, and protected folders can need Full Disk Access; both are marked. Anything that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
lsof [options] [file ...]
lsof -i [protocol][@host][:port]
lsof -p pid
```

With no option, `lsof` lists every open file for every process you are allowed
to see. That is a long list. The `-i` form selects internet sockets, which is
the use most people want.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-i` | Show internet sockets. |
| `-i :port` | Show sockets using this port, local or remote. |
| `-i TCP` | Show TCP sockets only. Use `-i UDP` for UDP. |
| `-P` | Do not translate port numbers to service names. |
| `-n` | Do not translate addresses to host names. |
| `-p pid` | Show only this process. |
| `-u user` | Show only processes for this user. |
| `-c name` | Show only processes whose command starts with this name. |
| `+D directory` | Search a directory tree for open files. This can be slow. |
| `-a` | AND the selection options instead of OR. |

`-a` is the flag people forget. Two filters such as `-i` and `-p` are combined
with OR by default, so the output can contain more than you asked for. Add `-a`
to require both.

## Examples

### 1. Your network connections

```sh
lsof -i
```

The `COMMAND`, `PID`, `USER`, `FD`, `TYPE`, `NAME` and `NODE` columns show
which process holds each socket. `FD` values such as `3u` mean file descriptor
3, open for reading and writing. The `NAME` column shows the local and remote
addresses.

### 2. What is using a port

```sh
sudo lsof -nP -i :8080
```

`-n` skips host name lookups and `-P` keeps port numbers as numbers, so the
command returns quickly. `sudo` is needed when the process belongs to another
user or to root. If the port is not in use, the command prints nothing and
exits 1.

### 3. Listening TCP sockets

```sh
lsof -nP -iTCP -sTCP:LISTEN
```

`-iTCP` selects TCP and `-sTCP:LISTEN` keeps only the sockets in the listening
state. This is the per process version of what [netstat](netstat.md) shows
without process names. The protocol and state names are case sensitive.

### 4. One process

```sh
lsof -p 1234
```

Lists every file the process has open, including its libraries, its working
directory and its sockets. This is useful when a program holds a file that you
cannot delete, or when it keeps a log file open after you have rotated it.

### 5. Files under a directory

```sh
lsof +D ~/Library/Caches
```

`+D` walks the directory tree and reports files that are currently open. It can
take a while on a large tree, and on macOS it may need Full Disk Access for
protected folders. `+d` limits the search to the directory itself, without
descending.

## Variations

### macOS (BSD) versus GNU/Linux

`lsof` is the same program on both systems, so the common flags match. The
differences are in what the kernel exposes and in the permissions:

| Task | macOS | Linux |
| --- | --- | --- |
| Sockets | `lsof -i` | `lsof -i`, or `ss -tp` |
| Port owner | `sudo lsof -nP -i :8080` | `sudo lsof -i :8080`, or `ss -ltnp` |
| Open files in a tree | `lsof +D dir` | `lsof +D dir` |
| Protected folders | Full Disk Access may be needed | permissions apply |

On macOS, Full Disk Access is granted per application in System Settings, not
per command, so a script run from a terminal inherits the terminal's access.
Without it, `lsof` simply omits some files rather than printing an error.

### zsh versus bash

`lsof` is a program, so both shells pass the same arguments. A port filter such
as `:8080` contains a colon but no glob, so it needs no quotes. A directory
path with a space does need quotes. In zsh, an unquoted `+D ~/Library/*` would
be expanded by the shell before `lsof` sees it; let `lsof` do the walking.

## Common mistakes and safety

- Without `-n`, `lsof` resolves every address, which can make it very slow on a
  machine with a broken DNS setup.
- Without `-a`, filters are combined with OR. `lsof -i -p 1234` shows all
  internet sockets plus all files of that process, not just its sockets.
- `lsof` shows only what your user is allowed to see. A missing process usually
  means permission, not that the port is free. Use `sudo` when you have a
  reason.
- `lsof +D` on a home directory can take a long time and use a lot of memory.
  Start with a narrower directory.
- Closing an application can leave a file open in another process. `lsof` shows
  the holder, and killing that process is a last resort; save its work first.
- The `NAME` column can contain a path with spaces, and the columns are not
  fixed width. Do not split the output on spaces in a script.
- `lsof` is a snapshot. A socket can close between the listing and your next
  command.

## Related commands

- [netstat](netstat.md) for the tables without process names.
- [nettop](nettop.md) for per process network traffic.
- [ps](../05-system/ps.md) to identify the process behind a PID.
- [kill](../05-system/kill.md) to end a process that holds a port.
- [ifconfig](ifconfig.md) for the interface addresses.
