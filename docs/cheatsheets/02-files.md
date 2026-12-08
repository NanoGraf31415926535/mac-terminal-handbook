# Files cheatsheet

The commands from the [Files category](../02-files/README.md), grouped by what
you are trying to do. Each name links to the page with the full explanation.

## Copy and move

| Command | What it does |
| --- | --- |
| `cp file copy` | Copy one file. Overwrites an existing target. |
| `cp -R dir copy` | Copy a directory and its contents. |
| `cp -p file copy` | Copy and keep permissions and timestamps. |
| `cp -n file copy` | Copy only if the target does not exist. |
| `cp -c big.mov copy.mov` | Clone on APFS, nearly instant. |
| `mv old new` | Rename or move. Overwrites an existing target. |
| `mv -n old new` | Move only if the target does not exist. |
| `mv file dir/` | Move into a directory, and fail if it is missing. |

Full pages: [cp](../02-files/cp.md), [mv](../02-files/mv.md).

## Delete

| Command | What it does |
| --- | --- |
| `rm file` | Delete a file, with no Trash and no undo. |
| `rm -i file` | Ask before deleting. |
| `rm -f file` | Delete without asking, and ignore a missing file. |
| `rm -r dir` | Delete a directory and everything in it. |
| `rmdir dir` | Delete an empty directory only. |

Check the path with `pwd` first, and quote it. Full pages:
[rm](../02-files/rm.md), [rmdir](../02-files/rmdir.md).

## Directories

| Command | What it does |
| --- | --- |
| `mkdir dir` | Create one directory. |
| `mkdir -p a/b/c` | Create missing parents, no error if it exists. |
| `mkdir -m 700 dir` | Create with specific permissions. |
| `rmdir -p a/b/c` | Remove empty directories up the chain. |

Full pages: [mkdir](../02-files/mkdir.md), [rmdir](../02-files/rmdir.md).

## Links

| Command | What it does |
| --- | --- |
| `ln -s target link` | Make a symbolic link. |
| `ln -sf target link` | Replace an existing link. |
| `ln target link` | Make a hard link to the same data. |
| `readlink link` | Print what a link points at. |

Full page: [ln](../02-files/ln.md).

## Permissions and ownership

| Command | What it does |
| --- | --- |
| `chmod 644 file` | Owner writes, everyone reads. |
| `chmod 600 file` | Private to the owner. |
| `chmod u+x script` | Add execute for the owner. |
| `chmod -R u+rwX dir` | Fix a tree, execute only where needed. |
| `chmod -N file` | Remove ACL entries. |
| `chown you:staff file` | Change owner and group. |
| `chown -R you:staff dir` | Change a whole tree, usually with sudo. |
| `chgrp staff dir` | Change only the group. |

Read the mode with `ls -l`, and the ACL with `ls -le`. Full pages:
[chmod](../02-files/chmod.md), [chown](../02-files/chown.md),
[chgrp](../02-files/chgrp.md).

## Metadata and timestamps

| Command | What it does |
| --- | --- |
| `touch file` | Create an empty file or update its times. |
| `touch -t 202401010900 file` | Set a specific timestamp. |
| `touch -r ref file` | Copy timestamps from another file. |
| `xattr file` | List extended attributes. |
| `xattr -p name file` | Print one attribute. |
| `xattr -d name file` | Delete one attribute. |

Full pages: [touch](../02-files/touch.md), [xattr](../02-files/xattr.md).

## Syncing and backup

| Command | What it does |
| --- | --- |
| `rsync -avn src/ dest/` | Show what a copy would do. |
| `rsync -av src/ dest/` | Copy the contents of src into dest. |
| `rsync -av src dest/` | Copy the src directory itself into dest. |
| `rsync -av --delete src/ dest/` | Mirror, removing extra files. Dry run first. |
| `rsync -avz -e ssh src/ you@host:dest/` | Copy to another machine. |
| `rsync -avP big.mov dest/` | Progress and resume. |

Full page: [rsync](../02-files/rsync.md).
