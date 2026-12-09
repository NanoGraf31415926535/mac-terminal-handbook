# vim

Edit text in a modal editor that is installed on every Mac.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
vim [options] [file ...]
vim +line file
```

`vim` starts in normal mode. Keys are commands there, not text. Press `i` to
type, and `Esc` to come back to normal mode.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-R` | Open in read-only mode. `:w` refuses to write until you override it. |
| `-u NONE` | Skip your vimrc and plugins, for a plain, predictable session. |
| `-c command` | Run a command after the file loads, for example `-c 'set number'`. |
| `+line` | Start at a line number, for example `+40`. |
| `-d` | Diff mode, which shows two files side by side with differences folded. |
| `-p` | Open each file in its own tab. |

macOS ships `vim` as `/usr/bin/vim`, and `vi` starts the same program. The build
is a normal console build without a graphical interface. Whether it includes
clipboard support depends on the build: `vim --version | grep clipboard` shows
`+clipboard` or `-clipboard`, and on macOS 14 this is unverified.

### Keys worth knowing

| Key | What it does |
| --- | --- |
| `i`, `a`, `o` | Insert before the cursor, after it, or on a new line below. |
| `Esc` | Back to normal mode. |
| `:w` | Save. |
| `:q` | Quit, but refuse if there are unsaved changes. |
| `:wq` or `ZZ` | Save and quit. |
| `:q!` | Quit and throw away changes. |
| `dd` | Delete the current line. |
| `yy` | Copy the current line. |
| `p` | Paste below the cursor. |
| `u` and `Ctrl+R` | Undo and redo. |
| `/pattern` then `n` | Search forwards, and repeat the search. |
| `gg` and `G` | Go to the first and last line. |
| `:%s/old/new/g` | Replace `old` with `new` on every line. |

## Examples

### 1. Open a file, edit it, save it

```sh
vim notes.txt
```

Press `i`, type your text, press `Esc`, then type `:wq` and press `Enter`. If you
only want to look, type `:q` instead.

### 2. Jump to a line and change one word

```sh
vim +40 server.conf
```

At line 40, press `/timeout` and `Enter` to jump to the first match, then `i` to
insert, `Esc`, and `:wq`. `n` moves to the next match without leaving normal
mode.

### 3. Replace every occurrence in a file, with confirmation

```sh
vim -c '%s/localhost/127.0.0.1/gc' app.conf
```

`g` means every match on a line, and `c` asks before each replacement. Answer
`y` or `n`, and `a` to accept the rest. This is the safe way to do a bulk change
in an editor, because you see each replacement before it happens.

### 4. Read a system file without risking a change

```sh
vim -R /etc/hosts
```

Read-only mode still allows editing keys, but saving needs `:w!`, which is a
deliberate act rather than a slip. Use `-R` when you are inspecting something you
must not change.

### 5. Compare two files

```sh
vim -d old.conf new.conf
```

Opens in diff mode. Lines that differ are folded away, and scrolling one side
scrolls the other. `:diffoff` turns the view back into two normal windows, and
`:qa` quits both.

## Variations

### macOS (BSD) versus GNU/Linux

`vim` is the same program on both, so the keys and commands match. What differs
is the build: many Linux distributions install `vim-tiny`, which lacks features
such as `+syntax` and split windows, or require you to install `vim` separately.
macOS ships a full console build, and `vi` is the same program, started in vi
compatible mode.

GNU/Linux also offers `gvim` for the graphical version. macOS has no graphical
vim in the base system; you can install MacVim with Homebrew if you want one.

### zsh versus bash

The shell does not change how vim works, because vim reads keys from the terminal
directly. Two shell details are still worth knowing:

- `$EDITOR` decides which editor other programs open. `export EDITOR=vim` in
  `~/.zshrc` for zsh or `~/.bash_profile` for bash makes `git commit` and
  `crontab -e` use vim.
- From inside vim, `:!command` runs a shell command. That shell is the one vim
  inherits, so a zsh alias you rely on may not exist there unless it is also in
  `$PATH`. Use the full command when in doubt.

## Common mistakes and safety

- `Ctrl+C` does not quit vim and does not reliably leave insert mode. Press `Esc`,
  then `:q!` if you want out without saving.
- `:q` refuses to quit when there are changes. That is a feature. `:q!` discards
  them, and there is no undo after that.
- A crash or a closed terminal leaves a swap file named `.notes.txt.swp`. vim
  offers to recover it on the next open. Read the prompt before deleting the swap
  file, because it may hold the only copy of your work.
- Editing a file as your user when it needs root, then saving with `:w`, fails.
  The common trick `:w !sudo tee %` runs `sudo` from inside vim, which is why it
  asks for a password at the bottom of the screen. It writes the whole buffer, so
  know what you are overwriting.
- `dd` deletes a line and also stores it in a register. A stray `dd` followed by
  `p` moves a line rather than restoring it, which surprises people. `u` undoes.
- `:%s/old/new/g` without `c` changes every match at once. On a config file you
  care about, use `gc`, or run it on a copy first.

## Related commands

- [nano](nano.md) for a menu driven editor with visible keys.
- [sed](sed.md) for scripted replacements without opening an editor.
- [less](less.md) for reading long files safely.
- [diff](diff.md) for comparing files from the shell.
