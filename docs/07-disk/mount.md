# mount

Show what is mounted now, and attach a file system.

**Checked on:** macOS 14 with zsh. The listing is checked. Attaching a file
system with `sudo` is unverified and listed in
[manual checks](../manual-checks.md).

## Syntax

```sh
mount
mount -t type
mount -t type -o options special node
```

With no arguments, `mount` prints one line per attached file system. The second
form filters the list by type. The third form is the real mount operation: it
takes a device and a directory, and it needs `sudo`.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-t type` | Limit to, or use, this file system type: `apfs`, `hfs`, `msdos`, `nfs`, `smbfs`. |
| `-o options` | Options passed to the file system, for example `ro` for read-only. |
| `-a` | With `-t`, mount every file system of that type that is not yet mounted. |
| `-u` | Update the flags of a mounted file system. |
| `-r` | Mount read-only. |
| `-v` | Print each mount as it happens. |
| `-f` | Force the operation. Dangerous with a live file system. |

## Examples

### 1. What is mounted right now

```sh
mount
```

Each line has the device, the word `on`, the mount point, and the options in
parentheses. A typical line looks like
`/dev/disk3s1s1 on / (apfs, sealed, local, read-only, journaled)`. The `local`
keyword tells you it is not a network share.

### 2. Only the volumes under Volumes

```sh
mount | grep ' /Volumes/'
```

External disks, disk images and network shares all mount under `/Volumes`, so
this is the short list of what you plugged in. `grep` is not required: on macOS
`ls /Volumes` shows the same names, and [df](df.md) `-h` shows them with their
free space.

### 3. Filter by file system type

```sh
mount -t apfs
mount -t smbfs
```

The first lists the internal volumes, the second the SMB shares. The `-t` value
must be the type the kernel knows. `mount -t` with an unknown type prints the
supported list, which is one way to check a name.

### 4. Mount a device at a directory

```sh
sudo mkdir -p /Volumes/Stick
sudo mount -t msdos /dev/disk4s1 /Volumes/Stick
```

This is the manual form for a disk that macOS did not mount by itself. The
directory must exist and must be empty, because anything inside it is hidden
while the file system is mounted there. Unverified: needs `sudo` and a real
disk.

### 5. Mount read-only

```sh
sudo mount -t msdos -o ro /dev/disk4s1 /Volumes/Stick
```

Read-only is the safe choice for a disk you do not trust or do not want to
change, such as a card from a camera. Writing is refused with a clear error
instead of failing halfway. Unverified: needs `sudo` and a real disk.

### 6. The ordinary way on macOS

```sh
diskutil mount disk4s1
diskutil unmount /Volumes/Stick
```

For a normal disk this is what you should use. `diskutil` picks the mount point,
handles the type and does not need `sudo` for a volume you own. `mount` is the
lower level tool, and its listing is the part you will use most.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| List mounts | `mount` | `mount` or `findmnt` |
| List one type | `mount -t apfs` | `mount -t ext4` |
| Mount a device | `sudo mount -t msdos /dev/disk4s1 /Volumes/Stick` | `sudo mount -t vfat /dev/sdb1 /mnt` |
| Mount an image | attach with `hdiutil` | `mount -o loop file.img /mnt` |
| Read-only | `-o ro` | `-o ro` |
| Device names | `/dev/disk4s1` | `/dev/sdb1` |
| Where things mount | `/Volumes` is the convention | `/mnt` and `/media` are the conventions |
| Persistent mounts | none; use Disk Arbitration or `launchd` | `/etc/fstab` |

macOS reads `/etc/fstab` only for a few cases, and the usual way to mount a disk
at boot is to leave it attached so Disk Arbitration handles it. Do not copy a
Linux `fstab` line to a Mac and expect it to work.

### zsh versus bash

`mount` is an external program and both shells pass the same arguments. The
shell matters for two things:

- The device name comes from another command in practice. In zsh an empty
  command substitution is an empty argument, and `mount` then prints usage. Test
  the variable before you run the command.
- `!` is history expansion in both interactive shells, so a device path with
  `!` in it must be quoted or the history expander runs first. Device names do
  not contain `!`, but paths from other commands can.

## Common mistakes and safety

- **Mounting over a directory that has files.** The contents are hidden, not
  deleted, until the file system is unmounted. Use an empty directory, or a
  mount point that exists for this purpose.
- **Forgetting `sudo`.** `mount` as a user prints `mount: Permission denied` on
  macOS. That is expected; the listing form needs no rights.
- **Using `mount` where `diskutil` belongs.** Manual mounts need the right type
  and options, and the wrong ones can produce a volume that looks empty. For an
  ordinary disk, let `diskutil mount` do it.
- **An unflushed write at unmount time.** Mounting is safe; detaching is where
  data is lost. Read [umount](umount.md) before you remove a disk.
- **Unplugging without unmounting.** The system keeps cached writes for a short
  time. A pull during that window loses them, and the volume can need a repair.
- **`-f` on a mounted file system.** Force changes flags and, with a broken file
  system, can leave it in a state that needs `diskutil repairVolume`. It is not
  a shortcut for a busy volume.
- **A network share that hangs.** `mount` asks the server for statistics, so a
  share whose server has gone away can make the plain listing wait. Use
  `mount | grep -v smbfs` or [df](df.md) `-l` when the list hangs.
- **Confusing the mount point with the disk.** `/Volumes/Backup` can be a folder
  on the startup disk when nothing is mounted there. Check `mount` or `df`
  before you write a backup into it.

## Related commands

- [umount](umount.md) for detaching what `mount` attached.
- [diskutil](diskutil.md) for the macOS way to mount, eject and inspect.
- [hdiutil](hdiutil.md) to attach a disk image.
- [df](df.md) for free space on the mounted file system.
- [lsof](../06-networking/lsof.md) to find the process that keeps a volume busy.
