# mdutil

Check and change the Spotlight indexing state of a volume.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md). This
command does not exist on Linux.

`mdutil` controls whether Spotlight builds an index for a volume, and can throw
the index away and rebuild it. Reading the status is harmless. Changing the
status needs administrator rights, and on the startup volume macOS may refuse
some changes even with `sudo`.

## Syntax

```sh
mdutil [options] volume ...
```

Volumes are given by mount point, such as `/` or `/Volumes/Backup`, not by the
name shown in Finder. Use `mount` or `df` to see the mount points.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-s` | Show the indexing status. This is the safe, read only option. |
| `-a` | Apply the command to all mounted volumes. |
| `-i on` and `-i off` | Turn indexing on or off for the volume. Needs admin rights. |
| `-E` | Erase the index and rebuild it. Needs admin rights, and rebuilding takes time. |
| `-d` | Disable Spotlight activity for the volume. Unverified for macOS 14 in detail. |
| `-X` | Remove the index from the volume. Needs admin rights. |
| `-p` | Report the volume's published state in the metadata store. The exact output differs between releases and is unverified here. |

## Examples

### 1. Check one volume

```sh
mdutil -s /
```

Prints something like `Indexing enabled.` for the startup volume. This needs no
special rights and is the first thing to run when `mdfind` returns nothing.

### 2. Check every mounted volume

```sh
mdutil -a -s
```

Prints one status block per volume, with the mount point as a heading. External
disks often show indexing off, which explains why searches on them are slow or
empty.

### 3. Turn indexing off for an external disk

```sh
sudo mdutil -i off /Volumes/Backup
```

Stops Spotlight from indexing that disk. Needs administrator rights. The change
persists across mounts for that volume, so remember to turn it back on if you
later want to search it. Turning indexing off also means `mdfind` cannot find
anything there.

### 4. Rebuild the index for the startup volume

```sh
# Erases the Spotlight index and starts a rebuild. This can take a long time,
# uses CPU and disk, and search results are incomplete until it finishes.
sudo mdutil -E /
```

`-E` is the usual fix for a corrupt or stale index. It does not touch your files,
only the index, but on a large disk the rebuild can run for hours and the fans
will be audible. Do not run it as a first response to one missing search result;
check the status and the excluded folders first.

### 5. Turn indexing back on

```sh
sudo mdutil -i on /Volumes/Backup
```

The index is rebuilt in the background, so a search straight afterwards can still
come back empty. Give it a few minutes, then check `mdutil -s /Volumes/Backup`.

### 6. See which volumes are indexed, in a script

```sh
if mdutil -s / | grep -q "Indexing enabled"; then
  echo "Spotlight is indexing the startup volume"
fi
```

Parsing this output is reasonable for a quick check, but the wording has changed
between releases. Treat a failed match as unknown rather than as "off".

## Variations

### macOS (BSD) versus GNU/Linux

There is no `mdutil` on Linux and no Spotlight. The closest idea is the file name
database behind `locate`, which is refreshed by `updatedb`, usually from a timer.
That database is a plain list of paths, while Spotlight stores content and
metadata and updates as files change.

Do not look for an equivalent of `mdutil -E` on Linux. Removing and rebuilding
the `locate` database with `updatedb` is a different operation with different
consequences.

### zsh versus bash

`mdutil` takes mount points, and the shell only affects how you name them:

- Quote a mount point that contains spaces, for example
  `mdutil -s "/Volumes/My Backup"`.
- In zsh, `/Volumes/*` that matches nothing stops the command. Check with `ls
  /Volumes` first, or quote the exact mount point.
- `sudo` prompts for your password on the terminal. In a script, the prompt can
  appear in an unexpected place, so run the command by hand the first time.

## Common mistakes and safety

- `-E` erases the index and rebuilds it. It is not destructive to your files, but
  it is disruptive: search results are incomplete, the disk is busy, and a laptop
  on battery will notice. Ask whether the index is really the problem first.
- Turning indexing off for the startup volume removes a feature that many parts
  of macOS use, including Mail search and some Open and Save dialogs. It is
  rarely the right fix for a slow Mac.
- `mdutil -X` removes the index and leaves the volume unindexed. Getting search
  back means turning indexing on and waiting for a rebuild.
- The startup volume is protected by System Integrity Protection on current
  releases. Some `mdutil` changes on `/` are refused even with `sudo`, and the
  error message is the whole answer. Unverified which changes are refused on
  which release.
- Never run a change against `/` from a script unattended. The tests in this
  repository only read the status, on macOS, and skip the command elsewhere.

## Related commands

- [mdfind](mdfind.md) to search the index that `mdutil` controls
- [mdls](mdls.md) to read the attributes stored for one file
- `df` to see which volumes are mounted and where
- [grep](grep.md) for searching text without any index at all
