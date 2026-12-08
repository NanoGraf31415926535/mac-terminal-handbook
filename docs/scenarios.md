# Scenarios

Recipes for common jobs, written as a sequence of commands with an explanation
of each step, are planned for a later stage. The planned list includes freeing up
disk space, finding which process is using port 3000, bulk renaming files,
finding large files, and cleaning up a project directory.

## What exists today

Some of the commands those recipes need live in categories that are not written
yet. The pieces that are written can already do part of the work:

- Finding large files under a directory: [find](04-search/find.md) with `-size`,
  then [sort](03-text/sort.md) and [head](03-text/head.md) to order and trim the
  list.
- Bulk renaming, the safe version: list the matches with
  [find](04-search/find.md), pass them on with [xargs](04-search/xargs.md) and
  move each one with [mv](02-files/mv.md). Read the safety section of the
  [xargs](04-search/xargs.md) page before running it on real files.
- Checking what a directory is using: [du](07-disk/du.md) `-sh` for one
  folder, `-d 1` for its children, and [df](07-disk/df.md) `-h` for the free
  space on the volume.
- Finding the process on a port: [lsof](06-networking/lsof.md) `-i :3000` and
  [ps](05-system/ps.md), with [grep](04-search/grep.md) to filter the output.

Freeing disk space can now be done by hand from the disk pages:
[df](07-disk/df.md) `-h` for the volume, [du](07-disk/du.md) `-d 1` to find the
large folders, and [tmutil](07-disk/tmutil.md) `listlocalsnapshots` for the space
that snapshots hold. Do not start with a delete: read the space first, then the
folder, then the file.

Two more jobs are covered by the pages that now exist:

- Moving text between Terminal and another application: copy with
  [pbcopy](09-macos-tools/pbcopy.md), edit, and read it back with
  [pbpaste](09-macos-tools/pbpaste.md). This needs a desktop session.
- Finding out why a Mac will not sleep: [pmset](09-macos-tools/pmset.md) `-g
  assertions` lists what is holding it awake, and
  [caffeinate](09-macos-tools/caffeinate.md) explains the temporary case.

## Archives and downloads

Three more jobs can be done with the [archives](12-archives/README.md) pages:

- Check a download before you open it: [shasum](12-archives/shasum.md) with
  `-a 256` gives a digest, and you compare it with the value the vendor
  published. A match is not proof that the file is safe, only that it is the file
  the value belongs to, so read the Gatekeeper section of
  [Gatekeeper and quarantine](11-security/gatekeeper-and-quarantine.md) as well.
- Send a folder to someone: [tar](12-archives/tar.md) `-czf` or
  [zip](12-archives/zip.md) `-r` makes one file, and listing it with `tar -tf` or
  `unzip -l` before you send it shows what is inside. Check the listing for a
  private file before the message goes out.
- Unpack an archive without damage: list it, make a new empty directory, and
  extract into that directory with `tar -xzf archive.tar.gz -C fresh` or
  `unzip -q archive.zip -d fresh`. Never extract over the folder you already
  have, because files with the same name are replaced and nothing asks.

One more job belongs to [security](11-security/README.md): logging in to a
server without a password. [ssh keys](11-security/ssh-keys.md) covers the key,
its file modes and the agent, and [ssh](06-networking/ssh.md) covers the
connection. The private key never leaves your Mac.

The rest of the scenarios page will be written when the categories it depends
on exist. Until then this list is the honest state of it: every recipe above can
be done with the pages that are finished, and none of them is written as a
scenario yet.
