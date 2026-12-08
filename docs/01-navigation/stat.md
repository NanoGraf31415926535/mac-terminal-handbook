# stat

Print detailed metadata about a file: size, times, permissions, owner and inode.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
stat [options] [file ...]
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-f format` | Print the fields named in the format string. |
| `-t timefmt` | Set the format used by the `%S` time fields, as in `strftime`. |
| `-x` | Print a labelled block of information instead of a format string. |
| `-L` | Follow symbolic links and describe the target. |
| `-n` | Do not add a newline after each piece of output. |

The format string uses its own specifiers. These are the ones people use most:

| Specifier | What it prints |
| --- | --- |
| `%N` | The file name, quoted. |
| `%z` | Size in bytes. |
| `%m` | Modification time as a Unix timestamp. |
| `%Sm` | Modification time as text, formatted by `-t`. |
| `%Sa`, `%Sc` | Access time and change time, formatted the same way. |
| `%Sp` | Permissions, for example `-rw-r--r--`. |
| `%Su`, `%Sg` | Owner name and group name. |
| `%i` | Inode number. |

## Examples

### 1. Print the default block

```sh
stat notes.txt
```

Without a format, macOS prints a short block with the file name, size, times,
permissions and inode. The layout differs from GNU `stat`, so read it rather than
parse it.

### 2. Print one field for a script

```sh
stat -f '%z' notes.txt
```

This prints the size in bytes and nothing else, which is what you want in a
script. Add `%N` when you loop over several files, so each line says which file
the number belongs to.

### 3. Format a timestamp

```sh
stat -f '%Sm' -t '%Y-%m-%d %H:%M:%S' notes.txt
```

`%Sm` is the modification time, and `-t` gives the `strftime` format. Without
`-t`, the time comes out in a default layout that is fine for people and awkward
for sorting. For sorting, use `%m`, which is a plain number.

### 4. Get a readable summary

```sh
stat -x notes.txt
```

The `-x` form prints labelled fields such as `File:`, `Size:` and `Modify:`. It is
the easiest form to read on a Mac, and it has no GNU equivalent.

### 5. Show permissions and owner

```sh
stat -f '%Sp %Su:%Sg %N' notes.txt
```

This gives a line like `-rw-r--r-- you:staff notes.txt`. It is a compact way to
check ownership across a directory.

### 6. Write a script that works on macOS and Linux

```sh
if [ "$(uname -s)" = "Darwin" ]; then
  size=$(stat -f '%z' "$file")
else
  size=$(stat -c '%s' "$file")
fi
```

The flag and the specifier both change: `-f %z` on macOS, `-c %s` on GNU. Keep
the branch in one place so the rest of the script does not care.

## Variations

### macOS (BSD) versus GNU/Linux

This is one of the clearest BSD and GNU splits in the handbook:

| Task | macOS | GNU/Linux |
| --- | --- | --- |
| Size in bytes | `stat -f '%z' file` | `stat -c '%s' file` |
| Name | `stat -f '%N' file` | `stat -c '%n' file` |
| Modification time, text | `stat -f '%Sm' -t '%F %T' file` | `stat -c '%y' file` |
| Permissions | `stat -f '%Sp' file` | `stat -c '%A' file` |
| Readable block | `stat -x file` | `stat file` or `stat -c` formats |

`stat -c` on macOS prints an error, because `-c` is not an option there. That
error is the quickest way to tell which version you have.

### zsh versus bash

`stat` is a program, so the shell does not change the output. Command
substitution strips trailing newlines from the result, and `-n` can be used to
avoid the newline in the first place when a script compares exact strings.

## Common mistakes and safety

- Using `stat -c` on macOS. It fails with an illegal option message. Use `-f`.
- Confusing size with disk usage. `%z` is the length of the file in bytes, while
  the space it takes on disk can be larger because of block sizes. `du` reports
  disk usage.
- Forgetting `-L` and then wondering why a symlink shows a size of a few bytes.
  By default you get the link, not the target.
- Parsing the default block or `-x` output. Both are for people, and the labels
  can be translated. Use a format string when a script needs a field.
- Expecting `stat` to succeed on a path that does not exist. It exits 1 and
  prints an error, which is a useful check in a script.

## Related commands

- [ls](ls.md) for a quick listing with `-l`, `-@` and `-O`.
- [file](file.md) to learn what kind of data the file holds.
- [realpath](realpath.md) to resolve the path before comparing it.
- [du](../07-disk/du.md) for disk usage as opposed to file size.
