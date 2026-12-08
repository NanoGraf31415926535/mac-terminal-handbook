# iconv

Convert text from one character encoding to another.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
iconv -f source-encoding -t target-encoding [file ...]
iconv -l
```

With no file, `iconv` reads standard input. `-f` names the encoding the input is
in, and `-t` names the encoding you want. Getting `-f` wrong is the usual reason
for garbled output.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-f encoding` | Source encoding, for example `UTF-8` or `ISO-8859-1`. |
| `-t encoding` | Target encoding. |
| `-l` | List the encodings this build supports. |
| `-c` | Drop characters that cannot be represented, instead of stopping. |
| `-s` | Suppress error messages. |

Encoding names vary between builds. `iconv -l` is the authority for yours, and it
accepts a few aliases for the common ones: `UTF-8`, `utf8`, `ISO-8859-1`,
`latin1`, `UTF-16`, `ASCII`.

## Examples

### 1. See what encodings are available

```sh
iconv -l | head -n 20
```

Prints the names your `iconv` knows. Some builds add a trailing `//` to each
name, so use the part before the slashes in `-f` and `-t`.

### 2. UTF-8 to ASCII, and what happens to accents

```sh
printf 'caf\u00e9\n' | iconv -f UTF-8 -t ASCII
```

This fails, because ASCII has no way to write `\u00e9`. The error message names the
position and says something like `illegal byte sequence` or that it cannot
convert the character. Some of the output may already have been written before
the failure, which is why the exit code matters as much as the text.

If dropping the accent is acceptable, ask for that explicitly:

```sh
printf 'caf\u00e9\n' | iconv -f UTF-8 -t ASCII -c
```

```text
caf
```

`-c` drops the character that cannot be converted. It does not transliterate it,
so `caf\u00e9` becomes `caf` and not `cafe`. That is a data loss, and it should be a
conscious choice.

### 3. Convert a Latin-1 file to UTF-8

```sh
printf 'caf\351\n' > latin1.txt
iconv -f ISO-8859-1 -t UTF-8 latin1.txt
```

```text
caf\u00e9
```

The byte `\351` is `\u00e9` in ISO-8859-1 and invalid on its own in UTF-8, so the
source encoding has to be right. If you guess UTF-8 here, `iconv` stops with an
error rather than guessing for you.

### 4. Convert a file and keep the original

```sh
iconv -f ISO-8859-1 -t UTF-8 latin1.txt > utf8.txt
```

`iconv` writes to standard output, so the redirect is what creates the new file.
There is no in place option. Check the exit code before you replace the original,
because a failed conversion can leave a partial file.

### 5. Convert files from older Mac software

```sh
iconv -f UTF-16 -t UTF-8 export.txt > export-utf8.txt
file export-utf8.txt
```

Tab separated and CSV exports from some older apps are UTF-16 with a byte order
mark. `iconv` recognises the mark with `-f UTF-16`, and the output is ordinary
UTF-8. If the file is big endian without a mark, `UTF-16BE` names it explicitly.

## Variations

### macOS (BSD) versus GNU/Linux

`iconv` comes from the C library on both systems, and the flags `-f`, `-t`, `-l`,
`-c` and `-s` are the same. The differences are in the encoding names and in the
optional suffixes:

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Convert to UTF-8 | `iconv -f ISO-8859-1 -t UTF-8` | same |
| Drop unconvertible characters | `iconv ... -c` | same |
| Transliterate where possible | `//TRANSLIT` support unverified | `iconv -t ASCII//TRANSLIT` |
| Ignore invalid input | `//IGNORE` support unverified | `iconv -t UTF-8//IGNORE` |

The `//TRANSLIT` and `//IGNORE` suffixes are documented by GNU libiconv and by
glibc. Whether the iconv that ships with macOS supports them depends on the
build, and on macOS 14 this is unverified. Test with
`printf 'caf\u00e9\n' | iconv -f UTF-8 -t ASCII//TRANSLIT` and see whether you get
`cafe` or an error. If it fails, use `-c` or a small `sed` replacement instead.

### zsh versus bash

Both shells pass byte strings through unchanged, so `iconv` behaves the same.
What differs is how you write a non ASCII byte in the first place. In bash and
zsh, `$'\351'` produces the single byte 0xE9, and `printf '\351'` does the same
in a portable way. Double quotes pass the escape to `printf`; single quotes in
the format string work the same.

zsh can store a byte that is not valid UTF-8 in a variable, which bash also does,
but printing it can depend on the locale. If a conversion produces unexpected
characters, check `locale` and try again with `LC_ALL=C` so the shell and the
tool agree on what a byte means.

## Common mistakes and safety

- Converting a file that is already UTF-8 produces an error or double encoded
  text. Check first with `file -I file`, which reports the MIME charset on macOS
  (unverified for some builds), or look at the bytes with `xxd`.
- `iconv` does not detect the source encoding. `-f` is your claim about the
  input, and a wrong claim produces mojibake or a hard error.
- Remember the redirect. `iconv -f A -t B file` prints to the screen and changes
  nothing.
- A failed conversion can leave a partial output file. Check the exit code before
  using or moving the result.
- `-c` silently drops characters, which is fine for a log and wrong for names,
  prices or addresses.
- ASCII is not a safe target for arbitrary text. Use UTF-8 unless a specific
  system requires otherwise.
- Encoding names are not portable between builds. Prefer `iconv -l` over a name
  copied from a tutorial.

## Related commands

- [tr](tr.md) for single character substitutions in one encoding.
- [sed](sed.md) for replacing text after the encoding is sorted out.
- [cat](cat.md) to inspect the result.
- [diff](diff.md) to compare a converted file with the original when only the
  encoding should have changed.
