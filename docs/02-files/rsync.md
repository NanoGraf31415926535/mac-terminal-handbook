# rsync

Copy files locally or over a network, skipping what is already there.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md). The rsync
Apple ships changed between releases: macOS 14 and earlier include rsync 2.6.9,
while macOS 15 and later ship openrsync. Run `rsync --version` before using the
less common flags, because the supported set differs.

## Syntax

```sh
rsync [options] source destination
rsync [options] source/ destination/
rsync [options] source user@host:path
rsync [options] user@host:path destination
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-a` | Archive mode: recurse, keep permissions, times, symlinks, owner and group. It does not include `-E`. |
| `-v` | Print each file as it is transferred. |
| `-n` | Dry run: show what would happen without changing anything. |
| `-z` | Compress during transfer, which helps on a slow link. |
| `-P` | Show progress and keep a partial file so a transfer can resume. |
| `--delete` | Remove files in the destination that are not in the source. |
| `--exclude pattern` | Skip paths that match the pattern. |
| `-e ssh` | Use ssh as the transport. |
| `-u` | Skip files that are newer in the destination. |
| `-c` | Compare by checksum instead of size and time. Slower, more exact. |
| `-E` | Apple specific: keep extended attributes, resource forks and ACLs. Both the old rsync and openrsync accept it. |

## Examples

### 1. See what a copy would do

```sh
rsync -avn Documents/ /Volumes/Backup/Documents/
```

The `n` in `-avn` is the dry run. It prints the file list and changes nothing,
which is the right first step for any copy you have not run before. Read the list
before removing the `n`.

### 2. Copy a folder to a backup disk

```sh
rsync -av Documents/ /Volumes/Backup/Documents/
```

The trailing slash on the source means "the contents of Documents". Without it,
the copy creates `/Volumes/Backup/Documents/Documents`. The destination's
trailing slash does not change the meaning, but writing it makes the intent
clear. The folder must exist; `rsync` creates the last part of a path only when
it is a single directory level.

### 3. Put the contents in a new folder

```sh
rsync -av Project/ /Volumes/Backup/Project-2024/
```

With a trailing slash on the source, the contents of `Project` land directly in
`Project-2024`, without an extra `Project` level. Copying without the slash does
the opposite, which is useful when you want a folder of folders.

### 4. Skip files you do not want

```sh
rsync -av --exclude '.git' --exclude 'node_modules' Project/ /Volumes/Backup/Project/
```

Patterns match relative to the source. A pattern with a leading slash is anchored
at the top of the transfer, so `--exclude '/build'` skips only the top level
`build`, while `--exclude 'build'` skips every directory with that name.
`--exclude-from file` reads one pattern per line.

### 5. Mirror a folder, deleting what is gone

```sh
rsync -avn --delete Photos/ /Volumes/Backup/Photos/
rsync -av --delete Photos/ /Volumes/Backup/Photos/
```

The first line is the dry run and it is not optional in practice. `--delete`
removes every file in the destination that is not in the source, so a wrong
source path turns a backup into a wipe. Run the dry run, read the list of
deletions, then run the real command.

### 6. Copy to another machine over ssh

```sh
rsync -avz -e ssh Project/ you@example.com:~/Project/
```

The transport is ssh, so keys and the ssh config work as usual. `-z` compresses,
which helps on a slow connection and costs some CPU. On a fast local network,
leave it out. For a first run, add `-n` and check the list.

### 7. Resume a large transfer

```sh
rsync -avP big-video.mov /Volumes/Backup/
```

`-P` is the same as `--partial --progress`. If the transfer is interrupted, run
the same command again and rsync continues from the partial file instead of
starting over. Add `-h` for human readable numbers.

## Variations

### macOS (BSD) versus GNU/Linux

Both sides run rsync, but not the same version:

- macOS 14 and earlier: rsync 2.6.9, from 2006, with Apple patches for extended
  attributes (`-E`) and resource forks.
- macOS 15 and later: openrsync, a reimplementation. Its manual page lists `-a`,
  `-E`, `--delete`, `--exclude`, `-e`, `-P` and `-u`, but it defines `-a` as
  `-Dgloprt`, which does not include extended attributes, so `-E` is still
  needed.
- Linux: usually rsync 3.x, which adds `--info=progress2`, `--dry-run` aliases and
  better incremental handling.

For anything beyond `-a`, `-v`, `-n`, `-z`, `--delete` and `--exclude`, check
`rsync --version` and the local `man rsync` on the machine you are using. The
same applies to the remote side: the version there can be older than yours.

### zsh versus bash

`rsync` is an external program, so the command is the same. The shells differ in
how the source path is built:

- An unquoted path with spaces splits into several arguments in both shells.
  Quote it, or use a variable in quotes.
- `rsync -av dir*/ backup/` expands in the shell before rsync starts, so each
  match becomes a separate source. In zsh an unmatched pattern stops the command;
  in bash the pattern is passed along and rsync reports a missing path.

## Common mistakes and safety

- **`--delete` with the wrong source.** This is the one that loses data. Run with
  `-n` first, every time, and check that the source path is the one you mean, not
  an empty directory or a mistyped mount point.
- **The trailing slash.** `src/` copies the contents; `src` copies the directory
  itself. Getting this wrong creates `dest/src/src` on the next run, and with
  `--delete` it can delete the wrong level.
- **Copying a folder into itself.** `rsync -a Photos/ Photos/backup/` keeps
  finding new files as it copies them. Exclude the destination or pick a
  destination outside the source.
- **Running as root.** With `sudo`, `-a` preserves the original owner and group,
  so files on the backup can belong to a user who does not exist on the other
  machine. That is fine for a restore and confusing for a share.
- **Assuming `-a` keeps everything.** It does not keep ACLs on older builds, and
  it does not keep extended attributes unless `-E` is given. Check a test file
  with `xattr` and `ls -le` after the first backup.
- **An unmounted backup disk.** If `/Volumes/Backup` is not mounted, the copy goes
  into a folder with that name on the startup disk, and with `--delete` the
  destination can look empty. Check `df` or `ls /Volumes` first.
- **Interrupting a transfer.** Without `-P`, the partial file is deleted on
  failure. With `-P` it stays, and a later run continues. Do not run two rsync
  jobs into the same destination at once.
- **One way only.** rsync is not a sync service. Running it in both directions
  without care can resurrect deleted files or create duplicates.

## Related commands

- [cp](cp.md) for small copies without the option list.
- [mv](mv.md) for moves on one volume.
- [xattr](xattr.md) for the attributes `-E` preserves.
- [chmod](chmod.md) and [chown](chown.md) for fixing permissions after a restore.
- `df -h` confirms the destination is mounted and has room. The df page is
  planned for the disk category.
