# git switch, git restore and git checkout

Move between branches with `git switch`, put a file back with `git restore`, and
recognise the older `git checkout` form that many guides still show.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git switch <branch>
git switch -c <branch> [start-point]
git switch --detach <commit>
git restore <file>
git restore --staged <file>
git restore --source=<commit> <file>
```

`git switch` is about branches and `git restore` is about files. Both were added
in Git 2.23 to split the two jobs that `git checkout` used to do. If you are on
macOS 14, the Git that ships with the system has them.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-c <branch>` | Create a branch and switch to it. |
| `-C <branch>` | Create the branch, or reset an existing one to the start point. |
| `--detach [commit]` | Put HEAD on a commit instead of on a branch. |
| `-t` | With `-c`, set up tracking of a remote branch. |
| `-` | Go back to the branch you were on before. |
| `--discard-changes` | Throw away local changes to tracked files. Same as `-f`. |
| `--orphan <branch>` | Start a branch with no history. Rarely needed. |
| `--staged` (`-S`) | For `restore`: restore the copy in the index, which unstages. |
| `--source=<tree>` (`-s`) | For `restore`: take the content from a commit or branch. |
| `--worktree` (`-W`) | For `restore`: restore the file on disk. This is the default. |
| `--patch` (`-p`) | For `restore`: choose which parts of the change to drop. |
| `--ours` (`-2`), `--theirs` (`-3`) | For `restore`: pick one side of a merge conflict. |

## Examples

### 1. Switch to a branch that already exists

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
git switch -c draft
git switch master
```

This runs inside a temporary directory, and the repository is a throwaway, so
nothing outside it is touched. The two commits give the later examples a parent
commit to work with. The output of the last line is `Switched to branch
'master'`, or `Switching to branch 'master'` in older releases. The working
tree changes to match the branch. A file that exists only on the other branch
disappears from the folder, and it is still in that branch.

### 2. Create a branch and start work on it

```sh
git switch -c fix-typo
git switch -c older HEAD~1
```

Both lines work in the throwaway repository, because it now has two commits.
`-c` means create. Without a start point the branch starts at the current
commit, so `fix-typo` starts at the second commit. With a start point, the
branch starts there, so `older` starts at the first commit and the working tree
changes to match, which drops the second line from `notes.txt`.

If the name already exists, git stops with `fatal: a branch named 'fix-typo'
already exists`. Use `-C` only when you mean to reset that branch to the start
point. `-C` moves an existing branch, which is easy to do by mistake.

### 3. Go back to the previous branch

```sh
git switch -
```

The dash means the branch you came from, the same idea as `cd -` in the shell.
Here it prints `Switched to branch 'fix-typo'`. When you were on a commit
rather than a branch, the output begins `Previous HEAD position was ...` and
then names the branch. This is the quick way to bounce between two branches
while you compare them.

### 4. Look at an old commit without leaving the branch

```sh
git switch --detach HEAD~1
git switch -
```

`--detach` moves HEAD onto a commit. The output is `HEAD is now at 45f4783
Add notes`, with the hash and subject of that commit. The next line returns to
`fix-typo` and prints `Previous HEAD position was ...` first. You can read
files, run the tests, and build while detached. You are not on a branch, so a
commit you make here belongs to no branch, and the next switch leaves it behind.
Copy the hash first if you want to keep it, or run `git switch -c rescue` while
you are still detached to give the work a branch.

### 5. Throw away local edits and switch anyway

```sh
printf 'unsaved work\n' > notes.txt
git switch --discard-changes draft
```

This runs in the throwaway repository. `--discard-changes` overwrites the
modified files with the version from the branch you switch to. There is no undo
for the edits it drops, and the next section on `git restore` is the smaller
tool when you only want one file back.

### 6. Unstage a file and keep the edit

```sh
printf 'extra line\n' >> notes.txt
git add notes.txt
git restore --staged notes.txt
git status --short
```

`git status --short` prints ` M notes.txt`, with the space in the first column:
the file is modified but no longer staged. `--staged` restores the index entry
from HEAD and leaves the file on disk alone. This is the command people used to
write as `git reset HEAD notes.txt`.

### 7. Put one file back from the last commit

```sh
git restore notes.txt
```

This copies the file from the index, which matches HEAD, so your edits are
gone. `git status` is clean afterwards. There is no undo for a file you have
not committed, so run `git diff notes.txt` first and read what you are about to
throw away.

### 8. Take a file from an older commit

```sh
git restore --source=HEAD~1 notes.txt
git diff --stat
```

`--source` copies the file from the commit you name. In the throwaway
repository this restores the older content, which then shows as a modification
in `git diff`. Commit it to make a new commit that puts the old version back,
or run `git restore notes.txt` again to drop the change.

### 9. Choose part of a file to restore

```sh
git restore --patch notes.txt
```

`--patch` asks about each changed block and restores only the ones you accept.
`y` takes the block, `n` keeps your change, and `q` stops. This is the safe way
to undo one hunk of a file without losing the rest of the edit.

### 10. The older form you will meet in guides

```sh
git switch master
git checkout draft
git checkout -b another
git checkout -- notes.txt
git checkout HEAD~1 -- notes.txt
```

`git checkout` does both jobs. The second line switches branch, which `git
switch draft` now does. The third creates a branch, which is `git switch -c
another`. The fourth restores a file, which is `git restore notes.txt`. The
fifth takes a file from an old commit, which is `git restore
--source=HEAD~1 notes.txt`. All of them still work in Git 2.39, and no page in
this handbook asks you to stop using them. The problem is the fourth form:
`git checkout notes.txt` looks like a switch, and its meaning depends on whether
a branch has that name. The two new commands remove the guess.

## Variations

### macOS (BSD) versus GNU/Linux

Git is the same program on both systems. The copy Apple ships is older than the
one you get from Homebrew, and the file system underneath differs:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Git that ships with the system | 2.39 (Apple Git) | 2.30 to 2.43 depending on the release |
| Where it comes from | the Command Line Tools package | the distribution package |
| A newer Git | `brew install git` | depends on the distribution |
| Default file system | APFS, case insensitive | usually case sensitive |
| File name encoding | normalised to NFD on some volumes | kept as given |

A case insensitive disk means `git switch -c Notes` and a branch called `notes`
can collide in ways that surprise a Linux user. A branch name is stored in Git,
not on the disk, so this is about file names inside the tree, not branch names.
Unverified: which macOS 14 volumes normalise file names, because it depends on
how the volume was formatted.

### zsh versus bash

`git` is a program, so both shells pass the same arguments. Three details:

- The dash in `git switch -` is an argument, not shell syntax. zsh does not
  treat it specially, and neither does bash, so it works in both.
- Quote a branch or file name with a space in it: `git switch 'my branch'`.
  Unquoted, both shells split the name into two arguments.
- A shell glob in a pathspec is expanded by the shell first. `git restore *.txt`
  becomes a list of names in the current folder, which is usually what you
  want, but zsh stops with `no matches found` when nothing matches, and bash
  passes the literal `*.txt` to git. Quote it as `git restore '*.txt'` when you
  want git to expand the pattern from the index.

In an interactive bash session, `!` starts history expansion. A branch name
such as `fix!now` is awkward to type there; zsh does not do this by default.

## Common mistakes and safety

- **`git restore` on a file you have not committed.** The edits are gone, and
  no command brings them back. Read `git diff <file>` first, and use
  `--patch` when you only want part of it back.
- **`git restore .`** drops every uncommitted change in the tree, and
  `git restore -S .` unstages everything. There is no prompt and no undo.
- **Telling `switch` and `restore` apart from `checkout`.** If you copy an old
  guide, `git checkout <name>` may mean a branch or a file. Use the modern
  commands, or put `--` before the file: `git checkout -- notes.txt`.
- **`git switch -c` on a name that exists.** Git refuses, which is the safe
  outcome. `-C` resets the branch to the start point and can move it away from
  commits that only it could reach.
- **Commits in a detached HEAD.** They are on no branch. `git switch` to a
  branch and the commits are reachable only through `git reflog` until a
  cleanup removes them. Make a branch before you leave.
- **`--discard-changes` on the wrong branch.** It discards edits in the working
  tree, not in the branch you leave. Read `git status` first.
- **Expecting a switch to merge.** `git switch` replaces the working tree with
  the other branch. If the two branches differ in a file you have edited, git
  refuses and lists the files. Commit, stash or restore, then switch.
- **A file name that is also a branch name.** This is the ambiguity that
  `git switch` and `git restore` end. Keep using the old form if you like, but
  write `--` before a file name.

## Related commands

- [undoing-changes](undoing-changes.md) for the order of the tools when you
  need to undo a commit, not a file.
- [branch](branch.md) to list, rename and delete branches.
- [status](status.md) and [diff](diff.md) to see what a restore would drop.
- [stash](stash.md) to put edits aside and get them back later.
- [merge](merge.md) for what happens when the two branches are joined.
- [git cheatsheet](../cheatsheets/13-git.md) for the one screen version.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
