# cd

Change the current working directory.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
cd [directory]
```

## Common flags and options

`cd` is a builtin of the shell, not a program in `/usr/bin`, so `man cd` opens the
man page for your shell rather than a page of its own. It takes two options, both
from POSIX:

| Flag | What it does |
| --- | --- |
| `-L` | Follow symbolic links and keep the logical path. This is the default. |
| `-P` | Use the physical path, with symbolic links resolved. |

zsh adds `-q` to suppress the message it prints when `CDPATH` is used, and the
forms `cd +n` and `cd -n` for moving through the directory stack. See
`man zshbuiltins` for the exact list on your release.

## Examples

### 1. Move into a directory below the current one

```sh
cd Documents
```

The shell prints nothing when the change works. If the directory does not exist,
you get a message and the exit status is 1.

### 2. Move with an absolute path

```sh
cd /Users/you/Documents/projects
```

An absolute path starts at the root of the disk, so it works from wherever you
are. A relative path starts from the current directory.

### 3. Move up one or two levels

```sh
cd ..
cd ../..
```

`..` is the parent directory. These paths are relative, so `cd ../..` goes up two
levels from where you are now.

### 4. Go home, or back to the previous directory

```sh
cd
cd -
```

`cd` with no argument goes to your home directory, which is `$HOME`. `cd -` goes
back to the directory you were in before and prints its path.

### 5. Move into a directory whose name contains a space

```sh
cd "My Project"
cd My\ Project
```

Both forms pass one argument. Without the quotes or the backslash, the shell
passes two arguments and `cd` reports an error.

### 6. Move to the directory a script lives in

```sh
cd "$(dirname "$0")" || exit 1
```

This is the usual first line of a script that works with files next to itself.
The `|| exit 1` stops the script if the directory is gone, instead of carrying on
in the wrong place.

## Variations

### macOS (BSD) versus GNU/Linux

`cd` is part of the shell on both systems, so the macOS and Linux versions do not
differ in the way that `sed` or `stat` do. What differs is the shell, covered
below. The one practical difference is the error message text, which comes from
the shell and is often translated by the locale.

### zsh versus bash

Both shells support `cd`, `cd -`, `cd ..`, `CDPATH` and the `-L` and `-P`
options. The differences are in the extras:

- zsh supports `cd +1` and `cd -1` for the directory stack. bash does not; use
  `pushd` and `popd` there.
- bash keeps the last directory in `$OLDPWD` and sets it when you use `cd -`.
  zsh does the same, and also exposes the stack through `$dirstack`.
- The message after `cd -` is printed by both, and zsh's `cd -` output can be
  quoted differently when the path contains spaces.

In scripts, `cd` behaves the same way in both shells: it changes the directory of
the shell that runs it, and nothing outside that process.

## Common mistakes and safety

- `sudo cd /somewhere` never works. `sudo` runs a program, and there is no `cd`
  program to run. Use `sudo -s` for a root shell, or `cd` first and then run the
  command with `sudo`.
- `cd $dir` with an unset or empty `dir` becomes plain `cd`, which takes you
  home. The command "works", so the mistake is silent. Quote it as `cd "$dir"`
  and check that the value is set. In bash 5 on Linux, `cd ""` returns success
  and stays where it is, so an empty value is not a reliable error either
  (unverified for macOS bash 3.2 and for zsh).
- An unquoted path with a space is passed as two arguments. Quote paths, or use
  tab completion, which escapes them for you.
- `cd` inside a subshell or a script does not move the shell you typed it in.
  `( cd /tmp; ls )` lists `/tmp` and returns you to where you started, because
  the parentheses create a subshell.
- A directory name that begins with `-` looks like an option. Use `cd ./-name`
  to be unambiguous.

## Related commands

- [pwd](pwd.md) to print where you are now.
- [pushd, popd and dirs](pushd-popd-dirs.md) to move around and keep a stack.
- [realpath](realpath.md) to see the physical path behind a symlink.
- [ls](ls.md) to see what is in the directory you just entered.
- [dirname](dirname.md) to take the directory part off a path.
