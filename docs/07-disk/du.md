# du

Show the space a directory or a file tree is using.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
du [options] [path ...]
du -sh [path ...]
du -h -d 1 [path ...]
```

With no path, `du` measures the current directory and every directory below it.
The size of a directory entry counts the space of its contents, not the size of
the name.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-h` | Human units: `4.0K`, `1.2G`. |
| `-s` | Summary: one total for each path given, no per directory lines. |
| `-k` | Blocks of 1024 bytes, which is the size used in most reports. |
| `-m` | Blocks of one megabyte. |
| `-d depth` | Stop at this many directory levels below the path. |
| `-a` | Print files as well as directories. |
| `-c` | Add a grand total line at the end. |
| `-x` | Stay on one file system, skipping other mounted volumes. |
| `-H` | Follow symlinks given on the command line only. |
| `-L` | Follow every symlink, which can loop and double count. |

## Examples

### 1. The size of one folder

```sh
du -sh ~/Downloads
```

One line: the total for the folder. Use this when a folder is suspected of
being large, before you dig into it. A path with a space needs quotes.

### 2. Which folders inside are large

```sh
du -h -d 1 ~/Library/Caches
```

`-d 1` lists the immediate children with their totals and no deeper. Read the
list from the bottom, or sort it. This is the usual second step after `-sh`.

### 3. Sort by size

```sh
du -k -d 1 ~/Pictures | sort -n | tail -n 5
```

`-k` gives plain numbers that `sort -n` can order, and `tail` keeps the five
largest. Human readable units do not sort correctly as text, which is why `-h`
is left out here. GNU `sort -h` understands units, but its presence on macOS is
release dependent, so the numeric form is the safe one.

### 4. Find large files, not just folders

```sh
du -ak ~/Projects | sort -n | tail -n 20
```

`-a` prints every file, so the biggest single files appear at the end. On a
large tree this is slow and produces a lot of output, so start with `-d 1` and
only go to `-a` on the folder you care about.

### 5. Measure a whole disk without crossing into another

```sh
du -sk -x /Volumes/Backup
```

`-x` stops at the boundary of the file system, so a mount point inside the tree
does not pull in another disk. This matters for a backup disk that has a sparse
bundle inside it, where the two figures would otherwise overlap.

### 6. Compare a copy with the original

```sh
du -sk Project Project-backup
```

Two lines with the size in 1024-byte blocks. A large difference after a copy
points at files that did not arrive, usually hidden files or extended
attributes. The sizes are not a proof that the contents match; use `diff -r` or
`rsync -n` for that.

### 7. Measure a scratch folder

```sh
demo=$(mktemp -d)
mkdir -p "$demo/inner"
printf 'a%.0s' $(seq 1 2000) > "$demo/inner/file.txt"
du -sk "$demo"
rm -rf "$demo"
```

`mktemp -d` makes a new temporary directory and prints its path. The last line
removes that directory again, so the delete stays inside it. Writing a test tree
in a temporary directory is the safe way to learn what the numbers do before you
point `du` at your home folder.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| One summary line | `du -sh dir` | `du -sh dir` |
| Limit the depth | `du -h -d 1` | `du -h -d 1` or `--max-depth=1` |
| Grand total | `du -c` | `du -c` |
| Stay on one file system | `du -x` | `du -x` |
| Leave out a pattern | not available | `du --exclude='*.log'` |
| Size on disk or apparent size | `du` reports allocated space | `du -b` or `--apparent-size` for the byte count |
| Skip files below a size | not available | `du -t 100M` |

The default block size also differs. Plain `du` prints 512-byte blocks on
macOS and 1024-byte blocks on most Linux systems, so a number copied between the
two can be off by a factor of two. Add `-k` whenever the exact figure matters.

### zsh versus bash

`du` is an external program, so the command is the same. The shell decides what
the paths are:

- `du -sh *` is expanded before `du` runs. In zsh an unmatched pattern stops
  with `no matches found`; in bash the pattern reaches `du` and the error comes
  from `du`.
- `du -sh **` in zsh with `setopt globstar`-style recursive matching can walk a
  tree twice. Use the `-d` flag of `du` rather than shell recursion.
- A path from `$HOME` with a space must be quoted in both shells, or `du`
  measures the wrong folder and reports a small total for it.

## Common mistakes and safety

- **A total that is too small.** When `du` cannot read a folder it prints
  `Operation not permitted` and leaves those bytes out of the total. Terminal
  needs Full Disk Access in System Settings, Privacy and Security to read
  protected folders such as Mail and Messages. This is the most common reason a
  home folder measures smaller than the Finder shows.
- **Running `du` on `/`.** Without `sudo` it produces pages of permission
  errors, and with `sudo` it takes a long time and still skips nothing in the
  system volume. Start at `/Users`, or at one folder you suspect.
- **Hard links and clones.** A file with two names is counted under each name,
  and an APFS clone is counted at its full size even though it shares blocks.
  So a tree of duplicates can measure larger than the space it really uses.
- **Sparse files and disk images.** A sparse bundle reports its logical size, not
  the blocks it occupies. Compare with `df -h` on the volume to see what was
  really taken.
- **Symlinks.** The default does not follow links, which is what you want. `-L`
  follows them, can loop, and can count the same data many times.
- **Expecting an exact match with Finder.** Finder shows decimal units and
  counts some metadata differently. A difference of a few percent between
  `du -sh` and Get Info is normal.
- **Measuring a folder that is being written.** The number moves while a
  download, a build or a backup is running. Stop the writer first if you need a
  stable figure.
- **Deleting what the list shows.** `du` only reads. The danger starts when the
  path goes to `rm -r`, so copy the path from the terminal and read it twice.
  See the safety section of [rm](../02-files/rm.md).
- **A full disk with a small home folder.** In that case the space is in
  `/System/Volumes/Data/private/var`, in local snapshots, or in another volume.
  Check [df](df.md) and [tmutil](tmutil.md) before deleting anything.

## Related commands

- [df](df.md) for free space on the volume that holds the folder.
- [find](../04-search/find.md) to select files by size before measuring them.
- [ls](../01-navigation/ls.md) for one file's size in the long format.
- [stat](../01-navigation/stat.md) for the byte count of a single file.
- [tmutil](tmutil.md) for Time Machine snapshots that hold space.
