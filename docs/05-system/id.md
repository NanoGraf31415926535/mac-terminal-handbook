# id

Print the user and group identity of the current process, or of another user.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
id [user]
id -u [-n] [user]
id -g [-n] [user]
id -G [-n] [user]
id -p [user]
id -P [user]
```

With no arguments, `id` prints the numeric user ID, the numeric group ID, the
group names, and the effective IDs when they differ from the real ones. A user
name or numeric ID as the argument prints that account's details instead.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-u` | Print the effective user ID as a number. |
| `-g` | Print the effective group ID as a number. |
| `-G` | Print every group ID the user belongs to. |
| `-n` | Print the name instead of the number, with `-u`, `-g` or `-G`. |
| `-r` | Use the real ID instead of the effective ID, with `-u` or `-g`. |
| `-p` | Print a readable summary with labels. |
| `-P` | Print the account as a line in the password file format. |

`-u -n` prints the short user name, and `-G -n` prints the group names. The
flags can be combined into one word, as in `-un` and `-Gn`.

## Examples

### 1. The full identity

```sh
id
```

```text
uid=501(alex) gid=20(staff) groups=20(staff),12(everyone),61(localaccounts),...
```

The `uid` and `gid` are the real IDs. The group list is long on macOS because
every account belongs to several system groups. The exact list depends on the
account.

### 2. The numbers for a script

```sh
uid=$(id -u)
if [ "$uid" -eq 0 ]; then
  echo "running as root"
fi
```

`id -u` prints only the number, with no label. Comparing it with `0` is the
reliable test for root. Comparing the user name with `root` works on macOS but
depends on the name rather than the ID.

### 3. The user name and group names

```sh
id -un
id -Gn
```

`id -un` is the same answer as [whoami](whoami.md). `id -Gn` prints the group
names on one line, separated by spaces, which is easier to read than the `id`
output. Use `id -Gn user` to check another account's groups.

### 4. Another user

```sh
id _www
```

```text
uid=70(_www) gid=70(_www) groups=70(_www),12(everyone),...
```

This reads the account record and needs no special rights. The `_www` account
is the web server user on macOS, and the leading underscore marks it as a
system account that does not log in.

### 5. The password file style line

```sh
id -P "$(id -un)"
```

Prints one line in the colon separated format of `/etc/passwd`, with the name,
the password placeholder, the numeric ID, the group ID, the full name, the home
directory and the shell. macOS does not store local accounts in `/etc/passwd`,
so this is a convenient summary rather than a copy of a file.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Effective user name | `id -un` | `id -un` |
| All group names | `id -Gn` | `id -Gn` |
| Readable summary | `id -p` | `id` |
| Password file line | `id -P` | not available |
| Security context | not available | `id -Z` on SELinux systems |

The common flags `-u`, `-g`, `-G`, `-n` and `-r` exist on both. GNU `id` adds
`-Z` for the SELinux context, which has no meaning on macOS. macOS adds `-A`
and `-M` for audit and mandatory access control details; those are for
debugging and are not needed for everyday use.

### zsh versus bash

`id` is a program, so both shells print the same values. `$(id -u)` is safe in
both. Do not confuse the command with the shell's own `$UID` variable, which is
set by bash and zsh at startup and can be read without running a program.

## Common mistakes and safety

- `id` with no argument shows the real IDs. In a setuid program the effective
  IDs can differ, which is why `-u` and `-r` exist. Use `-u` when the question
  is about permissions.
- `id -G` prints numbers unless you add `-n`. A list of numbers is hard to read
  and easy to misread as user IDs.
- A user can belong to a group without that group appearing in the login
  session until the next login. Compare `id -Gn` with the group membership
  record when a permission change seems not to apply.
- `id` on a network account can be slow or can fail when the directory service
  is unreachable. That is a sign of the directory, not of a broken `id`.
- `id` is read only. Looking up another account needs no `sudo`; changing an
  account does.

## Related commands

- [whoami](whoami.md) for just the user name.
- [env](env.md) and [printenv](printenv.md) for the environment variables.
- [ps](ps.md) for the user column of running processes.
- [groups](https://ss64.com/mac/groups.html) for the older group listing
  (external link).
- [manual checks](../manual-checks.md) for checks that need a real Mac.
