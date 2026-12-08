# whereis

Look for a program's binary, manual page and source in a fixed set of standard
directories.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md). The Apple
version behaves quite differently from the Linux one.

`whereis` does not read `PATH`. It searches a list of directories built into the
program, which on macOS means the system locations such as `/usr/bin` and
`/usr/share/man`. That makes it useful for finding system tools and misleading
for anything you installed yourself, such as a Homebrew package in
`/opt/homebrew/bin`.

## Syntax

```sh
whereis name ...
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-b` | Search only the directories that hold binaries. Unverified on macOS 14. |
| `-m` | Search only for manual pages. Unverified on macOS 14. |
| `-s` | Search only for source files. Unverified on macOS 14. |

The Apple build accepts a smaller set of options than the GNU one, and some
releases appear to ignore the options. Run `man whereis` on your own machine
before you depend on a flag, and treat the output as a hint rather than as an
authority.

## Examples

### 1. Find a system command

```sh
whereis grep
```

Prints the path or paths it found in the standard directories. The exact format,
whether the name is repeated and whether manual page paths are included, has
changed between releases, which is why this page marks it unverified. Compare the
output with `which grep` to see the difference between a fixed search and a
`PATH` search.

### 2. Look for a Homebrew tool

```sh
whereis brew
```

This often prints nothing, even though `brew` works, because the Apple build
does not search `/opt/homebrew/bin` on Apple silicon or `/usr/local/bin` on Intel
by default (unverified which directories are in its list on macOS 14). Use
`which brew` or `command -v brew` for this question.

### 3. Compare the three answers

```sh
whereis python3
which -a python3
command -v python3
```

The three commands answer three different questions: the fixed directory
search, the `PATH` search in order, and the shell's own resolution. When they
disagree, `command -v` is the one that matches what typing the name will run.

### 4. Check for a manual page

```sh
whereis -m grep
```

If it prints a path under `/usr/share/man`, the manual page is installed. If it
prints nothing, try `man -w grep` before concluding the page is missing; the
`man` command knows more search paths than `whereis` does.

### 5. Use it in a script with care

```sh
if [ -n "$(whereis -b sh)" ]; then
  echo "sh is in the standard directories"
fi
```

This checks the fixed set of directories, not the user's `PATH`. For a script
that must find the command the user will actually run, use `command -v`.

## Variations

### macOS (BSD) versus GNU/Linux

The Linux `whereis`, usually from the util-linux package, searches a configured
list of directories and normally reports the binary, the manual page and the
source file with labels. It also has options such as `-B`, `-M` and `-S` to add
directories to the search, and it can be told to search `PATH` with `-u`.

The Apple version is much smaller. It finds far less, has fewer options, and does
not search Homebrew or other user installed locations. The practical result is
that a Linux tutorial's `whereis mytool` works, while the same command on macOS
prints nothing for a tool installed with Homebrew.

### zsh versus bash

`whereis` is an external program, so the shell only affects quoting and globbing:

- Quote names that contain spaces, though command names rarely do.
- In zsh, an unquoted glob that matches nothing stops the command with
  `no matches found`. This command takes names, not patterns, so there is no glob
  to expand and the point is mostly about the arguments around it.
- The output is plain text on standard output, so it pipes and redirects the same
  way in both shells.

## Common mistakes and safety

- An empty result does not mean the command is missing. It means `whereis` did
  not find it in its fixed directories. Check `command -v`, then your `PATH`.
- The output format is not stable and not labelled consistently, so parsing it in
  a script is fragile. Prefer `command -v`.
- `whereis` cannot find aliases or shell functions, because those are not files.
- `whereis` only reads directories and prints paths, so it cannot damage
  anything.

## Related commands

- [which](which.md) to search `PATH` instead of the fixed directories
- [type](type.md) to see how the shell resolves the name
- [man](man.md) to read the page once you know it exists
- [apropos](apropos.md) to search the manual descriptions instead of the paths
