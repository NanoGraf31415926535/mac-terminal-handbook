# 12. Archives

Putting files and folders into one file, and taking them out again: tar, zip and
unzip, the single file compressors gzip and bzip2, the macOS specific ditto, and
the checksums that tell you a download arrived intact.

An archive is a container, and a compressor is not. A `.tar` holds many files in
one file, a `.gz` holds one file compressed, and a `.tar.gz` is both. A `.zip`
does both jobs at once, which is why people reach for it for a folder they want
to send. The pages here keep those three ideas apart, because most confusion in
this category comes from mixing them up.

| Page | What it covers |
| --- | --- |
| [tar](tar.md) | Create, list and extract tar archives with the bsdtar that ships with macOS. |
| [zip](zip.md) | Make a zip archive, list it, test it, and leave out the Finder metadata. |
| [unzip](unzip.md) | List, test and extract a zip, in a fresh directory. |
| [gzip](gzip.md) | Compress one file and decompress it again, keeping the original when you mean to. |
| [bzip2](bzip2.md) | The slower compressor that often does better on text, and the `.bz2` names. |
| [ditto](ditto.md) | Copy a tree with its metadata, and make or unpack a Finder style zip. |
| [shasum](shasum.md) | SHA-256 and other digests, and checking a file against a published value. |
| [md5](md5.md) | The old MD5 digest, why it is weak, and what to use instead. |

## Where to start

1. [tar](tar.md) and [zip](zip.md) and [unzip](unzip.md), because those cover
   most archives you will meet. In all three, list before you extract.
2. [gzip](gzip.md) next, so a single `.gz` file stops looking like an archive.
3. [shasum](shasum.md) before your next download. It is the one page in this
   category that protects you from something you cannot see.
4. [ditto](ditto.md) when you need the metadata a Finder made zip carries, and
   [bzip2](bzip2.md) when someone sends you a `.bz2` file.
5. [md5](md5.md) last. Read it to understand an old checksum, not to check a
   download.

## What needs care

- Extracting an archive over an existing folder is the mistake this category
  warns about most. It replaces files that have the same name, keeps files that
  are not in the archive, and asks nothing. Extract into a fresh empty directory
  and compare, then move what you need.
- `tar -xf` and `unzip -o` overwrite without a prompt. `unzip` alone prompts
  before it replaces a file, but the prompt is easy to answer without reading.
- List first. The listing shows the names, the top folder and the size, and it
  shows a file that would land somewhere you did not expect.
- An archive from the internet is untrusted input. List it, check the names, and
  read [Gatekeeper and quarantine](../11-security/gatekeeper-and-quarantine.md)
  before you run anything inside it.
- `gzip` and `bzip2` delete the original file by default. Use `-k`, or `-c` with
  a redirect, when you mean to keep it. Neither one can archive a folder, so both
  are usually used through `tar`.
- `md5` is weak. Two different files can be made with the same MD5 value on
  purpose, so a match is not proof of anything. Use `shasum -a 256`.
- Destructive examples on these pages run inside a directory made with
  `mktemp -d`, and the page says so. Anything that needs a real Mac, such as
  `ditto` and the Finder dialogs, is marked unverified and listed in
  [manual checks](../manual-checks.md).

## Going further

- [Archives cheatsheet](../cheatsheets/12-archives.md) for the one screen
  version.
- [BSD versus GNU](../bsd-vs-gnu.md) for the tar differences in one table.
- [Manual checks](../manual-checks.md) for the checks that need real files and a
  real Mac.
- [md5](md5.md) and [shasum](shasum.md) for the two checksum commands, and
  [xattr](../02-files/xattr.md) for the quarantine flag an archive can carry.
- Previous category: [Security](../11-security/README.md).
- Next category: [Git](../13-git/README.md), which is not written yet.
- Back to the [handbook index](../../README.md).
