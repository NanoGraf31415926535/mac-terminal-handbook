# nano

Edit a text file in the terminal with a small, menu driven editor.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
nano [options] [file]
nano +line,column file
```

`nano` opens the file, or an empty buffer when the file does not exist yet. The
bottom two lines list the keys, with `^` meaning the `Ctrl` key.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-w` | Do not wrap long lines. Useful for config files and code. |
| `-v` | Open in view mode, so the file cannot be changed. |
| `-m` | Enable mouse clicking for the cursor position. |
| `-B` | Keep a backup of the previous version when saving, named with a `~` at the end. |
| `-l` | Show line numbers. Newer nano builds only, unverified on older macOS releases. |

Whether `-l` and the long forms such as `--linenumbers` exist depends on the
editor build. GNU nano's `nano --version` prints the version and the features
that build was compiled with. On macOS the command may be Pico instead; see
below.

## Keys worth knowing

| Key | What it does |
| --- | --- |
| `Ctrl+O` | Write the file to disk. Press `Enter` to accept the file name. |
| `Ctrl+X` | Exit. If there are unsaved changes, nano asks whether to save them. |
| `Ctrl+K` | Cut the current line, or the marked region. |
| `Ctrl+U` | Paste the last cut text. |
| `Ctrl+W` | Search. `Alt+W` repeats the search. |
| `Ctrl+\` | Search and replace. |
| `Ctrl+G` | Help. |
| `Ctrl+C` | Show the cursor position: line, column and character. |
| `Ctrl+_` | Go to a line and column. |

## Examples

### 1. Create and save a file

```sh
nano greeting.txt
```

Type a line, then press `Ctrl+O` and `Enter` to write it, and `Ctrl+X` to leave.
If you press `Ctrl+X` with unsaved changes, nano asks `Save modified buffer?`.
Answer `Y` to save or `N` to discard.

### 2. Open a file at a specific line

```sh
nano +12 server.conf
```

Puts the cursor on line 12, which saves scrolling in a long configuration file.
The comma form, `nano +12,5 server.conf`, also sets the column where the build
supports it.

### 3. Edit a shell startup file

```sh
nano ~/.zshrc
```

The usual place for aliases and `PATH` changes in zsh. After saving, run
`source ~/.zshrc` or open a new terminal window so the change takes effect. The
bash equivalent is `~/.bash_profile`.

### 4. Look without changing

```sh
nano -v /etc/hosts
```

View mode refuses to save, so a stray keypress cannot damage a system file you
only wanted to read. Reading `/etc/hosts` normally does not need `sudo`; writing
it does.

### 5. Edit a long line without wrapping

```sh
nano -w ~/.gitconfig
```

Without `-w`, nano wraps what you see, and a long value can look broken even
though the file is fine. With `-w`, a long line scrolls sideways instead. The
saved file always keeps the real line breaks, so wrapping is a display question
rather than a data one.

## Variations

### macOS (BSD) versus GNU/Linux

On macOS, `/usr/bin/nano` is a link to Pico since macOS 12.3, so typing `nano`
may start Pico rather than GNU nano. Pico uses the same basic keys but has no
syntax highlighting, no line numbers and no `.nanorc` support. It also does not
accept `nano --version`: Pico treats that argument as a file name. Use
`nano -version` instead, which prints a line such as `Pico 5.09`. Install GNU
nano with `brew install nano` to get the fuller editor. Homebrew puts it first in
`PATH`, and then `nano --version` prints the GNU nano banner.

On Linux the command is GNU nano. The version differs between distributions, and
flags added in recent years, such as `--linenumbers`, may be missing in an older
build. `nano --version` is the way to check before you rely on one.

macOS ships vim as part of the base system. Some Linux distributions do not
install it by default, so check before you rely on it.

### zsh versus bash

There is no difference in nano itself, because it is a program rather than a
shell feature. What changes is the file you edit and the variable that chooses
it: zsh reads `~/.zshrc` and bash reads `~/.bash_profile` for a login shell.
Programs such as `git commit` and `crontab -e` open whatever `$EDITOR` names, so
`export EDITOR=nano` in your startup file makes them all use nano.

## Common mistakes and safety

- `Ctrl+O` is the letter O, not the digit zero. `Ctrl+0` does something else or
  nothing at all.
- Quitting with `Ctrl+X` and answering `N` throws away every change in that
  session. nano does not keep a history or a trash folder.
- Closing the terminal window is not a save. The buffer goes with the window.
- Do not run `sudo nano` on a system file unless you know the file should change.
  A typo in `/etc/sudoers` can lock you out of admin rights, and the safe tool
  there is `visudo`, which checks the file before saving.
- Wrapping is a display choice. If you see folded lines, check with `-w` before
  deciding the file is broken.
- A file ending in `~` next to yours is a backup from `-B`, not a second copy you
  need to keep. Delete it when you are happy with the edit.

## Related commands

- [vim](vim.md) for a modal editor with more power and a steeper start.
- [cat](cat.md) to print a file without editing it.
- [less](less.md) to read a file without the risk of a stray keypress.
- [sed](sed.md) for scripted changes when you do not want an editor at all.
