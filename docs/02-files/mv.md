# mv

Move or rename files and directories.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
mv [options] source target
mv [options] source ... directory
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-n` | Do not overwrite an existing target. |
| `-i` | Ask before overwriting an existing target. |
| `-f` | Do not prompt before overwriting an existing target. |
| `-v` | Print each move as it happens. |
| `-h` | If the target is a symbolic link to a directory, do not follow it, and rename the source to that name instead of moving into the directory. |

## Examples

### 1. Rename a file

```sh
mv draft.txt final.txt
```

Renaming inside one directory is instant, because only the name changes. The
file keeps its inode, permissions and timestamps.

### 2. Move a file into a directory

```sh
mv report.pdf Documents/
```

The trailing slash is a habit worth keeping. It makes it clear that the target is
a directory, and it makes `mv` report an error if the directory does not exist
instead of renaming `report.pdf` to a new file named `Documents`.

### 3. Move several files at once

```sh
mv *.log archive/
```

Every matching file goes into `archive/`. In zsh, if nothing matches, the command
fails with `no matches found` and nothing moves. In bash the pattern is passed as
text and `mv` reports a missing file.

### 4. Move without replacing anything

```sh
mv -n notes.txt notes-archive/ 
```

`-n` turns an overwrite into a quiet no-op. The exit status still reports
success, so if you need to know whether the move happened, use `-v` or check with
`-i` by hand.

### 5. Move and rename in one step

```sh
mv ~/Downloads/report.pdf ~/Documents/reports/report-2024-05.pdf
```

The target is a full path, so the file is both moved and renamed. The directory
`reports` must exist. This is easier to read than a `cd` followed by `mv`, and it
leaves the shell where it was.

### 6. Move a directory to another volume

```sh
mv ~/Movies/old-clip.mov /Volumes/Backup/Movies/
```

When source and target are on the same volume, this is a rename. Across volumes,
the macOS manual says `mv` behaves like `cp -pRP` followed by `rm -rf` of the
source, so it takes time, needs room for a second copy, and can be interrupted
halfway. Use `rsync` when a large move across volumes must be resumable.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Do not overwrite | `mv -n` | `mv -n`, `mv --no-clobber` |
| Ask first | `mv -i` | `mv -i` |
| Move into a directory named at the end | not available | `mv -t dest src ...` |
| Only if the source is newer | not available | `mv -u`, `mv --update` |
| Keep a backup of the target | not available | `mv --backup` |

On both, `mv` replaces an existing target silently unless you ask it not to. The
target is unlinked and the source takes its name, so the target's old permissions
and contents are gone.

### zsh versus bash

The program is the same. Two shell habits matter:

- `mv` with a glob that matches nothing behaves differently, as described above.
  zsh stops, bash passes the pattern along.
- A file whose name starts with a dash needs `mv -- -old.txt old.txt`. Without the
  `--`, `mv` reads the name as an option.

## Common mistakes and safety

- **Silent overwrite.** `mv a.txt b.txt` destroys whatever `b.txt` held. Add `-n`
  or `-i`, and remember that `-f` cancels an earlier `-i` if both appear.
- **A destination that is a symlink to a directory.** `mv file link-to-dir` moves
  the file into the directory the link points at. `mv -h file link-to-dir`
  replaces the link with the renamed file instead, which destroys the link, so
  know which of the two you want.
- **Missing target directory.** `mv file archive` with no `archive` directory
  renames the file to `archive`. The trailing slash in `mv file archive/` turns
  that mistake into an error.
- **Moving a directory into itself.** `mv dir dir/sub` fails with `Invalid
  argument`, but `mv dir dir2` where `dir2` is inside `dir` can leave a confusing
  tree. Check the target path before pressing Return.
- **Cross volume moves are copies.** They are not atomic. If the machine sleeps
  or the disk fills, you can end up with a partial copy and the original still in
  place, or a completed copy and a failed delete. `rsync` then `rm` is easier to
  reason about.
- **Moving open files.** On macOS the process keeps reading the open file, but
  the path it knew is gone. Quit the application before moving its data files.
- **Moving system files.** Anything under `/System`, `/usr` and most of `/Library`
  is protected by System Integrity Protection even for `sudo`. Do not try to work
  around it by moving things.
- **`mv` is not undo.** There is no Trash for Terminal moves. Time Machine local
  snapshots may help if they are enabled, but do not count on them.

## Related commands

- [cp](cp.md) for a copy that leaves the original alone.
- [rm](rm.md) for deleting instead of moving.
- [ln](ln.md) for a link rather than a move.
- [rsync](rsync.md) for resumable moves across volumes or machines.
- [mkdir](mkdir.md) for creating the target directory first.
