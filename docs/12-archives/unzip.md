# unzip

List, test and extract a zip archive.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages and the versions of the bundled tools, and anything that needs `sudo`, a signed in keychain, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
unzip -l archive.zip
unzip archive.zip
unzip archive.zip -d directory
```

macOS ships Info-ZIP UnZip 6.00, the partner of [zip](zip.md). The archive
name comes first, then the options. With no `-d`, unzip writes into the current
directory, so read the examples before you run it in a folder that matters.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-l` | List the entries and their sizes. Nothing is written. |
| `-t` | Test the archive and its entries. |
| `-q` | Quiet: print less, but keep errors. |
| `-d directory` | Extract into this directory instead of the current one. |
| `-o` | Overwrite existing files without asking. |
| `-n` | Never overwrite an existing file. |
| `-j` | Junk paths: write the base names only, without directories. |
| `-x pattern` | Leave out names that match the pattern. Quote it. |

Without `-o` or `-n`, unzip asks before it replaces a file. The prompt offers
`y` for this file, `n` for this file, `A` for all files in this run and `N` for
none of them. Unverified: the exact prompt wording on macOS 14.

## Examples

### 1. List before you extract

```sh
cd "$(mktemp -d)"
mkdir -p notes
printf 'first\n' > notes/one.txt
zip -q -r notes.zip notes
unzip -l notes.zip
```

This runs in a temporary directory, so nothing outside it is touched. The
listing shows the length, the date, the time and the name of each entry. Read
the names: a path that starts with `/`, or that contains `..`, is not a normal
archive from a colleague.

### 2. Test the archive

```sh
unzip -t notes.zip
```

`-t` reads every entry and checks it. The last line is
`No errors detected in compressed data of notes.zip`, or a message that names
the entry that failed. Do this for anything you downloaded.

### 3. Extract into a fresh empty directory

```sh
mkdir -p fresh
unzip -q notes.zip -d fresh
find fresh -type f
```

`-d fresh` puts everything inside that directory, so the archive cannot
replace a file next to it. The directory is empty on purpose, and `-q` keeps
the output short. After the extract, `fresh/notes/one.txt` exists. Check the
result with `find`, then copy or move what you need.

### 4. Keep the files that are already there

```sh
mkdir -p second
unzip -n notes.zip -d second
unzip -n notes.zip -d second
```

The first run writes the files. The second run finds them already there, prints
less and changes nothing. Use `-n` when an archive is one of several that go
into the same folder. Do not use `-o` for that job.

### 5. Extract one pattern

```sh
mkdir -p only-text
unzip -q notes.zip -d only-text 'notes/*.txt'
```

Quote the pattern, because both shells would otherwise expand it against the
current directory before unzip sees it. The pattern is matched against the
stored path, so `notes/*.txt` also matches a file in a subfolder such as
`notes/archive/two.txt`. Unverified: how the macOS build treats a pattern that
matches nothing, and whether it warns or exits non zero.

## Variations

### macOS (BSD) versus GNU/Linux

`unzip` is Info-ZIP on both systems, so the flags are the same. The contents of
a zip made on macOS are what differs:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| The program | Info-ZIP UnZip 6.00 at `/usr/bin/unzip` | Info-ZIP UnZip 6.00 |
| Apple metadata | `__MACOSX/` and `._name` entries, unless the zip was made with `-X` | shown as ordinary junk files |
| The GUI way | Archive Utility, opened by a double click | desktop archive managers |

The `__MACOSX` folder and the `._` files hold resource forks and Finder
information. They are harmless and usually unwanted on Linux. Unverified: what
Archive Utility does on macOS 14 with a zip that has its own top folder.

### zsh versus bash

`unzip` is a program, so both shells pass the same arguments. The one trap is
the pattern:

- Quote the `-x` and the name pattern: `unzip -q notes.zip -d fresh '*.txt'`.
  Unquoted, the shell expands it first, and unzip receives a list of names from
  the current folder, not a pattern.
- In zsh an unmatched glob stops the command with `no matches found`, and bash
  passes the pattern through. Quoting gives the same result in both.

## Common mistakes and safety

- **`unzip -o` over a project.** It replaces files with no undo, and files that
  are not in the archive stay where they are. The result is a mix, and you
  cannot tell which file came from where. Extract into a new empty directory
  and copy what you need.
- **Running `unzip archive.zip` in the wrong folder.** The current directory
  receives every entry. Run `pwd` first, or use `-d` with a name you chose.
- **Extracting an untrusted zip.** List it before you extract, and do not open
  an app from the archive before it is checked. macOS marks files from the
  internet with the quarantine flag, and Gatekeeper checks an app when you
  first open it. See
  [gatekeeper-and-quarantine](../11-security/gatekeeper-and-quarantine.md).
- **A zip that tries to escape the destination.** An entry name can contain
  `..`. Unverified: what the macOS build of unzip does with such a name, so do
  not rely on it. The listing shows the name before anything is written.
- **Permissions and owner.** unzip restores the mode stored in the archive, so
  a script can arrive executable. The owner is not restored: the files belong
  to you. Unverified: the exact mode handling on macOS 14.
- **Pipes and partial archives.** A truncated download makes unzip report
  `unexpected end of central directory`, and nothing is extracted. Download
  again, and check the file with [shasum](shasum.md).
- **Unzipping a zip inside a zip.** That is normal for some downloads. Unzip
  the outer one first, list the inner one, then extract it into its own new
  directory.

## Related commands

- [zip](zip.md) to create an archive and to list or test it.
- [tar](tar.md) for a tarball, which keeps more of the file metadata.
- [ditto](ditto.md) to extract a zip while keeping macOS metadata.
- [shasum](shasum.md) to check a download before you open it.
- [find](../04-search/find.md) to see what an extract actually wrote.
- [gatekeeper-and-quarantine](../11-security/gatekeeper-and-quarantine.md) for
  the first run check on a downloaded app.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
