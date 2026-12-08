# man

Read the manual page for a command, a system call or a file format.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

The manual pages are the reference that ships with the system, and they describe
the version of the tool that is actually installed. When a web tutorial and the
manual page disagree, the manual page for your release is the one to trust. A
page opens in a pager, usually `less`: press `q` to quit, the space bar to go on,
`b` to go back, and `/` to search inside the page.

## Syntax

```sh
man [options] [section] name
```

Sections are the numbered parts of the manual:

| Section | What it holds |
| --- | --- |
| 1 | User commands |
| 2 | System calls |
| 3 | Library functions |
| 4 | Device drivers and special files |
| 5 | File formats and configuration files |
| 6 | Games |
| 7 | Miscellaneous topics |
| 8 | System administration commands |
| 9 | Kernel interfaces, where the system provides them |

Most of the time you want section 1. When two pages share a name, name the
section to choose: `man 5 passwd` is the file format, `man 1 passwd` is the
command.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-k keyword` | Search the short descriptions. The same as [apropos](apropos.md). |
| `-f name` | Print the short description only. The same as `whatis`. |
| `-a` | Show every page with that name, one after another. |
| `-w` | Print the path of the page instead of opening it. |
| `-P pager` | Use this pager for this run. |
| `-M path` | Search this manual path instead of the default. Unverified on macOS 14. |

Three environment variables are worth knowing: `MANPAGER` sets the pager,
`PAGER` is the fallback, and `MANPATH` adds or replaces the search path.

## Examples

### 1. Read the page for a command

```sh
man ls
```

Opens the page in `less`. The synopsis near the top shows the order of the
arguments and which options take a value. The description follows, then the
options in alphabetical order, then examples on some pages, then the history and
the authors.

### 2. Read a file format page

```sh
man 5 passwd
```

Section 5 describes the file itself: the fields, their meaning and their order.
Without the `5`, `man passwd` shows the command from section 1 instead. This is
the usual reason a page "does not mention" what you were looking for.

### 3. Find a command by description

```sh
man -k compress
```

The same database as `apropos`, through the same program. If nothing comes back,
the whatis database is missing on this machine.

### 4. Print the description only

```sh
man -f grep
```

Prints one line, such as `grep(1) - file pattern searcher`. It is useful when you
only need to confirm that a page exists and what it covers.

### 5. Find where the page lives

```sh
man -w grep
```

Prints the file path, for example `/usr/share/man/man1/grep.1`. That is handy
when you want to read the page in an editor, or check which of two installs
provided it.

### 6. Read a page without the pager

```sh
MANPAGER=cat man ls | head -40
```

Setting `MANPAGER` to `cat` sends the page straight to standard output, which is
what you want in a script or a pipeline. `head` then keeps the first part. The
same idea with `col -b` turns the backspace based formatting into plain text:
`MANPAGER=cat man ls | col -b > ls.txt`.

### 7. Compare two pages with the same name

```sh
man -a printf
```

Shows every matching page one after another. On macOS, `printf` exists as a
builtin in the shell and as a program in `/usr/bin`, and the two pages are not
identical. The first page is usually the one that matters at the prompt.

## Variations

### macOS (BSD) versus GNU/Linux

- macOS uses a BSD style `man` and the pages that Apple ships. GNU systems
  usually use man-db, which adds options such as `-H` to open a page in a
  browser, `--html` output and a different set of configuration files. Do not
  rely on those on macOS.
- The pages available depend on what is installed. On a new Mac, pages for the
  developer tools arrive with Xcode or the Command Line Tools, so `man cc` or
  `man make` can be missing until then. That is a packaging difference, not a
  fault in `man`.
- The default pager is `less` on both, but the configuration files differ:
  `/etc/man.conf` on macOS and `/etc/manpath.config` on many Linux systems.

### zsh versus bash

- `man` is an external program, so the shell matters only for quoting and for
  the environment. Quote a page name only if it contains spaces, which is rare.
- `MANPAGER` and `PAGER` are inherited by the pager, so a value set in `~/.zshrc`
  or `~/.bash_profile` changes the behaviour in that shell. A value set for one
  command, as in example 6, applies only to that command.
- In an interactive zsh, a page name containing `!` needs single quotes, because
  of history expansion. This is unlikely for a command name.

## Common mistakes and safety

- `man` opens a pager and waits. In a script, that looks like a hang. Use `man
  -w`, `MANPAGER=cat`, or redirect the output.
- If the terminal is left in a strange state after a pager problem, run `reset`.
  It is a shell command, and it fixes the display without closing the window.
- A page that is missing is usually a missing package, not a broken system. Check
  whether the tool is installed with `command -v`, and install the developer
  tools if you need the section 2 and 3 pages.
- Section numbers are not decoration. `man 1 printf` and `man 3 printf` describe
  different things, and reading the wrong one wastes time.
- `man` only reads files and prints text, so nothing here is destructive.

## Related commands

- [apropos](apropos.md) for searching descriptions across all pages
- [which](which.md) and [type](type.md) to confirm which program a page belongs
  to
- [whereis](whereis.md) to find the page file on disk
- `less` for the keys used inside the pager
- `man man` itself, because it explains the sections and the search path in
  full
