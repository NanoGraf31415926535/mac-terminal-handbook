# pwd

Print the full path of the current working directory.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
pwd [-L | -P]
```

## Common flags and options

`pwd` exists twice: as a builtin in zsh and bash, and as `/bin/pwd`. The builtin
runs when you type the name, unless you call the file by its full path.

| Flag | What it does |
| --- | --- |
| `-L` | Print the logical path, the one built from the names you used. This is the default in both shells. |
| `-P` | Print the physical path, with every symbolic link resolved. |

## Examples

### 1. Print the current directory

```sh
pwd
```

On a Mac this prints something like `/Users/you/Documents`. The shell keeps this
value in `$PWD` as well, and the two normally agree.

### 2. Print the physical path inside a symlinked directory

```sh
mkdir -p project/src
ln -s project/src shortcut
cd shortcut
pwd
pwd -P
```

The first `pwd` prints the path you walked through, ending in `shortcut`. The
second resolves the link and prints the real location, ending in `project/src`.
The exact difference is worth knowing when a script compares paths.

### 3. Use pwd in a variable

```sh
here=$(pwd)
printf 'Working in %s\n' "$here"
```

This is the usual way to remember the starting directory before moving around.
Quote the variable when you use it.

### 4. Show the physical path of a script's own directory

```sh
cd "$(dirname "$0")" || exit 1
script_dir=$(pwd -P)
```

`pwd -P` here gives a path with no symlinks, which is useful when the script is
started through a link or from another directory.

## Variations

### macOS (BSD) versus GNU/Linux

`pwd` is a shell builtin, so the macOS and Linux builtins follow the shell rather
than the operating system. The flags `-L` and `-P` work the same on both. GNU
coreutils also ships `/bin/pwd` or `/usr/bin/pwd` with the same two options, and
some Linux systems add `--help` and `--version` to it.

One macOS detail: `/tmp` and `/var` are symlinks into `/private`, so `pwd` and
`pwd -P` can disagree in those trees. That is normal and not a sign that
something is wrong.

### zsh versus bash

Both shells print the same kind of output. The difference is in how they keep
`$PWD`:

- zsh updates `$PWD` when you `cd`, and `pwd` follows it. If a program changes the
  directory behind the shell's back, zsh notices and corrects `$PWD` before it
  prints it.
- bash also updates `$PWD` on `cd`, but a directory moved by another process can
  leave `$PWD` stale until the next `cd`. `pwd -P` still reads the real state, so
  prefer it in scripts that check paths.

## Common mistakes and safety

- Comparing `pwd` output with a path that was built somewhere else. Symlinks,
  trailing slashes and `/private` prefixes make two paths that point at the same
  directory look different. Compare with `pwd -P` on both sides.
- Using `$PWD` in a script after changing directory in a subshell. The variable
  belongs to the shell that changed, not to its parent.
- Expecting `pwd` to fail when the directory has been deleted. It can still
  print the path of a directory that no longer exists, and `pwd -P` can then
  report an error. Handle the exit status if that matters.
- Running `sudo pwd` when you meant to find out where you are. It prints the
  directory of the root shell, which is usually not what you wanted.

## Related commands

- [cd](cd.md) to change directory.
- [realpath](realpath.md) to resolve a path with symlinks.
- [ls](ls.md) to list the contents of the directory printed here.
- [dirname](dirname.md) to take the directory name off a path.
- [basename](basename.md) to take the file name off a path.
