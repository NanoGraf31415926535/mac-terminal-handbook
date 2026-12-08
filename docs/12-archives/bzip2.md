# bzip2

Compress one file at a time with a block sorting compressor that is slower than
gzip and often smaller on text.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages and the versions of the bundled tools, and anything that needs `sudo`, a signed in keychain, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
bzip2 [options] file ...
bunzip2 [options] file.bz2 ...
```

`bzip2` replaces the input file with a compressed copy that ends in `.bz2`.
`bunzip2` is the same program with decompression on, and `bzcat` is the same
program writing plain text to standard output. All three are names for one
binary.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-k` | Keep the input file as well as the compressed one. |
| `-c` | Write to standard output and leave the input alone. |
| `-d` | Decompress. `bunzip2` is the same thing. |
| `-t` | Test the integrity of a compressed file. |
| `-1` to `-9` | Block size from 100k to 900k. The default is `-9`. |
| `-v` | Print the name, the size and the ratio. |
| `-f` | Force an overwrite. |

There is no list option. `bzip2` does not report the uncompressed size of a
file, so use `ls -l` for the compressed size and unpack, or test, when you need
to know more.

## Examples

### 1. Compress one file

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
bzip2 notes.txt
ls
```

This runs inside a temporary directory, so nothing outside it is touched. The
input is gone after the command and `notes.txt.bz2` is there instead. That is
the default, not a flag you forgot.

### 2. Keep the original

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
bzip2 -k notes.txt
ls -l
```

Both files exist now. `bzip2 -c notes.txt > notes.txt.bz2` also keeps the input
and gives you control of the output name. `-k` is shorter for one file and `-c`
is the form that composes with other commands.

### 3. Test a compressed file

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
bzip2 -k notes.txt
bzip2 -t notes.txt.bz2
```

`-t` prints nothing and exits 0 when the file is intact. Unverified: the exact
output of `bzip2 -tv` on macOS 14, which adds the word `ok` per file. A non zero
exit status is the reliable signal in a script.

### 4. Read it without unpacking

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
bzip2 -k notes.txt
bzcat notes.txt.bz2 | head
```

`bzcat` writes the plain text to standard output, so the file on disk is not
changed. `bunzip2 -c` does the same job, and `bzip2 -dc` is the long form.

### 5. Unpack, and pack a folder

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
bzip2 -k notes.txt
bunzip2 notes.txt.bz2
mkdir folder
printf 'inside\n' > folder/file.txt
tar -cjf folder.tar.bz2 folder
```

The first part unpacks one file in place. The last line is the usual way to
compress a directory: `tar` makes one stream and `-j` hands it to bzip2, so the
result is `folder.tar.bz2`. That file is both a tar archive and a bzip2 stream,
and it needs `tar -xjf` or `tar -xf` to unpack, not `bunzip2` alone.

## Variations

### macOS (BSD) versus GNU/Linux

bzip2 is the same program on both sides and the version is 1.0.8 in both cases.
The flags above behave the same way, and a `.bz2` file made on one system
unpacks on the other.

| Point | macOS 14 | GNU/Linux |
| --- | --- | --- |
| Version | 1.0.8 | 1.0.8 on most distributions |
| Compress with tar | `tar -cjf archive.tar.bz2 dir` | `tar -cjf archive.tar.bz2 dir` |
| Decompress with tar | `tar -xjf archive.tar.bz2` | `tar -xjf archive.tar.bz2` |
| Recover a damaged file | `bzip2recover`, unverified on macOS 14 | `bzip2recover` from the same package |

The compression output is deterministic for the same input and the same level,
so two people can compare the files. A `.bz2` file is not a tar archive: it holds
one stream with no names, permissions or folder structure. A `.tar.bz2` holds
both.

### zsh versus bash

`bzip2` is a program, so both shells pass the same arguments. Points that
matter:

- `bzip2 *.txt` is expanded by the shell. zsh stops with `no matches found` when
  nothing matches, and bash passes the pattern through.
- An unquoted path with a space becomes two arguments in both shells. Quote it.
- `bzip2 -c file > file.bz2` truncates the output before `bzip2` reads its
  input. Do not use the same name for both.

## Common mistakes and safety

- **Compressing a directory.** `bzip2 folder` fails with "is a directory".
  Use `tar -cjf` and keep the tree inside the archive.
- **Losing the original.** Without `-k` or `-c`, the input is deleted. There is
  no undo, and a `.bz2` file with a typo in its name is hard to notice later.
- **Expecting it to be fast.** bzip2 is slower than gzip, often several times
  slower on a large file. It earns that time on text, not on images or video.
- **Compressing data that is already compressed.** A JPEG, PNG or MP4 gets
  slightly larger. So does a `.gz` or `.zip` file.
- **Unpacking with the wrong tool.** `gzip -d file.bz2` refuses the file, and
  `bunzip2 file.tar.gz` refuses too. Match the tool to the suffix, or use
  `tar -xf`, which detects the compression.
- **Unpacking into a shared folder.** `bunzip2` writes the plain file next to
  the archive and `-f` overwrites without asking. Unpack in a fresh directory
  when the archive came from somewhere else.
- **Assuming the other side wants bzip2.** A `.tar.gz` is the safer choice when
  you send a file to someone whose tools you do not know. bzip2 support is
  common but not universal.

## Related commands

- [gzip](gzip.md) for the faster, more common compressor.
- [tar](tar.md) for `-j`, which puts a whole tree into one `.tar.bz2` file.
- [zip](zip.md) and [unzip](unzip.md) for archives with many files and names.
- [shasum](shasum.md) to check a downloaded `.bz2` file.
- [12. Archives](README.md) for the rest of this category.
