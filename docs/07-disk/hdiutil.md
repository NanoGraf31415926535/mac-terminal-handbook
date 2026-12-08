# hdiutil

Create, attach, convert and detach disk images.

**Checked on:** macOS 14 with zsh. Creating and detaching an image in a
temporary directory is the part that could be checked; attaching a real
installer image or encrypting one is unverified and listed in
[manual checks](../manual-checks.md).

## Syntax

```sh
hdiutil create -size 100m -fs APFS -volname Name image.dmg
hdiutil attach image.dmg
hdiutil detach /Volumes/Name
hdiutil convert image.dmg -format UDZO -o smaller.dmg
```

A disk image is a file that behaves like a disk. When it is attached, macOS
mounts the file system inside it at `/Volumes/Name` and everything that works
on a real volume works there. Most installers on macOS are disk images.

## Common verbs and options

| Verb or option | What it does |
| --- | --- |
| `create` | Make a new image file, empty or from a folder. |
| `attach` | Attach the image and mount what is inside it. |
| `detach` | Unmount and detach it. Takes the mount point or the device. |
| `info` | The images attached right now, and their device names. |
| `imageinfo` | The format, size and partitions of an image, without attaching. |
| `verify` | Check the checksums of a compressed image. |
| `convert` | Rewrite an image in another format, for example compressed. |
| `compact` | Give back unused space in a sparse image. |
| `-size` | Size of a new image, such as `100m` or `8g`. |
| `-fs` | File system for a new image: `APFS`, `HFS+`, `ExFAT`, `MS-DOS`. |
| `-volname` | The name that appears under `/Volumes`. |
| `-srcfolder` | Build the image from the contents of a folder. |
| `-nobrowse` | Attach without opening a Finder window. |
| `-readonly` | Attach read-only, which is the right choice for an installer. |
| `-mountpoint` | Mount at a fixed path instead of `/Volumes/Name`. |
| `-format UDZO` | Compressed read-only output for `convert`. |
| `-force` | Detach even when the volume is busy. Dangerous. |

## Examples

### 1. Make an empty test image

```sh
cd "$(mktemp -d)"
hdiutil create -size 40m -fs APFS -volname Scratch test.dmg
hdiutil info | grep test.dmg
```

The image is a file in the current directory, so this example must run in a
temporary directory and nowhere else. `create` does not mount anything; it only
writes the file. `hdiutil info` then shows the path, not a mount point.

### 2. Attach it without a Finder window

```sh
hdiutil attach -nobrowse test.dmg
```

The output gives the device, such as `/dev/disk4`, and the mount point, such
as `/Volumes/Scratch`. The volume is now mounted and writable, which is the
point of a read/write image. `-nobrowse` keeps Finder from opening a window and
is useful in a script.

### 3. Write a file, then detach

```sh
printf 'hello\n' > /Volumes/Scratch/note.txt
sync
hdiutil detach /Volumes/Scratch
```

`sync` asks the system to flush pending writes before the detach. The detach
refuses when a file on the volume is still open, and the error says so. Do not
answer that refusal with `-force` unless you are willing to lose the write that
is in progress.

### 4. Build a compressed image from a folder

```sh
hdiutil create -srcfolder ./Project -format UDZO -volname Project project.dmg
```

This is the way to hand someone a folder as one file that arrives with its
permissions and names intact. `UDZO` is compressed and read-only, which is right
for an archive and wrong for something the other person must edit.
`-srcfolder` reads the folder, so run it on a copy if the folder is changing.

### 5. Inspect an installer before you open it

```sh
hdiutil imageinfo Installer.dmg
hdiutil verify Installer.dmg
```

`imageinfo` prints the format, the partition layout and the size without
mounting anything. `verify` reads the checksums and reports whether the file is
complete. A truncated download fails here, and that failure is clearer than the
`no mountable file systems` error you get from `attach`.

### 6. Attach an installer read-only

```sh
hdiutil attach -readonly -nobrowse Installer.dmg
```

Read-only is the safe way to look inside an installer: the files cannot be
changed, and a package you copy out is a copy. The volume appears under
`/Volumes`, and `hdiutil detach /Volumes/Name` removes it. Unverified: needs a
real installer image.

### 7. Compress an existing image

```sh
hdiutil convert large.dmg -format UDZO -o large-compressed.dmg
```

`-o` names the output, and `hdiutil` refuses to overwrite a file that exists, so
remove an old output first. `convert` reads the whole input, which takes time on
a multi gigabyte image. The result is smaller and read-only.

## Variations

### macOS (BSD) versus GNU/Linux

`hdiutil` is macOS only. It understands Apple's UDIF format, which Linux does
not mount out of the box:

| Task | macOS | Linux |
| --- | --- | --- |
| Make an image | `hdiutil create` | `mkfs` on a file, then `dd` |
| Attach an image | `hdiutil attach` | `mount -o loop file /mnt` |
| Detach | `hdiutil detach` | `umount /mnt` |
| Compress | `hdiutil convert -format UDZO` | `gzip` the file |
| ISO images | mounted by `hdiutil attach` | `mount -o loop` |

A `.dmg` made with `hdiutil` on macOS will not mount on Linux without extra
tools, which is why a cross platform archive is usually a `.zip` or a `.tar.gz`.

### zsh versus bash

`hdiutil` is an external program, so the arguments are the same in both shells.
The differences are in the paths:

- `hdiutil attach ~/Downloads/*.dmg` expands in the shell. If two images match,
  `hdiutil` receives two paths and attaches only the first, or reports usage.
  Name the image, or check the count first.
- The mount point `/Volumes/My Disk` must be quoted in both shells.
- `$?` after `hdiutil attach` is the exit status, and it is the reliable test in
  a script. Parse the printed mount point, or pass `-plist` and read the
  property list properly.

## Common mistakes and safety

- **Detaching a volume that is still being written to.** This is the main data
  loss in this category. A backup, an installer or a running program can hold
  files open on the image. `hdiutil detach` refuses with a busy error; stop the
  program and try again. `-force` detaches anyway and can leave the volume
  damaged.
- **Ejecting the disk that holds the image file.** If the `.dmg` lives on an
  external disk, ejecting that disk detaches the image too. Copy large images to
  the startup disk first.
- **`-force` as a habit.** It is the same class of action as unplugging a USB
  stick without ejecting it, and it exists for a stuck network image, not for a
  volume you are writing to.
- **Mounting an untrusted image.** Attaching an image runs no code by itself,
  but the volume often contains a package or an application. Mount it read-only,
  look at what is inside, and run `xattr -l` before you open anything from it.
  The [xattr](../02-files/xattr.md) page covers the quarantine flag.
- **`create` on an existing path.** `hdiutil create` fails rather than
  overwriting, which is a safety feature. Remove the old image yourself if you
  mean to replace it.
- **A full disk while the image grows.** A sparse or read/write image grows as
  you write to it. The free space it needs is on the volume that holds the
  image, not the size it shows when mounted. Check [df](df.md) before you copy
  into one.
- **`-srcfolder` while the folder changes.** The image then holds a mix of old
  and new files with no warning. Quit the application that writes to the folder
  first.
- **Erasing the mounted volume.** `diskutil eraseVolume` on the mount point of
  an attached image works and empties the image. That is a useful way to test
  the command, and a bad surprise in the middle of an installer. See
  [diskutil](diskutil.md).

## Related commands

- [diskutil](diskutil.md) for the volume inside the image, and for erasing it.
- [mount](mount.md) and [umount](umount.md) for what is attached.
- [df](df.md) to see how much room is left where the image file lives.
- [xattr](../02-files/xattr.md) for the quarantine flag on a downloaded image.
- [ditto](../12-archives/README.md) is the macOS copy tool that keeps metadata
  when you build an archive by hand.
