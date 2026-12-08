# rmdir

Remove empty directories.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
rmdir [options] directory ...
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-p` | Remove the directory and then its parents, as long as each one is empty. |
| `-v` | Print each directory as it is removed. |

`rmdir` has no force flag on purpose: if the directory has anything in it, the
command fails and tells you.

## Examples

### 1. Remove an empty directory

```sh
mkdir empty
rmdir empty
```

The directory is gone and the exit status is 0. If anything at all is inside,
including a hidden file, the command fails with `Directory not empty` and leaves
everything in place.

### 2. Watch a non empty directory refuse to go

```sh
mkdir -p scratch/inner
printf 'x\n' > scratch/inner/file.txt
rmdir scratch
```

The output is `rmdir: scratch: Directory not empty`, and `scratch` is still there.
This failure is the useful part: `rmdir` cannot be talked into deleting data.

### 3. Remove a chain of empty directories

```sh
mkdir -p logs/2024/01
rmdir -p logs/2024/01
```

`-p` removes `01`, then `2024`, then `logs`, stopping at the first directory that
is not empty. Add `-v` if you want to see each one go by. If `logs` also contains
other files, those files stay and the command reports the failure for `logs`.

### 4. Clean up in a script without hiding errors

```sh
if rmdir build/cache 2>/dev/null; then
  printf 'cache directory removed\n'
else
  printf 'cache directory is not empty, leaving it\n'
fi
```

Checking the exit status is better than adding `|| true`, because `|| true` also
hides a typo in the path. If you genuinely want to remove a directory that may
have contents, use `rm -r`, and read the [rm](rm.md) page first.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Remove parents | `rmdir -p a/b/c` | `rmdir -p a/b/c` |
| Ignore a non empty directory | not available | `rmdir --ignore-fail-on-non-empty` |
| Verbose output | `rmdir -v` | `rmdir -v` |

GNU's `--ignore-fail-on-non-empty` is the flag to look for in Linux scripts. It
makes `rmdir` exit 0 when the directory has contents, which macOS cannot do, so
the portable version checks the exit status yourself.

### zsh versus bash

The program behaves the same. As with every command that ends in a list of paths,
an unmatched glob stops zsh with `no matches found` and runs in bash with the
literal pattern, which then fails as a missing directory. Neither case removes
anything unexpected.

## Common mistakes and safety

- **Trying to remove a directory that is not empty.** That is a failure, not a
  bug. Use `rm -r` deliberately or remove the contents first.
- **Hidden files.** A directory that looks empty in Finder may contain
  `.DS_Store`. `ls -A dir` shows it.
- **`rmdir -p` walking further than you meant.** It removes parents until one is
  not empty. Run it on a path you wrote out, not on a variable that might be
  short.
- **Confusing it with `rm -d`.** `rm -d` removes empty directories too, but `rm`
  also accepts `-f`, which makes a missing path silent. `rmdir` failing loudly is
  usually the better default.
- **A trailing slash.** `rmdir dir/` works and removes `dir`. It does not follow
  symbolic links, so removing a link to a directory needs `rm link`.

## Related commands

- [mkdir](mkdir.md) for creating directories.
- [rm](rm.md) for removing a directory and its contents.
- [ls](../01-navigation/ls.md) with `-A` to see hidden files.
- [find](../04-search/find.md) with `-type d -empty` to locate empty directories
  before removing them.
