# mdls

List the Spotlight metadata attributes of a file.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md). This
command does not exist on Linux.

`mdls` reads the metadata that Spotlight has stored for a file: its content
type, size, dates, kind, and any attributes an application or a plug-in added.
It is the companion to [mdfind](mdfind.md), because the attribute names it prints
are the names you put in a Spotlight query.

## Syntax

```sh
mdls [options] file ...
```

With no options, `mdls` prints every attribute it has for each file, one
`name = value` pair per line. Missing attributes are printed as `(null)`.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-name attribute` | Print only the named attribute. Repeat the flag for more than one. |
| `-raw` | Print the value without the attribute name and without quotes, which is what scripts want. |
| `-nullMarker text` | Print this text instead of `(null)` for missing attributes. Unverified on macOS 14. |

## Examples

### 1. Read every attribute of a file

```sh
mdls report.pdf
```

Prints a block such as `kMDItemContentType = "com.adobe.pdf"` followed by size,
dates, page count and other values that Spotlight or a PDF plug-in recorded. The
list is not fixed: it depends on the file type and on what is installed.

### 2. Read one attribute

```sh
mdls -name kMDItemContentType report.pdf
```

Prints just that line. The attribute names are case sensitive and always start
with `kMDItem`. A typo gives `(null)` rather than an error, so check the spelling
against the full listing from example 1.

### 3. Get a value for a script

```sh
mdls -name kMDItemFSSize -raw report.pdf
```

`-raw` prints only the value, here a number of bytes with no label and no
quotes. Without it you would have to strip `kMDItemFSSize = ` and any quotes
before using the value.

### 4. Read one attribute for several files

```sh
for file in *.md; do
  printf '%s: ' "$file"
  mdls -name kMDItemFSSize -raw "$file"
done
```

Prints one line per file. In an interactive shell this is a quick way to compare
file sizes, though `stat -f %z` is faster and does not depend on indexing. In zsh,
a glob that matches nothing stops the loop with an error, so run it in a folder
that has matches.

### 5. Check whether Spotlight indexed the content

```sh
mdls -name kMDItemTextContent notes.txt
```

For many file types this prints `(null)`, even when `mdfind` can find words inside
the file. Spotlight indexes the text, it does not store it in the attribute, so
`kMDItemTextContent` is usually only present for plain text. The `(null)` here
does not mean the file cannot be found by content search.

### 6. Decide what a file is, before opening it

```sh
kind=$(mdls -name kMDItemContentType -raw mystery-file)
case "$kind" in
  com.adobe.pdf) echo "PDF" ;;
  public.plain-text) echo "text" ;;
  *) echo "something else: $kind" ;;
esac
```

This is the shape of a real script: read one attribute raw, then act on the
value. It is more reliable than matching the output of `file` when the file has
no extension.

## Variations

### macOS (BSD) versus GNU/Linux

Linux has no `mdls` and no equivalent attribute store. The closest tools are
`stat` for size and timestamps, `file` for the type, and `xattr` for extended
attributes, and none of them gives the content type or the application metadata
that Spotlight collects. On macOS, `xattr` reads the file's own extended
attributes, which are different from Spotlight's index, so the two commands
answer different questions.

### zsh versus bash

`mdls` prints aligned text, and the shell only affects how you use it:

- Quote the attribute and the file name. Attribute names contain no spaces, but
  paths often do.
- In zsh, `for file in *.md` stops with `no matches found` when the directory is
  empty. Bash passes the literal pattern instead, which then gives `(null)`.
  Neither is what you want, so check the folder or use `setopt null_glob`.
- `-raw` values can contain newlines for some attributes, so reading them with
  `head -1` is safer than assuming one line per value.

## Common mistakes and safety

- `(null)` is not zero and not an error. It means Spotlight has no value for that
  attribute, which happens when the index is off, when the file type has no
  importer, or when the attribute name is misspelled.
- Do not parse the unlabelled output. The alignment is for people, and it changes
  between releases. Use `-name` with `-raw`.
- `mdls` reads the index, not the file, so a file created a moment ago can show
  old or missing values until Spotlight catches up. `stat` reads the file itself.
- A file on an external disk that is excluded from Spotlight returns almost
  nothing, and that is not a problem with the file.
- `mdls` is read only and safe to run anywhere.

## Related commands

- [mdfind](mdfind.md) to search using the attributes that `mdls` shows
- [mdutil](mdutil.md) to check whether the volume is indexed
- `xattr` for the file's own extended attributes, such as the quarantine flag
- `stat` for size, mode and timestamps straight from the file
- `file` to identify a file from its contents
