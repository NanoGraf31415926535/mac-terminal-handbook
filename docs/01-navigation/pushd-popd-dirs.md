# pushd, popd and dirs

Move between directories and keep a stack of the ones you came from.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
pushd [directory]
popd
dirs [-v] [-p] [-c]
```

## Common flags and options

All three are shell builtins, so their behaviour comes from zsh or bash rather
than from a program on disk.

| Command or flag | What it does |
| --- | --- |
| `pushd directory` | Move into the directory and put the old one on the stack. |
| `pushd` | Swap the top two directories on the stack. |
| `pushd +n` | Rotate the stack so that entry `n` comes to the top. |
| `popd` | Remove the top entry and move to the new top. |
| `popd +n` | Remove entry `n` from the stack. |
| `dirs` | Print the stack on one line. |
| `dirs -v` | Print the stack with an index per line. |
| `dirs -p` | Print one entry per line, without indices. |
| `dirs -c` | Clear the stack, leaving only the current directory. |

## Examples

### 1. Move somewhere and keep the way back

```sh
pushd /tmp
pwd
popd
pwd
```

`pushd /tmp` moves to `/tmp` and prints the stack. `popd` takes you back to the
directory you started in. The output after each command comes from the shell, not
from you, so it can be redirected with `>/dev/null` when you want silence.

### 2. Look at the stack with indices

```sh
pushd ~/Documents
pushd /tmp
dirs -v
```

The numbered list shows `0` for the current directory and higher numbers for the
ones below it. The exact spacing and quoting differ between shells, so read the
numbers rather than the layout.

### 3. Jump to an entry by index

```sh
pushd +2
```

This rotates the stack until entry 2 is current. The entries keep their relative
order, so nothing is lost. The same index in `popd +2` removes that entry
instead.

### 4. Swap the top two directories

```sh
pushd
```

With no argument, `pushd` swaps the current directory with the one below it,
which is a fast way to flip between two folders.

### 5. Start a script from a known directory and return

```sh
pushd /path/to/project >/dev/null || exit 1
make
popd >/dev/null
```

This pattern is the reason `pushd` is worth knowing. The `|| exit 1` handles a
missing directory, and the redirection hides the stack output so the script's own
output stays readable.

## Variations

### macOS (BSD) versus GNU/Linux

These commands come from the shell, not the operating system, so there is no BSD
or GNU version. What you get depends on the shell you run. `/bin/sh` on macOS is
bash in POSIX mode, and POSIX does not require `pushd` at all, so a script that
starts with `#!/bin/sh` may not have these commands. Use `#!/bin/bash` or
`#!/bin/zsh` when you need them.

### zsh versus bash

The commands exist in both, with different corners:

- bash supports `pushd +n`, `popd +n`, `dirs -v`, `dirs -p` and `dirs -c`.
  zsh supports the directory stack and `dirs -v` as well, but the exact set of
  `dirs` options and the way spaces in paths are printed differs. Run `man
  zshbuiltins` and look at `dirs` before depending on a flag.
- zsh can also use `cd +n` and `cd -n` for the stack, which bash does not have.
- In zsh, `dirs` prints your home directory as `~` in some configurations, so a
  string comparison against a full path can fail. `pwd -P` is the reliable way to
  get a path.
- The stack belongs to one shell process. A new terminal window starts with an
  empty stack.

## Common mistakes and safety

- Expecting the stack to survive a new terminal window or a script. It is shell
  state, and it disappears with the shell.
- Using `pushd` inside a script and assuming the caller's directory changes. Only
  the script's own shell moves.
- Parsing `dirs` output. The format and the way paths are quoted differ between
  zsh and bash, and a path with spaces can be printed escaped. Use `pwd` for the
  current directory and keep your own list when you need one.
- Forgetting that `popd` on an empty stack fails with an error. Check the exit
  status when a script depends on it.
- Leaving stack output in a script's output. Redirect it to `/dev/null`, as in the
  examples above.

## Related commands

- [cd](cd.md) for a plain change of directory.
- [pwd](pwd.md) to print the directory you are in.
- [realpath](realpath.md) to turn a stack entry into a physical path.
- [basename](basename.md) to show just the folder name from a path.
