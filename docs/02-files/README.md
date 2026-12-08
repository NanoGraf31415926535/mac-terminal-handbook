# 02. Files

Creating, copying, moving and removing files, plus the parts of a file that are
not its contents: permissions, ownership, links and extended attributes. The last
page in the category covers syncing a tree, which is how most backups are made.

| Page | What it covers |
| --- | --- |
| [cp](cp.md) | Copy files and directories, keep metadata, clone files on APFS. |
| [mv](mv.md) | Move and rename, across directories or across volumes. |
| [rm](rm.md) | Delete files and trees, and the flags that make it safe to run. |
| [mkdir](mkdir.md) | Create directories, including missing parents. |
| [rmdir](rmdir.md) | Remove empty directories and fail when they are not empty. |
| [ln](ln.md) | Hard links and symbolic links, and when each one makes sense. |
| [touch](touch.md) | Create empty files and set timestamps. |
| [chmod](chmod.md) | Read and change permission bits, and where ACLs fit in. |
| [chown](chown.md) | Change the owner, usually after a restore. |
| [chgrp](chgrp.md) | Change the group, usually to share a folder. |
| [xattr](xattr.md) | Read and write extended attributes, including quarantine. |
| [rsync](rsync.md) | Copy or mirror a tree locally or over ssh. |

## Where to start

If you are new to this category, read [cp](cp.md), [mv](mv.md) and [rm](rm.md)
first. Those three are most of what daily file work needs, and `rm` is the one
that can lose data.

Then read [chmod](chmod.md) when a file will not open or a script will not run.
Permissions explain a large share of confusing errors.

[rsync](rsync.md) is worth reading before your first backup, because two of its
habits, the trailing slash and `--delete`, decide whether the backup is a copy or
a mistake.

- [Files cheatsheet](../cheatsheets/02-files.md)
- [Previous category: Navigation](../01-navigation/README.md)
- [Next category: Text](../03-text/README.md)
- [Back to the handbook](../../README.md)
- [Manual checks](../manual-checks.md)
