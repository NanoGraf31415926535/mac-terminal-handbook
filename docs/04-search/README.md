# 04. Search

Finding things is most of what a terminal is for: text inside a file, a file
somewhere on disk, the program behind a command name, and the manual page that
explains a flag. This category covers the classic Unix tools and the Spotlight
commands that exist only on macOS.

| Page | What it covers |
| --- | --- |
| [grep](grep.md) | Lines that match a pattern, in one file or a whole tree |
| [find](find.md) | Files selected by name, type, size, age or permission |
| [xargs](xargs.md) | Turning a list of paths into arguments for another command |
| [mdfind](mdfind.md) | Spotlight queries: fast, indexed, and macOS only |
| [mdls](mdls.md) | The metadata attributes that Spotlight stores for a file |
| [mdutil](mdutil.md) | Whether a volume is indexed, and rebuilding the index |
| [which](which.md) | The first program with that name in your `PATH` |
| [type](type.md) | How the shell resolves a name, aliases and builtins included |
| [whereis](whereis.md) | A fixed directory search, and why it finds less than you expect |
| [apropos](apropos.md) | Searching the one line descriptions of the manual pages |
| [man](man.md) | Reading the reference for the version you actually have |

## Two ways to search

`find` and `grep` walk the file system each time, so they always see the current
state and they work on any Mac. They are slower on a large home directory.

`mdfind` and `mdls` read the Spotlight index, so they are fast and can search
inside PDFs and photos, but they only see what has been indexed. If a result is
missing, check [mdutil](mdutil.md) and the Spotlight privacy list in System
Settings before you conclude the file is gone.

## Where to go next

- [Search cheatsheet](../cheatsheets/04-search.md) for the one screen version.
- [Manual checks](../manual-checks.md) for the Spotlight and manual page checks
  that need a person on a real Mac.
- Previous category: [Text](../03-text/README.md).
- Next category: [System](../05-system/README.md).
- Back to the [handbook index](../../README.md).
