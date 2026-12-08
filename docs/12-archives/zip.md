# zip

Put files and folders into a zip archive, the format that opens on almost every
system.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages and the versions of the bundled tools, and anything that needs `sudo`, a signed in keychain, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
zip archive.zip file ...
zip -r archive.zip directory
zip -sf archive.zip
```

macOS ships Info-ZIP 3.0. The same program is on Linux, so the flags are the
same on both. The archive name comes first, then the names to add. Without
`-r`, a folder is stored as an entry with no contents, which is almost never
what you want.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-r` | Recurse into directories and add everything inside them. |
| `-q` | Quiet: print nothing except errors. |
| `-sf` | Show the files in the archive, without their sizes. |
| `-T` | Test the archive and its entries. |
| `-x pattern` | Leave out names that match the pattern. Quote it. |
| `-j` | Junk paths: store the base names without their directories. |
| `-e` | Ask for a password and encrypt the entries. |
| `-X` | Leave out the extra file attributes that macOS adds. |

There is also `-P password`, which takes the password on the command line.
This page does not show it: the password appears in the process list and in
your shell history.

Info-ZIP has no `-l` listing flag. On this version `-l` changes line endings,
and `zip -l archive.zip` fails with `Nothing to do`. Use `zip -sf` for the names,
and `unzip -l` when you want the sizes and dates as well.

## Examples

### 1. Create an archive from a folder

```sh
cd "$(mktemp -d)"
mkdir -p notes/archive
printf 'first\n' > notes/one.txt
printf 'second\n' > notes/archive/two.txt
zip -r notes.zip notes
```

This runs in a temporary directory, so nothing outside it is touched. The
output is one `adding:` line per file and a final `stored` or `deflated` line
per entry. `-r` is the flag that makes the folder work.

### 2. List before you extract

```sh
zip -sf notes.zip
unzip -l notes.zip
```

`zip -sf` prints `Archive contains:` and then one path per line, then a count.
`unzip -l` prints the length, the date, the time and the name of each entry, then
a total. Use the first for the names and the second when the sizes matter. Check
that every path is relative, that it starts with the folder you meant, and that
no entry is much larger than you expect. Both commands read the archive and
write nothing.

### 3. Test the archive

```sh
zip -T notes.zip
```

`-T` reads every entry and checks its checksum. The last line is
`No errors detected in compressed data of notes.zip`, or a message that names
the entry that failed. Do this after a download, and after a copy to another
disk.

### 4. Leave out files you do not need

```sh
zip -r backup.zip project -x '*.DS_Store' -x '__MACOSX/*'
```

`-x` takes a pattern and can be repeated. Quote the pattern so that zip
receives it instead of your shell. On macOS the Finder writes `.DS_Store`
files into folders it has shown, and those are noise in an archive. This
example writes `backup.zip` inside the temporary directory, next to `project`,
so the archive does not try to include itself.

### 5. Store names without their folders, and without Apple extras

```sh
mkdir flat
cp notes/one.txt flat/
zip -j -X flat-notes.zip flat/one.txt
```

`-j` stores the name `one.txt`, not `flat/one.txt`, which is useful when a
program wants a flat list of files. `-X` leaves out the extra attributes that
carry the macOS metadata. Unverified: the exact extra fields the macOS build
writes, and whether `-X` removes all of them on macOS 14.

## Variations

### macOS (BSD) versus GNU/Linux

`zip` is Info-ZIP on both systems, not a BSD or GNU tool, so a recipe from
Linux works unchanged. What differs is what ends up inside the archive:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| The program | Info-ZIP 3.0 at `/usr/bin/zip` | Info-ZIP 3.0, sometimes 3.1 |
| Apple metadata | stored as `._name` entries and `__MACOSX` unless `-X` is used | no such entries |
| The GUI way | Finder, Compress, or Archive Utility | desktop archive managers |
| An alternative | `ditto -c -k`, which keeps more metadata | `tar -czf`, or `7z` |

Finder's Compress, `ditto -c -k` and `zip -r` all make a zip, and they do not
produce identical archives from the same folder. Unverified: the exact
differences on macOS 14.

### zsh versus bash

`zip` is a program, so both shells pass the same arguments. Two details matter:

- Quote every pattern, in `-x` and anywhere else. zsh stops with `no matches
  found` when a glob matches nothing, and bash passes the literal pattern
  through. Quoting gives zip the pattern in both shells.
- Quote a name with a space or a `?`. Both shells split an unquoted space into
  two arguments, and `?` is a one character glob in both.

## Common mistakes and safety

- **Zipping from inside the folder.** Running `zip -r ../backup.zip .` from
  inside `project` stores relative names without a top folder, and the archive
  grows while zip reads the same tree. Run zip from the folder above, and name
  the folder: `zip -r project.zip project`.
- **Forgetting `-r`.** `zip notes.zip notes` stores one entry for the folder
  and no files. The listing shows it immediately, which is one more reason to
  list.
- **Expecting `zip -l` to list the archive.** On Info-ZIP 3.0 that flag changes
  line endings, and the command fails with `Nothing to do`. Use `zip -sf` or
  `unzip -l`.
- **A password on the command line.** `-P` puts the password in the process
  list and in the shell history. `-e` asks for it instead, but the traditional
  zip encryption it uses is weak. Do not put a secret in a zip; use an
  encrypted disk image or a password manager instead.
- **Archiving a huge tree by accident.** `zip -r all.zip ~` starts reading
  your whole home folder, including caches, and there is no size limit. Name
  the folder you mean, and run `du -sh` first.
- **Treating a zip as a backup.** The archive is a copy at one moment. It does
  not update, and a damaged archive is not a backup. Keep a second copy on
  another disk.
- **Extracting it over an existing tree.** That is the danger on the
  [unzip](unzip.md) page: extract into a new empty directory and compare.
- **Sending an archive with private files.** List the archive before you send
  it. A folder can hold a `.env` file, a key, or a photo that was not meant to
  travel.

## Related commands

- [unzip](unzip.md) to list, test and extract a zip.
- [tar](tar.md) for a tarball, which keeps permissions and is the usual format
  on servers.
- [ditto](ditto.md) for a zip that keeps macOS metadata, and for copying a
  tree.
- [shasum](shasum.md) to check the archive after a download or a copy.
- [du](../07-disk/du.md) to see the size of the folder before you archive it.
- [gatekeeper-and-quarantine](../11-security/gatekeeper-and-quarantine.md) for
  an app that arrives inside an archive.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
