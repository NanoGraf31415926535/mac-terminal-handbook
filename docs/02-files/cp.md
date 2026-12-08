# cp

Copy files and directories.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
cp [options] source target
cp [options] source ... directory
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-R` | Copy a directory and everything inside it. |
| `-p` | Keep the permissions, ownership and timestamps of the source. |
| `-a` | Archive mode, the same as `-RpP`: recursive, keep metadata, keep symlinks as symlinks. |
| `-P` | With `-R`, copy symlinks as symlinks. This is the default for a recursive copy. |
| `-L` | With `-R`, follow every symlink and copy what it points at. |
| `-H` | With `-R`, follow symlinks given on the command line, but not ones inside the tree. |
| `-n` | Do not overwrite an existing target. |
| `-i` | Ask before overwriting an existing target. |
| `-f` | Overwrite without prompting, even when the target is not writable. |
| `-c` | Ask APFS to clone the file, which is nearly instant and takes no extra space until one copy changes. |
| `-v` | Print each path as it is copied. |
| `-X` | Do not copy extended attributes or resource forks. |

## Examples

### 1. Copy one file

```sh
cp notes.txt notes.backup.txt
```

The target does not exist, so `cp` creates it. If `notes.backup.txt` exists
already, it is replaced without a question. That default is worth remembering.

### 2. Copy several files into a directory

```sh
cp report.md chart.png notes/ 
```

Every source goes into `notes/`. The last argument must be an existing
directory, otherwise `cp` copies the first file to the second name and then
complains that the rest are not directories.

### 3. Copy a directory with everything in it

```sh
cp -R Projects/Archive Projects/Archive-2024
```

`-R` is required for directories. Without it, `cp` prints `cp: Projects/Archive
is a directory (not copied).` and does nothing useful.

Where the new directory lands is the part people get wrong:

```sh
cp -R Archive Backup      # makes Backup/Archive if Backup exists
cp -R Archive/ Backup     # copies the contents of Archive into Backup
```

With no trailing slash on the source, `Archive` itself is copied, so an existing
`Backup` gains a `Backup/Archive` directory. With a trailing slash, the contents
are copied instead, so `Backup` receives the files directly. If `Backup` does not
exist, both forms create it and the difference disappears. Use `-v` when you are
not sure which one you will get.

### 4. Keep permissions and timestamps

```sh
cp -p deploy.sh deploy.sh.bak
```

Without `-p`, the copy gets the current time and your default permissions. With
`-p`, the executable bit and the modification time survive, which matters when
the copy is a backup you may restore later.

### 5. Make a fast clone on APFS

```sh
cp -c video.mov video-copy.mov
```

APFS clonefile shares the data blocks, so this returns quickly even for a large
file. It works only when both files are on an APFS volume, which is the normal
case for the startup disk. On a USB stick formatted as exFAT it falls back or
fails, so check the output if the speed surprises you.

### 6. Replace a file only when it is missing

```sh
cp -n config.example.json config.json
```

`-n` never overwrites, which makes this safe to run in a setup script: the first
run creates the file and later runs leave the user's edits alone.

## Variations

### macOS (BSD) versus GNU/Linux

The basic form is the same on both. The differences are in the extras:

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Copy a tree | `cp -R src dest` | `cp -R src dest` |
| Keep metadata | `cp -p` or `cp -a` | `cp -p`, `cp -a`, `cp --preserve=all` |
| Clone on the file system | `cp -c` | `cp --reflink=auto` |
| Copy into a directory named later | not available | `cp -t dest src ...` |
| Do not overwrite | `cp -n` | `cp -n`, `cp --no-clobber` |
| Update only if newer | not available | `cp -u`, `cp --update` |
| Keep the full source path | not available | `cp --parents` |

GNU `cp` also accepts `--backup`, which renames an existing target out of the
way. macOS has no equivalent flag, so use `mv` or a timestamped name.

### zsh versus bash

`cp` is the same program in both shells, so the command itself does not change.
What changes is the glob:

```sh
cp *.jpg photos/ 
```

In zsh, a pattern that matches nothing stops with `no matches found` and nothing
is copied. In bash, the pattern is passed through as text and `cp` reports a
missing file. zsh is the safer of the two here, but only because it refuses
early.

A file name that starts with a dash needs a marker before it:

```sh
cp -- -notes.txt notes.txt
```

## Common mistakes and safety

- **Copying a directory without `-R`** fails. Copying it to a name inside itself,
  as in `cp -R Archive Archive/backup`, creates a growing tree. Stop it and delete
  the partial copy.
- **`cp` overwrites without asking by default.** Add `-i` when you are working by
  hand and `-n` in scripts where the target must survive.
- **Dereferencing symlinks.** Without `-R`, `cp` follows a symlink and copies the
  file it points at. With `-R`, it copies the link itself unless you add `-L`.
  When a backup turns a symlink into a second copy of a large file, this is
  usually why.
- **Dropping extended attributes.** `-X` deliberately drops them, which also
  drops resource forks and quarantine flags. Do not use it on app bundles or
  downloaded files unless you mean it.
- **Trailing slashes on the source.** `cp -R src dest` copies the directory,
  while `cp -R src/ dest` copies its contents. The difference only shows when the
  destination already exists, and it is the one people forget.
- **Copying onto itself.** `cp file file` prints `cp: file and file are identical`
  and exits with an error, which is harmless but will fail a script that expected
  success.
- **Permissions are not ownership.** A normal user cannot make a copy owned by
  someone else. Use `sudo` only when you truly need it, since a root owned backup
  is hard to edit later.

## Related commands

- [mv](mv.md) for moving and renaming without a second copy.
- [rsync](rsync.md) for copies you may need to resume or mirror.
- [ln](ln.md) for links instead of copies.
- [chmod](chmod.md) for the permissions `-p` preserves.
- [xattr](xattr.md) for the metadata `-X` drops.
- [rm](rm.md) for removing what you copied.
