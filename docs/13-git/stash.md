# git stash

Set your uncommitted changes aside for a moment, so you can switch branches or
pull with a clean working tree, and bring them back later.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git stash
git stash push -m "message"
git stash list
git stash show -p
git stash pop
git stash apply
git stash drop
git stash clear
```

A stash saves your tracked changes as a commit that no branch points at, then
restores the working tree to the last commit, so the files look as they did after
your last commit. The saved entry stays in the repository, in `refs/stash`,
until you drop it.

Plain `git stash` is the same as `git stash push`. The stash belongs to one
repository on one Mac: it is never pushed, never fetched, and it is not a
backup. A branch, a commit or a copy of the folder is a backup.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `push` | Save the current changes and clean the working tree. The default subcommand. |
| `-m "message"` | Give the entry a description, which `git stash list` shows. |
| `-u`, `--include-untracked` | Also stash files Git was not tracking yet. |
| `-a`, `--all` | Also stash ignored files. Rarely what you want. |
| `list` | List the entries, newest first, as `stash@{0}`, `stash@{1}` and so on. |
| `show` | Show the summary of the newest entry. `-p` shows the patch. |
| `apply` | Put the changes back and keep the entry. |
| `pop` | Put the changes back and drop the entry. |
| `drop` | Delete one entry, for example `git stash drop 'stash@{0}'`. |
| `clear` | Delete every entry. It asks nothing. |

`git stash show -p 'stash@{1}'` reads an older entry. Every subcommand that takes
an entry accepts that name, so `apply`, `pop`, `drop` and `show` can all work on
one particular stash instead of the newest.

## Examples

### 1. Set changes aside and confirm the tree is clean

```sh
cd "$(mktemp -d)"
git init demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
printf 'changed\n' >> notes.txt
git stash
git status -sb
cat notes.txt
```

This runs in a temporary directory, in a throwaway repository, so nothing
outside it is touched. The stash prints `Saved working directory and index
state`, the status shows a clean tree, and `notes.txt` holds the committed
content again: your change is in the stash, not in the file.

### 2. Give the entry a message and read it back

```sh
cd "$(mktemp -d)"
git init demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
printf 'changed\n' >> notes.txt
git stash push -m "notes edit"
git stash list
git stash show -p
```

The list shows one line with `stash@{0}`, the branch name and the message.
`show -p` prints the diff, which is the same view as [diff](diff.md) but for the
stashed change. Do this before you pop when the stash is old and you have
forgotten what is in it.

### 3. Bring the changes back

```sh
cd "$(mktemp -d)"
git init demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
printf 'changed\n' >> notes.txt
git stash
git stash apply
git stash list
git stash drop 'stash@{0}'
git stash clear
```

`apply` restores the files and keeps the entry, so `git stash list` still shows
it and you can drop it once you are happy. `git stash pop` does both steps at
once. Prefer `apply` when the restore might conflict or when you are unsure: a
pop that conflicts leaves the entry in place, but a pop that succeeds removes
your only copy of that work. `drop` removes one entry and `clear` removes them
all, and neither asks for confirmation.

### 4. Include a file that is not tracked yet

```sh
cd "$(mktemp -d)"
git init demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
printf 'draft\n' > draft.txt
git status --short
git stash push -u -m "notes and draft"
git status --short
git stash pop
git status --short
```

Plain `git stash` leaves untracked files alone, so `draft.txt` stays visible and
the tree is not clean. `-u` puts it in the stash as well. The three status
commands show `?? draft.txt` before, nothing in the middle, and `?? draft.txt`
again after the pop.

### 5. Use a stash so a pull can run

```sh
cd "$(mktemp -d)"
git init --bare --initial-branch=main origin.git
git clone origin.git alice
git clone origin.git bob
cd alice
printf 'one\ntwo\nthree\n' > notes.txt
git add notes.txt
git -c user.name=Alice -c user.email=alice@example.com commit -m "Add notes"
git push -u origin main
cd ../bob
git pull --ff-only
printf 'one\ntwo\nthree from bob\n' > notes.txt
cd ../alice
printf 'one from alice\ntwo\nthree\n' > notes.txt
git -c user.name=Alice -c user.email=alice@example.com commit -am "Change the first line"
git push
cd ../bob
git pull --ff-only
git stash
git pull --ff-only
git stash pop
cat notes.txt
```

This is the everyday reason for a stash. Bob has an uncommitted edit to
`notes.txt`, and Alice's commit touches the same file, so the pull refuses with
a message about local changes that would be overwritten. `git stash` saves Bob's
edit and cleans the tree, the pull then fast-forwards, and `git stash pop` puts
the edit back. The final `cat` shows both lines: Alice's first line and Bob's
third line. If the pop conflicts, Git lists the files and keeps the entry in the
list, so nothing is lost.

## Variations

### macOS (BSD) versus GNU/Linux

Git is the same program on both systems, and the stash commands are identical.
The differences are in what Git stores and in the file system:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Where a stash lives | `.git/refs/stash` and `.git/logs/refs/stash` | The same files |
| File name case | APFS is case insensitive by default | Often case sensitive |
| Line endings | `core.autocrlf` is unset by default | Some installs set it to `true` |
| File modes | The executable bit is stored and restored | The same, on a file system that has it |

The case and line ending rows are where a stash can surprise you: a file whose
name differs only in case from another, or a file rewritten with different line
endings, can look changed after a pop on one system and not on the other.

### zsh versus bash

`git stash` takes the same arguments in both shells. One habit removes the only
real difference:

- Quote the entry name: `git stash drop 'stash@{0}'`. The braces are special to
  zsh brace expansion when they hold a comma or a range, so the plain form
  usually works, but the quoted form is right in both shells and cannot be read
  as a pattern.
- Both shells keep the command in history. That is harmless here, because a
  stash message is not a secret, but the habit is worth keeping.
- Pipe the list when you want to read it: `git stash list | less` works the same
  in both shells.

## Common mistakes and safety

- **Treating a stash as a backup.** It lives in one repository on one machine,
  and `git stash clear` removes every entry without a prompt. Push a branch, or
  commit on a temporary branch, for anything you would be sorry to lose.
- **Stashing instead of committing for days.** A stash is hard to find later and
  is not part of any branch, so it does not travel with a clone or a push. Use a
  branch for work that lasts.
- **Popping a second time.** After a successful pop the entry is gone. The
  changes are in the working tree only, so a `git checkout` or a reset can lose
  them. `apply` is the safer form when in doubt.
- **Expecting untracked files to be included.** They are not, without `-u`. A
  pull can still refuse because of them, and the status shows them as `??`.
- **`-a` by accident.** It stashes ignored files too, such as build output, and
  a pop then puts them back over whatever exists. Use `-u` when you need
  untracked files, and leave `-a` alone.
- **Dropping the wrong entry.** The list numbers entries from zero, newest
  first, and the numbers shift after every drop. Read `git stash list` again
  rather than reusing `stash@{1}` from an earlier output.
- **A conflict on pop.** The files are left with conflict markers and the entry
  stays in the list. Resolve the file, then `git add` it and drop the entry
  yourself. Read [merge](merge.md) for the conflict markers.
- **Stashing a secret.** A stash is stored in the repository like a commit, so a
  token stashed by accident is still there. Never put a personal access token in
  a file you stash, a commit, a script or a chat.

## Related commands

- [commit](commit.md) for the permanent way to save work, and [status](status.md)
  with [diff](diff.md) to see what a stash would hold.
- [fetch-and-pull](fetch-and-pull.md) for the pull that a stash makes possible,
  and [switch-and-checkout](switch-and-checkout.md) for the other command that
  needs a clean tree.
- [undoing-changes](undoing-changes.md) for restore, revert and reset.
- [branch](branch.md) for the alternative to a stash: a throwaway branch.
- [git cheatsheet](../cheatsheets/13-git.md) for the one screen version.
- [the category index](README.md) for the rest of this category.
- [manual checks](../manual-checks.md) for what needs a real remote.
