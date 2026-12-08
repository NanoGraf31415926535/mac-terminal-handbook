# dirname

Print the directory part of a path, with the last component removed.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
dirname path [path ...]
```

## Common flags and options

The Apple version has no options. It takes one or more paths and prints one line
for each. GNU adds `-z` for null separated output; macOS does not have that flag.

| Flag | What it does |
| --- | --- |
| (no flag) | Print the directory part of each path. |
| `-z` | GNU only: end each result with a null byte. |

Older macOS releases accepted only one path. Current releases accept several
(unverified for each release).

## Examples

### 1. Take the directory from a full path

```sh
dirname /Users/you/Documents/notes.txt
```

The output is `/Users/you/Documents`. The last component is removed and any
trailing slash with it.

### 2. See what a bare file name gives

```sh
dirname notes.txt
```

The output is `.`, meaning the current directory. This surprises people who
expect an empty line. `.` is the correct answer, because the file is in the
current directory.

### 3. Walk up from a path

```sh
dirname /a/b/c/d.txt
dirname "$(dirname /a/b/c/d.txt)"
```

The first prints `/a/b/c` and the second prints `/a/b`. Nesting the call is a
readable way to go up more than one level when you already have the path.

### 4. Move to a script's own directory

```sh
cd "$(dirname "$0")" || exit 1
```

This is the standard first line of a script that reads files stored next to it.
`$0` is the path the script was started with, and `dirname` turns it into a
directory. The `|| exit 1` stops the script if that directory is gone.

### 5. Use it on several paths

```sh
dirname /tmp/one.txt /tmp/two.txt
```

Two lines come out: `/tmp` and `/tmp`. On an older system that accepts only one
path, call it once per path.

## Variations

### macOS (BSD) versus GNU/Linux

Both versions follow the POSIX rules for the plain form, including the `.` result
for a name with no slash and the `/` result for the root. GNU adds `-z` and
`--help` and `--version`, none of which the Apple version has. The handling of
trailing slashes is the same on both: `dirname /a/b/` prints `/a`.

### zsh versus bash

`dirname` is a program, so the result does not depend on the shell. Quoting is
the only difference worth knowing: an unquoted empty variable disappears in zsh
and stays as an empty argument in bash, so write `"$(dirname "$path")"` with the
quotes in both.

Command substitution strips trailing newlines from the result. A directory name
that ends with a newline is therefore lost, which is one more reason to avoid
loops that read names line by line.

## Common mistakes and safety

- Treating `.` as an error. It means the current directory and is the correct
  answer for a bare file name.
- Using `dirname` to get the parent of a directory. `dirname /a/b` prints `/a`,
  which is the parent. `dirname /a/b/` also prints `/a`, not `/a/b`, which is a
  common source of off by one mistakes when you meant the directory itself.
- Assuming the result is an absolute path. `dirname` does no resolution, so a
  relative input gives a relative output. Follow it with `cd ... && pwd -P` when
  you need an absolute path.
- Splitting paths on `/` with `cut` or `awk` instead. Those break on repeated
  slashes and on paths that begin with `/`. `dirname` handles both.
- Putting `dirname` in a loop over `ls` output. Use `find` with `-print0` when
  names may contain spaces or newlines.

## Related commands

- [basename](basename.md) for the last component of the same path.
- [cd](cd.md) to move into the directory you just extracted.
- [pwd](pwd.md) and [realpath](realpath.md) to make the result absolute.
- [find](../04-search/find.md) to walk a tree without splitting strings.
