# git fetch and git pull

Bring commits from a remote into your repository, and decide whether to put them
into your working files.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git fetch
git fetch origin
git fetch --all
git fetch --prune
git pull
git pull --ff-only
git pull --rebase
```

`git fetch` downloads the commits and updates the remote-tracking branches
under `refs/remotes/origin`, such as `origin/main`. It does not move your own
branches and it does not change a single file in your working directory.

`git pull` is `git fetch` followed by a merge of the fetched branch into the
branch you are on. With `--rebase` it is a fetch followed by a rebase instead.
The everyday safe form is `git pull --ff-only`: it either moves your branch
forward without a merge commit, or it stops and tells you the two sides have
diverged.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `git fetch <remote>` | Fetch from one remote. With no remote, from the one the branch tracks. |
| `--all` | Fetch from every remote in the repository. |
| `--prune` | Delete remote-tracking branches whose branch no longer exists on the remote. Also `-p`. |
| `--tags` | Fetch tags as well as branches. |
| `--dry-run` | Print what would be fetched and change nothing. |
| `git pull <remote> <branch>` | Merge a named remote branch into the current one. |
| `--ff-only` | Refuse anything that is not a fast-forward. |
| `--rebase` | Replay your unpushed commits on top of the fetched ones. |
| `--no-rebase` | Merge, even when the configuration says rebase. |
| `--quiet` | Print less. Also `-q`. |

`git pull` with no arguments uses the upstream branch set by `git push -u` or by
`git branch --set-upstream-to`. Without one it fails with a message that asks
you to name the remote and the branch.

## Examples

### 1. Fetch first, and look before you merge

The remote in these examples is a bare repository in the same temporary
directory, which is why the examples are safe: no network, no account and no
credential are involved.

```sh
cd "$(mktemp -d)"
git init --bare --initial-branch=main origin.git
git init --initial-branch=main alice
cd alice
printf 'zero\n' > notes.txt
git add notes.txt
git -c user.name=Alice -c user.email=alice@example.com commit -m "First notes"
git remote add origin ../origin.git
git push -u origin main
cd ..
git clone origin.git bob
cd alice
printf 'one\n' > notes.txt
git -c user.name=Alice -c user.email=alice@example.com commit -am "Change the line"
git push
cd ../bob
git fetch origin
git log --oneline --max-count=1 origin/main
git status -sb
```

This runs in a temporary directory. Alice's second push lands in `origin.git`,
and Bob's fetch copies that commit into Bob's repository under the name
`origin/main`. The log shows `Change the line` through the remote-tracking name,
and the status line says that Bob's `main` is behind `origin/main`. Bob's
`notes.txt` still holds `zero`, not `one`: a fetch changes no files.

### 2. Pull it in, only if it is a fast-forward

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
ls
```

`--ff-only` moves Bob's `main` to the fetched commit and writes `notes.txt` into
the working directory. The output says `Fast-forward` and lists the file that
changed. If the two sides had diverged, the same command would stop with
`Not possible to fast-forward, aborting.` and leave everything as it was.

### 3. Watch a fast-forward refusal on diverged branches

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
git pull --ff-only
```

Both sides now have a commit the other does not, so the pull refuses and exits
non zero. That refusal is the useful part: nothing was merged, nothing was
rewritten, and Bob can decide between a merge and a rebase after reading
[diff](diff.md) and [log](log.md).

### 4. Rebase your own unpushed commit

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
git config user.name "Bob"
git config user.email "bob@example.com"
git pull --ff-only
printf 'bob\n' > bob.txt
git add bob.txt
git commit -m "Add bob file"
cd ../alice
printf 'alice\n' >> notes.txt
git -c user.name=Alice -c user.email=alice@example.com commit -am "Add alice line"
git push
cd ../bob
git pull --rebase
git log --oneline
```

`--rebase` takes Bob's one commit, sets it aside, moves `main` to Alice's
commit, and applies Bob's change again on top. The log shows Bob's commit last,
with a new hash, and the tree holds both changes. That is a rewrite, and it is
safe only because this commit of Bob's was never pushed. A rebase always
changes hashes, so never rebase a branch other people already have.

### 5. Fetch everything, and prune a branch that is gone

```sh
cd "$(mktemp -d)"
git init --bare --initial-branch=main origin.git
git init --initial-branch=main alice
cd alice
git -c user.name=Alice -c user.email=alice@example.com commit --allow-empty -m "First"
git remote add origin ../origin.git
git push -u origin main
git switch -c topic
git -c user.name=Alice -c user.email=alice@example.com commit --allow-empty -m "Topic work"
git push -u origin topic
git fetch --prune
git branch -r
git -C ../origin.git branch -d topic
git fetch --prune
git branch -r
```

The first listing of remote branches shows `origin/main` and `origin/topic`.
Deleting the branch in the bare repository with `git -C ../origin.git branch -d
topic` stands in for somebody deleting it on the server. The second
`git fetch --prune` drops `origin/topic` from the listing, and your own branches
stay. With more than one remote, `git fetch --all --prune` visits and tidies
every one.

## Variations

### macOS (BSD) versus GNU/Linux

Git is the same program on both systems here. The differences come from the
transport and from the tools around it:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Credential storage | `osxkeychain` helper | `libsecret` or `store`, unverified here |
| SSH agent | `ssh-add --apple-use-keychain` | `ssh-add`, with a desktop agent |
| Line endings in a pull | `core.autocrlf` is unset by default | Some installs set it to `true` |
| File name case | APFS is case insensitive by default | Often case sensitive |

The last row shows up as a pull that changes a file name which differs from
another name only in case. On macOS the two names can collide, and Git reports
one file where the remote has two.

### zsh versus bash

`git fetch` and `git pull` take the same arguments in both shells. Points that
matter:

- Quote branch names. `git pull origin 'feature/x'` is clear; an unquoted glob
  character is expanded by zsh first, and an unmatched pattern stops zsh with
  `no matches found`.
- Both shells record the command in history, including a remote URL if you type
  one. Use a remote name instead.
- A pull that asks for a password reads it from the terminal, not from standard
  input. Piping the password in does not work, and it would put the secret in
  your history anyway.

## Common mistakes and safety

- **Thinking a fetch changed your files.** It did not. Only a merge, a rebase,
  `git pull` or a checkout moves files. A fetch is the safe way to look first.
- **Pulling with uncommitted changes.** Git refuses when the incoming commit
  touches a file you have changed, and stops partway through a merge when it
  cannot proceed. Commit the work, or run `git stash` and pull again. See
  [stash](stash.md).
- **Pulling and getting a merge commit you did not want.** `git pull` merges by
  default. `git pull --ff-only` keeps history linear and tells you when that is
  not possible, which is a better default while you are learning.
- **Rebasing a branch that other people have.** A rebase gives every replayed
  commit a new hash. Anyone who based work on the old commits now has a
  divergence. History rewriting is not a normal step; do it only on commits
  that nobody else has.
- **Ignoring a refusal.** `Not possible to fast-forward` is information, not an
  error to work around. Read the log on both sides, then merge or rebase on
  purpose.
- **Expecting `--prune` to delete your branches.** It only removes
  remote-tracking branches. Your own branches are local and stay.
- **Assuming a pull brings tags.** It does not fetch tags that point at commits
  outside the fetched history. Use `git fetch --tags` when you need them.
- **Pulling over a network you do not trust.** Check `git remote -v` before the
  first pull, and give a token only to the host you meant to use.
- **Resolving a conflict by deleting the markers and hoping.** A conflict needs
  a decision per hunk. Read [merge](merge.md) before you commit the result.

## Related commands

- [push](push.md) for the other direction, sending commits to a remote.
- [remote](remote.md) for the names and URLs this page uses.
- [merge](merge.md) for what a pull does when it is not a fast-forward.
- [stash](stash.md) for the way out of a pull that refuses because of local
  changes.
- [log](log.md) and [diff](diff.md) to read what arrived before you merge it.
- [branch](branch.md) for the tracking branches a fetch creates.
- [clone](clone.md) for the first copy, which sets up `origin` and an upstream.
- [git cheatsheet](../cheatsheets/13-git.md) for the one screen version.
- [manual checks](../manual-checks.md) for what needs a real remote.
