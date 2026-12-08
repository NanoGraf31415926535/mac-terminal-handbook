# Undoing changes in Git

The safe order of the tools for taking a change back, from the file you have not
committed to the commit other people already have.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git restore <file>
git restore --staged <file>
git reset --soft HEAD~1
git reset --hard HEAD
git revert --no-edit <commit>
git clean -n
git reflog
```

The first question is always the same: has anyone else got this commit? A
change that was never committed is yours alone and is safe to throw away. A
commit that was pushed is shared, and the way to undo it is `git revert`, which
adds a new commit instead of moving history.

## Common flags and options

| Form | What it does |
| --- | --- |
| `git restore <file>` | Drop uncommitted changes in that file. No undo. |
| `git restore --staged <file>` | Unstage the file, keep the content on disk. |
| `git reset --soft HEAD~1` | Undo the last commit, keep the changes staged. |
| `git reset HEAD~1` | Undo the last commit, keep the changes unstaged. This is `--mixed`. |
| `git reset --hard HEAD~1` | Undo the last commit and throw the changes away. No undo. |
| `git revert <commit>` | Make a new commit that reverses an earlier one. |
| `git clean -n` | List the untracked files that `-f` would delete. |
| `git clean -f -d` | Delete untracked files and folders. No undo. |
| `git reflog` | The list of where HEAD has been, for finding a lost commit. |

`git reset` moves the branch pointer. With `--soft` the index and the working
tree stay as they are, so the change looks staged. `--mixed` is the default: it
moves the index too, so the change looks unstaged. `--hard` moves the working
tree as well and there is no copy left.

## Examples

### 1. Undo work that was never committed

```sh
cd "$(mktemp -d)"
git init demo
cd demo
git config user.name Demo
git config user.email demo@example.com
printf 'one\n' > notes.txt
git add notes.txt
git commit -m 'Add notes'
printf 'two\n' >> notes.txt
git commit -am 'Add a second line'
printf 'draft\n' > notes.txt
git restore notes.txt
printf 'draft\n' > notes.txt
git add notes.txt
git restore --staged notes.txt
git status --short
```

This runs inside a temporary directory, and the repository is a throwaway, so
nothing outside it is touched. The first `restore` drops the edit, so
`notes.txt` holds `two` again. The second pair stages the edit and then unstages
it. `git status --short` prints ` M notes.txt`: modified, not staged. The file
on disk still has `draft`.

### 2. Undo the last commit and keep the change staged

```sh
git add notes.txt
git commit -m 'Add a draft'
git reset --soft HEAD~1
git status --short
git log --oneline
```

The commit is gone from the branch and the change is staged, which `git status
--short` shows as `M  notes.txt` with the letter in the first column. Run `git
commit` again to make the commit once more, or `git restore --staged notes.txt`
to unstage it. Nothing is lost in this step.

### 3. Undo the last commit and keep the change unstaged

```sh
git commit -m 'Add a draft'
git reset HEAD~1
git status --short
```

`git reset HEAD~1` is the same as `git reset --mixed HEAD~1`. The commit is
gone, the index matches the new HEAD, and the file on disk still has your edit,
so the change shows as unstaged. This is the form people used to write as `git
reset HEAD -- .` when they wanted to unstage everything.

### 4. Throw the change away with `--hard`

```sh
printf 'rough notes\n' > notes.txt
git status --short
git reset --hard HEAD
cat notes.txt
git status --short
```

`--hard` resets the index and the working tree to HEAD, so the edit is gone and
`cat` shows the file back at `one` then `two`. There is no undo for this: the
file was never committed, so
nothing in Git holds a copy. `git reflog` will not help. Think of `--hard` as
delete, and read `git diff` before you type it.

Two details: `--hard` does not remove untracked files, which stay in the folder,
and `git reset --hard origin/main` moves your branch to a remote branch, which
throws away every local commit that is not on it.

### 5. Undo a commit that other people already have

```sh
git log --oneline
git revert --no-edit HEAD
cat notes.txt
git log --oneline
```

`git revert` reads the commit, works out the change it made, and commits the
reverse. The output names the new commit, for example `Revert "Add a second
line"`. History moves forward, so anyone who has pulled the branch can pull
again and get the undo without a force push. `--no-edit` keeps the suggested
message instead of opening an editor. To undo an older commit, give its hash
instead of `HEAD`.

Reverting a merge commit needs the parent to keep: `git revert -m 1 <hash>`
keeps the side the merge was made on. Unverified: the exact behaviour of a
later re-merge after reverting a merge, which depends on the Git version and on
what changed in between.

### 6. See what `git clean` would delete

```sh
printf 'scratch\n' > scratch.txt
mkdir -p junk
printf 'x\n' > junk/x.txt
git clean -n
git clean -nd
```

`-n` lists and deletes nothing. `-d` adds folders to the list. The output is one
line per path, for example `Would remove scratch.txt` and `Would remove
junk/`. Run `git status` first: a file you forgot to add is untracked, and
`git clean -f` deletes it with no copy left anywhere. There is no undo for
`-f`, so always read the `-n` list.

### 7. Find a commit you dropped

```sh
printf 'three\n' >> notes.txt
git commit -am 'Add a third line'
git reset --hard HEAD~1
git log --oneline
git reflog
git switch -c rescue 'HEAD@{1}'
cat notes.txt
```

This runs in the throwaway repository. After the hard reset the log no longer
mentions `Add a third line`, and `cat` shows the file without it. `git reflog`
lists every position HEAD has had, newest first, and the entry labelled `commit:
Add a third line` names the hash. `git switch -c rescue 'HEAD@{1}'` starts a
branch at that entry, and `cat` then shows `one` and `three` again.

The reflog is local. It is not pushed, it does not exist on the remote, and it
expires: the default is 90 days for entries that are still reachable and 30 days
for the ones that are not. A `git gc` after that can remove the commits
themselves. Treat the reflog as a rescue for today, not as a backup.

## Variations

### macOS (BSD) versus GNU/Linux

Git behaves the same way on both systems. The differences are in the version and
in the files:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Version | 2.39 (Apple Git) | depends on the distribution |
| `git restore` and `git switch` | present, added in 2.23 | present on any recent release |
| Default file system | APFS, case insensitive | usually case sensitive |
| Line endings | `core.autocrlf` is unset by default | often set for Windows shares |

A case insensitive disk matters when you restore a file: `git restore
Notes.TXT` finds `notes.txt` on macOS and fails on Linux. Unverified: the exact
matching rule for each macOS volume, because it follows the volume format.

Line endings can make a file look changed after a restore. If `git diff` shows
every line as changed and the text looks identical, read
[diff](diff.md) and check `git config core.autocrlf`.

### zsh versus bash

The commands are the same. The quoting around them differs in one place that
matters here:

- `HEAD@{1}` braces are expanded by zsh in some patterns, such as `{1..3}`, and
  a single number is left alone. Quote it as `'HEAD@{1}'` in a script so both
  shells pass the text through unchanged.
- `git clean -n` and `-f` take no file arguments in the examples above. A glob
  such as `git clean -f *.log` is expanded by the shell first, and zsh stops
  with `no matches found` when nothing matches, where bash passes the literal
  pattern and Git then reports a path that does not exist.
- In an interactive bash session, `!` starts history expansion, so a message
  such as `git revert HEAD -m 'undo!'` is awkward to type. Use single quotes,
  which also stop history expansion in bash.

## Common mistakes and safety

- **`git reset --hard` on work you wanted.** The change is gone, and no command
  brings back a file that was never committed. Run `git diff` and `git status`
  first, and use `git stash` when you only want the change out of the way.
- **Undoing a shared commit by resetting and force pushing.** That rewrites
  history for everyone who pulled. Use `git revert`, which adds a commit, and
  read [push](push.md) before you use `--force`.
- **Undoing a merge with `git reset --hard`.** On a shared branch this rewrites
  the merge for other people. `git revert -m 1 <merge>` is the form that keeps
  history intact.
- **`git reset` on the wrong branch.** It moves the branch you are on, not the
  one you named in the commit. Check `git status` for the branch name first.
- **`git clean -f` in a folder with new files.** Files you have not added yet
  are untracked, and `-f` deletes them. `git clean -n` costs nothing and shows
  the list.
- **`git restore` instead of `git restore --staged`.** Without `--staged` the
  edit on disk goes away. With it, the edit stays and only the index changes.
- **Waiting too long for the reflog.** A lost commit is easy to find today and
  may be gone after the entries expire and a cleanup runs.
- **Copying a hash from a chat or a note you do not trust.** Check it with `git
  show <hash>` and read the commit before you put it back on a branch.

## Related commands

- [switch-and-checkout](switch-and-checkout.md) for `git switch` and the file
  forms of `git restore` in more detail.
- [commit](commit.md) for what a commit holds and when to make one.
- [log](log.md) to find the commit you want to revert.
- [push](push.md) for why a force push can destroy other people's work.
- [stash](stash.md) to put a change aside instead of deleting it.
- [status](status.md) and [diff](diff.md) to read before you undo.
- [git cheatsheet](../cheatsheets/13-git.md) for the one screen version.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
