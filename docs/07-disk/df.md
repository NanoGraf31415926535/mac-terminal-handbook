# df

Show the free space on each mounted file system.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
df [options]
df [options] file ...
```

With no arguments, `df` reports every mounted file system. With a path, it
reports only the file system that holds that path.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-h` | Human units: `1.2Gi`, `450Mi`. |
| `-H` | Human units with powers of 1000 instead of 1024. |
| `-k` | Blocks of 1024 bytes. |
| `-m` | Blocks of one megabyte. |
| `-g` | Blocks of one gigabyte. |
| `-i` | Inodes instead of space. |
| `-l` | Local file systems only, which hides network shares. |
| `-P` | Portable output: one line per file system, no wrapping. |
| `-T` | Add a column with the file system type. |
| `-a` | Include file systems with zero blocks, such as `devfs`. |

## Examples

### 1. See how full everything is

```sh
df -h
```

One line per mounted file system, with columns for total size, used space,
available space, capacity as a percentage, and the mount point. On a Mac with
APFS you see several lines for the same physical disk, including
`/System/Volumes/Data` and small synthetic volumes.

### 2. Ask about one path

```sh
df -h /Users/you
df -h .
```

`df` does not measure the folder. It finds the file system that contains the
path and reports the whole volume, so a path inside your home folder and `/`
can give the same answer. This is the quickest way to see whether the disk that
holds a path is full.

### 3. Read the numbers as a script

```sh
df -kP / | awk 'NR==2 {print $5}'
```

`-P` keeps each file system on one line, `-k` fixes the block size, and `awk`
skips the header and prints the capacity column. Read the column by position,
not by the header text, because the header is translated on a non English
system. The same line works on Linux with GNU `df`.

### 4. Hide network shares

```sh
df -h -l
```

`-l` limits the list to local file systems, which is what you usually want
before you clean up. A mounted network share can be large, slow and not yours
to delete from, and it distorts a quick look at free space.

### 5. Check inodes

```sh
df -i
```

An APFS volume can run out of file identifiers before it runs out of space,
especially on a volume holding millions of tiny files. If `df -h` shows free
space and creating a file still fails with `No space left on device`, check
this column.

### 6. See the file system type

```sh
df -hT
```

The extra column shows `apfs`, `hfs`, `msdos` for a FAT stick, `exfat` for a
large card, `nfs` or `smbfs` for a network share. That tells you at a glance
whether the destination of a copy can hold permissions, symlinks or files
larger than 4 GB.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Human units | `df -h` | `df -h` |
| Powers of 1000 | `df -H` | `df -H` |
| Inodes | `df -i` | `df -i` |
| Portable output | `df -P` | `df -P` |
| File system type | `df -T`, one extra column | `df -T`, one extra column |
| Choose the columns | not available | `df --output=source,size,used,avail,pcent,target` |
| Leave out a type | not available | `df -x tmpfs` |
| Add a total line | not available | `df --total` |

The column header for the block size differs. macOS with `-P` reports
`512-blocks`, GNU reports `1024-blocks`, so add `-k` to both when a script reads
a fixed position. GNU also has `-B size`, which macOS does not.

### zsh versus bash

`df` is an external program, so both shells run it the same way. The shell only
matters for the argument:

- An unquoted path with a space becomes two arguments, and `df` reports the
  first one. Quote it: `df -h "/Volumes/My Book"`.
- A glob such as `df -h *` is expanded by the shell first. In zsh an unmatched
  pattern stops the command; in bash the literal `*` reaches `df`, which then
  reports the current directory.
- Neither shell changes what `df` prints. If you want the output on one line for
  a prompt, ask for one file system with `df -h /` instead.

## Common mistakes and safety

- **Reading Capacity as free space.** The percentage is used, not available. A
  volume at `100%` capacity is full; the two numbers next to it are the ones to
  read.
- **Expecting one line per disk.** APFS puts several volumes in one container
  that share free space. Two volumes can show the same `Avail` figure because
  it is the container's free space, not one volume's. `df` cannot tell you which
  volume will fill first.
- **The read-only system volume.** Since macOS 10.15 the system volume is
  sealed and read-only, so `df /` shows a small used figure while your data
  lives on `/System/Volumes/Data`. Read the Data line for your own files.
- **Time Machine local snapshots.** APFS snapshots keep blocks allocated, so
  space that `df` reports as used can be released later when the system removes
  a snapshot. [tmutil](tmutil.md) `listlocalsnapshots` shows them.
- **A full disk still fails.** `df -h` showing a few megabytes free is not
  enough for macOS, which needs room for swap and updates. Below about 10 GB free
  on the startup disk, expect failures that do not look like disk errors.
- **Network shares in the list.** A hung NFS mount can make `df` wait, because
  it asks the server for the figures. Use `-l` or name the local path.
- **Parsing the pretty output.** `df -h` rounds and may wrap a long device name.
  Use `df -kP` in a script, and check the exit status.
- **`df` reads metadata only.** It reports what the file system says, so a disk
  with a damaged catalog can report space that cannot be used. `diskutil verify`
  is the tool for that, not `df`.

## Related commands

- [du](du.md) for the space a directory takes inside that free space.
- [diskutil](diskutil.md) for the disk and volume behind a mount point.
- [mount](mount.md) for what is attached, including network shares.
- [tmutil](tmutil.md) for local snapshots that hold space.
- [stat](../01-navigation/stat.md) for one file's size and times.
