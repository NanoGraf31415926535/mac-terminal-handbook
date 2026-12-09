# tmutil

Read and control Time Machine backups.

**Checked on:** macOS 14 with zsh. Reading status and snapshots is the part that
works without a backup destination. Starting a backup, changing a destination
and deleting anything are unverified and listed in
[manual checks](../manual-checks.md).

## Syntax

```sh
tmutil status
tmutil listbackups
tmutil verb [arguments]
```

`tmutil` talks to the Time Machine service. Most verbs only read. The ones that
change a backup, a destination or an exclusion need `sudo` or an administrator
account, and the ones that delete are not reversible.

## Common flags and options

| Verb | What it does |
| --- | --- |
| `status` | Whether a backup is running, and the progress figures. |
| `destinationinfo` | The backup destinations and their identifiers. |
| `listbackups` | The backups that exist on the current destination. |
| `latestbackup` | The path of the newest backup. |
| `startbackup` | Start a backup now. |
| `stopbackup` | Stop the running backup. |
| `listlocalsnapshots /` | The local APFS snapshots for a volume. |
| `localsnapshot` | Take a local snapshot without a backup destination. |
| `addexclusion path` | Keep a path out of future backups. |
| `isexcluded path` | Whether a path is excluded, and why. |
| `enable` | Turn automatic backups on. Needs `sudo`. |
| `disable` | Turn automatic backups off. Needs `sudo`. |
| `setdestination` | Choose the backup disk. Needs `sudo`. |

## Examples

### 1. Is a backup running

```sh
tmutil status
```

The output is a short property list. `Running = 1` means a backup is in
progress, with `Percent` and `TimeRemaining` when the service has figures for
them. This is the command to run before you shut the lid or unplug the backup
disk.

### 2. Where do the backups go

```sh
tmutil destinationinfo
```

One block per destination, with its name, kind, mount point and identifier. An
empty result means Time Machine has no destination set up, and then most of the
other verbs return nothing useful.

### 3. Which backups exist

```sh
tmutil listbackups
tmutil latestbackup
```

`listbackups` prints one path per backup, oldest first, under the destination's
`Backups.backupdb` or in an APFS snapshot. `latestbackup` prints only the newest.
Both read the destination, so the disk must be mounted when the backup lives on
an external disk.

### 4. Local snapshots and free space

```sh
tmutil listlocalsnapshots /
```

APFS keeps local snapshots on the startup disk between backups. They show up as
`com.apple.TimeMachine.2024-01-31-120000.local` and they hold space that
[df](df.md) reports as used. macOS removes them under disk pressure, so they are
not a problem by themselves; they explain why free space is lower than the sum
of your folders.

### 5. Take a snapshot without a disk

```sh
tmutil localsnapshot
```

This creates a local snapshot of the startup volume and needs no destination and
no `sudo`. It is useful before a risky change, and it does not replace a backup
on another disk, because a failing startup disk takes the snapshot with it.

### 6. Start a backup and watch it

```sh
tmutil startbackup
tmutil status
```

`startbackup` returns while the backup runs in the background. `status` then
shows the progress. `tmutil startbackup --block` waits for the backup to finish,
which is what a script wants. Unverified: needs a configured destination.

### 7. Keep a build folder out of the backup

```sh
tmutil addexclusion "$HOME/Projects/build"
tmutil isexcluded "$HOME/Projects/build"
```

The first line adds the path to the exclusion list, the second confirms it and
names the rule that matched. Excluding a large generated folder makes each
backup smaller and faster. Unverified: the exclusion list is read by the backup
service, so the effect shows up in the next backup.

## Variations

### macOS (BSD) versus GNU/Linux

`tmutil` is macOS only, and so is Time Machine. Linux has no equivalent in the
base system:

| Task | macOS | Linux |
| --- | --- | --- |
| Automatic versioned backup | Time Machine, `tmutil` | `rsnapshot`, `borg`, `restic` |
| Snapshots of a volume | `tmutil localsnapshot` on APFS | LVM or Btrfs snapshots |
| List snapshots | `tmutil listlocalsnapshots /` | `lvs`, `btrfs subvolume list` |

A backup tool on Linux is configured by hand and stores its own format. Time
Machine stores a browsable tree of hard linked folders on HFS+ destinations, or
APFS snapshots on APFS destinations.

### zsh versus bash

`tmutil` is an external program, so the command is the same. Two shell points:

- The verbs that change state need `sudo`, and `sudo` resets the environment, so
  `$HOME` stays your home folder but other variables you set do not survive.
  Pass an absolute path.
- Paths with spaces need quotes in both shells. `tmutil addexclusion ~/My
  Project` adds two paths, and both are wrong.

## Common mistakes and safety

- **Deleting backups as a space saving measure.** `tmutil delete` removes a
  backup from the destination, and there is no undo. Deleting the oldest
  backups shortens the history you may need. Remove local snapshots or move the
  data instead.
- **`tmutil disable` with `sudo`.** This stops automatic backups until someone
  turns them back on, and nothing on screen tells you later. Check
  `tmutil status` before you assume backups run.
- **Reading a destination that is not mounted.** `listbackups` on an unmounted
  external disk reports nothing or an error. Mount the disk first and confirm
  with [df](df.md).
- **Expecting a local snapshot to survive a disk failure.** A local snapshot
  lives on the same disk as the data. It protects against a bad edit, not
  against a dead SSD.
- **Excluding a folder and forgetting.** The folder stays out of every later
  backup until it is removed from the list. `tmutil isexcluded` is the check,
  and it names the rule that matched.
- **A backup that never finishes.** A large first backup over a slow link takes
  hours, and `status` can stay at a low percentage. Do not stop it and start it
  again repeatedly, because each start begins a new comparison pass.
- **`setdestination` to the wrong disk.** The identifier from
  `destinationinfo` is what the verb takes, and a wrong identifier either fails
  or picks another disk. Confirm with `destinationinfo` afterwards. Unverified:
  needs `sudo` and a real disk.
- **Comparing `df` with the backup size.** Time Machine uses hard links and
  APFS snapshots, so the folder sizes on the destination do not add up to the
  free space it uses. This is normal and not a sign of a failed backup.
- **Time Machine and a disk you erase.** Erasing a destination disk with
  [diskutil](diskutil.md) destroys its backups, and Time Machine then starts
  from an empty history. Confirm which disk holds the backups before an erase.

## Related commands

- [df](df.md) and [du](du.md) for the space a backup consumes.
- [diskutil](diskutil.md) for the destination disk and its volumes.
- [mount](mount.md) to check the backup disk is attached.
- [mdutil](../04-search/mdutil.md) for Spotlight, which Time Machine excludes.
- [rsync](../02-files/rsync.md) for a manual copy alongside Time Machine.
