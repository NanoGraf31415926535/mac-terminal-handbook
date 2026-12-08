# ls

List the contents of a directory.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
ls [options] [path ...]
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-l` | Long format: permissions, links, owner, group, size, date and name. |
| `-a` | Include names that start with a dot, including `.` and `..`. |
| `-A` | Include dot files but leave out `.` and `..`. |
| `-h` | Print sizes in human units, such as `4.0K`, with `-l`. |
| `-R` | Recurse into subdirectories. |
| `-t` | Sort by modification time, newest first. |
| `-S` | Sort by size, largest first. |
| `-r` | Reverse the sort order. |
| `-d` | List a directory itself instead of its contents. |
| `-F` | Add a type marker: `/` for a directory, `*` for an executable, `@` for a symlink. |
| `-1` | One entry per line. |
| `-i` | Show the inode number. |
| `-G` | Colour the output by file type (macOS only; the GNU flag is `--color`). |
| `-@` | Show extended attributes after the long format (macOS only). |
| `-O` | Show file flags such as `uchg` or `hidden` (macOS only). |

## Examples

### 1. List the current directory

```sh
ls
```

Names are sorted and printed in columns when the output goes to a terminal. When
the output goes into a pipe, `ls` prints one name per line, which is why the
layout changes in scripts.

### 2. List everything, including dot files

```sh
ls -la
```

The `-l` part gives one line per entry with permissions, owner, group, size and
date. `-a` adds `.hidden` files such as `.zshrc`. The first two entries, `.` and
`..`, are the current and parent directories.

### 3. Read sizes in human units

```sh
ls -lh ~/Downloads
```

Sizes appear as `12K`, `3.4M` and so on. Without `-h` you get bytes, which is
useful for scripts and hard to read for people.

### 4. Find the most recently changed files

```sh
ls -lt | head -n 5
```

`-t` puts the newest first. The pipe sends the list to `head`, which keeps the
first five lines. This is a quick way to see what changed most recently in a
directory.

### 5. List only directories

```sh
ls -d */
```

The `*/` pattern matches directories, and `-d` stops `ls` from listing what is
inside them. The trailing slash also makes the output easy to read.

### 6. Look at macOS metadata

```sh
ls -l@ notes.txt
ls -lO notes.txt
```

`-@` prints the extended attribute names and sizes, for example
`com.apple.quarantine`. `-O` prints file flags. Both flags are specific to the
macOS version of `ls` and are unverified on very old releases.

## Variations

### macOS (BSD) versus GNU/Linux

- Colour: `ls -G` on macOS, `ls --color=auto` on GNU. BSD `ls` rejects
  `--color`, and GNU `ls` rejects `-G` unless it was built to accept it.
- Extended attributes and file flags: macOS adds `-@` and `-O`. GNU `ls` has no
  equivalent, because it has no such metadata to show.
- Grouping: GNU adds `--group-directories-first`, which macOS does not have.
- `-h` works on both, and so do `-l`, `-a`, `-A`, `-R`, `-t`, `-S`, `-r`, `-d`,
  `-F`, `-1` and `-i`.

### zsh versus bash

The command is the same, but the glob in `ls *` is not. In bash, a pattern that
matches nothing is passed to `ls` as a literal `*`, and `ls` reports that the
file does not exist. In zsh, the shell itself stops with `no matches found`
before `ls` runs. That difference matters when a directory may be empty.

`ls -G` output also depends on the `LSCOLORS` variable, and zsh and bash do not
set it for you. An alias such as `alias ls='ls -G'` behaves the same in both
shells.

## Common mistakes and safety

- Do not parse `ls` output in a script. Names can contain spaces, tabs and
  newlines, and the column layout changes when output is piped. Use a glob, or
  `find` with `-print0`, instead. This is the single most common `ls` mistake.
- `ls` hides dot files, so a backup script that loops over `*` will miss
  `.zshrc` and friends. Use `find . -maxdepth 1` or a dot glob when you really
  need everything.
- `ls -R` on a large tree such as `/` or your home directory can take a long time
  and produce thousands of lines. Use `tree -L 2` or `find -maxdepth` when you
  want a bounded view.
- `ls -l` on a symlink shows the link, not the target. Add `-L` to follow links,
  and remember that `-L` with `-R` can loop forever on a symlink cycle.
- Aliasing `ls` to something with colour in a script changes the output and can
  add escape codes where you expected plain names.

## Related commands

- [tree](tree.md) for a recursive view with indentation.
- [stat](stat.md) for one file's metadata in a format you can script.
- [file](file.md) to find out what kind of data a file holds.
- [find](../04-search/find.md) to select files by name, size or date.
- [cd](cd.md) to move into a directory you saw in the listing.
