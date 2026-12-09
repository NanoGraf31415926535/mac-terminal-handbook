# chown

Change the owner of files and directories.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
chown [options] owner file ...
chown [options] owner:group file ...
chown -R [options] owner:group directory
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-R` | Recurse into directories. |
| `-h` | If the argument is a symbolic link, change the link, not its target. |
| `-L` | Follow symbolic links and change the targets. |
| `-P` | Do not follow symbolic links. This is the default. |
| `-v` | Print each change as it is made. |
| `-f` | Do not report files that could not be changed. |

## Examples

### 1. Set the owner to yourself

```sh
chown "$(id -un)" notes.txt
```

Changing a file to the user who already owns it succeeds and changes nothing.
This form is useful when a file was created by another account and you have the
rights to take it back.

### 2. Set owner and group together

```sh
chown you:staff project/
```

The colon separates user and group. On macOS the default group for a normal user
is `staff`, which you can check with `id -gn`. Writing `chown you project/` sets
only the owner and leaves the group alone.

### 3. Take ownership of a copied tree

```sh
sudo chown -R "$(id -un):$(id -gn)" /Volumes/Backup/project
```

This is the usual fix after copying files from another Mac or restoring a backup
as root. It needs `sudo` because the files belong to someone else. Run it on the
smallest directory that needs it, never on a home directory or a volume root.

### 4. Give a file to another user

```sh
sudo chown colleague report.pdf
```

Only root can give a file away. A normal user can change the group of a file to a
group they belong to, but not the owner. The user name must exist, or you get
`chown: colleague: illegal user name`.

### 5. Change the link, not its target

```sh
chown -h you:staff link-to-log
```

Without `-h`, `chown` follows the link and changes the target, which can be a
system file. With `-h` it changes the link's own ownership, which is mostly a
record and has little effect on access.

### 6. Check the result

```sh
ls -l notes.txt
```

The third and fourth columns are owner and group. If they did not change, the
command reported an error, usually a missing `sudo` or an unknown user.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Set owner and group | `chown user:group file` | `chown user:group file` |
| Set only the group | `chown :group file` | `chown :group file` |
| Copy ownership from a file | not available | `chown --reference=ref file` |
| Change only if it matches | not available | `chown --from=old new file` |
| Report only actual changes | `chown -v` prints changes | `chown -c` prints changes, `-v` prints everything |

The macOS manual notes that the historic `user.group` form is still accepted.
Prefer the colon, which works on both systems and is unambiguous.

### zsh versus bash

The program is the same. What differs is how easy it is to build a dangerous
argument:

- `chown -R you *` is expanded by the shell before `chown` runs. Hidden files are
  not included, and in zsh an empty match stops the command.
- Command substitution such as `chown -R "$(id -un)" "$dir"` is safer than typing
  a name, and quoting keeps a path with spaces in one piece.

## Common mistakes and safety

- **`chown -R` on the wrong directory.** Changing ownership of everything under
  your home, or worse under `/`, breaks applications and can leave you unable to
  log in. Check `pwd` and the path, and prefer a specific folder.
- **Using `sudo` to fix a permission problem you do not understand.** A file owned
  by root in your home directory is usually a sign that an earlier `sudo` command
  created it. Fix that file, not the whole tree.
- **System Integrity Protection.** SIP stops even root from changing ownership of
  protected paths such as `/System` and most of `/usr`. A `sudo chown` there fails,
  which is intended.
- **External disks.** macOS can ignore ownership on a volume, so ownership changes
  there appear to do nothing. Check Get Info in Finder and the `nobrowse` and
  `ignore ownership` options before concluding the command failed.
- **App bundles.** Changing ownership inside an application bundle can stop it
  launching or break code signing. Repair permissions with the installer instead.
- **Home folders.** Do not `chown -R` another user's home to yourself. Their apps
  and keychain will stop working, and the fix is not obvious.
- **`chown` does not change permissions.** After taking ownership, you may still
  need `chmod` to read or write the file.

## Related commands

- [chgrp](chgrp.md) to change only the group.
- [chmod](chmod.md) for the permission bits.
- [ls](../01-navigation/ls.md) with `-l` to read owner and group.
- [id](../05-system/id.md) for the user and group IDs, and `id -Gn` for the groups
you belong to.
- [cp](cp.md) with `-p` to keep ownership when copying as root.
