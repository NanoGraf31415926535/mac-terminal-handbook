# file

Guess the type of a file from its contents.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
file [options] path ...
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-b` | Brief output, without the file name before the description. |
| `-I` | Print a MIME type instead of a description. |
| `-L` | Follow symbolic links and describe the target. |
| `-h` | Describe the link itself instead of following it. |
| `-f list` | Read the paths to check from a file, one per line. |

`-I` is the flag on macOS. GNU `file` also accepts `--mime-type`, and some Linux
builds are compiled without `-I`, so the long form is the safer one there.

## Examples

### 1. Check what a file really is

```sh
file notes.txt
```

The output is `notes.txt: ASCII text` for a plain text file. `file` looks at the
first bytes of the content, not at the extension, so a `.txt` file full of PDF
data is reported as a PDF.

### 2. Print just the description

```sh
file -b photo.jpg
```

Without the file name the output is easier to use in a script or a sentence, for
example `JPEG image data, JFIF standard 1.01`.

### 3. Ask for a MIME type

```sh
file -I report.pdf
```

The output looks like `report.pdf: application/pdf; charset=binary`. MIME types
are what web servers and upload forms use, so this is the form to compare against
a list of accepted types.

### 4. Check several files at once

```sh
file -b *
```

This prints one line per entry, without the names, in the same order the shell
expanded the pattern. With `-b` you lose the mapping from line to file, so drop
`-b` when the names matter.

### 5. Check a symlink and its target

```sh
ln -s notes.txt link.txt
file link.txt
file -L link.txt
```

The first call describes the link, the second describes the text file it points
at. Which one you want depends on whether you are checking the link or the data.

### 6. Check the kinds of files in a directory tree

```sh
find . -type f -exec file -b {} + | sort | uniq -c | sort -rn
```

This counts how many files of each type a directory holds. It is a quick way to
find the odd binary in a folder full of text.

## Variations

### macOS (BSD) versus GNU/Linux

Both systems use a version of the same `file` program, with a magic database
that maps byte patterns to descriptions. The databases are updated on different
schedules, so the exact wording differs between macOS releases and Linux
distributions. `PNG image data` on one machine can be `PNG image data, 800 x 600`
on another. Do not compare the text exactly in a script; look for a substring, or
use `-I` and check the MIME type.

`file` on macOS also knows about some Apple formats that a Linux build may not
name, such as disk images and compiled property lists (unverified for individual
formats).

### zsh versus bash

`file` is a program, so the output is the same in both shells. The difference is
in the argument: `file *` with no matching file is passed literally in bash and
stops with an error in zsh. Use `file ./*` when you want a visible error, or
`find` when a directory may be empty.

## Common mistakes and safety

- Trusting the extension. `file` reads content for a reason. A file named
  `invoice.pdf` can be an executable.
- Running `file` on a huge file or a special file such as a device node. It reads
  the start of the file, which is normally quick, but a device or a named pipe
  can block until data arrives. Be careful with `file /dev/...`.
- Running `file` on a network path that is slow or offline. It opens every file
  you name, so a glob over a mounted share can hang.
- Parsing the description text exactly. The wording changes with the magic
  database version. Compare a substring, or use `-I`.
- Assuming `file` proves a file is safe. It reports the format it recognises, not
  whether the content is trustworthy. Use `codesign` and `spctl` for apps.

## Related commands

- [ls](ls.md) to see names, sizes and permissions first.
- [stat](stat.md) for sizes and dates in a scriptable format.
- [open](open.md) to open a file once you know what it is.
- [grep](../04-search/grep.md) to search inside text files.
