# git push

Send your commits from a local branch to a remote, so other people and other
machines can fetch them.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git push
git push -u origin main
git push origin main
git push --tags
git push origin --delete topic
git push --dry-run
```

`git push` sends commits that the remote does not have, then moves the remote
branch to the same commit as yours. It does not create a commit and it does not
touch your working files. With no arguments it uses the upstream branch that
`git push -u` or `git clone` set for the current branch.

The remote in every example is a bare repository in the same temporary
directory. That is a local stand-in for a server: it needs no network, no
account and no credential, which is why the examples are safe to run.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-u`, `--set-upstream` | Set the remote branch as the upstream of this local branch, so later `git push` and `git pull` need no arguments. |
| `<remote> <branch>` | Push this branch to that remote. |
| `--tags` | Push all your tags as well as the branch. |
| `--follow-tags` | Push annotated tags that point at commits being pushed, and no others. |
| `--delete` | Delete a branch on the remote. |
| `--dry-run`, `-n` | Print what would be sent or deleted and change nothing. |
| `--force`, `-f` | Replace the remote branch even when the push is not a fast-forward. |
| `--force-with-lease` | The same, but refuse if the remote moved since your last fetch. |
| `--verbose`, `-v` | Print more detail about the refs. |

`git push` refuses a push that would throw away commits on the remote. The
message is `! [rejected] ... (non-fast-forward)` together with a hint to pull
first. A rejection is normal when someone else pushed while you were working.

## Examples

### 1. The first push of a new branch

```sh
cd "$(mktemp -d)"
git init --bare --initial-branch=main origin.git
git init --initial-branch=main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git remote add origin ../origin.git
git push -u origin main
git branch -vv
```

The first push prints the branch, the commit and `main -> main`, and adds
`* [new branch]`. `-u` records `origin/main` as the upstream, which `git branch
-vv` then shows in brackets. From here, plain `git push` and plain
`git pull --ff-only` work with no arguments.

Unverified: the same push against a real host, because it needs a network and a
credential, and the host may ask for a token before it accepts anything.

### 2. Push later commits with no arguments

```sh
cd "$(mktemp -d)"
git init --bare --initial-branch=main origin.git
git init --initial-branch=main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git remote add origin ../origin.git
git push -u origin main
printf 'two\n' >> notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -am "Add second line"
git push --dry-run
git push
```

The second push sends only the new commit. The output names the range, for
example `abc1234..def5678  main -> main`. If nothing is new, Git prints
`Everything up-to-date` and exits zero. `--dry-run` prints the same ref update
lines and sends nothing, which is the cheapest check that you are pushing the
branch you think you are pushing.

### 3. Push tags

```sh
cd "$(mktemp -d)"
git init --bare --initial-branch=main origin.git
git init --initial-branch=main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git remote add origin ../origin.git
git push -u origin main
git -c user.name=Demo -c user.email=demo@example.com tag -a v1.0 -m "First version"
git push --tags
```

A tag does not travel with a branch push. `--tags` sends every tag in the
repository. `--follow-tags` sends only annotated tags that point at commits in
the push, which is the tidier habit in a repository with old tags. A version
tag that people already use should not be moved; make a new tag instead.

### 4. Delete a branch on the remote

```sh
cd "$(mktemp -d)"
git init --bare --initial-branch=main origin.git
git init --initial-branch=main demo
cd demo
git -c user.name=Demo -c user.email=demo@example.com commit --allow-empty -m "First"
git remote add origin ../origin.git
git push -u origin main
git switch -c topic
git -c user.name=Demo -c user.email=demo@example.com commit --allow-empty -m "Topic work"
git push -u origin topic
git push origin --delete topic
```

The last command prints `- [deleted]  topic`. The branch disappears from the
remote, and its commits become unreachable there unless another branch or tag
still points at them. The local branch `topic` stays. Use `--dry-run` first when
you are not sure of the exact name.

### 5. See a non-fast-forward rejection

```sh
cd "$(mktemp -d)"
git init --bare --initial-branch=main origin.git
git clone origin.git alice
git clone origin.git bob
cd alice
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Alice -c user.email=alice@example.com commit -m "Add notes"
git push -u origin main
cd ../bob
git pull --ff-only
printf 'bob\n' >> notes.txt
git -c user.name=Bob -c user.email=bob@example.com commit -am "Add bob line"
cd ../alice
printf 'alice\n' >> notes.txt
git -c user.name=Alice -c user.email=alice@example.com commit -am "Add alice line"
git push
cd ../bob
git push
```

Bob's push is rejected, because the remote `main` has moved on to Alice's
commit and Bob's branch does not contain it. Git prints `non-fast-forward` and
suggests a pull. Pull with `--ff-only` or `--rebase`, then push again. Do not
reach for `--force` here: Bob's commit is safe locally, but forcing would remove
Alice's commit from the remote, and Alice may have nothing else that points at
it.

## Variations

### macOS (BSD) versus GNU/Linux

Git is the same program on both systems, and the push commands are identical.
What differs is the credential prompt and the default branch name:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Git build | Apple Git 2.39 | The distribution's own build |
| Credential store | `credential.helper osxkeychain` | `libsecret` or `store`, unverified here |
| Default branch name | `master`, with a hint, unless you set it | Distribution dependent, many set `main` |
| SSH key in the agent | Added with `ssh-add --apple-use-keychain` | Added with `ssh-add` |

The default branch name matters the first time: set it before `git init` with
`git config --global init.defaultBranch main`, or the first push uses whatever
name your local branch has.

### zsh versus bash

`git push` takes the same arguments in both shells. Points that matter:

- Quote branch names and refspecs. A `*` or `?` in an unquoted word is a glob,
  and zsh stops with `no matches found` when nothing matches.
- A branch name with a `!` in it is history expansion in both interactive
  shells. Quote it, or escape the `!`.
- Both shells record the command in history. A remote URL typed in full ends up
  there, and so does anything you put inside it.

## Common mistakes and safety

- **A force push can destroy other people's work.** `git push --force` replaces
  the remote branch with yours. Commits that exist only on the remote become
  unreachable there, and the person who wrote them loses work that was already
  shared. On a branch that other people use, this is not a normal step and it
  needs their agreement first.
- **`--force-with-lease` is still a force push.** It is safer because it refuses
  when the remote branch moved since your last fetch, so it will not overwrite
  work you have not seen. It does not make the push harmless: it still replaces
  history on the remote.
- **The only common case for a force push** is a branch that only you own, for
  example a pull request branch where you amended a commit or rebased on the
  main branch. Even then, say in the pull request that you did it.
- **History rewriting is not a normal step.** `git commit --amend`, `git rebase`
  and `git filter-repo` change commit hashes. When other people already have
  those commits, their copies diverge and they must repair their branches. Agree
  first, and prefer a new commit that reverts the change when the work is
  shared. See [undoing-changes](undoing-changes.md).
- **Pushing a secret.** A file committed and pushed is in the remote's history,
  in everyone's clones, and in any backup. Deleting it and pushing again does
  not remove the old commit. Revoke the token or rotate the key first, then
  clean the history with agreement. Never put a personal access token in a
  document, a script, a chat or a commit.
- **Pushing to the wrong branch.** `git push origin main` while you meant
  `topic` moves `main`. Use `--dry-run`, and check `git status -sb` first.
- **Assuming a push sent your tags or your other branches.** It sent the one
  branch. Add `--follow-tags` for annotated tags.
- **Treating a rejection as a problem to force away.** The rejection means the
  remote has a commit you do not. Fetch it, look at it, and integrate it.
- **Pushing from a detached HEAD.** `HEAD` is then not on a branch, so there is
  nothing to advance. Switch to the branch you meant to push.

## Related commands

- [fetch-and-pull](fetch-and-pull.md) for the other direction, and for the pull
  that clears a rejection.
- [remote](remote.md) for the URLs and names a push uses.
- [commit](commit.md) for the commit you are sending, and
  [undoing-changes](undoing-changes.md) for amend, revert and reset.
- [branch](branch.md) for branches that exist locally and not on the remote,
  and [merge](merge.md) for two people pushing to one branch.
- [git cheatsheet](../cheatsheets/13-git.md) for the one screen version.
- [ssh](../06-networking/ssh.md) for the transport behind an SSH remote.
- [manual checks](../manual-checks.md) for what needs a real remote and a
  credential.
