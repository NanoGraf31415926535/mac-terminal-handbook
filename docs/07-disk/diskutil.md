# diskutil

Inspect, mount, eject, verify and erase disks and volumes.

**Checked on:** macOS 14 with zsh. Listing and reading are checked. Erasing,
repairing and any operation on a real external disk are marked unverified and
listed in [manual checks](../manual-checks.md).

## Syntax

```sh
diskutil list
diskutil info device
diskutil verb [options] device
```

`diskutil` is a front end for the Disk Arbitration framework. Almost every
verb takes a device such as `disk4` or `disk4s1`, a mount point, or a volume
name, and applies to that one item only. With no device, the verb either lists
or fails.

## Common flags and options

| Verb or option | What it does |
| --- | --- |
| `list` | Every disk, its partitions and the volume names, as a tree. |
| `info` | One volume or disk in detail: name, type, size, mount point, UUID. |
| `info -all` | The same for every disk that has a volume. |
| `listFilesystems` | The file system names that `eraseVolume` accepts. |
| `mount` | Attach a volume that is unmounted but still present. |
| `unmount` | Detach a volume and leave the disk attached. |
| `eject` | Unmount every volume on the disk, then eject the disk. |
| `verifyVolume` | Read the volume and report catalog problems. |
| `repairVolume` | Fix what `verifyVolume` found. |
| `eraseVolume` | Format one existing volume. Destroys its data. |
| `eraseDisk` | Partition and format a whole disk. Destroys every volume on it. |
| `apfs list` | The APFS containers, their volumes and their roles. |
| `activity` | A live log of disk arbitration events. |
| `-plist` | Print the result as a property list for a script. |

## Examples

### 1. See the disks

```sh
diskutil list
```

The output is a tree per disk. `/dev/disk0` is usually the internal disk.
`disk0s1` is the first partition, `disk3s1s1` is a snapshot of the first volume
on disk 3, and the identifiers grow with the number of volumes. The `IDENTIFIER`
column is what the other verbs take.

### 2. Read one volume in detail

```sh
diskutil info /
diskutil info disk3s1
```

`info` prints the volume name, the file system, the mount point, the size, the
free space, whether it is read-only, and whether the volume is internal. The
`Mounted` line is the one to read before you try to unmount something.

### 3. Find out what a format name should be

```sh
diskutil listFilesystems
```

`eraseVolume` wants a name, not a guess. This prints the accepted names, such
as `APFS`, `APFSX`, `JHFS+`, `MS-DOS FAT32` and `ExFAT`, so the erase command
does not fail after you have already started.

### 4. Eject a disk safely

```sh
diskutil unmount /Volumes/Backup
diskutil eject /Volumes/Backup
```

`unmount` detaches the volume but keeps the disk attached, which is what you
want before formatting it. `eject` unmounts and then asks the hardware to
release the disk, which is what you want before you unplug it. Both refuse when
a file is still open, and the error names the reason: `Resource busy`.

### 5. Check a volume for damage

```sh
diskutil verifyVolume /Volumes/Backup
```

This reads the catalog and reports errors without changing anything. `repairVolume`
does the changing, and it only works on a volume that is unmounted. The startup
volume cannot be repaired while you are booted from it, because it cannot be
unmounted, so that check needs Recovery mode. Unverified: needs a second volume
and a boot from Recovery.

### 6. Erase a test image, never a real disk

```sh
cd "$(mktemp -d)"
hdiutil create -size 40m -fs APFS -volname Scratch test.dmg
hdiutil attach -nobrowse test.dmg
diskutil eraseVolume JHFS+ Scratch /Volumes/Scratch
hdiutil detach /Volumes/Scratch
cd / && rm -rf "$OLDPWD"
```

Every step here happens to a disk image in a temporary directory, so the erase
cannot reach anything else. The device name in the third line is the one
`hdiutil attach` printed, and `/Volumes/Scratch` is where it mounted. On a real
machine, `eraseVolume` with `/Volumes/Backup` in that position wipes the backup
disk instead. Read the target twice.

### 7. Look at the APFS layout

```sh
diskutil apfs list
```

APFS puts one container on the disk and several volumes inside it. The output
shows the role of each volume, such as `System`, `Data`, `Preboot` and
`VM`, and how much space the container has. Changes to these volumes are what
`eraseDisk` and Disk Utility do, so read the layout before you touch it.

## Variations

### macOS (BSD) versus GNU/Linux

`diskutil` is macOS only. Linux has no equivalent single tool:

| Task | macOS | Linux |
| --- | --- | --- |
| List disks | `diskutil list` | `lsblk` |
| Read one file system | `diskutil info` | `blkid`, `findmnt` |
| Unmount | `diskutil unmount` | `umount` |
| Eject | `diskutil eject` | `eject` |
| Check and repair | `diskutil verifyVolume`, `repairVolume` | `fsck` |
| Format | `diskutil eraseVolume` | `mkfs` |

### zsh versus bash

`diskutil` is an external program and takes the same arguments in both shells.
Two shell details matter:

- The device is often taken from the output of another command, as in
  `diskutil info "$(diskutil list | awk '/Scratch/ {print $NF}')"`. An empty
  result becomes an empty argument, and `diskutil` then reports usage instead of
  acting. Check the variable before you use it.
- `/Volumes/Scratch` needs quotes if any volume name has a space. A command line
  completion on the path works in both shells.

## Common mistakes and safety

- **`eraseDisk` on the wrong identifier.** This destroys every volume on the
  disk in one step, with no prompt and no undo. Run `diskutil list` in the same
  terminal session, and copy the identifier from that output. Do not reuse an
  identifier from an old note, because disk numbers change when you plug
  something in.
- **`eraseVolume` while the volume is in use.** The command refuses if a file is
  open, but FileVault, Spotlight and a Time Machine backup can hold the volume
  open without an obvious window on screen. Unmount it first and watch for the
  refusal.
- **Ejecting a disk that is still writing.** `diskutil eject` and Finder both
  warn, and both can be overridden. A half written backup is worse than a slow
  one: stop the copy, then eject.
- **`diskutil unmount force`.** The `force` keyword is not a flag, but it is the
  same danger as `umount -f`. It detaches the volume without flushing what is in
  memory.
- **Repairing the running system.** `repairVolume` on `/` cannot work while you
  are booted from it. That is the system protecting itself, not a bug; use
  Recovery mode.
- **Formatting a disk for the wrong system.** `JHFS+` is read only on Windows
  and `MS-DOS FAT32` cannot hold a file larger than 4 GB. `ExFAT` is the usual
  choice for a stick that moves between macOS and Windows.
- **A whole disk of `Untitled` volumes.** macOS names a fresh volume `Untitled`
  when the format tool is given no name. Seeing several is normal and is not
  evidence that the disk is damaged.
- **Trusting `verifyVolume` as a backup check.** It reports damage to the file
  system, not whether your files are readable. A copy that opens is a better
  test.
- **`sudo` does not make it safe.** Most erase verbs need `sudo` when the volume
  belongs to another user, and root permission only removes the last guard
  against a misunderstanding.

## Related commands

- [hdiutil](hdiutil.md) to make and attach the test image used above.
- [df](df.md) for the free space of a volume once it is mounted.
- [mount](mount.md) and [umount](umount.md) for the lower level of the same job.
- [tmutil](tmutil.md) before you erase a disk that holds backups.
- [system_profiler](../05-system/system_profiler.md) for the hardware behind
  the disks.
