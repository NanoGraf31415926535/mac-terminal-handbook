# ditto

Copy a directory tree, or make and extract a zip archive, while keeping the
macOS metadata that plain tools can drop.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages and the versions of the bundled tools, and anything that needs `sudo`, a signed in keychain, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
ditto [options] source destination
```

With no mode flag, `ditto` copies the source tree to the destination and keeps
permissions, timestamps, extended attributes, ACLs and resource forks. With `-c`
it writes an archive, and with `-x` it reads one. `-k` selects the PKZip format,
which is the one Finder and every unzip tool understand. Without `-k`, `-c`
writes a CPIO archive, which is not a zip and has its own extension.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-c` | Create an archive from the source. |
| `-x` | Extract an archive into the destination directory. |
| `-k` | Create or extract a PKZip (`.zip`) archive instead of the default CPIO format. |
| `--keepParent` | Put the top folder itself inside the archive. |
| `--sequesterRsrc` | Store resource forks in a `__MACOSX` folder, the way Finder does. |
| `-z` | Compress a CPIO archive with gzip, which gives a `.cpgz` file. |
| `-j` | Compress a CPIO archive with bzip2. |
| `--zlibCompressionLevel n` | Set the zip compression level from 0 to 9. |
| `--norsrc` | Leave resource forks out. |
| `--noextattr` | Leave extended attributes out. |
| `--noqtn` | Leave the quarantine flag out. |
| `--noacl` | Leave ACLs out. |

`ditto` has no password option. Do not look for one: a zip made here is not
encrypted, and `zip -e` is a weak form of encryption that this handbook does
not recommend for secrets.

## Examples

### 1. Make a zip that keeps the folder

```sh
cd "$(mktemp -d)"
mkdir notes
printf 'one\n' > notes/one.txt
ditto -c -k --keepParent notes notes.zip
unzip -l notes.zip
```

This runs inside a temporary directory, so nothing outside it is touched. The
listing shows `notes/one.txt`, because `--keepParent` kept the top folder.
Without that flag the archive holds `one.txt` at its top level, and the folder
name is lost.

### 2. A zip that looks like the Finder's

```sh
cd "$(mktemp -d)"
mkdir notes
printf 'one\n' > notes/one.txt
ditto -c -k --sequesterRsrc --keepParent notes finder-style.zip
unzip -l finder-style.zip
```

`--sequesterRsrc` puts resource forks and some metadata into a `__MACOSX`
folder inside the archive. This is the layout Finder makes when you choose
Compress, and it is why a Finder zip opened on Linux shows extra `._` files.
Unverified: which files a given release puts in that folder.

### 3. Extract into a new empty directory

```sh
cd "$(mktemp -d)"
mkdir notes
printf 'one\n' > notes/one.txt
ditto -c -k --keepParent notes notes.zip
mkdir -p fresh
ditto -x -k notes.zip fresh
ls fresh/notes
```

Extracting into a fresh directory is the safe form: if the archive holds
unexpected names, they land where you can see them and delete them together.
`ditto -x` creates the target if it is missing, but making it yourself with
`mkdir -p` keeps the step visible.

### 4. What happens over an existing tree

```sh
cd "$(mktemp -d)"
mkdir notes
printf 'one\n' > notes/one.txt
ditto -c -k --keepParent notes notes.zip
mkdir -p existing/notes
printf 'old\n' > existing/notes/keep.txt
ditto -x -k notes.zip existing
ls existing/notes
```

Do not copy this pattern onto a real folder. `ditto -x` merges into the
destination, overwrites a file with the same name without asking, and leaves
files that are not in the archive alone. The example above shows both effects:
`one.txt` arrives overwriting nothing, and `keep.txt` is still there. There is
no dry run flag, so list the archive with `unzip -l` first.

### 5. Copy a tree with metadata

```sh
cd "$(mktemp -d)"
mkdir src
printf 'one\n' > src/one.txt
ditto src copy
ls copy
```

This is the copy mode. It is useful when a plain `cp -R` loses an extended
attribute or a resource fork that an application needs. It is slower than `cp`,
and it is macOS only, so do not put it in a script that also runs on Linux.

## Variations

### macOS (BSD) versus GNU/Linux

`ditto` is part of macOS. Linux has no command with the same name or the same
job, so the column on the right is two commands instead of one.

| Task | macOS | Linux |
| --- | --- | --- |
| Copy a tree and keep metadata | `ditto src dst` | `cp -a src dst` |
| Make a zip of a folder | `ditto -c -k --keepParent dir dir.zip` | `zip -r dir.zip dir` |
| Extract a zip | `ditto -x -k dir.zip dest` | `unzip dir.zip -d dest` |
| Keep resource forks | `--sequesterRsrc` | not applicable |

The zip that `ditto` writes is a normal PKZip file and opens on Linux. The
difference is in the metadata: `ditto` writes `__MACOSX` entries when asked to,
and it keeps extended attributes and ACLs, which `zip` handles differently.
Unverified: whether Linux `unzip` restores those attributes on macOS volumes.

### zsh versus bash

`ditto` is a program, so both shells call it the same way. Points that matter:

- Quote every path. A folder name with a space becomes two arguments in both
  shells, and `ditto` then reads the second word as the destination.
- An unmatched glob is an error in zsh and passed through by bash. Check that
  the source exists before the command runs.
- `ditto` writes to the destination you name and nothing else. It does not use
  the shell's current directory, so a relative path is relative to where you
  are, not to the archive.

## Common mistakes and safety

- **Extracting over an existing tree.** This is the mistake this page exists to
  prevent. `ditto -x` merges and overwrites without a prompt, and it does not
  remove files that are not in the archive. On a project folder that means a
  mix of old and new files with no record of which is which. Extract into a
  fresh empty directory, look, then move what you need.
- **Leaving out `--keepParent` when you meant to keep the folder.** The archive
  then unpacks its contents into the destination directly, which is fine for
  one file and a mess for a project.
- **Expecting a progress or verbose flag.** `ditto` is quiet. Use `unzip -l` to
  see what you made, and compare folder sizes with `du -sh` afterwards.
- **Expecting to open the archive with `tar`.** The output of `-c -k` is a zip,
  not a tar. Use `unzip`, `ditto -x`, or Finder.
- **Using `--norsrc`, `--noextattr`, `--noacl` without a reason.** They make the
  archive smaller and more portable, and they drop the metadata that was the
  reason to use `ditto` instead of `zip`.
- **A script that only runs on macOS.** `ditto` does not exist on Linux. If the
  script has to run on both, use `zip -r` and `unzip -d` and accept the
  metadata difference.
- **No encryption.** `ditto` cannot password protect a zip. If the archive holds
  private data, encrypt the disk image or use a tool that does real encryption,
  and do not call a zip with a password secure.

## Related commands

- [zip](zip.md) and [unzip](unzip.md) for the portable tools that make and read
  the same format.
- [tar](tar.md) for archives that keep permissions and owners and work on both
  macOS and Linux.
- [cp](../02-files/cp.md) for the everyday copy, including `-p` and `-c`.
- [xattr](../02-files/xattr.md) for the attributes that `ditto` preserves.
- [12. Archives](README.md) for the rest of this category.
