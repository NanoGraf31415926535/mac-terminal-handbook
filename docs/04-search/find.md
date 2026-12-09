# find

Walk a directory tree and select files by name, type, size, age or permissions.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
find path ... expression
```

`find` starts at each path, walks everything below it, and applies the
expression. An expression is a chain of tests and actions. Tests filter, actions
do something, and the default action is `-print`. The order of the parts matters,
which is why `find` expressions read backwards to many people at first.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-name pattern` | Match the last part of the path against a shell style pattern. Quote it. |
| `-iname pattern` | The same, ignoring case. |
| `-type f`, `-type d`, `-type l` | Select regular files, directories, or symbolic links. |
| `-size n` | Match size, with a suffix: `c` bytes, `k` KiB, `M` MiB, `G` GiB. A leading `+` means larger, `-` means smaller. |
| `-mtime n` | Match files modified n days ago. `+7` means more than 7 days ago. |
| `-mmin n` | The same in minutes. |
| `-newer file` | Match files modified more recently than `file`. |
| `-maxdepth n` | Stop descending after n levels. Put it before the tests. |
| `-mindepth n` | Skip the first n levels. |
| `-perm mode` | Match permission bits, for example `-perm -u+w`. |
| `-user name` | Match the owner. |
| `-print` | Print the path, followed by a newline. This is the default. |
| `-print0` | Print the path followed by a null byte, for safe piping into `xargs -0`. |
| `-exec cmd {} \\;` | Run a command once per file. |
| `-exec cmd {} +` | Run a command with as many files at a time as fit, which is much faster. |
| `-delete` | Delete each match. Destructive, see the warnings below. |
| `-prune` | Do not descend into a matching directory. |
| `-E` | Use extended regular expressions in `-regex`. |
| `!` or `-not` | Negate the next test. |

## Examples

### 1. Find files by name

```sh
find . -name '*.md'
```

Prints every match below the current directory, one path per line. Quote the
pattern, or the shell expands `*.md` in the current directory before `find` ever
sees it.

### 2. Find only directories, or only files

```sh
find . -type d -name '.git'
find . -type f -name '*.log'
```

`-type d` limits the result to directories and `-type f` to regular files. This
is the usual way to skip symbolic links, which are type `l`.

### 3. Find files larger than 1 MiB

```sh
find . -type f -size +1M
```

The size is rounded up to the unit before the comparison, so `-size +1M` means
strictly more than 1 MiB, and plain `-size 1M` matches files up to and including
1 MiB. Without a suffix, the unit is 512 byte blocks, which is why `-size +2048`
and `-size +1M` mean nearly the same thing.

### 4. Stop the search at two levels

```sh
find . -maxdepth 2 -type f -name '*.json'
```

`-maxdepth` has to come before the tests in the expression on some versions of
`find`, so put it first as a habit. Without it, a search from your home directory
walks into every project and cache folder you own.

### 5. Run a command on each match

```sh
find . -name '*.txt' -exec wc -l {} +
```

`{}` is replaced by the matching paths and `+` batches them, so `wc` gets many
files in one call and prints a total. Use `\\;` instead of `+` when the command
takes exactly one file, such as `basename`.

### 6. Find files newer than a reference file

```sh
find . -type f -newer notes.txt
```

Prints files changed after `notes.txt` was changed. This is the portable form of
"what has changed since I last looked", and it works the same on macOS and
Linux. The `-newermt` date form is GNU only.

### 7. Skip a directory while searching

```sh
find . -name node_modules -prune -o -type f -name '*.js' -print
```

Read it as: if the name is `node_modules`, do not descend and do not print;
otherwise print JavaScript files. The `-print` at the end is needed because the
`-o` branch has no action of its own once `-prune` is in play.

### 8. Delete temporary files, carefully

```sh
cd "$(mktemp -d)"
printf 'x\\n' > one.tmp
find . -name '*.tmp' -print
find . -name '*.tmp' -delete
```

`mktemp -d` makes a new temporary directory and `cd` moves into it, so the
delete cannot reach anything else. Run the `-print` version first and read the
list. `-delete` removes files without asking and without a trash. The test
scripts run this only inside a directory made with `mktemp -d`, and you should
do the same.

## Variations

### macOS (BSD) versus GNU/Linux

Most expressions are identical. The extras are where the two part company:

- `-printf` is GNU only. On macOS, either use `-exec stat -f '%z %N' {} +` or
  pipe `-print0` into `xargs -0`.
- `-regex` uses a BSD regular expression on macOS. Add `-E` before the
  expression for the extended dialect. GNU uses
  `-regextype posix-extended` instead, and `-E` there means something else.
- `-newermt` and the relative date tests are GNU only. Use `-newer` with a
  reference file, or compute the cutoff and compare timestamps yourself.
- `-delete` exists on both and is equally final.
- `-perm` accepts symbolic modes on both, with small differences in how a
  leading `-` is read. Test a permission expression before you rely on it.

### zsh versus bash

The shell only matters for the expression's quoting.

- Always quote the pattern in `-name`, `-iname` and `-path`. In zsh an unquoted
  `*.md` that matches nothing stops the command with `no matches found`; in bash
  the literal text reaches `find`, which then finds nothing. Quoting makes both
  behave the same way.
- An exclamation mark starts history expansion in an interactive zsh and bash,
  so `find . ! -name '*.md'` can fail when typed. Write `find . -not -name
  '*.md'`, or wrap the whole expression in single quotes where possible.
- Braces in `{}` are safe unquoted, but `{} +` must be passed as two separate
  arguments, exactly as written.

## Common mistakes and safety

- `find . -name *.log` without quotes usually searches for a single file name
  that the shell already expanded, or fails to expand and searches for the
  literal string. Quote the pattern.
- `-delete` and `-exec rm {} +` are irreversible and skip the trash. They have no
  confirmation step and they follow the expression you wrote, including a typo in
  the starting path. Run the same expression with `-print` first.
- `find / -name something` reads every readable directory on the disk, takes a
  long time and prints permission errors. Start from a narrower path. Add `2>
  /dev/null` only when you are sure you do not need the errors.
- A `-prune` branch that is missing `-print` silently prints nothing, which looks
  like `find` is broken. The `-o` expression in the example above is the pattern
  to copy.
- `find . -exec cmd {} \\;` starts one process per file. On a big tree it is slow;
  `+` is usually what you want.
- Deleting with `-delete` on a network volume or an external disk still deletes
  for real. Keep the first run to a temporary directory.

## Related commands

- [grep](grep.md) to search inside the files that `find` selects
- [xargs](xargs.md) to build commands from `-print0` output
- [mdfind](mdfind.md) for a fast metadata search when Spotlight has indexed the
  folder
- `stat` for sizes and timestamps in a format you choose
- `ls` when you only need one directory
