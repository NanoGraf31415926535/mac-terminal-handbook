# touch

Create empty files and change file timestamps.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
touch [options] file ...
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-a` | Change only the access time. |
| `-m` | Change only the modification time. |
| `-c` | Do not create the file if it does not exist. |
| `-t stamp` | Use a timestamp in the form `[[CC]YY]MMDDhhmm[.SS]`. |
| `-d stamp` | Use an ISO style timestamp, such as `2024-01-01T09:00:00`. |
| `-A adjust` | Move both timestamps by `[-][[hh]mm]SS` and never create a file. |
| `-r file` | Copy the timestamps from another file. |
| `-h` | If the argument is a symbolic link, change the link, not its target. |

## Examples

### 1. Create an empty file

```sh
touch notes.txt
```

If the file does not exist, `touch` creates it empty. If it does exist, the
contents are untouched and both timestamps move to now.

### 2. Create several files at once

```sh
touch index.html style.css app.js
```

This is a quick way to start a small project, and it is also how build systems
mark that a step has run. A common pattern in scripts is `touch .build-stamp`.

### 3. Update only the modification time

```sh
touch -m notes.txt
```

`make` and similar tools compare modification times, so this makes a target look
newer without changing what is in it. `-a` does the same for the access time,
which most tools ignore.

### 4. Set a specific timestamp

```sh
touch -t 202401010900 meeting-notes.txt
```

The format is year, month, day, hour and minute, so this sets 1 January 2024 at
09:00 in local time. Add seconds with `.SS`:

```sh
touch -t 202401010900.30 meeting-notes.txt
```

The two digit year form has a cutoff: values 69 to 99 mean 1969 to 1999, and 00 to
68 mean 2000 to 2068. Write four digits when it matters.

### 5. Use an ISO style timestamp

```sh
touch -d 2024-01-01T09:00:00 meeting-notes.txt
```

macOS expects a strict form here: year, month, day, the letter T or a space,
then hours, minutes and seconds, with an optional fraction and a trailing `Z`
for UTC. It is not the free form date parsing that GNU `touch -d` offers, so
phrases such as "yesterday" fail on macOS.

### 6. Copy timestamps from a reference file

```sh
touch -r template.md new-page.md
```

The access and modification times of `template.md` are applied to `new-page.md`.
This is handy when you want generated files to sort next to their source.

### 7. Refuse to create a missing file

```sh
touch -c maybe-missing.txt
```

With `-c`, a missing file is left missing and the command still succeeds. That
makes it a safe way to nudge a timestamp in a cleanup step without accidentally
creating files.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Create or update | `touch file` | `touch file` |
| Set an explicit time | `touch -t 202401010900 file` | `touch -t 202401010900 file` |
| Use a date string | `touch -d 2024-01-01T09:00:00 file`, strict form | `touch -d '2024-01-01 09:00' file`, free form |
| Adjust an existing time | `touch -A -0100 file` | not available |
| Copy times from a file | `touch -r ref file` | `touch -r ref file` |
| Change a link, not its target | `touch -h link` | `touch -h link`, `--no-dereference` |

The practical difference is what `-d` accepts. macOS takes a strict timestamp and
nothing else, while GNU parses phrases such as `yesterday` and `next Friday`.
GNU also has no `-A`; on macOS it is the quick way to correct a timestamp by an
offset without computing the new value.

### zsh versus bash

`touch` is the same program. The shell only matters for how the file list is
built, and an unmatched glob behaves as usual: zsh stops with `no matches found`
while bash passes the literal pattern, which `touch` then creates as a file named
after the pattern. That second case is a reason to check `ls` after a glob with
`touch`.

## Common mistakes and safety

- **A typo creates a file.** `touch notse.txt` succeeds and leaves an empty file.
  Nothing warns you. Use `-c` when you meant to update an existing file.
- **It does not empty a file.** `touch` never truncates. To make a file empty, use
  `: > file` or `truncate -s 0 file`.
- **Timestamps are not content.** Build tools that depend on timestamps can be
  fooled, and that is occasionally useful and usually confusing. If a build
  behaves strangely, check the times with `ls -lT` or `stat`.
- **`-t` is local time.** The value is interpreted in the current time zone, so the
  same command on two machines can mean different instants. Use ISO 8601 text in
  the file itself when the meaning must survive a move.
- **`-A` never creates a file.** It implies `-c`, so a typo in the name passes
  silently.
- **Directories.** `touch somedir` updates the directory's timestamps and does not
  create anything. That is rarely useful and can confuse a later `find -newer`.
- **Permissions.** You need write permission on the file, or on its directory when
  creating it. Otherwise you get `Permission denied`, which `sudo` would fix at
  the cost of leaving a root owned file.

## Related commands

- [mkdir](mkdir.md) for directories instead of files.
- [stat](../01-navigation/stat.md) to read the timestamps back.
- [ls](../01-navigation/ls.md) with `-lT` for a full timestamp listing.
- [cp](cp.md) with `-p` to preserve the times you set.
- [find](../04-search/find.md) with `-newer` to compare times.
