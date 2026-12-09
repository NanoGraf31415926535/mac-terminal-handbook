# Git cheatsheet

The Git commands people reach for most, grouped by task. Each line links to the
page with the full explanation. Everything here works on a repository you own,
in a folder you can throw away. Read
[undoing changes](../13-git/undoing-changes.md) before the first command in the
undo table.

## Start and clone

| Task | Command |
| --- | --- |
| Start a repository here | [`git init`](../13-git/init.md) |
| Start it with `main` | `git init -b main` |
| Set your name and email once | `git config --global user.name "Your Name"` then `git config --global user.email "you@example.com"` |
| Copy a repository | [`git clone <url>`](../13-git/clone.md) |
| Copy the last commit only | `git clone --depth 1 <url>` |
| Look before you clone | `git ls-remote <url>` |
| Which repository am I in | `git rev-parse --show-toplevel` |

## Status and staging

| Task | Command |
| --- | --- |
| What changed | [`git status`](../13-git/status.md) |
| The short form | `git status -s` |
| Stage one file | [`git add notes.txt`](../13-git/add.md) |
| Stage everything, deletions included | `git add -A` |
| Stage part of a file | `git add -p` |
| Take it out of the next commit | `git restore --staged notes.txt` |
| The older form you will see | `git reset HEAD notes.txt` |
| Ignore a file for good | add its name to `.gitignore` |

## Committing

| Task | Command |
| --- | --- |
| Commit what is staged | [`git commit -m "Add notes"`](../13-git/commit.md) |
| Subject and body | `git commit -m "Subject" -m "Body"` |
| Commit tracked changes, skipping the index | `git commit -a -m "Fix the typo"` |
| Add to the last commit | `git commit --amend` |
| What the next commit will hold | `git diff --staged` |

## Reading history

| Task | Command |
| --- | --- |
| The changes you have not staged | [`git diff`](../13-git/diff.md) |
| A summary of them | `git diff --stat` |
| Two commits, or two branches | `git diff main..feature` |
| One commit per line | [`git log --oneline`](../13-git/log.md) |
| The branch graph | `git log --oneline --graph --all` |
| One file through the history | `git log --follow -- notes.txt` |
| The commit that added a word | `git log -S "word"` |

## Branches

| Task | Command |
| --- | --- |
| List them | [`git branch`](../13-git/branch.md) |
| All of them, with the remote ones | `git branch -a` |
| Each with its last commit | `git branch -v` |
| Which one am I on | `git branch --show-current` |
| Rename the current one | `git branch -m new-name` |
| Delete a merged branch | `git branch -d old-name` |
| Delete it anyway | `git branch -D old-name` |

## Moving and restoring

| Task | Command |
| --- | --- |
| Move to a branch | [`git switch main`](../13-git/switch-and-checkout.md) |
| Create it and move there | `git switch -c topic` |
| Back to the last branch | `git switch -` |
| Look at an old commit | `git switch --detach <hash>` |
| Put one file back | `git restore notes.txt` |
| Take a file from the last commit | `git restore --source=HEAD~1 notes.txt` |
| The older form in old guides | `git checkout main`, `git checkout -- notes.txt` |

## Undo

| Task | Command |
| --- | --- |
| Undo edits you never staged | [`git restore notes.txt`](../13-git/undoing-changes.md) |
| Undo a commit, keep the change staged | `git reset --soft HEAD~1` |
| Undo it and keep the change in the files | `git reset HEAD~1` |
| Throw the change away | `git reset --hard HEAD`, which has no undo |
| Undo a commit others already have | `git revert <hash>` |
| See what `clean` would delete | `git clean -n` |
| Find a commit you dropped | `git reflog` |

## Merging

| Task | Command |
| --- | --- |
| Bring a branch in | [`git merge topic`](../13-git/merge.md) |
| Always make a merge commit | `git merge --no-ff topic` |
| Stop a merge with a conflict | `git merge --abort` |
| Bring it in as one commit | `git merge --squash topic` |
| Refuse anything but a fast forward | `git merge --ff-only topic` |

## Remotes and sharing

| Task | Command |
| --- | --- |
| Which remotes | [`git remote -v`](../13-git/remote.md) |
| Add one | `git remote add origin <url>` |
| The keychain helper | `git config --global credential.helper osxkeychain` |
| Read from the remote, change nothing else | [`git fetch`](../13-git/fetch-and-pull.md) |
| Read, then merge | `git pull` |
| Read, then merge only if it can fast forward | `git pull --ff-only` |
| Send a new branch | [`git push -u origin topic`](../13-git/push.md) |
| Send your commits | `git push` |
| Delete a remote branch | `git push origin --delete topic` |

## Stash

| Task | Command |
| --- | --- |
| Set changes aside | [`git stash`](../13-git/stash.md) |
| Set them aside with a message | `git stash push -m "half done"` |
| Include a new file | `git stash push -u -m "half done"` |
| List the entries | `git stash list` |
| Bring the newest one back and drop it | `git stash pop` |
| Bring it back and keep the entry | `git stash apply` |
| Drop one entry | `git stash drop 'stash@{0}'` |

## Remember

- **A personal access token is a password.** Never paste it into a document, a
  script, a chat message or a remote URL. Type it at the prompt and let the
  keychain helper store it, and revoke it if it leaks.
- **A force push can destroy other people's work.** `git push --force` and
  `--force-with-lease` replace the remote branch with yours, and commits that
  others pushed and you did not have are gone from it. It is not a normal step.
  Use it only on a branch that nobody else works on.
- **History rewriting is not a normal step.** `--amend`, a rebase or a filter
  changes commits other people already have. Do it on commits nobody else has,
  or agree with the team first.
- **`git reset --hard` and `git clean -f` delete work with no undo.**
  `git restore` on an edited file does the same for one file. Check
  `git status` first, and `git clean -n` before `git clean -f`.
- **`git revert` is the safe undo for shared history.** It makes a new commit
  that reverses an old one, so nobody else has to rewrite anything.
- **Stage what you read.** `git diff` shows the change, `git diff --staged`
  shows what will be committed. They are different lists.
- **Commit often and say why.** A small commit with a clear message is easy to
  read, to revert and to review.
- **Do not commit secrets.** A key or a token that is committed stays in the
  history after a later delete, and removing it needs a rewrite.
- Anything that needs a real remote, a credential prompt or the macOS keychain
  is unverified on the page and listed in
  [manual checks](../manual-checks.md).

Full details, including the modern and older forms and the
[BSD and GNU differences](../bsd-vs-gnu.md), are on the
[Git category index](../13-git/README.md).
