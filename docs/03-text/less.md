# less

Read a file one screen at a time, with searching and scrolling.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
less [options] [file ...]
```

`less` is an interactive program: it takes over the screen and waits for keys.
That is the point of it, and it is also why it does not belong inside a script.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-R` | Show raw control characters, which is what makes coloured output appear in colour. |
| `-S` | Chop long lines instead of wrapping them. Scroll sideways with the arrow keys. |
| `-N` | Show line numbers. |
| `-F` | Quit immediately if the file fits on one screen. |
| `-X` | Do not clear the screen on exit, so the text stays in your scrollback. |
| `-i` | Make searches ignore case. |
| `+F` | Start in follow mode, like `tail -f`. |
| `+/pattern` | Start at the first line matching `pattern`. |

### Keys worth knowing

| Key | What it does |
| --- | --- |
| `Space` or `f` | Next screen. |
| `b` | Previous screen. |
| `g` | Start of the file. |
| `G` | End of the file. |
| `/pattern` | Search forwards. |
| `?pattern` | Search backwards. |
| `n` and `N` | Next and previous match. |
| `q` | Quit. |
| `h` | Help. |

## Examples

### 1. Open a file

```sh
less notes.txt
```

The file appears one screen at a time. `Space` moves forward, `b` moves back,
`q` returns you to the shell.

### 2. Jump to something

```sh
less +/ERROR server.log
```

Opens the file at the first line containing `ERROR`. Press `n` to move to the
next match and `N` to go back. The pattern is a regular expression, so
`+/^ERROR` anchors the search at the start of a line.

### 3. Follow a growing log

```sh
less +F server.log
```

Starts in follow mode and prints new lines as they arrive, which is `tail -f`
inside a pager. Press `Ctrl+C` to leave follow mode without quitting, then use
the normal keys to scroll through what has already been read. `q` quits.

### 4. Page through another command's output

```sh
ls -l /usr/bin | less -S
```

`-S` keeps each long line on one line, so the columns stay lined up. Use the
left and right arrow keys to scroll sideways. Without `-S`, the lines wrap and
the columns become hard to read.

### 5. Colour survives the pager

```sh
git log --color=always | less -R
```

Programs often turn colour off when their output is not a terminal. `--color=always`
forces colour, and `-R` tells `less` to pass the escape sequences through
instead of printing them as text.

## Variations

### macOS (BSD) versus GNU/Linux

`less` is the same program on both platforms, so its flags and keys match. What
differs is the neighbour: macOS also ships `more`, which is the older BSD pager
and has fewer keys. GNU `more` is a different program again. When in doubt, use
`less`.

The version that ships with macOS changes with the release, and a few newer
options are missing from older releases. `less --version` prints the version and
the options your build has. Treat new flags as unverified until that output
confirms them.

### zsh versus bash

There is no difference inside `less`, because it is not a shell builtin. The
shell matters when you hand it several files:

```sh
less *.log
```

works in both shells while at least one file matches. In zsh an unmatched
pattern stops the command with `no matches found`; in bash the literal `*.log`
is passed to `less`, which reports that it cannot open it. Quote the pattern or
use `setopt null_glob` in zsh when an empty match is expected.

## Common mistakes and safety

- `less` waits for a key. Running it inside a script or a CI job hangs until
  something kills it. Use `cat` for scripts, or pass `-F` so short input does
  not open the pager at all.
- Piping into `less` gives it a stream it cannot rewind freely. Scrolling back
  works through the part it has buffered, and long input may not all be
  reachable. Give it the file name when you need to move around.
- Coloured output shows as `ESC[32m` style noise until you add `-R`.
- `less` shows the file as it is now. If another program is still writing to it,
  the view is a snapshot plus whatever arrived. That is why `+F` exists.
- Searching is case sensitive unless you pass `-i` or press `-i` inside the
  pager. A search that finds nothing looks like a broken file until you check
  the case.

## Related commands

- [cat](cat.md) for printing a file with no pager.
- [head](head.md) and [tail](tail.md) for the start and end of a file.
- `grep` is in the search category, and pairs with `less` when you want
  only matching lines.
- [vim](vim.md) if you need to edit rather than read.
