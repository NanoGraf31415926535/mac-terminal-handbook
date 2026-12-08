# 07. Disk

Space and volumes: how much room is left, what is using it, how disks and disk
images are attached and ejected, and how Time Machine backups are inspected.

| Page | What it covers |
| --- | --- |
| [df](df.md) | Free space per file system, and what the columns mean. |
| [du](du.md) | The space a directory or a file tree is using. |
| [diskutil](diskutil.md) | List, inspect, mount, eject, verify and erase disks and volumes. |
| [hdiutil](hdiutil.md) | Create, attach, convert and detach disk images. |
| [mount](mount.md) | What is mounted now, and the mount operation itself. |
| [umount](umount.md) | Detaching a file system without losing data. |
| [tmutil](tmutil.md) | Time Machine status, backups, destinations and snapshots. |

## Where to start

"How full is this Mac?" is [df](df.md) `-h`. "What is using the space?" is
[du](du.md), starting at one folder and adding `-d 1` to see its children. Those
two answer most disk questions, and they need no special rights.

For the hardware behind those numbers, [diskutil](diskutil.md) `list` shows the
disks, their partitions and the volume names. [mount](mount.md) shows what the
system has attached right now. [hdiutil](hdiutil.md) handles disk images, which
is how most installers arrive. [tmutil](tmutil.md) is for Time Machine, not for
free space, although its local snapshots do take up room.

Some commands in this category change the disk, and a mistake is not
recoverable. `diskutil eraseVolume` and `diskutil eraseDisk` destroy everything
on the target. `hdiutil detach` on a volume that is still being written to can
lose data. `umount -f` does the same by force. Each page names the danger in the
section on mistakes, and the examples that write or erase anything run inside a
temporary directory on a test disk image, never on a real volume.

Listing disks and reading space need no special rights. Erasing, repairing and
some mounting need `sudo`. [du](du.md) needs Full Disk Access in System
Settings, Privacy and Security to read protected folders. Those cases are
marked unverified on the page and listed in [manual checks](../manual-checks.md).

## Going further

- [Disk cheatsheet](../cheatsheets/07-disk.md) for the one screen version.
- [Manual checks](../manual-checks.md) for the privileged and hardware checks.
- Previous category: [Networking](../06-networking/README.md).
- Next category: [Packages](../08-packages/README.md).
- Back to the [handbook index](../../README.md).
