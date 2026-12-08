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

The rest of the scenarios page will be written when the categories it depends
on exist. Until then this list is the honest state of it: every recipe above can
be done with the pages that are finished, and none of them is written as a
scenario yet.
