# setuid and sticky bits

The three extra permission bits, what they do, and why two of them are dangerous.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs `sudo`, a signed in keychain, a restart in Recovery mode, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

The mode you read with `ls -l` is not only the three digits in `chmod 644`. A
fourth digit holds three more bits:

| Digit | Bit | Name | On a file | On a directory |
| --- | --- | --- | --- | --- |
| 4 | setuid | run as the owner | The program runs with the rights of the file's owner. | Ignored. |
| 2 | setgid | run as the group | The program runs with the rights of the file's group. | New files inherit the directory's group. |
| 1 | sticky | restricted delete | No effect on current macOS. | Only the file's owner, the directory's owner or root can delete or rename a file inside. |

So `4755` is setuid plus the usual `755`, and `1777` is sticky plus `777`.
`ls -l` shows the bits in place of the execute letters: `s` or `S` in the owner
position, `s` or `S` in the group position, and `t` or `T` in the other
position. A lowercase letter means the matching execute bit is also set. An
uppercase `S` or `T` means the special bit is set and the execute bit is not,
which is usually a mistake.

## Syntax

```sh
chmod u+s file
chmod g+s directory
chmod +t directory
chmod 4755 file
chmod 1777 directory
ls -l file
ls -ld directory
find . -perm -4000
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `chmod u+s` | Set the setuid bit for the owner. |
| `chmod u-s` | Clear the setuid bit. |
| `chmod g+s` | Set the setgid bit for the group. |
| `chmod +t` | Set the sticky bit. It applies to all three classes. |
| `chmod -t` | Clear the sticky bit. |
| `chmod 4755` | The same as `755` plus setuid, written as four digits. |
| `chmod 2755` | The same as `755` plus setgid. |
| `chmod 1777` | The same as `777` plus sticky, the mode of `/tmp`. |
| `chmod -R` | Recurse. Do not use it with `u+s`. |
| `ls -l`, `ls -ld` | Read the bits back. `-d` shows a directory itself. |
| `find -perm -4000` | List entries that have the setuid bit. |

`+s` without a letter means both `u+s` and `g+s`. That is rarely what you want,
and it is one of the mistakes below.

## Examples

### 1. See the bits on a real system file

```sh
ls -l /usr/bin/passwd
ls -ld /tmp
```

`/usr/bin/passwd` is setuid root, because a normal user has to write the
protected password database through it. Its mode starts with `-rwsr-xr-x`,
where the `s` sits in the owner execute position. `/tmp` is sticky, and its mode
starts with `drwxrwxrwt`, where the `t` is in the other execute position.

Reading these two is safe. Changing either of them is not: both are protected by
System Integrity Protection, and a change to `passwd` would break every login.
See [csrutil](csrutil.md).

### 2. Set the bit on a test file inside a temporary directory

```sh
cd "$(mktemp -d)"
printf '#!/bin/sh\nid\n' > demo.sh
chmod 755 demo.sh
ls -l demo.sh
chmod u+s demo.sh
ls -l demo.sh
chmod u-s demo.sh
ls -l demo.sh
```

Everything runs inside a directory made with `mktemp -d`, so no real file is
touched. The mode goes from `-rwxr-xr-x` to `-rwsr-xr-x` and back. The bit is
really set by the third `chmod`; what it means for a shell script is the next
point.

### 3. Why this page does not show a working setuid program

```sh
printf '#!/bin/sh\nid\n' > demo.sh
chmod 4755 demo.sh
./demo.sh
```

The output from `id` is your own account, not root. The kernel ignores the
setuid and setgid bits on a script, in both macOS and Linux, because the
interpreter would otherwise let the script author run any command with the
owner's rights. Unverified: the exact behaviour on macOS 14, where the check
lives in the kernel and not in `/bin/sh`.

The bit only takes effect on a compiled program, and a compiled program with
setuid root is a way to become root. That is the whole danger, and it is why
this page explains the bit instead of demonstrating it.

### 4. A shared folder with the sticky bit

```sh
cd "$(mktemp -d)"
mkdir shared
chmod 1777 shared
ls -ld shared
```

The mode is `drwxrwxrwt`. Every user on the Mac can create files in the folder,
and only the creator of a file, the owner of the folder or root can delete or
rename it. Without the `t`, any user could delete any other user's file in a
world writable folder. Unverified: the behaviour with two real accounts, which
needs a second user and `sudo` to create one.

1777 is still not a private folder. Everyone can read the file names, and
everyone can read a file whose own mode allows it. Use `chmod 700` and group
membership for work that is not public.

### 5. Group inheritance with setgid on a directory

```sh
cd "$(mktemp -d)"
mkdir project
chmod 2775 project
touch project/note.txt
ls -ld project
ls -l project/note.txt
```

With setgid on a directory, a file created inside takes the directory's group
instead of the creator's primary group. On a shared project folder that saves a
`chgrp` after every file. Unverified: the group that results, because it depends
on your accounts and groups. Use `id` to see your own groups.

## Variations

### macOS (BSD) versus GNU/Linux

The bits mean the same thing on both systems, and the commands are the same.
What differs is who guards the system binaries.

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Set setuid | `chmod 4755 file` | `chmod 4755 file` |
| Sticky on a shared folder | `chmod 1777 dir` | `chmod 1777 dir` |
| Read the bits | `ls -l` | `ls -l` |
| Find setuid entries | `find . -perm -4000` | `find . -perm -4000` |
| Setuid on a script | ignored by the kernel | ignored by the kernel |
| Who protects system files | System Integrity Protection, see [csrutil](csrutil.md) | the package manager and distribution policy |

On Linux, a distribution update can replace a setuid binary and a package
manager checks its files. On macOS, System Integrity Protection stops even root
from changing the system ones in place. Neither system makes a setuid program
that you wrote yourself safe.

### zsh versus bash

`chmod`, `ls` and `find` are programs, so the shells pass the same arguments.
Two shell points matter:

- An unmatched glob differs. `chmod u+s *` in an empty folder stops in zsh with
  `no matches found` and runs with the literal `*` in bash, which then fails.
  Either way nothing changes, but check the folder first.
- The recursive flag is expanded by the shell before `chmod` sees it. `chmod -R
  u+s *` does not include hidden files, and it does not include the directory
  itself.

## Common mistakes and safety

- **`chmod +s`.** Without a letter it sets setuid and setgid together, so a
  program that needed neither now runs as its owner and its group. Type the
  letter you mean.
- **`chmod -R u+s` or `chmod -R 4777`.** Recursion turns every program in the
  tree into a setuid program, including the ones you forgot were there. Never
  use `-R` with a setuid bit. Fix the one file you meant.
- **Setuid on your own program.** A setuid root program runs with full root
  rights, so any bug in it, in a library it loads or in a file it reads is a way
  to become root. No beginner task needs one, and no script can be one.
- **Setuid on a script.** The bit is ignored, so the script runs as you and the
  protection you thought you had does not exist. Use `sudo` for the one command
  that needs it, and read the [sudo](sudo.md) page first.
- **Leaving a test binary in a folder on your `PATH`.** A setuid copy of a
  program you compiled in a scratch directory stays setuid until you remove it.
  Delete the test file, or clear the bit with `chmod u-s`.
- **Copying a system binary and setting setuid on the copy.** The copy keeps
  working, is outside the files the system protects, and now has root rights in
  a place you can overwrite. This is a known way to build a backdoor, on purpose
  or by accident.
- **`sudo chmod u+s` on a file you do not own.** The bit belongs to the owner,
  so this is the only way to set it on root's file, and it is also the most
  dangerous form. There is no routine task that needs it.
- **Believing the sticky bit makes a folder private.** `1777` is world readable
  and world writable. It only limits who can delete what. For private work use
  `700`.
- **Expecting the bits in a backup or a copy.** Some copy tools and archive
  formats keep the special bits and some do not. Check with `ls -l` after a
  restore, and see [tar](../12-archives/tar.md) for the archive side.

## Related commands

- [chmod](../02-files/chmod.md) for the mode digits and the symbolic form.
- [chown](../02-files/chown.md) for the owner that a setuid program runs as.
- [ls](../01-navigation/ls.md) with `-l` to read the bits.
- [sudo](sudo.md) for the supported way to run one command as root.
- [csrutil](csrutil.md) for the protection that covers the system setuid
  binaries.
- [find](../04-search/find.md) with `-perm` to audit a tree.
- [manual checks](../manual-checks.md) for the checks that need a second user.
- [Alphabetical index](../index.md) for the rest of the handbook.
