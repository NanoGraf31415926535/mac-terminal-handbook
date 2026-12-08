# shasum

Print or check a SHA digest of a file, which is how you confirm that a download
arrived intact and unmodified.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages and the versions of the bundled tools, and anything that needs `sudo`, a signed in keychain, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
shasum [options] [file ...]
shasum -a 256 -c checksum-file
```

With no file, `shasum` reads standard input. With no `-a`, it uses SHA-1, which
is the reason the examples always name the algorithm. The output is one line per
file: the hex digest, two spaces, then the file name.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-a 256` | Use SHA-256. Also `-a 1`, `-a 224`, `-a 384`, `-a 512`. |
| `-c file` | Read a list of digests and names, and check each file. |
| `-b` | Read the file in binary mode. On macOS this is the default. |

The digest is the same value whatever the file is called. Only the name and the
spacing differ between the macOS tool and the GNU tools, so a SHA-256 value
published for Linux can be checked here.

## Examples

### 1. Hash one file

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
shasum -a 256 notes.txt
```

This runs inside a temporary directory, so nothing outside it is touched. The
line is a 64 character hex digest, two spaces, and `notes.txt`. Two spaces is the
format that `-c` expects, so do not retype the line with one space.

### 2. Hash several files at once

```sh
cd "$(mktemp -d)"
printf 'one\n' > one.txt
printf 'two\n' > two.txt
shasum -a 256 one.txt two.txt
```

Each file gets its own line. Both start with a different digest and end with
their own name. A file that cannot be read prints an error and is left out, so
check the exit status in a script.

### 3. Save and check a digest

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\nthree\n' > notes.txt
shasum -a 256 notes.txt > notes.sha256
shasum -a 256 -c notes.sha256
```

`-c` prints `notes.txt: OK` when the file still matches and `notes.txt: FAILED`
when it does not, then a summary line, and it exits non zero on a failure. Do not
edit the saved line by hand. If you need to check a file that has been renamed,
change the name in the file or hash the file again.

### 4. Check a download

```sh
shasum -a 256 ~/Downloads/tool-1.2.dmg
```

Compare that line with the value the publisher lists, character by character.
Do not retype the published value into the command: read both lines and compare
them. A digest proves that the file matches the value you compared against. It
proves nothing about who published that value, so get the value from a second
place when the download matters, such as the project's signed release notes.
Unverified: which vendor pages publish a value you can trust, because that
changes from project to project.

### 5. Check a list of downloads from a file

```sh
cd "$(mktemp -d)"
printf 'one\n' > one.txt
printf 'two\n' > two.txt
shasum -a 256 one.txt two.txt > downloads.sha256
shasum -a 256 -c downloads.sha256
```

This is the form most projects publish: one file with many digests. A failure
names only the file that changed, which is what you want when one file of twenty
is corrupt.

## Variations

### macOS (BSD) versus GNU/Linux

`shasum` is a Perl script that ships with macOS, not a BSD or GNU core tool. The
GNU tools have separate names.

| Task | macOS | GNU/Linux |
| --- | --- | --- |
| SHA-256 of one file | `shasum -a 256 file` | `sha256sum file` |
| Check a list | `shasum -a 256 -c file.sha256` | `sha256sum -c file.sha256` |
| SHA-512 | `shasum -a 512 file` | `sha512sum file` |
| SHA-1 | `shasum -a 1 file` | `sha1sum file` |
| Another way on the same machine | `openssl dgst -sha256 file`, unverified on macOS 14 | `openssl dgst -sha256 file` |

The digest value is identical for the same bytes. The output formats are close
but not identical, so a checksum file made on one side usually checks on the
other and a hand written line often does not. On Linux, `sha256sum` prints two
spaces by default in text mode and a space and an asterisk in binary mode.

### zsh versus bash

`shasum` is a Perl script, so both shells start it the same way. Points that
matter:

- Quote the file name. A space in a name splits it into two arguments in both
  shells, and `shasum` then reports a missing file.
- `shasum -a 256 *` is expanded by the shell before `shasum` runs, and it skips
  dot files. Hash the files you name.
- `shasum -a 256 file > file.sha256` empties the output file first. Do not use
  the same name for the input and the output.

## Common mistakes and safety

- **Leaving out `-a`.** The default is SHA-1, and the line looks almost the same.
  Always write `-a 256` so the next reader knows what the value is.
- **Comparing the wrong file.** A digest of the `.zip` and a published digest of
  the `.dmg` inside it will never match. Check the name on the line.
- **Hashing a folder.** `shasum` hashes files only. `shasum -a 256 folder` fails.
  To compare two trees, compare a tar file of each, or the files inside.
- **Checking after you extract.** The digest covers the archive as it arrived.
  Run the check on the download, before unpacking, so you know the input was
  intact.
- **Editing the checksum file until it passes.** That defeats the only thing the
  check does. If a value does not match, download the file again and compare the
  published value once more.
- **Using MD5 for a download you do not trust.** MD5 collisions are practical,
  so a matching MD5 is weak evidence. SHA-256 is the right choice, and the
  [md5](md5.md) page explains why in more detail.
- **Reading a match as "safe".** A checksum says the bytes match a value. It
  says nothing about whether the software is honest. Download from the project
  you meant to use.
- **Forgetting the exit status in a script.** `shasum -c` prints `FAILED` and
  returns non zero. Test the status, or `set -e`, rather than reading the text.

## Related commands

- [md5](md5.md) for the older, weak digest and the format difference on Linux.
- [tar](tar.md) and [zip](zip.md) to pack a tree before you hash and send it.
- [curl](../06-networking/curl.md) to download a file and its checksum file.
- [sw_vers](../05-system/sw_vers.md) to record the macOS version when a result
  differs from this page.
- [12. Archives](README.md) for the rest of this category.
