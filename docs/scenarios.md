# Scenarios

Recipes for common jobs, written as a sequence of commands with an explanation
of each step, are planned for a later stage. The planned list includes freeing up
disk space, finding which process is using port 3000, bulk renaming files,
finding large files, and cleaning up a project directory.

## What exists today

Most of the commands those recipes need live in categories that are not written
yet. The pieces that are written can already do part of the work:

- Finding large files under a directory: [find](04-search/find.md) with `-size`,
  then [sort](03-text/sort.md) and [head](03-text/head.md) to order and trim the
  list.
- Bulk renaming, the safe version: list the matches with
  [find](04-search/find.md), pass them on with [xargs](04-search/xargs.md) and
  move each one with [mv](02-files/mv.md). Read the safety section of the
  [xargs](04-search/xargs.md) page before running it on real files.
- Checking what a directory is using: `du -sh` is the command, and its page is
  planned in the disk category.
- Finding the process on a port: `lsof -i :3000` and `ps` are planned in the
  networking and system categories, and [grep](04-search/grep.md) is the tool
  that filters their output.

The scenarios page will be written when the categories it depends on exist. Until
then this list is the honest state of it: two of the five recipes can be done
with the pages that are finished, and the rest cannot.
