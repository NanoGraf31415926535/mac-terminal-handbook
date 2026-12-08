# ln

Create hard links and symbolic links.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
ln [options] target link_name
ln [options] target ... directory
ln -s [options] target link_name
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-s` | Make a symbolic link instead of a hard link. |
| `-f` | Remove an existing link_name before creating the new link. |
| `-h` | If target is a symbolic link, link to the link rather than to its target. |
| `-v` | Print each link as it is created. |

## Examples

### 1. Create a symbolic link

```sh
ln -s /Users/you/Projects/app/config.json config.json
```

`config.json` now points at the file in Projects. Reading it reads the target,
editing it edits the target, and deleting the link leaves the target alone.

### 2. Use a relative target

```sh
ln -s ../shared/notes.txt notes.txt
```

The target is stored as the text `../shared/notes.txt`, and it is resolved from
the directory that contains the link, not from where you ran the command. That
makes the link survive moving the whole project folder, as long as the relative
layout stays the same. This is the form to prefer inside a repository.

### 3. Replace a link you already have

```sh
ln -sf /Applications/Safari.app current-browser
```

`-f` removes the old link first. Without it, `ln` reports `File exists`. If the
old name is a real file rather than a link, `-f` deletes that file, so check with
`ls -l` before you use it.

### 4. Make a hard link

```sh
ln report.txt report-hardlink.txt
```

Both names now refer to the same data and the same inode. Editing either one
changes the other. Deleting one leaves the data reachable through the other.
Hard links cannot point at directories and cannot cross volumes.

To see that they are the same file, compare the inode numbers:

```sh
ls -i report.txt report-hardlink.txt
```

Both lines show the same number before the name.

### 5. Link a directory

```sh
ln -s /Volumes/Backup/Photos ~/Photos-backup
```

Directories need `-s`; a hard link to a directory is not allowed. The link is a
small file that points at the directory, so Finder shows it with an arrow badge.

### 6. See what a link points at

```sh
ls -l config.json
readlink config.json
```

`ls -l` prints `config.json -> /Users/you/Projects/app/config.json`, and
`readlink` prints just the target path. `readlink` prints nothing and exits with
status 1 when the argument is a normal file.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Symbolic link | `ln -s target name` | `ln -s target name` |
| Hard link | `ln target name` | `ln target name` |
| Replace an existing link | `ln -sf target name` | `ln -sf target name` |
| Relative symbolic link from the current directory | not available | `ln -sr target name` |
| Create links in a directory | `ln -s target dir/` | `ln -s target dir/` |
| Back up an existing target | not available | `ln --backup` |

GNU `-r` is convenient and macOS does not have it: there you work out the
relative path yourself, or use `realpath --relative-to`, whose availability on
macOS is unverified.

### zsh versus bash

The command is the same. The shells differ in how much they follow links:

- `cd` follows a symbolic link and `pwd` prints the logical path by default in
  both shells. With `pwd -P` you get the physical path.
- In zsh, `cd link-to-dir/` follows the link, and the shell's directory stack
  remembers the link path. Bash behaves the same way for `cd`, with small
  differences in what `cd -` returns.
- Globs do not follow directory symlinks in either shell unless the pattern ends
  in a slash.

## Common mistakes and safety

- **A relative target that resolves from the wrong place.** `ln -s notes.txt
  sub/link.txt` points at `sub/notes.txt`, not at the `notes.txt` in your current
  directory. Use `ln -s "$(pwd)/notes.txt" sub/link.txt` when you want an absolute
  target, or compute the relative path.
- **Linking to a name that is already a directory.** `ln -s file dir` where `dir`
  exists puts a link to `file` inside `dir`. That is often not what the person
  meant.
- **`-f` destroying a real file.** `ln -sf` removes whatever is at the link name,
  including a normal file with contents.
- **Dangling links.** If the target is moved or deleted, the link stays and fails
  when used. `ls -l` shows it in red in most setups, and `test -e link` returns
  false for a broken link.
- **Hard links and backups.** A hard link is a second name for the same data, so a
  backup tool that copies files sees the content twice, and editing one name
  changes both.
- **Deleting through a link.** `rm -rf link/` with a trailing slash follows the
  link and can delete the target's contents. Use `rm link`, with no slash.
- **Links in application bundles.** Changing a link inside an app or a system
  folder can break code signing. Leave those alone.

## Related commands

- [cp](cp.md) for copying instead of linking.
- [mv](mv.md) for moving the target or the link.
- [rm](rm.md) for removing a link.
- [ls](../01-navigation/ls.md) with `-l` to see where a link points.
- [stat](../01-navigation/stat.md) to compare inode numbers and link counts.
