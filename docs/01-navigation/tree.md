# tree

Print a directory and its contents as an indented tree.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
tree [options] [directory ...]
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-L n` | Stop after `n` levels of depth. |
| `-d` | Show directories only. |
| `-a` | Include hidden entries, which start with a dot. |
| `-f` | Print the full path for each entry. |
| `-h` | Print human readable sizes next to files. |
| `-I pattern` | Leave out names that match the pattern. |
| `-C` | Force colour even when the output is not a terminal. |

`tree` is not part of macOS. Apple does not ship it, so a fresh Mac answers
`zsh: command not found: tree`. Install it with Homebrew first:

```sh
brew install tree
```

## Examples

### 1. Show the current directory as a tree

```sh
tree
```

The output lists each directory, then its contents indented below it, and ends
with a count of directories and files.

### 2. Limit the depth

```sh
tree -L 2
```

Two levels is usually enough to understand a project without printing every file
in `node_modules` or `.git`. This is the form to reach for in a large repository.

### 3. Show directories only

```sh
tree -d -L 3
```

Files are left out, which gives a quick map of how a project is organised.

### 4. Leave out noisy directories

```sh
tree -I '*.log'
```

The pattern is matched against each name and understands wildcards such as `*`
and `?`. Current releases also accept alternatives separated by a vertical bar,
for example `-I 'node_modules|.git'`; whether older builds do is unverified, so
test that form on your machine. Quotes are needed either way, because the shell
would expand the pattern itself.

### 5. Print full paths and sizes

```sh
tree -f -h -L 2
```

Every line gets the path from the starting directory, and files get a size such
as `4.0K`. This is useful when you want to copy a path out of the output.

## Variations

### macOS (BSD) versus GNU/Linux

There is no BSD or GNU version of `tree`, because Apple does not ship it at all.
The Homebrew formula builds the same upstream program that Linux distributions
package, so the flags match for a given version. Version differences do exist
between the 1.8 releases and the 2.x releases: options such as `--gitignore` or
JSON output are not present in older builds. Run `tree --version` and `man tree`
on your machine before relying on one of those.

On Linux, install it with your package manager, for example `apt install tree`.
On a Mac, use Homebrew as shown above.

### zsh versus bash

`tree` is a program, so the shell does not change its output. The one shell
difference is the argument: in zsh an unquoted pattern that matches nothing
stops the command with an error, so quote the `-I` pattern in both shells.

## Common mistakes and safety

- Assuming `tree` exists on a Mac you have just set up. It does not, and a script
  that calls it fails on a clean machine. Check with `command -v tree`, or fall
  back to `find . -maxdepth 2`.
- Running `tree` in a home directory or a large project without `-L`. The output
  can be enormous and slow to scroll. Start with `-L 2`.
- Parsing the output in a script. The indentation and the trailing summary are
  meant for people. Use `find` when you need a machine readable list.
- Forgetting to quote `-I` patterns with `|`, `*` or spaces, which the shell
  expands before `tree` sees them.

## Related commands

- [ls](ls.md) for one directory at a time.
- [find](../04-search/find.md) to select files rather than draw a tree.
- [pwd](pwd.md) to check where the tree starts.
- [open](open.md) to look at the same folder in Finder.
