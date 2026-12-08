# git branch

List, create, rename and delete branches, which are names for commits that move
as you work.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that
ships with macOS 14. The commands were not run on a Mac in this environment;
flags and output come from the Git 2.39 documentation and the macOS 14 manual
pages. Anything that needs a remote, a credential or a real Mac is marked
unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git branch
git branch new-name
git branch -m old-name new-name
git branch -d old-name
```

A branch is a pointer to one commit. `git branch` with no argument lists the
local branches and puts a `*` next to the one you are on. Creating a branch
writes a new name at the current commit and does not move you to it. Moving
between branches is the job of
[git switch and git checkout](switch-and-checkout.md), which is a common source
of confusion: `git branch feature` creates the name, `git switch feature` goes
there.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-a` | List local and remote tracking branches. |
| `-r` | List remote tracking branches only. |
| `-v` | List with the short hash and the subject of the last commit. |
| `-vv` | Also show the upstream branch and how far ahead or behind it is. |
| `--show-current` | Print the name of the current branch, and nothing else. |
| `--merged` | List branches already contained in the current branch. |
| `--no-merged` | List branches not yet merged, which is the safe check before a delete. |
| `-m` | Rename a branch. `-M` renames even when the new name exists. |
| `-c` | Copy a branch under a new name. |
| `-d` | Delete a branch that is already merged. |
| `-D` | Delete a branch whatever its state. |
| `-u upstream` | Set the upstream branch for tracking. |

## Examples

### 1. List the branches

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git branch
git branch -vv
```

This runs in a throwaway repository inside a temporary directory, so nothing
outside it is touched. The plain listing shows one line, `* main`. `-vv` adds the
short hash, the subject and the upstream, which is empty here because there is
no remote.

### 2. Create a branch and see where it points

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git branch feature
git branch -v
git switch feature
git branch --show-current
```

`git branch feature` creates the name at the same commit as `main`, so both
branches point to one commit and the working tree does not change. `git switch
feature` is the step that moves you. A new branch made this way is a full copy
of the history so far, with no extra space used.

### 3. Rename a branch

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git branch draft
git branch -m draft notes
git branch
```

`-m` renames the branch in place, and with the current branch named, it renames
that branch. The old name is gone and the commits are the same commits. A rename
does not touch the remote: if the branch was already pushed, the remote still has
the old name until you push the new one and delete the old one, and you should
ask before you do that on a shared branch.

### 4. Delete a branch that is merged

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git switch -c feature
printf 'two\n' >> notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add second line"
git switch main
git merge --no-ff --no-edit feature
git branch -d feature
git branch
```

This runs in a temporary directory. After the merge, `feature` is contained in
`main`, so `-d` deletes the name without complaint. The commits stay: they are
now reachable from `main`, and the branch name was only a pointer to the last of
them.

### 5. The `-D` danger, and the check before it

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git switch -c feature
printf 'two\n' >> notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add second line"
git switch main
git branch --no-merged
git branch -d feature
git branch -D feature
```

The first delete fails, because `feature` holds a commit that `main` does not
have, and Git prints the hash it would orphan. `--no-merged` lists exactly those
branches, which is the check to run first. `-D` deletes anyway. The commit is
then not reachable from any branch or tag.

It is not gone at once: Git keeps it in the reflog, and `git switch -c feature
<hash>` can bring the name back for a while. The default expiry is 90 days for
reachable entries and 30 days for unreachable ones, and a `git gc` can remove
the objects after that. Treat `-D` as a delete, not as a pause.

## Variations

### macOS (BSD) versus GNU/Linux

Git is not a BSD tool or a GNU tool, so `git branch` behaves the same on macOS and
on Linux.

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Git build | Apple Git 2.39 | the distribution package |
| Default branch name | `master`, with a hint, unless `init.defaultBranch` is set | the same rule, and newer systems often preconfigure `main` |
| Listing layout | one name per line, or in columns if `column.ui` is set | the same |
| Name case | `Feature` and `feature` can collide on APFS | they are different names on a case sensitive file system |

The case rule is the one that bites on macOS: a branch rename that only changes
case can be refused or confused. Use a name that differs by more than case.
Unverified on macOS 14: the exact error text for a case only rename, because it
depends on the volume format.

### zsh versus bash

`git branch` is a program, so both shells pass the same arguments. Points that
matter:

- Quote a branch name with a space or a special character, and prefer names with
  slashes and hyphens such as `feature/login-fix`. Slashes are allowed and are
  used as folders under `.git/refs/heads`.
- In zsh, an unquoted glob that matches nothing stops the command, and a `*` in
  a name you pass would be expanded by the shell first.
- `git branch -a` output marks remote branches as `remotes/origin/main`. That
  name is not a local branch, and `git branch -d remotes/origin/main` fails.
  Delete a remote branch through [push](push.md), not here.

## Common mistakes and safety

- **Expecting `git branch name` to move you.** It does not. Use
  [git switch](switch-and-checkout.md) after it, or `git switch -c name` to do
  both at once.
- **`git branch -D` on a branch with work.** The commits become unreachable. Read
  the hash Git printed, and recover it with `git switch -c name <hash>` if it
  was a mistake, before a garbage collection runs.
- **Deleting a shared branch.** Deleting it locally is harmless, but deleting it
  on the remote removes the name for everyone and can lose the reference others
  use. Ask first.
- **Renaming a pushed branch.** The remote keeps the old name, the upstream
  setting is lost, and the next push creates a second branch. Set the upstream
  again with `git branch -u origin/new-name`.
- **Working on `main` by habit.** The first line of `git status` names the
  branch. Check it before you commit, so work for a change does not land on the
  shared branch by accident.
- **A branch name that shadows a file or a tag.** Git refuses names that would be
  ambiguous. Pick another name rather than forcing it with `-M`.
- **Deleting a branch as a way to undo.** The name goes, not the commit. To undo
  a commit that is already shared, read
  [undoing changes](undoing-changes.md).

## Related commands

- [switch-and-checkout](switch-and-checkout.md) to move between branches.
- [merge](merge.md) to bring a branch's commits into the current one.
- [log](log.md) to see the commits a branch points to.
- [remote](remote.md) for the remote side of branch names.
- [fetch-and-pull](fetch-and-pull.md) to bring remote branches into view.
- [push](push.md) to publish a branch or delete one on the remote.
- [13. Git](README.md) for the rest of this category.
