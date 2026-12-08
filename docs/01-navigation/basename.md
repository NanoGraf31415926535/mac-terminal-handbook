# basename

Print the last part of a path, with the directories removed.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
basename path [suffix]
basename -a path ... [-s suffix]
```

## Common flags and options

The plain form is POSIX and works everywhere. The two flags are available on
current macOS releases, and were not present on much older ones, so check
`man basename` if you support old systems.

| Flag | What it does |
| --- | --- |
| `-a` | Treat every argument as a path, not just the first. |
| `-s suffix` | Strip `suffix` from each path, used together with `-a`. |

The `suffix` argument in the first form is removed only if the name ends with it.

## Examples

### 1. Take the file name from a full path

```sh
basename /Users/you/Documents/notes.txt
```

The output is `notes.txt`. Everything up to the last slash is removed.

### 2. Remove a known suffix

```sh
basename report.tar.gz .gz
```

The output is `report.tar`. Only one suffix is removed, so the `.tar` part stays.
This is the behaviour you want for a file that was compressed, not for a file
with several extensions.

### 3. Strip an extension properly

```sh
name=$(basename "$file")
stem=${name%.*}
```

Parameter expansion removes everything from the last dot, which handles
`archive.tar.gz` as well. It also stays inside the shell, so it is faster than
calling `basename` in a loop over thousands of files.

### 4. Use it in a loop

```sh
for path in /tmp/one.txt /tmp/two.txt; do
  printf '%s\n' "$(basename "$path")"
done
```

The quotes matter when a name contains a space. Without them, `basename` would
receive several arguments and print only the first name in most cases.

### 5. Handle several paths with one call

```sh
basename -a /tmp/one.txt /tmp/two.txt
```

This prints `one.txt` and `two.txt`, one per line. On a system without `-a`, use
a loop as in the previous example.

### 6. Basename of a directory path

```sh
basename /Users/you/projects/handbook/
```

A trailing slash is ignored, so the output is `handbook`. This is a common way to
get the name of a project folder from a path.

## Variations

### macOS (BSD) versus GNU/Linux

- GNU `basename` supports `-a`, `-s` and `-z`, where `-z` ends each name with a
  null byte for safe piping.
- macOS `basename` supports `-a` and `-s` on current releases. It does not have a
  null separated mode.
- With no options, both print the last component of the first path, and both
  accept a suffix argument.
- `basename ""` prints an empty line and exits 0 on GNU. Do not depend on the
  exit status of the empty case (unverified on macOS).

### zsh versus bash

`basename` is a program, so the output is the same in both shells. What differs
is what happens when you pass a variable that is empty or contains spaces:

- bash passes an empty argument as an empty argument, so `basename $name` with an
  empty `name` runs `basename ""`.
- zsh removes an unquoted empty variable from the command line entirely, so the
  same line runs `basename` with no argument and prints a usage message.

Quoting `"$name"` removes the difference.

## Common mistakes and safety

- Using `basename` to find a file extension. It removes exactly the suffix you
  give it, so `basename photo.jpeg .jpg` leaves `photo.jpeg` unchanged. Use
  `${name##*.}` or `${name%.*}` instead.
- Forgetting that only the first path is used without `-a`. A loop is clearer
  than remembering the flag.
- Assuming the output is a file that exists. `basename` is pure string handling
  and never checks the disk.
- Passing a path with a newline in it to a loop that reads lines. File names can
  contain newlines; use `find -print0` and `xargs -0` when that matters.
- Using `basename` on a path whose last component is `..`. It prints `..`, which
  is not a name you can use as a file.

## Related commands

- [dirname](dirname.md) for the directory part of the same path.
- [pwd](pwd.md) and [realpath](realpath.md) to turn a path into an absolute one.
- [ls](ls.md) to list the names in a directory.
- [find](../04-search/find.md) to produce the paths you feed into a loop.
