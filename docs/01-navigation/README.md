# 01. Navigation

Moving around the file system, finding out where you are, and reading the path
you are looking at. These are the first commands to learn, because everything
else assumes you can get to the right directory and name a file correctly.

| Page | What it covers |
| --- | --- |
| [cd](cd.md) | Change directory, go home, go back to the previous folder. |
| [pwd](pwd.md) | Print the current directory, logically and physically. |
| [ls](ls.md) | List a directory, including hidden files and macOS metadata. |
| [tree](tree.md) | Draw a directory tree, with depth limits and filters. |
| [open](open.md) | Open a file, folder or URL in the right macOS application. |
| [pushd, popd and dirs](pushd-popd-dirs.md) | Keep a stack of directories and move through it. |
| [realpath](realpath.md) | Resolve a path to its physical absolute form. |
| [basename](basename.md) | Take the file name off a path. |
| [dirname](dirname.md) | Take the directory off a path. |
| [file](file.md) | Guess a file's type from its contents. |
| [stat](stat.md) | Read size, times, permissions and owner in a scriptable form. |

Start with `cd`, `pwd` and `ls`, then read the rest as you need them. The
[navigation cheatsheet](../cheatsheets/01-navigation.md) has the same commands on
one page.

Where a command needs something extra, the page says so: `open` is macOS only,
`tree` is not installed on a fresh Mac, and `realpath` is not on every release.
Behaviour that could not be checked on macOS is marked unverified on the page and
listed in [manual checks](../manual-checks.md).

The full list of finished pages is in the [handbook index](../../README.md). The
next category is [files](../02-files/README.md).
