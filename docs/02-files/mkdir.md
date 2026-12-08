# mkdir

Create directories.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
mkdir [options] directory ...
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-p` | Create missing parent directories, and do not fail if the directory already exists. |
| `-m mode` | Set the permissions with an octal or symbolic mode instead of the default from `umask`. |
| `-v` | Print each directory as it is created. |

## Examples

### 1. Create one directory

```sh
mkdir notes
```

The new directory gets the permissions allowed by your `umask`, which is usually
`755` for directories, so you can write and everyone can read and enter.

### 2. Create a nested path

```sh
mkdir -p Projects/2024/spring/reports
```

Without `-p`, this fails unless every parent already exists. With `-p`, missing
parents are created and an existing directory is not an error, which makes the
line safe to repeat in a setup script.

### 3. Create a directory only you can enter

```sh
mkdir -m 700 private
```

`700` gives the owner read, write and execute, and nothing to anyone else. Use
`750` when a group should have access. In symbolic form, macOS interprets `+`
and `-` against an initial `a=rwx`, so `mkdir -m u=rwx,go= dir` does what it
looks like. Check the result with `ls -ld private`.

### 4. Create several directories at once

```sh
mkdir -p archive/{2022,2023,2024}
```

The shell expands the braces into three names before `mkdir` runs, so this is
three arguments. In zsh, a brace that matches nothing still expands, unlike a
glob. Both shells support this form.

### 5. Create a temporary directory in a script

```sh
work=$(mktemp -d)
mkdir -p "$work/logs"
```

`mktemp -d` makes a directory with a unique name under the temporary folder, which
is safer than inventing a name that another process might already use. Remember to
remove it when the script exits, with a `trap`.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Create parents | `mkdir -p a/b/c` | `mkdir -p a/b/c` |
| Set the mode | `mkdir -m 700 dir` | `mkdir -m 700 dir`, `--mode=700` |
| Verbose | `mkdir -v dir` | `mkdir -v dir` |
| Context for SELinux | not applicable | `mkdir -Z dir` |

`mkdir` is one of the commands where the two families agree on everything a
reader is likely to use. One detail worth knowing: with `-p`, intermediate
directories get `0777` reduced by your umask, plus write and search permission
for the owner.

### zsh versus bash

The command is the same. The shell decides how the argument is built:

- An unquoted directory name with a space in it becomes two arguments in both
  shells. Quote it: `mkdir "My Notes"`.
- A brace expansion such as `mkdir dir{1,2,3}` works in both. A glob such as
  `mkdir */x` only works when something matches, and zsh reports an error when
  nothing does.

## Common mistakes and safety

- **Forgetting `-p`.** `mkdir a/b` fails when `a` does not exist. The error is
  clear, and the fix is usually to add `-p`.
- **Assuming `-p` reports an existing directory.** It exits 0 and prints nothing.
  If you need to know whether it was created, test first with `[ -d dir ]`.
- **Wrong permissions for secrets.** A plain `mkdir secrets` is readable by other
  users on the machine. Use `mkdir -m 700 secrets` for anything private.
- **Building paths from variables.** `mkdir $dir/sub` breaks when `$dir` is empty,
  because it becomes `mkdir /sub`, which needs root and lands in the wrong place.
  Quote the variable and check it is not empty first.
- **Names that look like flags.** `mkdir -archive` is read as options. Use
  `mkdir -- -archive`.
- **Case only differences.** APFS is usually case insensitive, so `mkdir Notes`
  when `notes` exists may reuse or clash with the existing directory depending on
  the volume. Pick a different name rather than relying on case.

## Related commands

- [rmdir](rmdir.md) for removing empty directories.
- [rm](rm.md) for removing a directory that is not empty.
- [touch](touch.md) for creating files.
- [cp](cp.md) and [mv](mv.md) for filling the new directory.
- [ls](../01-navigation/ls.md) for checking the result and its permissions.
