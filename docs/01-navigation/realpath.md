# realpath

Print the absolute path of a file, with symbolic links resolved.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
realpath [path ...]
```

## Common flags and options

macOS has a `/usr/bin/realpath` on recent releases and does not have one on older
releases. We could not confirm which release added it, so treat that as
unverified and check on your machine:

```sh
command -v realpath
man realpath
```

The Apple version takes one or more paths and prints the resolved absolute path.
Its option list is much shorter than the GNU one. The GNU flags below are listed
so you recognise them in Linux material; do not expect them on macOS.

| Flag | Where it exists | What it does |
| --- | --- | --- |
| (no flag) | macOS and GNU | Resolve every path given and print it. |
| `-e` | GNU | Every part of the path must exist. |
| `-m` | GNU | Resolve even when parts of the path do not exist. |
| `-s` | GNU | Do not resolve symbolic links. |

## Examples

### 1. Print the physical path of the current directory

```sh
realpath .
```

This prints an absolute path with no symlinks in it. It is the same answer as
`pwd -P`, and `pwd -P` works on every macOS release.

### 2. Resolve a symlink

```sh
mkdir -p project/src
ln -s project/src shortcut
realpath shortcut
```

The output is the full path of `project/src`, not of the link. This is the usual
reason to reach for the command.

### 3. Resolve several paths at once

```sh
realpath notes.txt ../project/src .
```

Each path is printed on its own line. Scripts often feed the result into a
comparison, which is why the resolved form matters: two different paths that
reach the same file should compare equal after resolution.

### 4. Use the portable form instead

```sh
cd /path/with/symlink && pwd -P
```

`pwd -P` is the answer that works on every macOS release, because it is part of
the shell. It only resolves the directory you are in, so for a file you need
`dirname` first:

```sh
dir=$(cd "$(dirname "notes.txt")" && pwd -P)
```

### 5. Guard a script that may run on an older Mac

```sh
if command -v realpath >/dev/null 2>&1; then
  resolved=$(realpath "$target")
else
  resolved=$(cd "$(dirname "$target")" && pwd -P)/$(basename "$target")
fi
```

The fallback is longer but works everywhere. Writing it once at the top of a
script is better than discovering the missing command on someone else's Mac.

## Variations

### macOS (BSD) versus GNU/Linux

GNU `realpath` has `-e`, `-m`, `-s`, `-z`, `--relative-to` and `--relative-base`.
The Apple version is much smaller, and which options it has depends on the
release. Scripts written on Linux that use `realpath -m` therefore fail on
macOS, often with a usage message. The safe pattern is to avoid the options, or
to use the `pwd -P` form above.

GNU `readlink -f` does the same job as `realpath` for a single path. macOS has
`readlink`, but whether it accepts `-f` also depends on the release, so this is
not a reliable substitute either (unverified).

### zsh versus bash

`realpath` is a program, so the shell does not change its output. The shell does
change the fallback: in zsh, an unquoted empty variable disappears from the
command line, while bash keeps an empty argument. Quote `"$target"` in both
shells and the two behave the same.

## Common mistakes and safety

- Assuming the command exists. A script that works in your terminal can fail on
  a Mac running an older release. Check with `command -v realpath` first.
- Passing a path whose parent directory does not exist. GNU `realpath` fails in
  that case, but it still resolves a path whose last component is missing unless
  you add `-e`, so the exit status is not a reliable existence check. The macOS
  behaviour for both cases is unverified here, so check the status on your
  machine if a script depends on it.
- Comparing a resolved path with an unresolved one. Resolve both sides, or
  neither.
- Expecting `realpath` to reveal whether a file is a symlink. It prints the
  target either way. Use `ls -l` or `stat` when you want to see the link itself.
- A symlink loop makes resolution fail. That is the correct behaviour, and it is
  a sign of a broken link rather than a problem with `realpath`.

## Related commands

- [pwd](pwd.md) for the current directory, with `-P` for the physical path.
- [cd](cd.md) to move into the directory you resolved.
- [ls](ls.md) to see links and their targets with `-l`.
- [basename](basename.md) and [dirname](dirname.md) to split the resolved path.
