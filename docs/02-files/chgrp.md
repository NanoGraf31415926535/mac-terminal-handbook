# chgrp

Change the group of files and directories.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
chgrp [options] group file ...
chgrp -R [options] group directory
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-R` | Recurse into directories. |
| `-h` | If the argument is a symbolic link, change the link, not its target. |
| `-L` | Follow symbolic links and change the targets. |
| `-P` | Do not follow symbolic links. This is the default. |
| `-v` | Print each change as it is made. |
| `-f` | Do not report files that could not be changed. |

## Examples

### 1. Set the group of one file

```sh
chgrp staff notes.txt
```

The group must be one you belong to, unless you are root. `id -Gn` lists the
groups you have. Changing a file to a group you are not in fails with
`chgrp: you are not a member of group name`.

### 2. Share a folder with a group

```sh
chgrp -R design team-assets
chmod -R g+rwX team-assets
```

The first line changes the group of the tree, the second gives that group read
and write access, with execute only where it is needed. Both steps are necessary:
a group name on a file grants nothing by itself.

### 3. Set the group of a new project directory

```sh
mkdir -p shared/reports
chgrp staff shared/reports
chmod 2775 shared/reports
```

The leading `2` in `2775` is the setgid bit. New files inside the directory then
inherit the directory's group instead of the creator's default group, which is how
shared folders are usually set up. The setgid bit is not supported on every file
system, so check with `ls -ld`.

### 4. Change a link, not its target

```sh
chgrp -h staff link-to-config
```

Without `-h`, the group of the target changes. That is a quiet way to change a
file elsewhere, so use `-h` when you mean the link and `-L` when you really mean
to follow it.

### 5. Check the result

```sh
ls -l notes.txt
```

The fourth column is the group. If it did not change, read the error rather than
adding `sudo` straight away: the usual causes are a group you are not in and a
file you do not own.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Set the group | `chgrp staff file` | `chgrp staff file` |
| Recurse | `chgrp -R staff dir` | `chgrp -R staff dir` |
| Copy the group from a file | not available | `chgrp --reference=ref file` |
| Report changes only | `chgrp -v` | `chgrp -c` |

Group names and IDs differ between machines. A script that hard codes `staff`
works on macOS and fails on a Linux machine where the group is `users`. Use
`$(id -gn)` when you mean the current user's group.

### zsh versus bash

The command is the same. The shell only affects the file list: zsh stops on an
unmatched glob with `no matches found`, while bash passes the pattern through and
`chgrp` reports it as missing. Quoting a path with spaces works the same in both.

## Common mistakes and safety

- **Assuming a group grants access.** The group needs permission bits as well.
  Run `ls -l` and look for `rw` in the group section, or use `chmod g+rwX`.
- **`chgrp -R` over a large tree you do not own.** It stops at the first file you
  cannot change unless you add `-f`, and `-f` hides the failures. Read the errors.
- **Using a group that does not exist.** `chgrp` reports `unknown group` and
  changes nothing. The list of groups is in System Settings, Users and Groups, and
  `dscl . list /Groups` prints it, though the output is long.
- **Changing the group of system files.** SIP protects most of them, and the ones
  it does not protect can stop working if their group changes. Do not do this to
  troubleshoot an unrelated problem.
- **Ownership on external disks.** If the volume ignores ownership, group changes
  may not stick. Check the volume's Get Info panel in Finder.
- **Forgetting the setgid bit on shared folders.** Without it, files created by
  other group members get their own default group and the sharing quietly stops
  working for the next person.

## Related commands

- [chown](chown.md) for the owner, and for setting owner and group together.
- [chmod](chmod.md) for the permission bits that make a group useful.
- [ls](../01-navigation/ls.md) with `-l` to read the group column.
- [mkdir](mkdir.md) for creating the shared directory first.
- [id](../05-system/id.md) for the user and group IDs, and `id -Gn` for the groups
you belong to.
