# 13. Git

Recording the history of a project, and sharing that history with other people:
starting and cloning a repository, staging and committing, reading status, diffs
and logs, branching and switching, merging, remotes, fetching, pulling and
pushing, and stashing work you are not ready to commit.

Git keeps a copy of every commit you make in the `.git` folder inside the
project. A commit is a snapshot plus a message, and the history is the chain of
those snapshots. Almost everything on these pages is one of three jobs: putting
a change into a commit, reading what is there, or moving a branch pointer. Once
those three are clear, the commands stop looking like a list of spells.

The pages put the modern commands first. `git switch` moves between branches and
`git restore` puts a file back, and both have replaced most uses of
`git checkout`. You will still meet `git checkout` in older guides and in older
scripts, so [switch and checkout](switch-and-checkout.md) explains that form
too, and says when a reader is looking at the old one.

| Page | What it covers |
| --- | --- |
| [git init](init.md) | Turn a folder into a repository, set your name and email, make the first commit. |
| [git clone](clone.md) | Copy a repository with its history, into a folder you choose. |
| [git status](status.md) | What is changed, what is staged, and what Git is ignoring. |
| [git add](add.md) | Put changes into the next commit, a file or a hunk at a time. |
| [git commit](commit.md) | Record the staged changes with a message, and amend the last one. |
| [git diff](diff.md) | Read the changes themselves, before and after staging. |
| [git log](log.md) | Read the history, and find the commit that changed a line. |
| [git branch](branch.md) | List, create, rename and delete branches. |
| [git switch, git restore and git checkout](switch-and-checkout.md) | Move between branches, put a file back, and the older checkout form. |
| [Undoing changes in Git](undoing-changes.md) | Restore, reset, revert and reflog, and which of them loses work. |
| [git merge](merge.md) | Bring one branch into another, and resolve a conflict. |
| [git remote](remote.md) | The short names for other copies of the repository, and the configuration a first setup needs. |
| [git fetch and git pull](fetch-and-pull.md) | Read from a remote, then decide whether to merge. |
| [git push](push.md) | Send your commits to a remote, and why a force push is a last resort. |
| [git stash](stash.md) | Set changes aside for a moment without committing them. |

## Where to start

1. [git init](init.md) and [git status](status.md), because they are the two
   commands you run before and after every change.
2. [git add](add.md) and [git commit](commit.md) next. A commit is the unit of
   everything else in Git, and these two make one.
3. [git diff](diff.md) and [git log](log.md) once you are committing. They are
   how you check what you are about to record and what you already recorded.
4. [git branch](branch.md) and
   [switch and checkout](switch-and-checkout.md) when you want to try something
   without touching your working branch.
5. [Undoing changes in Git](undoing-changes.md) before you need it, not after.
   It is the page that says which commands throw work away.
6. [git merge](merge.md), then [git remote](remote.md),
   [git fetch and git pull](fetch-and-pull.md) and [git push](push.md) when the
   work leaves your Mac.
7. [git stash](stash.md) last. It is a convenience, not a backup.

## What needs care

- **A personal access token is a password.** GitHub and other hosts ask for one
  instead of your account password when two factor authentication is on. Never
  paste it into a document, a script, a chat message or a remote URL, because a
  URL is written to `.git/config` in clear text and a command is kept in the
  shell history. Type it only at the password prompt, and let the keychain
  helper store it. [git remote](remote.md) shows the setting.
- **A force push can destroy other people's work.** `git push --force` and
  `--force-with-lease` replace a branch on the remote with your version, and any
  commit another person pushed there and you did not have is gone from the
  branch. It is not a normal step. The one common case is a branch that only you
  own, and even then the safe form is `--force-with-lease`.
- **History rewriting is not a normal step.** `git commit --amend`, a rebase, or
  a filter changes the commits other people already have, so their copies no
  longer match. Do it on commits that nobody else has, or agree with the other
  people first.
- **`git reset --hard` and `git clean -f` throw work away with no undo.**
  `git restore` on an edited file does the same for one file. Read
  [undoing changes](undoing-changes.md) before the first time you use either.
- **Git is happy to commit secrets.** An API key, a token or a `.env` file that
  is committed stays in the history even after a later delete, and a rewrite is
  the only way to remove it. Read [git add](add.md) and use a `.gitignore`.
- **Destructive examples on these pages run inside a directory made with
  `mktemp -d`, with a throwaway repository inside it**, and the page says so.
  Anything that needs a real remote, a credential prompt or a real Mac, such as
  the keychain helper and every real push, is marked unverified and listed in
  [manual checks](../manual-checks.md).

## Going further

- [Git cheatsheet](../cheatsheets/13-git.md) for the one screen version.
- [bash versus zsh](../bash-vs-zsh.md) for the shells that run the commands on
  this page.
- [ssh keys](../11-security/ssh-keys.md) for the other way to authenticate,
  which avoids the token prompt, and [ssh](../06-networking/ssh.md) for the
  connection it uses.
- [less](../03-text/less.md) for the pager `git log` and `git diff` open.
- [Manual checks](../manual-checks.md) for what needs a remote, a credential or
  a real Mac.
- Previous category: [Archives](../12-archives/README.md).
- Next category: [Scripting](../14-scripting/README.md).
- Back to the [handbook index](../../README.md).
