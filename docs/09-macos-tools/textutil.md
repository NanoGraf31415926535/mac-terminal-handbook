# textutil

Convert text documents between plain text, rich text, HTML, Word and OpenDocument formats.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
textutil -info file ...
textutil -convert format [-output path] file ...
textutil -cat format -output path file ...
```

The format is one of `txt`, `html`, `rtf`, `rtfd`, `doc`, `docx`, `wordml`,
`odt` or `webarchive`. `textutil` uses the same text system as the macOS text
views, so it reads the formats that TextEdit reads.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-info` | Print the format, encoding, size and metadata of each file. It changes nothing. |
| `-convert format` | Convert each input file and write a new file in that format. |
| `-cat format` | Join several input files into one output file. |
| `-output path` | Name the first output file. Use this in every script. |
| `-stdout` | Write the first output file to standard output. |
| `-stdin` | Read the input from standard input instead of a file. |
| `-encoding name` | Encoding for plain text or HTML output. The default is UTF-8. |
| `-inputencoding name` | Force the encoding of plain text input. |
| `-format format` | Force the input format instead of detecting it from the contents. |
| `-extension ext` | Use this extension for the output files. |
| `-strip` | Do not copy metadata such as the author and the title. |

An encoding can be given as an IANA name such as `UTF-8` or `macintosh`, or as
a number that the Cocoa text system understands. The manual page says the
operation fails if the text cannot be written in that encoding.

## Examples

### 1. Find out what a file really is

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\n' > notes.txt
textutil -info notes.txt
```

This prints the format, the character encoding, the size and the metadata. It
is the safe first step: it tells you whether you have an RTF file with a `.txt`
name before you convert anything. Everything here is inside a fresh temporary
directory.

### 2. Plain text from a rich text file

```sh
cd "$(mktemp -d)"
cat > notes.rtf <<'EOF'
{\rtf1\ansi one\par two}
EOF
textutil -convert txt -output notes-plain.txt notes.rtf
cat notes-plain.txt
```

`-output` puts the result in a new file with the name you choose. The paragraph
breaks are kept and the styling is dropped, which is the point of the
conversion.

### 3. Plain text to HTML

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\n' > notes.txt
textutil -convert html -output notes.html notes.txt
head -n 12 notes.html
```

The output is a small HTML document with the text inside it. The conversion
adds the HTML wrapper and keeps the line breaks as paragraphs, so it is not a
byte for byte copy of the input.

### 4. Read a conversion without writing a file

```sh
cd "$(mktemp -d)"
cat > notes.rtf <<'EOF'
{\rtf1\ansi one\par two}
EOF
textutil -convert txt -stdout notes.rtf | head -n 5
```

`-stdout` sends the first output to the pipe, so nothing is written to the
disk. This is the form to use when you only want to look at the text.

### 5. A Word document to plain text

```sh
cd "$(mktemp -d)"
cp ~/Documents/report.docx .
textutil -convert txt -output report.txt report.docx
```

The text and the paragraph order are kept. Tables can become plain text,
images are dropped, and comments and tracked changes are not carried over.
`report.txt` is a new file. The original `report.docx` is only read, and the
copy in the temporary directory is deleted with the directory.

### 6. Join several files into one document

```sh
cd "$(mktemp -d)"
printf 'first\n' > one.txt
printf 'second\n' > two.txt
textutil -cat rtf -output combined.rtf one.txt two.txt
textutil -info combined.rtf
```

`-cat` reads the files in the order you name them and writes one document. Use
`-output` so the name is known, and check the result with `-info`.

## Variations

### macOS (BSD) versus GNU/Linux

`textutil` is macOS only. On Linux the usual replacements are different tools
with their own options:

| Task | macOS | Linux |
| --- | --- | --- |
| Document conversion | `textutil -convert` | `pandoc`, or `libreoffice --headless --convert-to` |
| Read the format and encoding | `textutil -info` | `file`, and the text editor or converter you use |
| Join documents | `textutil -cat` | `pandoc` with several inputs, or concatenate plain text |

The outputs are not identical. `textutil` uses Apple's text system, and
`pandoc` has its own idea of how a document maps to HTML or Markdown. Do not
expect the same bytes from both.

### zsh versus bash

`textutil` is a program, so the command is the same in both shells. Points that
matter:

- A glob such as `*.rtf` expands in both shells, but zsh stops with `no matches
  found` when nothing matches, while bash passes the pattern to `textutil`,
  which then reports a missing file. Quote the names in a script.
- File names with spaces need quotes in both shells. `textutil -info "my
  notes.rtf"` and `textutil -info my\ notes.rtf` both work.
- `-stdout` output goes through the shell's pipe. In both shells the exit status
  of the pipeline is the status of the last command, so use
  `set -o pipefail` (bash) or `setopt pipe_fail` (zsh) when the conversion
  status matters.

## Common mistakes and safety

- **`-convert` without `-output` writes beside the input.** The new file takes
  the input name with the new extension, and an existing file with that name is
  replaced. Always pass `-output` in a script, and try the command in a
  temporary directory first.
- **Conversion is not reversible.** Styles, images, tables, footnotes and
  comments can be lost or changed. Keep the original file and write the
  conversion to a new name.
- **Word formats are approximate.** A `.docx` file with complex layout will look
  different after a round trip through `txt` or `html`. Check the result before
  you delete anything.
- **`-stdout` only affects the first output.** If you pass several files, the
  rest still need a place to go. Convert one file at a time, or use `-output`.
- **An encoding guessed wrong gives readable-looking rubbish.** A file saved in
  MacRoman and read as UTF-8 shows odd characters. Use `-inputencoding` when you
  know the real encoding, and check with `-info` first.
- **Metadata travels with the document.** Author, title and comments can be
  copied into the output. Use `-strip` when you share a converted file.
- **Unverified: some conversions need a window server.** The manual page warns
  that some options may require a connection to the window server. RTFD and
  HTML with resources are the likely cases, so they are listed in
  [manual checks](../manual-checks.md).

## Related commands

- [iconv](../03-text/iconv.md) for character encodings without changing the
  document format.
- [cat](../03-text/cat.md) and [less](../03-text/less.md) to read the text that
  comes out.
- [file](../01-navigation/file.md) to see the format before you convert.
- [open](../01-navigation/open.md) to open the result in TextEdit and check it.
- [osascript](osascript.md) to drive TextEdit for a conversion that `textutil`
  cannot do.
- [manual checks](../manual-checks.md) for the conversions that need a person.
