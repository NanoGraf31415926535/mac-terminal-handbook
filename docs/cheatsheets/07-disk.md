# Disk cheatsheet

Space, volumes and disk images, grouped by what you are trying to do. Each
command links to the page with the full explanation.

## Space

| Task | Command |
| --- | --- |
| Free space per volume | [`df`](../07-disk/df.md) `-h` |
| Free space for one path | `df -h .` |
| Inodes | `df -i` |
| Local file systems only | `df -h -l` |
| One folder's size | [`du`](../07-disk/du.md) `-sh ~/Downloads` |
| Its largest children | `du -h -d 1 ~/Library/Caches` |
| Largest folders, sorted | `du -k -d 1 . \| sort -n \| tail -n 5` |
| Largest files | `du -ak . \| sort -n \| tail -n 20` |

## Disks and volumes

| Task | Command |
| --- | --- |
| List disks | [`diskutil`](../07-disk/diskutil.md) `list` |
| One volume in detail | `diskutil info /` |
| Accepted format names | `diskutil listFilesystems` |
| Unmount a volume | `diskutil unmount /Volumes/Backup` |
| Eject a disk | `diskutil eject /Volumes/Backup` |
| Check a volume | `diskutil verifyVolume /Volumes/Backup` |
| APFS containers | `diskutil apfs list` |
| What is mounted | [`mount`](../07-disk/mount.md) |
| Only Volumes | `mount \| grep ' /Volumes/'` |
| Detach a volume | [`umount`](../07-disk/umount.md) `/Volumes/Backup` |
| What keeps it busy | `lsof +D /Volumes/Backup` |

## Disk images

| Task | Command |
| --- | --- |
| Make a test image | [`hdiutil`](../07-disk/hdiutil.md) `create -size 40m -fs APFS -volname Scratch test.dmg` |
| Attach it | `hdiutil attach -nobrowse test.dmg` |
| Attach read-only | `hdiutil attach -readonly Installer.dmg` |
| Detach it | `hdiutil detach /Volumes/Scratch` |
| Image from a folder | `hdiutil create -srcfolder ./Project -format UDZO project.dmg` |
| Inspect without mounting | `hdiutil imageinfo Installer.dmg` |
| Check the checksums | `hdiutil verify Installer.dmg` |
| Attached images | `hdiutil info` |

## Time Machine

| Task | Command |
| --- | --- |
| Is it running | [`tmutil`](../07-disk/tmutil.md) `status` |
| Backup destinations | `tmutil destinationinfo` |
| List backups | `tmutil listbackups` |
| Newest backup | `tmutil latestbackup` |
| Local snapshots | `tmutil listlocalsnapshots /` |
| Take a snapshot | `tmutil localsnapshot` |
| Start a backup | `tmutil startbackup` |
| Keep a folder out | `tmutil addexclusion ~/Projects/build` |

## Remember

- `diskutil eraseDisk`, `diskutil eraseVolume` and `diskutil partitionDisk`
  destroy data with no prompt. Read the identifier twice.
- `umount -f` and `hdiutil detach -force` skip the flush. They can lose data.
- Detaching while a copy is running is the common way to damage a backup.
- APFS volumes in one container share free space, so `df` can print the same
  `Avail` figure for several volumes.
- `du` prints 512-byte blocks by default on macOS. Add `-k` when a figure must
  match a Linux report.
- Terminal needs Full Disk Access before `du` can read Mail, Messages and the
  other protected folders.
- Unplug a disk only after `diskutil eject` returns.
- Practise erase and detach on a disk image in a temporary directory, never on
  a real volume.

Full details, including the BSD and GNU differences, are on the
[disk category index](../07-disk/README.md).
