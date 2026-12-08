# umount

Detach a file system from a directory.

**Checked on:** macOS 14 with zsh. The manual form, and every detach of a real
disk, is unverified and listed in [manual checks](../manual-checks.md), because
it needs a mounted volume and can lose data.

## Syntax

```sh
umount -v /Volumes/Name
umount -f /Volumes/Name
```

`umount` takes the mount point or the device. It refuses when the volume is in
use, and that refusal is the feature. `diskutil unmount` does the same job on
macOS with a clearer message.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-v` | Print what was detached. |
| `-f` | Force the detach, without waiting for open files. Dangerous. |

Two flags is the whole set the macOS manual lists. GNU `umount` has many more,
including `-l` for a lazy detach and `-R` for recursive unmounts, and those are
not available here.

## Examples

### 1. Detach a volume

```sh
umount /Volumes/Backup
```

The command is silent on success. If a file on the volume is open you get
`umount: /Volumes/Backup: Resource busy`, and nothing is detached. Close the
program, then run it again.

### 2. See whether it worked

```sh
umount -v /Volumes/Backup
df -h /Volumes/Backup
```

`-v` prints the mount point it detached. The second line is the check that
matters: after a successful detach, `df` fails because the path no longer exists
as a mounted file system. If a volume is still listed, it is still mounted.

### 3. Find what keeps a volume busy

```sh
lsof +D /Volumes/Backup
```

`+D` lists every open file under that directory, with the process that holds it.
Run it before you force anything. A Terminal window sitting in the directory
counts as busy too, and so does Finder after you opened a file from it.

### 4. Use the macOS form

```sh
diskutil unmount /Volumes/Backup
diskutil eject /Volumes/Backup
```

The first unmounts and leaves the disk attached. The second unmounts and ejects,
which is what you want before you unplug a USB disk. Both print a clear
`Resource busy` message instead of the bare `umount` error.

### 5. Detach an attached disk image

```sh
hdiutil detach /Volumes/Scratch
```

A disk image is a file system too, so the same rule applies. This is the normal
way to release a `.dmg` after you installed from it, and it refuses while the
installer is still running from the image.

### 6. Last resort, and why it is last

```sh
umount -f /Volumes/Backup
```

`-f` detaches even when files are open. Anything in the write cache that has not
reached the disk is lost, and the file system can be left inconsistent. There is
no prompt. Unverified: it needs a volume that is genuinely stuck, and a person
should watch the result.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Detach | `umount /Volumes/Backup` | `umount /mnt/backup` |
| Verbose | `umount -v` | `umount -v` |
| Force | `umount -f` | `umount -f` |
| Detach when busy, later | not available | `umount -l` |
| Detach a tree | not available | `umount -R` |
| Find the busy process | `lsof +D path` | `lsof +D path` or `fuser -m` |

macOS has no lazy detach. If a volume will not unmount, the fix is to find the
process, not to force it harder.

### zsh versus bash

`umount` is an external program, so the command line is the same. Two shell
points:

- Volume names often contain spaces, as in `/Volumes/My Book`. Unquoted, that is
  two arguments and `umount` reports usage. Quote the path.
- `umount` needs `sudo` for a volume owned by another user, and in both shells
  `sudo` applies to that one command. Do not put `sudo umount` in a loop that
  also removes local files.

## Common mistakes and safety

- **Forcing a busy volume.** This is the mistake that loses data. `umount -f`
  and `diskutil unmount force` skip the flush. Stop the copy or the program that
  holds the files, then detach normally.
- **Unplugging before the detach finishes.** The busy error is a warning, and the
  hardware is still writing. Remove the disk in the interface, or run
  `diskutil eject` and wait for it to return.
- **A Terminal window in the directory.** Your own shell counts as a user of the
  volume. `cd ~` before you unmount.
- **Spotlight and backups.** A Time Machine backup or a Spotlight index can hold
  a volume open. `tmutil status` and `mdutil -s` tell you whether one is
  running. Wait for it to finish.
- **Unmounting the startup disk.** The macOS system volume cannot be unmounted
  while you are booted from it, and no flag changes that. Use Recovery mode for
  work that needs it.
- **Confusing `umount` with `diskutil eject`.** Unmounting leaves the hardware
  attached, so a USB disk can still be spinning and unsafe to pull. Eject before
  you unplug.
- **A network share that will not go away.** A server that has stopped answering
  can make the detach hang. Press Control C and use Finder's eject, which has a
  timeout, or unmount the share with `diskutil unmount` after the network is
  back.
- **One volume, several names.** The same disk can be mounted at more than one
  path. `mount` shows every line, and you must detach the one you mean.

## Related commands

- [mount](mount.md) to see what is attached before you detach it.
- [diskutil](diskutil.md) for the macOS unmount and eject verbs.
- [hdiutil](hdiutil.md) for detaching a disk image.
- [lsof](../06-networking/lsof.md) for the process that keeps a volume busy.
- [df](df.md) to confirm the volume is gone from the list.
