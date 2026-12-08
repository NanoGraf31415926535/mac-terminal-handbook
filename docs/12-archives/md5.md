# md5

Print the MD5 digest of a file or a string, and understand why it is no longer
the right tool for checking a download.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages and the versions of the bundled tools, and anything that needs `sudo`, a signed in keychain, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

MD5 is weak. A person with ordinary hardware can build two different files with
the same MD5 value on purpose, so a matching MD5 does not prove that a file is
the one the publisher meant. It also says nothing about whether the software is
safe. Use `shasum -a 256` to check a download, as the [shasum](shasum.md) page
shows. Read this page to understand an old checksum you were given, not to
protect a download.

## Syntax

```sh
md5 [options] file ...
md5 -s string
```

With no file, `md5` reads standard input. With a file it prints one line:
`MD5 (file) = hash`. The value is 32 hex characters, whatever the size of the
input.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-q` | Print only the hash, with no name and no label. |
| `-r` | Print the hash and the name, in the order GNU `md5sum` uses. |
| `-s string` | Hash the string itself instead of a file. |
| `-p` | Read standard input and echo it. Unverified on macOS 14. |

`-s` hashes exactly the characters you type, with no newline added. That is the
usual reason a value does not match a file's value.

## Examples

### 1. Hash one file

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
md5 notes.txt
```

This runs inside a temporary directory, so nothing outside it is touched. The
output names the file inside brackets and then the digest. The file is unchanged;
`md5` only reads it.

### 2. Only the hash

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
md5 -q notes.txt
```

`-q` prints the 32 hex characters and nothing else, which is the form to paste
next to a published value when you compare by eye.

### 3. The format GNU tools use

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
md5 -r notes.txt
```

`-r` prints the hash, a space, and the name, which is the shape `md5sum` prints
on Linux. The digest is the same value as in the first example; only the layout
changes. This is the form to use when you have a checksum file written for GNU
tools.

### 4. A string instead of a file

```sh
cd "$(mktemp -d)"
printf 'hello\n' > greeting.txt
md5 -s 'hello'
md5 -q greeting.txt
```

The two values differ. `-s` hashed the five letters with no newline, and the file
holds `hello` plus a newline. This is a common source of "the checksum does not
match" when someone checks a file by pasting its contents into `-s`.

### 5. Compare a published value

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
md5 -q notes.txt
```

Read that value and the published value side by side. If they differ, the file
is not the file the value was made from, or the value was typed with a mistake.
Do not adjust the file to make the values match. For anything you download,
check the SHA-256 value instead, and treat a published MD5 as a historical note.

## Variations

### macOS (BSD) versus GNU/Linux

The digest algorithm is the same, so the same bytes give the same 32 hex
characters on both systems. The commands and the output shapes differ.

| Task | macOS | GNU/Linux |
| --- | --- | --- |
| Hash a file | `md5 file` | `md5sum file` |
| Output shape | `MD5 (file) = hash` | `hash  file` |
| GNU shape from the macOS tool | `md5 -r file` | `md5sum file` |
| Hash a string | `md5 -s string` | `printf '%s' string \| md5sum` |
| Check a list | no check option, compare by eye | `md5sum -c file.md5` |

There is no `-c` on the macOS tool, and no `-q` on the GNU one. A checksum file
made on Linux can be checked on macOS only by comparing the values, which is one
more reason to use `shasum` on this side.

### zsh versus bash

`md5` is a program, so both shells call it the same way. Points that matter:

- Quote the file name and the string. A space splits the argument in both
  shells, and `-s` then hashes only the first word.
- `md5 *.txt` is expanded by the shell. zsh stops with `no matches found` when
  nothing matches, and bash passes the pattern through.
- In zsh, `!` starts history expansion in an interactive session. A string with
  `!` in it belongs in single quotes.

## Common mistakes and safety

- **Using MD5 to check a download's security.** This is the mistake that
  matters. A matching MD5 can be produced for a malicious file on purpose. Use
  `shasum -a 256`, as [shasum](shasum.md) shows.
- **Reading a match as proof of safety.** Even a matching SHA-256 says only that
  the bytes match a value. It says nothing about what the program does.
- **Mixing the output formats.** `MD5 (file) = hash` and `hash  file` are not
  the same line, so a copied value into the wrong tool fails. Use `md5 -r` when
  you need the GNU shape.
- **Hashing a folder.** `md5 folder` fails with "Is a directory". Hash a tar or a
  zip of the tree instead.
- **Hashing a string and expecting the file's value.** `-s` has no trailing
  newline. Hash the file, not the text inside it.
- **Using md5 for passwords.** MD5 is fast to compute, which is exactly what a
  password hash must not be. Use a password manager and a real password hashing
  function; this page does not cover either.
- **Assuming the value is unique.** Two different files can share an MD5. That
  is why the algorithm is no longer used for signatures or for release checks
  by serious projects.

## Related commands

- [shasum](shasum.md) for SHA-256 and SHA-512, and the right way to check a
  download.
- [tar](tar.md) and [zip](zip.md) to pack a tree before you hash it.
- [xattr](../02-files/xattr.md) for the quarantine flag that a download carries.
- [12. Archives](README.md) for the rest of this category.
