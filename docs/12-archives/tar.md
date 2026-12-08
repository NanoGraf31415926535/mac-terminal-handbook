# tar

Pack many files and folders into one archive, usually with compression.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages and the versions of the bundled tools, and anything that needs `sudo`, a signed in keychain, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
tar -cf archive.tar directory
tar -czf archive.tar.gz directory
tar -tf archive.tar.gz
tar -xzf archive.tar.gz -C target-directory
```

The first letters say what to do: `-c` creates an archive, `-t` lists one, and
`-x` extracts one. `-f` says that the next word is the archive name, and `-z`
adds gzip compression. macOS ships bsdtar, the tar from the libarchive project,
not GNU tar. The two agree on the flags on this page, and the Variations section
names the places where they do not.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-c` | Create an archive. |
| `-x` | Extract an archive. |
| `-t` | List the names in an archive without extracting. |
| `-f file` | Use this file as the archive. Put it last in the group, before the names to add. |
| `-v` | Print each name as it is added, listed or extracted. |
| `-z` | Compress with gzip (`.tar.gz`, `.tgz`). |
| `-j` | Compress with bzip2 (`.tar.bz2`, `.tbz2`). |
| `-C dir` | Change to this directory before adding or extracting names. |
| `--exclude pattern` | Leave out names that match the pattern. |
| `--strip-components n` | On extract, drop the first n parts of each stored path. |
| `-k` | On extract, refuse to overwrite a file that already exists. |
| `-P` | Keep absolute paths. Dangerous on extract, because files land outside the target. |

bsdtar reads gzip, bzip2 and xz archives automatically, so `-z` and `-j` are
only needed when you create an archive. Listing and extracting work without
them.

## Examples

### 1. Create an archive from a folder

```sh
cd "$(mktemp -d)"
mkdir -p project/notes
printf 'first\n' > project/notes/one.txt
printf 'second\n' > project/notes/two.txt
tar -czf project.tar.gz project
ls -l project.tar.gz
```

This runs in a temporary directory, so nothing outside it is touched. The
archive holds the folder `project` and everything inside it. `-czf` means
gzip, create, and this file, in that order. The name of the archive comes
before the name of the folder, because `-f` takes the next word.

### 2. List before you extract

```sh
tar -tf project.tar.gz
```

The output is one stored path per line. Do this every time, for an archive you
made and for one you downloaded. The list shows the top folder, the depth of
the tree, and any name you did not expect. Add `-v` for the size, the owner
and the date of each entry. A list that shows an absolute path, or a name with
`..` in it, is a warning: do not extract it yet.

### 3. Extract into a fresh empty directory

```sh
mkdir fresh
tar -xzf project.tar.gz -C fresh
find fresh -type f
```

`-C fresh` makes tar extract inside that directory, so the archive cannot
overwrite a file next to it. `fresh` is empty on purpose. After the extract,
the path `fresh/project/notes/one.txt` exists. Compare what arrived with the
listing from the step before, then move the files you want into place.

### 4. Extract one name from the archive

```sh
mkdir partial
tar -xzf project.tar.gz -C partial project/notes/one.txt
```

Copy the path exactly as `tar -tf` printed it. A trailing slash is a folder,
and tar then extracts everything below it. Anything not named stays in the
archive.

### 5. Refuse to overwrite, and drop the top folder

```sh
mkdir guarded
tar -xzf project.tar.gz -C guarded -k
tar -xzf project.tar.gz -C guarded --strip-components 1
```

`-k` makes tar stop with an error when a file already exists, which is the safe
form for a second extract into the same folder. `--strip-components 1` removes
the first part of every stored path, so `project/notes/one.txt` becomes
`notes/one.txt`. Use it when the archive has one top folder and you want that
folder's contents.

## Variations

### macOS (BSD) versus GNU/Linux

macOS ships bsdtar and most Linux systems ship GNU tar. The everyday flags are
the same, and an archive made by one unpacks with the other for these cases.

| Task | macOS (bsdtar) | GNU tar |
| --- | --- | --- |
| Create with gzip | `tar -czf out.tar.gz dir` | `tar -czf out.tar.gz dir` |
| List | `tar -tf out.tar.gz` | `tar -tf out.tar.gz` |
| Extract into a directory | `tar -xzf out.tar.gz -C dir` | `tar -xzf out.tar.gz -C dir` |
| Drop the top folder | `--strip-components 1` | `--strip-components 1` |
| Leave out names | `--exclude '*.log'` | `--exclude '*.log'` |
| Rewrite stored names | not available | `--transform` |
| Create a zip | `tar -a -cf out.zip dir` | not available |
| Read a zip | yes, bsdtar reads zip and other formats | no |

`tar --version` says which one you have. Unverified: whether every macOS 14
release accepts `-a` to pick the format from the file name, and the exact rules
bsdtar applies to absolute paths and `..` on extract.

### zsh versus bash

`tar` is a program, so both shells pass the same arguments. Three details
matter:

- Quote the archive name and any `--exclude` pattern. An unquoted pattern is
  expanded by your shell first, so `--exclude *.log` becomes a list of names in
  the current folder instead of a pattern for tar.
- An unmatched glob stops zsh with `no matches found`, and bash passes the
  literal pattern through. That changes what tar sees.
- `-C` is a tar flag and changes directory only for tar. The shell form
  `(cd dir && tar -xzf ../archive.tar.gz)` does the same job with a subshell,
  and both are common in scripts.

## Common mistakes and safety

- **Extracting over an existing tree.** `tar -xf` does not ask before it
  replaces a file. Files that are not in the archive stay where they are, so
  the result is a mix of old and new files with no record of which is which.
  There is no undo. Extract into a new empty directory, look at the result, and
  then copy or move what you need.
- **Not listing first.** An archive can contain absolute paths, a name with
  `..`, a second archive, or one very large file. `tar -tf` shows the names and
  `-v` shows the sizes. Unverified: bsdtar refuses some unsafe path names on
  extract, but the exact rule depends on the release, so do not rely on it.
- **`-P` on extract.** It keeps absolute paths, so the archive writes to the
  paths it stores instead of the directory you chose. Use it only when you know
  what the archive holds.
- **Creating the archive inside the tree it holds.** `tar -czf project.tar.gz
  project` is fine, because the archive is outside `project`. Running
  `tar -czf project/backup.tar.gz project` makes tar add the growing archive to
  itself and can fill the disk. Put the archive next to the folder.
- **Extracting as root.** `sudo tar -xzf` can write to system paths and keeps
  the archive's owner and permissions. Do not do it for a personal archive.
- **Expecting metadata to travel.** Extended attributes and resource forks are
  stored by bsdtar in some formats and not in others. Unverified: the exact
  behaviour on macOS 14. A Finder-made zip is not a tar, and the two are not
  interchangeable.
- **Reading a partial or damaged archive as complete.** A truncated download
  makes tar stop with an error, and the files already written stay. Check the
  archive after download with [shasum](shasum.md).

## Related commands

- [zip](zip.md) and [unzip](unzip.md) for the zip format, which is the one to
  send to someone on Windows.
- [gzip](gzip.md) and [bzip2](bzip2.md) for one file at a time.
- [ditto](ditto.md) for archives that keep macOS metadata, and for copying a
  tree with it.
- [shasum](shasum.md) to check an archive after you download it.
- [find](../04-search/find.md) and [stat](../01-navigation/stat.md) to compare
  a tree with the listing.
- [gatekeeper-and-quarantine](../11-security/gatekeeper-and-quarantine.md) for
  what happens when an extracted app came from the internet.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
