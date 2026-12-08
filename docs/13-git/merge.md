# git merge

Join the work on one branch into another, and finish the job when the two
branches changed the same lines.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git merge <branch>
git merge --no-ff <branch>
git merge --squash <branch>
git merge --abort
```

You run `git merge` on the branch that should receive the work, with the other
branch as the argument. When the receiving branch has no new commits, Git moves
it forward and says `Fast-forward`. When both branches have new commits, Git
makes a merge commit with two parents, or stops and asks you to resolve
conflicts first.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `--no-ff` | Make a merge commit even when a fast forward is possible. |
| `--ff-only` | Merge only if a fast forward is possible, otherwise stop. |
| `--squash` | Stage the combined change, make no commit and no merge commit. |
| `-m <message>` | Set the merge commit message instead of opening an editor. |
| `--no-commit` | Stop before the merge commit so you can inspect the result. |
| `--abort` | Stop the merge and put the branch back as it was. |
| `--continue` | Carry on after you resolved the conflicts and committed nothing. |

## Examples

### 1. Merge a branch that is ahead

```sh
cd "$(mktemp -d)"
git init demo
cd demo
git config user.name Demo
git config user.email demo@example.com
printf 'one\n' > notes.txt
git add notes.txt
git commit -m 'Add notes'
git switch -c feature
printf 'two\n' >> notes.txt
git commit -am 'Add a second line'
git switch master
git merge feature
```

This runs inside a temporary directory, and the repository is a throwaway, so
nothing outside it is touched. The examples call the first branch `master`,
which is the default name unless `init.defaultBranch` says otherwise; a fresh
install prints a hint about that setting. The output begins `Updating` with two
short
hashes, then `Fast-forward`, then a summary of the files that changed. No commit
is made: the branch pointer moves to the other branch's commit, so history stays
a straight line. This is what you want when you are the only person on the
branch.

### 2. Keep a merge commit with `--no-ff`

```sh
git switch -c plain
printf 'three\n' >> notes.txt
git commit -am 'Add a third line'
git switch master
git merge --no-ff --no-edit plain
git log --oneline --graph
```

The merge could have been a fast forward, and `--no-ff` asks for a merge commit
anyway. The output starts `Merge made by the` and names the strategy. `--no-edit`
keeps the suggested message, `Merge branch 'plain'`. The graph shows the two
lines of history joining. Teams that want every branch to leave a visible record
use this form; it costs one extra commit.

### 3. Resolve a conflict

```sh
git switch -c left
printf 'left\n' > notes.txt
git commit -am 'Use the left version'
git switch master
printf 'right\n' > notes.txt
git commit -am 'Use the right version'
git merge left
git status --short
cat notes.txt
```

Both branches changed the same line of the same file, so Git stops with
`CONFLICT (content): Merge conflict in notes.txt` and
`Automatic merge failed; fix conflicts and then commit the result.` The status
line `UU notes.txt` means both sides modified the file and it is unmerged. The
file itself now holds markers:

```text
<<<<<<< HEAD
right
=======
left
>>>>>>> left
```

`HEAD` is the branch you are on, so the part after the first marker is yours.
The part after `=======` is theirs. Edit the file into the version you want,
remove all three markers, then stage it and finish:

```sh
printf 'left and right\n' > notes.txt
git add notes.txt
git commit --no-edit
```

A conflict is a normal step, not a failure. Resolve it once, in one file at a
time, and run the tests before you commit. `git add` marks the file resolved;
until you stage every conflicted file, `git commit` refuses.

### 4. Stop a merge you do not want

```sh
git switch -c reuse-left
printf 'ship\n' > notes.txt
git commit -am 'Ship the left wording'
git switch master
printf 'hold\n' > notes.txt
git commit -am 'Hold the right wording'
git merge reuse-left
git status --short
git merge --abort
git status --short
```

Two new branches, made after the merge commit from the step before, change the
same line again, so this merge conflicts too. `git merge --abort` puts the
branch back where it was and clears the conflicted file, so the second `git
status --short` prints nothing. If the working tree was clean before the merge,
this returns you to exactly that state. If you had uncommitted work in the tree
when you started, make sure it is still there before you continue.

### 5. Bring a branch in as one commit

```sh
git switch master
git switch -c tidy
printf 'four\n' >> notes.txt
git commit -am 'Add a fourth line'
git switch master
git merge --squash tidy
git status --short
git commit -m 'Add the tidy branch as one commit'
```

`--squash` stages the combined change and stops. Nothing is committed, and no
merge commit is made, so the branch you are on gets one ordinary commit that
holds the whole change. The tidy branch's own commits stay where they are. Git
does not record that the work is merged, so a later merge of the same branch can
conflict again on lines you already took. Use it when the other branch is a
long list of small commits you do not want to keep.

### 6. Refuse anything but a fast forward

```sh
git merge --ff-only tidy
```

The branches have diverged, because of the squash commit, so this prints `fatal:
Not possible to fast-forward, aborting.` and changes nothing. `--ff-only` is the
strict form: the merge either moves the branch forward or does not happen. Some
teams use it on the main branch to keep history linear and to catch a merge they
did not expect.

## Variations

### macOS (BSD) versus GNU/Linux

`git merge` is the same program on both systems. What differs is the version and
the tools it can call:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Version | 2.39 (Apple Git) | depends on the distribution |
| Merge strategy message | names the strategy in use | same, name follows the version |
| Conflict tool | `git mergetool --tool=opendiff` | `meld`, `vimdiff` and others |
| Default file system | APFS, case insensitive | usually case sensitive |

A case insensitive disk can hide a conflict. If one branch renames `Notes.txt`
to `notes.txt` and the other edits the file, the two names are one file on
macOS and two files on Linux. Git stores names as written, so the checkout and
the conflict look different on each system. `git mergetool` is a wrapper around
a visual tool and is not needed for the examples above; unverified: which merge
tools are installed on a given Mac, because that comes with the developer tools
and with whatever you installed yourself.

### zsh versus bash

`git` receives the same arguments from both shells. Three details matter:

- Quote a merge message that contains a space or an exclamation mark: `git merge
  -m 'Merge the notes fix' feature`. In an interactive bash session, `!` inside
  double quotes starts history expansion, and zsh leaves it alone.
- A branch name with a slash, such as `feature/notes`, needs no quoting, but a
  name you copy from an issue must be typed exactly. Neither shell guesses.
- Unquoted globs are expanded by the shell before Git sees them, so `git merge
  *.txt` is not a merge of anything useful. zsh also stops with `no matches
  found` when the pattern matches nothing, where bash passes it on.

## Common mistakes and safety

- **Merging into the wrong branch.** `git merge` joins the other branch into the
  one you are on. Run `git status` or `git branch --show-current` first. On a
  shared branch, tell the team before you merge.
- **Uncommitted work in the tree.** Git refuses a merge that would overwrite a
  modified file, and it lists the files, so the work is not lost. If the two
  changes touch different files, the merge goes ahead with your edits still in
  the tree, which makes `--abort` less predictable. Commit or stash first, and
  read [stash](stash.md).
- **Committing conflict markers.** A `<<<<<<<` line left in a file is a real
  error that breaks the build. Search for the markers before you commit:
  `grep -rn '<<<<<<<' .` in the folder, or read the file.
- **Resolving by deleting one side without reading it.** Take the time to read
  both parts. If you are unsure, `git restore --ours notes.txt` or `--theirs`
  picks one side whole, and you can still edit afterwards.
- **Merging a branch that was already rewritten.** If someone force pushed the
  branch, your local copy and the remote one disagree, and the merge can bring
  back commits that were removed. Fetch first and read [fetch-and-pull](fetch-and-pull.md).
- **Squash merging a branch you will merge again.** The record of the merge is
  not kept, so the next merge can ask you to resolve the same lines again.
- **Merging `main` into a long lived branch and then back.** This is normal, but
  each merge commit adds to the graph. Decide with your team which branch
  receives and which one is merged.

## Related commands

- [branch](branch.md) to see which branch you are on and to delete a merged one.
- [switch-and-checkout](switch-and-checkout.md) to move between the branches.
- [status](status.md) and [diff](diff.md) to read a conflicted file.
- [stash](stash.md) to put uncommitted work aside before a merge.
- [fetch-and-pull](fetch-and-pull.md) and [push](push.md) for merging work that
  comes from a remote.
- [undoing-changes](undoing-changes.md) for undoing a merge you already pushed.
- [git cheatsheet](../cheatsheets/13-git.md) for the one screen version.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
