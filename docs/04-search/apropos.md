# apropos

Search the one line descriptions of the manual pages.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

`apropos` answers the question "which command does this job" when you do not know
the name. It reads a database of manual page names and their short descriptions,
built when the manual pages were installed, so it can only find pages that exist
on your machine.

## Syntax

```sh
apropos keyword ...
man -k keyword ...
```

`man -k` is the same search through the `man` command, and it is the form
documented in `man man`. Both print lines shaped like
`tar(1) - manipulate tape archives`.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `keyword` | Match the keyword against the short description. A keyword is a regular expression, not a shell glob. |
| `-a` | Require all keywords to match. Unverified on macOS 14. |
| `-s section` | Limit the search to one manual section. Unverified on macOS 14. |

The Apple build supports fewer options than the GNU one. Run `man apropos` on
your release before you use a flag in a script.

## Examples

### 1. Search by what the command does

```sh
apropos compress
```

Prints every page whose short description mentions compressing, including
`gzip`, `bzip2` and `tar`. The search is over descriptions, not page bodies, so a
word that appears only in the text of a page is not found.

### 2. Search for a phrase

```sh
apropos copy
```

One word is usually enough. Searching for `copy` returns `cp`, `rsync`, `ditto`
and others. If you pass two words, most versions match pages that contain either,
which is why the result list can be long.

### 3. Narrow the result with grep

```sh
apropos copy | grep -i file
```

Because the output is plain text, the usual pipe works. This keeps only the
descriptions that mention a file, which is a fast way to cut a long list down to
the page you meant.

### 4. Use the man command's form

```sh
man -k zip
```

`man -k` prints the same database in the same shape. It is worth remembering
because `man` is always installed, while `apropos` is a separate program that
some minimal systems leave out.

### 5. Anchor the pattern

```sh
man -k '^tar'
```

The keyword is a regular expression, so `^tar` matches descriptions that begin
with "tar". Without the anchor, `tar` also matches `star` and anything else with
those letters in the description.

### 6. Check that the database exists

```sh
apropos . | head
```

A dot matches any description, so this prints the first entries in the database.
If it prints nothing, the whatis database is missing or empty on this machine,
and every other search here will also return nothing. That is a common state on a
fresh install before the developer tools are installed.

## Variations

### macOS (BSD) versus GNU/Linux

Both versions search the same kind of database. The options differ:

- GNU apropos adds `-e` for exact matching, `-r` for a regular expression,
  `-w` for whole words, `-l` for long output and `--and`, `--or` and `--not` for
  combining terms. The Apple build does not have these, and its option set is
  smaller. Unverified exactly which of them work on macOS 14.
- The database itself is built by `makewhatis` on FreeBSD style systems and by
  `mandb` on many Linux distributions. On macOS it is maintained as part of the
  installed manual pages, and a package that adds pages without rebuilding the
  database will not appear in `apropos` until it is rebuilt.

### zsh versus bash

- Quote a multi word keyword. In both shells, `apropos copy files` passes two
  keywords, while `apropos "copy files"` passes one pattern with a space, which
  may match nothing.
- In an interactive zsh, a keyword containing `!` starts history expansion.
  Single quotes prevent that.
- The output is plain text, so `| less` and `| grep` behave the same in both
  shells.

## Common mistakes and safety

- No results usually means a missing or stale database, or a machine without the
  developer tools, not a wrong keyword. Check with `apropos . | head` before
  changing the search.
- `apropos` searches descriptions only. If you need to search the text of the
  manual pages, use `man -k` for the index or `grep` over the files under
  `/usr/share/man`.
- The keyword is a regular expression. Characters such as `.`, `*` and `[` mean
  something, so escape them or use a narrower word.
- `apropos` reads the database and prints text, so it cannot change anything.

## Related commands

- [man](man.md) for reading a page, and for `man -k` and `man -f`
- [which](which.md) to find the program once you know its name
- [whereis](whereis.md) to find the files that belong to a command
- [grep](grep.md) to narrow a long result list
- `less` to page through the output
