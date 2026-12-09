# xattr

Read and change extended attributes on files.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
xattr [options] file ...
xattr -w name value file ...
xattr -p name file ...
xattr -d name file ...
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-l` | Show attribute names and their values. Without it, only the names are listed. |
| `-p name` | Print the value of one attribute. |
| `-w name value` | Write a value. |
| `-d name` | Delete one attribute. |
| `-c` | Clear every attribute on the file. |
| `-r` | Recurse into directories. |
| `-s` | If the argument is a symbolic link, act on the link itself. |
| `-v` | Always print the file name, even when there is only one file. |
| `-x` | Show or read values as hexadecimal. |

## Examples

### 1. List the attributes on a file

```sh
xattr notes.txt
```

Most files print nothing. A file downloaded in a browser prints one name:

```text
com.apple.quarantine
```

Some files also carry `com.apple.metadata:kMDItemWhereFroms`, which records the
URL they came from, and `com.apple.lastuseddate#PS`, which Finder writes.

### 2. Read one value

```sh
xattr -p com.apple.quarantine installer.dmg
```

The value is a short string of fields separated by semicolons, starting with a
hex flags value. It is not meant to be edited by hand. For a readable timestamp
or URL, use `mdls` instead, because Spotlight indexes the same metadata.

### 3. Add your own attribute

```sh
xattr -w com.example.reviewed 2024-05-01 report.pdf
xattr -p com.example.reviewed report.pdf
```

Custom names use reverse DNS style so they do not collide with Apple's. The value
is plain text here; `-x` reads and writes hex for binary values.

### 4. Copy an attribute between files

```sh
xattr -wx com.example.reviewed "$(xattr -px com.example.reviewed template.pdf)" report.pdf
```

The inner command prints the value as hex, and the outer one writes that hex to
the copy. This is the form to use for values that are not plain text, and it is
the approach the macOS man page shows for copying Finder metadata. Values
written with `-x` are read with `-x`, and a value that contains spaces needs the
quotes.

### 5. Delete one attribute

```sh
xattr -d com.example.reviewed report.pdf
```

Deleting an attribute that is not there prints `xattr: report.pdf: No such
xattr: com.example.reviewed` and exits with an error. In a script, check the
attribute exists first or accept that error.

### 6. See attributes across a tree

```sh
xattr -r -l Downloads
```

With `-l` this prints each name and its value, so a tree with many files makes a
long report. Use `find` and `xargs` when you need to select the files first.

### The quarantine attribute

When a browser or Mail saves a file, macOS attaches `com.apple.quarantine`. The
first time you open it, Gatekeeper checks the signature and asks for
confirmation. The attribute is why a downloaded app shows the "downloaded from
the internet" dialog and an app you built yourself does not.

Removing it is possible:

```sh
xattr -d com.apple.quarantine MyApp.app
```

That skips the warning for that copy of the app. Only do this for software you
trust and have checked another way, because the warning is the only barrier
between you and a tampered download. For a zip or disk image, the attribute is on
the archive; the extracted app gets its own.

## Variations

### macOS (BSD) versus GNU/Linux

Extended attributes exist on Linux, but the tools and the namespaces differ:

| Task | macOS | GNU/Linux |
| --- | --- | --- |
| List names | `xattr file` | `getfattr -d file` |
| Read one | `xattr -p name file` | `getfattr -n name file` |
| Write one | `xattr -w name value file` | `setfattr -n name -v value file` |
| Delete one | `xattr -d name file` | `setfattr -x name file` |
| Remove all | `xattr -c file` | `setfattr -x` per name, or `attr -r` |

Linux attributes live in namespaces such as `user.` and `security.`, and not
every file system stores them. On macOS, `xattr` is part of the base system and
works on APFS and HFS+ without extra tools.

### zsh versus bash

The command is the same. Because values often contain spaces, quoting matters:

```sh
xattr -w com.example.note "reviewed on Tuesday" report.pdf
```

Unquoted, this writes `reviewed` and then treats the rest as file names. Both
shells behave the same way, and both expand `$` inside double quotes, so use
single quotes when the value should stay literal.

## Common mistakes and safety

- **`xattr -c` removes everything.** That includes the quarantine flag and
  Finder's metadata, not just your attribute. Read the list with `xattr file`
  before clearing.
- **`-c` or `-d` on a downloaded app disables a safety check.** The Gatekeeper
  prompt is there for a reason. Verify the download some other way first.
- **`xattr -r` over a home directory.** It touches every file, is slow, and can
  remove attributes from apps and documents you did not mean to change. Point it
  at a specific folder.
- **Values are not text by default.** `-p` prints printable text, but binary
  values come out garbled. Use `-x` for hex when the value is not text.
- **Resource forks are not attributes.** They are stored separately, though
  `xattr -l` may show related names. Use `ditto` or `rsync -E` to copy them; see
  [rsync](rsync.md).
- **Some files cannot be changed.** System files protected by SIP, and files you
  do not own, refuse the write. `sudo` is not a fix for SIP.
- **Attributes can be lost.** Copying with `cp -X`, some network file systems and
  archives created without metadata support all drop them. Check after a restore.

## Related commands

- [ls](../01-navigation/ls.md) with `-l@` to list attributes next to a file.
- [stat](../01-navigation/stat.md) for size and times rather than metadata.
- [rsync](rsync.md) with `-E` to keep attributes in a copy.
- [cp](cp.md) and its `-X` flag, which drops them.
- [mdls](../04-search/mdls.md) for the readable metadata Spotlight indexes.
