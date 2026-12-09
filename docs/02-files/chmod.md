# chmod

Change the permissions of files and directories.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
chmod [options] mode file ...
chmod -R [options] mode directory ...
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-R` | Recurse into directories. This is the flag to be careful with. |
| `-h` | If the argument is a symbolic link, change the link, not its target. |
| `-H` | With `-R`, follow symlinks given on the command line, but not inside the tree. |
| `-L` | With `-R`, follow every symlink. |
| `-P` | With `-R`, do not follow symlinks. This is the default. |
| `-v` | Print each changed file. Repeat it as `-vv` to see the old and new mode. |
| `-f` | Do not report files that could not be changed. |
| `+a entry` | Add an ACL entry, for example `+a "staff allow read"`. |
| `-a entry` | Remove matching ACL entries. |
| `=a# n entry` | Rewrite the ACL entry at position n. |
| `-E` | Read a whole ACL from standard input and replace the existing one. |
| `-N` | Remove the ACL from the file, leaving the POSIX mode. |
| `-i` | Remove the inherited bit from the file's ACL entries. |
| `-I` | Remove all inherited entries from the file's ACL. |

### Reading a mode

A mode has three digits, one for the owner, one for the group, and one for
everyone else:

| Value | Meaning |
| --- | --- |
| 4 | Read |
| 2 | Write |
| 1 | Execute, or enter for a directory |
| 0 | No permission |

So `644` is read and write for you, read for everyone else, which is the normal
mode for a text file. `755` adds execute for everyone, which is normal for a
directory or a script. `600` is private to you.

The symbolic form uses `u`, `g`, `o` and `a` for owner, group, others and all,
with `+`, `-` and `=` to add, remove or set:

```sh
chmod u+x script.sh     # add execute for the owner
chmod go-w notes.txt    # stop group and others writing
chmod a=r public.txt    # read only for everybody
```

## Examples

### 1. Make a script runnable

```sh
printf '#!/bin/sh\necho hello\n' > hello.sh
chmod +x hello.sh
./hello.sh
```

`+x` without a letter means "for everyone", which is the usual reason a script
works for you and not for a colleague. Prefer `chmod u+x` when only you need to
run it.

### 2. Make a file private

```sh
chmod 600 ~/.ssh/config
```

Only the owner can read and write. For a directory that others should not enter,
use `700`. For a key file, `600` is the mode `ssh` expects; it refuses to use a
key that others can read.

### 3. Add permissions across a tree, carefully

```sh
chmod -R u+rwX project
```

The capital `X` is the useful part: it sets execute only on directories and on
files that already have execute for someone. That makes a tree usable without
turning every text file into an executable.

### 4. Remove group and other access recursively

```sh
chmod -R go-rwx private-notes
```

Directories lose the execute bit for group and others as well, which is what you
want for a private folder: without execute on a directory you cannot enter it,
even if you can read its names.

### 5. Change a link, not the file behind it

```sh
chmod -h 755 link-to-tool
```

Without `-h`, `chmod` follows the link and changes the target's mode. That is
almost never what someone means, and it is a quiet way to change a system file by
accident.

### 6. Add and remove an ACL entry

```sh
chmod +a "staff allow read" report.pdf
ls -le report.pdf
chmod -N report.pdf
```

The first line grants the `staff` group read access through an ACL, which is
separate from the mode bits. `ls -le` shows a `+` after the mode and then lists
the entries. `chmod -N` removes the whole ACL and returns the file to plain POSIX
permissions. Removing an ACL can change who has access, so read the entries
first. The ACL grammar has many permission words, and the macOS `man chmod`
lists them; this page only shows the common shape.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Set an octal mode | `chmod 644 file` | `chmod 644 file` |
| Symbolic change | `chmod u+x file` | `chmod u+x file` |
| Copy a mode from another file | not available | `chmod --reference=ref file` |
| Show old and new modes | `chmod -vv` | `chmod -c` shows only changes |
| Refuse a recursive change on `/` | not available | `chmod --preserve-root` |
| ACL entries | `+a`, `-a`, `-N`, `-E` | `setfacl`, `getfacl` |

The ACL tools are the largest difference. macOS has ACLs built into `chmod` and
`ls`, while Linux uses separate commands with a different syntax. A copied Linux
`setfacl` line will not work on macOS.

### zsh versus bash

`chmod` is the same program. Two shell details matter:

- `chmod +x *.sh` with no matching file stops in zsh and runs with the literal
  pattern in bash, which then fails. Either way nothing bad happens, but the error
  message is different.
- `chmod -R` with a glob is expanded by the shell before `chmod` sees it, so
  `chmod -R 700 *` applies to the matches in the current directory, not to hidden
  files, and not to the current directory itself.

## Common mistakes and safety

- **`chmod -R 777`.** It makes every file in the tree writable and executable by
  everyone on the machine. It is not a fix for a permission problem, it is a way
  to create several. Find the one path that needs a change instead.
- **`chmod -R` on a home directory or `/`.** The recursive flag does not ask. A
  typo in the path can make applications fail to start or make your files
  unreadable. Run `pwd` and check the path first, and prefer `u+rwX` over a fixed
  octal mode.
- **`.*` in a recursive wildcard.** The macOS manual warns that this can match
  the `..` hard link to the parent directory, so `chmod -R 700 .*` can climb out
  of the folder you meant. Name the entries you want, or select them with `find`.
- **Removing execute from a directory.** `chmod -R -x dir` makes the directory
  impossible to enter, including for yourself. Recovery means `chmod +x` on the
  directory again, using the full path.
- **Following links.** `chmod -R` follows symbolic links in some cases. Use `-h`
  when you mean the link, and check a tree with links before recursing.
- **`sudo chmod`.** Running it as root can change files you do not own, including
  system files protected by SIP. If a command needs `sudo` to change permissions,
  stop and ask why the file is owned by someone else.
- **Permissions are not encryption.** `chmod 600` stops other users on the same
  Mac, and an administrator can still read the file. Use FileVault for data at
  rest and a password manager for secrets.
- **ACLs can override what you expect.** A file can look like `600` and still
  grant access through an ACL entry. `ls -le` shows them.

## Related commands

- [chown](chown.md) and [chgrp](chgrp.md) for ownership and group.
- [ls](../01-navigation/ls.md) with `-l` and `-le` to read modes and ACLs.
- `umask` for the default mode of new files. It is a shell builtin, so read
  `man umask` in the shell that creates the file.
- [xattr](xattr.md) for metadata that is not part of the mode.
- [cp](cp.md) with `-p` to carry permissions into a copy.
