# Archives cheatsheet

The archive commands people reach for most, grouped by task. Each line links to
the page with the full explanation. In every row that extracts, the safe habit is
the same: list first, then extract into a new empty directory.

## tar

| Task | Command |
| --- | --- |
| Make a .tar.gz | [`tar -czf notes.tar.gz notes`](../12-archives/tar.md) |
| Make a .tar.bz2 | `tar -cjf notes.tar.bz2 notes` |
| List before extracting | `tar -tf notes.tar.gz` |
| Extract into a new folder | `mkdir fresh` then `tar -xzf notes.tar.gz -C fresh` |
| Extract one name from the listing | `tar -xzf notes.tar.gz -C fresh notes/one.txt` |
| Refuse to overwrite | `tar -xkf notes.tar.gz -C fresh` |
| Drop the top folder | `tar -xzf notes.tar.gz -C fresh --strip-components 1` |
| Leave a pattern out | `tar -czf notes.tar.gz --exclude '*.DS_Store' notes` |

## zip and unzip

| Task | Command |
| --- | --- |
| Zip a folder | [`zip -r notes.zip notes`](../12-archives/zip.md) |
| List the contents | `zip -sf notes.zip` |
| Listing with sizes | `unzip -l notes.zip` |
| Test the archive | `zip -T notes.zip` |
| Leave out Finder metadata | `zip -rX notes.zip notes` |
| Exclude a pattern | `zip -r notes.zip notes -x '*.DS_Store'` |
| List before extracting | [`unzip -l notes.zip`](../12-archives/unzip.md) |
| Test it | `unzip -t notes.zip` |
| Extract into a new folder | `mkdir fresh` then `unzip -q notes.zip -d fresh` |
| Keep existing files | `unzip -n notes.zip -d fresh` |
| Overwrite without asking | `unzip -o notes.zip -d fresh`, which has no undo |

## Single file compressors

| Task | Command |
| --- | --- |
| Compress one file | [`gzip notes.txt`](../12-archives/gzip.md) |
| Keep the original | `gzip -k notes.txt` |
| Keep it with a redirect | `gzip -c notes.txt > notes.txt.gz` |
| Size in and out | `gzip -l notes.txt.gz` |
| Test the file | `gzip -t notes.txt.gz` |
| Decompress | `gunzip notes.txt.gz` |
| Read without unpacking | `gzip -dc notes.txt.gz \| less` |
| bzip2, keep the original | [`bzip2 -k notes.txt`](../12-archives/bzip2.md) |
| bzip2, test | `bzip2 -t notes.txt.bz2` |
| bzip2, read | `bzcat notes.txt.bz2 \| less` |

## Finder style zips with ditto

| Task | Command |
| --- | --- |
| Zip with the top folder | [`ditto -c -k --keepParent notes notes.zip`](../12-archives/ditto.md) |
| Zip the way Finder does | `ditto -c -k --sequesterRsrc --keepParent notes notes.zip` |
| Unpack into a new folder | `mkdir fresh` then `ditto -x -k notes.zip fresh` |
| Copy a tree with metadata | `ditto src dst` |

## Checksums

| Task | Command |
| --- | --- |
| Hash a download | [`shasum -a 256 download.dmg`](../12-archives/shasum.md) |
| SHA-512 instead | `shasum -a 512 download.dmg` |
| Save the value | `shasum -a 256 download.dmg > download.sha256` |
| Check against the saved value | `shasum -a 256 -c download.sha256` |
| Hash several files | `shasum -a 256 *.dmg` |
| Old MD5, only to read one | [`md5 -q file`](../12-archives/md5.md) |

## Remember

- List before you extract: `tar -tf`, `unzip -l`, `zip -sf`. The listing shows
  the names, the top folder and the size, and it costs nothing.
- Extract into a new empty directory, then compare. Extraction over an existing
  folder replaces files with the same name, leaves files that are not in the
  archive, and asks nothing.
- `unzip -o` and `tar -xf` overwrite without a prompt. `unzip` alone asks, but the
  question is easy to answer without reading.
- An archive from the internet is untrusted input. List it, check the names, and
  read [Gatekeeper and quarantine](../11-security/gatekeeper-and-quarantine.md)
  before you run anything in it.
- `gzip` and `bzip2` replace the file by default. Use `-k` or `-c` when you mean
  to keep it. Neither one archives a folder, so a folder goes through `tar`.
- A `.gz` or `.bz2` file is one compressed file, not an archive. A `.tar.gz` is
  both. A `.zip` is both jobs in one file.
- Do not compress data that is already compressed. A photo or a video usually
  gets slightly larger.
- `md5` is weak: two different files can share a value on purpose, so a match is
  not proof of anything. `shasum -a 256` is the right choice for a download.
- A checksum proves the file matches the value you compared. It says nothing
  about who published the value, so get the value from the vendor over a second
  channel when it matters.
- `ditto` keeps metadata that `cp` and `zip` can drop, and it merges into an
  existing folder without asking. It exists only on macOS.
- Anything that needs a real Mac, such as `ditto` and the Finder dialogs, is
  unverified on the page and listed in [manual checks](../manual-checks.md).

Full details, including the BSD and GNU differences, are on the
[archives category index](../12-archives/README.md).
