# rm

Remove files and directories.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
rm [options] file ...
rm -r [options] directory ...
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-f` | Force: never prompt, and do not report a missing file as an error. |
| `-i` | Ask before every removal. |
| `-r` | Remove directories and everything inside them. |
| `-R` | The same as `-r` on macOS. |
| `-d` | Remove empty directories without `-r`. |
| `-v` | Print each path as it is removed. |
| `-I` | Ask once before removing more than three files, or a recursive tree. |

## Examples

### 1. Remove one file

```sh
cd "$(mktemp -d)"
printf 'notes\n' > notes.txt
rm notes.txt
```

There is no Trash and no confirmation. The file is unlinked, and if no other name
points at the same data, the space is free. The first two lines make a throwaway
file in a new temporary directory, so the delete cannot reach anything of yours.

### 2. Remove a file only if it exists

```sh
cd "$(mktemp -d)"
rm -f build/output.log
```

`-f` makes a missing file a success, which is what you want in a cleanup script.
It also suppresses prompts and ignores a read only file, so use it when you mean
it. The `cd` keeps the example inside a temporary directory.

### 3. Remove a directory and its contents

```sh
demo=$(mktemp -d)
mkdir -p "$demo/scratch/inner"
printf 'test\n' > "$demo/scratch/inner/file.txt"
rm -r "$demo/scratch"
rm -r "$demo"
```

This is safe because `mktemp -d` makes a new temporary directory, the tree lives
inside it, and the last line removes that directory again. In real use, read the
path twice before running `rm -r`, and prefer a path that starts with `./` so a
typo cannot reach outside the current directory.

### 4. Check the path before the force delete

```sh
demo=$(mktemp -d)
target="$demo/old-installer"
mkdir -p "$target"
printf 'about to remove: %s\n' "$target"
rm -rf -- "$target"
rm -rf "$demo"
```

The demo above works on a temporary directory, so nothing of yours is at risk.
The `printf` line is the dry run: it prints the exact path, and you read it before
`rm` sees it. `--` stops `rm` from reading a name that starts with a dash as a
flag. The quotes keep a path with spaces together.

### 5. Ask for each file

```sh
cd "$(mktemp -d)"
printf 'a\n' > one.log
printf 'b\n' > two.log
rm -i *.log
```

`rm` prints each name and waits for `y`. This is slow, and it is the right choice
the first time you clean up a directory whose layout you do not know. The
temporary directory keeps the example away from your own logs.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Recursive removal | `rm -r` | `rm -r` |
| Force | `rm -f` | `rm -f` |
| Remove empty directories | `rm -d dir` | `rm -d dir` |
| Overwrite before deleting | `rm -P`, which the manual says has no effect | not available, use `shred` |
| Refuse to delete `/` | not available | on by default, `--preserve-root` |
| Stay on one file system | `rm -rf -x` | `rm -rf --one-file-system` |
| Prompt once before a big delete | `rm -I` | `rm -I` |

GNU `rm` refuses `rm -rf /` unless you add `--no-preserve-root`. macOS has no
such guard, so a bad variable expands to a real delete of the root directory
contents. That is the whole reason for the patterns in the next section.

### zsh versus bash

When a glob matches nothing, zsh stops with `no matches found` and does not run
`rm` at all. Bash passes the literal pattern to `rm`, which then reports that the
file does not exist. Neither one deletes something unexpected, but only zsh
refuses to run the rest of the command.

The bigger difference is in interactive settings. zsh can ask for confirmation
before a glob is expanded into a command with `setopt rm_star_wait`, and both
shells can alias `rm` to `rm -i`. Aliases do not apply inside scripts, so a
script's `rm` is always the plain command.

## Common mistakes and safety

- **`rm -rf "$dir"/` with an empty `$dir`** becomes `rm -rf /`. Never build a
  recursive delete this way. Use `rm -rf -- "$dir"` and guard it:
  `[ -n "$dir" ] || exit 1`.
- **`rm -rf ~/` or `rm -rf $HOME`** deletes your home directory, and on macOS some
  of it is protected, so you get a half deleted home rather than a clean one. No
  undo.
- **A space in the wrong place.** `rm -rf /Users/you/My Documents` becomes two
  arguments: /Users/you/My, and Documents in the current directory. Quote paths.
- **`rm -rf *` in the wrong directory.** Run `pwd` and `ls` first. Consider
  `rm -rf ./build` rather than `rm -rf build` so a mistyped relative path cannot
  climb.
- **Trailing slash on a symlink.** `rm -rf link/` follows the link and can delete
  the contents of the directory it points at. Use `rm link` for the link itself,
  with no slash.
- **Wildcards and hidden files.** `rm -rf *` does not match dotfiles. Use
  `rm -rf ./*` and check again, or name the files you mean.
- **`-P` does nothing on current macOS.** The manual says the flag has no effect
  and is kept for compatibility. No flag makes deletion secure on an SSD, so rely
  on FileVault and full disk encryption instead.
- **Deleting protected files.** `sudo rm` under `/System` or `/usr` fails even for
  root because of System Integrity Protection. That failure is the system working
  as intended.
- **Terminal does not use the Trash.** If you want recoverable deletes, move the
  files to `~/.Trash` with `mv` instead.

## Related commands

- [rmdir](rmdir.md) for removing an empty directory and failing loudly otherwise.
- [mv](mv.md) for moving a file to the Trash folder instead of deleting it.
- [cp](cp.md) and [rsync](rsync.md) for keeping a copy before a delete.
- [find](../04-search/find.md) for selecting files by age or name before removing
  them.
- [xargs](../04-search/xargs.md) for feeding a safe list of paths into `rm`,
  preferably with `-print0` and `-0`.
