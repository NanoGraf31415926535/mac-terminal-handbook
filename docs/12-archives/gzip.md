# gzip

Compress one file at a time, usually to save space or to shrink a file before
sending it.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages and the versions of the bundled tools, and anything that needs `sudo`, a signed in keychain, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
gzip [options] file ...
gunzip [options] file.gz ...
```

`gzip` reads a file, writes a compressed copy with `.gz` added to the name, and
then deletes the input. That last step is the one people forget. `gunzip` is the
same program with `-d` already set.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-k` | Keep the input file as well as the compressed one. |
| `-c` | Write the result to standard output and leave the input alone. |
| `-d` | Decompress. `gunzip` is the same thing. |
| `-l` | List the compressed and uncompressed size, and the ratio. |
| `-t` | Test the integrity of the compressed file. |
| `-1` to `-9` | Compression level. `-1` is fastest, `-9` is smallest. The default is 6. |
| `-v` | Print the name and the compression ratio. |
| `-f` | Force an overwrite or compress a linked file. |
| `-N` | Save or restore the original file name and timestamp. |

The compression level rarely matters. For text, `-9` can save a few per cent
and take noticeably longer. The default is a good balance.

## Examples

### 1. Compress one file

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
gzip notes.txt
ls
```

This runs inside a temporary directory, so nothing outside it is touched. After
the last line, `notes.txt` is gone and `notes.txt.gz` is there instead. If you
wanted the original, this is already the wrong moment to notice.

### 2. Keep the original

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
gzip -k notes.txt
ls
```

Now both files exist. `gzip -c notes.txt > notes.txt.gz` produces the same
result without `-k`, and it is the form to use when the output name matters. Both
forms leave the input untouched, which is why they are safer in a script.

### 3. Look inside before you unpack

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
gzip -k notes.txt
gzip -l notes.txt.gz
```

`-l` prints a header of four columns: compressed size, uncompressed size, ratio
and the file name. It reads the footer of the file, so on a damaged file the
numbers can be wrong. Use `-t` when you need to know the file is intact.

### 4. Test, then read without unpacking

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
gzip -k notes.txt
gzip -t notes.txt.gz
gzip -dc notes.txt.gz | head
```

`-t` prints nothing and exits 0 when the file is intact, and prints an error
otherwise. `-dc` writes the plain text to standard output, so it can go into a
pipe. `gzip -dc` is the same as `gunzip -c`, and `gzcat` is a short name for it
on macOS. Unverified: whether `gzcat` is installed on every release.

### 5. Unpack in place

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
gzip -k notes.txt
gunzip notes.txt.gz
ls
```

`gunzip` replaces the `.gz` file with the plain file. If a file of that name
already exists, `gunzip` stops and asks unless you pass `-f`, which is why the
order of the two steps in a script matters.

## Variations

### macOS (BSD) versus GNU/Linux

gzip is the same program on both sides, and the flags above work the same way.
The versions differ:

| Point | macOS 14 | GNU/Linux |
| --- | --- | --- |
| The tool | Apple gzip, based on the classic gzip | gzip from the GNU project |
| `gzip -k` | Accepted, the manual page lists it | Accepted since gzip 1.6 |
| Version output | Unverified: the line names an Apple build | `gzip --version` prints a version |
| Short name for decompress to stdout | `gzcat`, unverified on newer releases | `zcat` |

A `.gz` file is not a zip. `gzip` stores one file and no directory structure, so
`unzip` cannot open it and `zip` will not make it. To compress a folder, make a
tar file first, as shown on the [tar](tar.md) page.

### zsh versus bash

`gzip` is a program, so both shells call it the same way. Two points:

- `gzip *.txt` is expanded by the shell first. zsh stops with `no matches
  found` when nothing matches; bash passes the pattern through and `gzip`
  reports a missing file.
- `gzip -c file > file.gz` truncates `file.gz` before `gzip` starts, as any
  redirection does. Do not name the output the same as the input.

## Common mistakes and safety

- **Forgetting that the input is deleted.** `gzip report.txt` leaves only
  `report.txt.gz`. Use `-k` or `-c` until you are used to it.
- **Compressing data that is already compressed.** A JPEG, PNG, MP4, zip or
  `.gz` file gets slightly larger, because the header is added and nothing
  shrinks. It costs time and saves nothing.
- **Trying to compress a folder.** `gzip folder` fails with "is a directory".
  Archive first, then compress: `tar -czf folder.tar.gz folder`.
- **Compressing a symlink or a hard link.** `gzip` follows a symlink and by
  default refuses a file with more than one link. `-f` forces it, and that can
  leave the other names pointing at nothing useful. Compress a copy instead.
- **Unpacking a file with the wrong name.** `gunzip notes.txt` stops with "unknown
  suffix". Use `gzip -dc notes.txt > notes.out`, or name the input with `.gz`.
- **Trusting the size in `gzip -l`.** It comes from the footer. Run `gzip -t`
  before you rely on the contents.
- **Unpacking into a shared folder.** `gunzip` writes the plain file next to the
  archive, and `-f` overwrites without asking. Unpack inside a fresh directory
  when the file came from somewhere else.

## Related commands

- [tar](tar.md) to put a whole directory tree into one file before compression.
- [bzip2](bzip2.md) for a slower compressor that is often smaller on text.
- [zip](zip.md) and [unzip](unzip.md) for archives that hold many files.
- [shasum](shasum.md) to check a downloaded `.gz` file before you unpack it.
- [12. Archives](README.md) for the rest of this category.
