# git clone

Copy a repository, with its whole history, into a new folder on your Mac.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git clone repository-url
git clone repository-url directory-name
git clone --depth 1 repository-url
```

The first form writes the copy into a folder named after the repository, and
the second form names the folder yourself. `repository-url` can be an `https`
address, an `ssh` address such as `git@example.com:team/project.git`, or a path
to a repository on this Mac. After the clone, Git remembers the source as the
remote called `origin`.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `--depth 1` | Fetch only the newest commit of each branch, which makes the download much smaller. |
| `-b name`, `--branch name` | Check out this branch or tag instead of the default branch. |
| `--single-branch` | Fetch only the branch you checked out, with no other branches. |
| `--recurse-submodules` | Also clone the repositories a submodule points at. |
| `-o name`, `--origin name` | Call the remote something other than `origin`. |
| `--quiet` | Print less while it works. |

`--depth 1` is also called a shallow clone. It is enough to read or build the
code, and it is not enough to run `git log` over the history or to compare with
an old release. `git fetch --unshallow` adds the missing history later.

## Examples

### 1. Clone a repository you have on this Mac

```sh
cd "$(mktemp -d)"
git init -b main source
cd source
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > one.txt
git add one.txt
git commit -m "Add one file"
cd ..
git clone source copy
cd copy
git log --oneline
```

Everything here runs inside a temporary directory, and `source` is a throwaway
repository, so nothing outside it is touched. The clone has its own history, and
`git log --oneline` in `copy` prints the commit you made a moment ago. Git also
adds a remote called `origin` that points at `source`.

### 2. Choose the folder name and the version

```sh
cd "$(mktemp -d)"
git init -b main source
cd source
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > one.txt
git add one.txt
git commit -m "Add one file"
git tag v1.0
cd ..
git clone -b v1.0 source release-copy
cd release-copy
git branch --show-current
```

`-b v1.0` checks out the tag, and `git branch --show-current` prints nothing
because a tag is not a branch; Git calls this a detached HEAD. Read
[switch-and-checkout](switch-and-checkout.md) before you commit in that state.
The folder is `release-copy`, not `source`, because the second word of `git
clone` is the destination.

### 3. A shallow clone, and its cost

```sh
cd "$(mktemp -d)"
git init -b main source
cd source
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > one.txt
git add one.txt
git commit -m "Add one file"
printf 'two\n' >> one.txt
git commit -am "Add a second line"
cd ..
git clone --depth 1 file://"$PWD/source" shallow
cd shallow
git log --oneline | wc -l
```

The `file://` form matters. On a plain local path Git ignores `--depth`, with a
warning that says so; with `file://` the request goes through the same code as a
network clone. The count is `1`, because only the newest commit arrived. A
shallow clone is the right choice for a big repository you only want to read,
and the wrong choice if you need the history.

### 4. Look before you clone

```sh
cd "$(mktemp -d)"
git init -b main source
cd source
git config user.name "Demo User"
git config user.email "demo@example.com"
git commit --allow-empty -m "First"
cd ..
git ls-remote source
```

`git ls-remote` prints the refs at the far end and changes nothing: no folder,
no download. The two long hashes are `HEAD` and `refs/heads/main`. Expect one
line for each branch and tag on a real project, which is a quick way to see how
many branches you are about to get. It works against a remote URL in the same
way, and the network cases are unverified here.

### 5. A clone from a server

```sh
git clone https://github.com/NanoGraf31415926535/mac-terminal-handbook.git
cd mac-terminal-handbook
git remote -v
```

This is the everyday form on a real machine. `https` asks for a username and a
password on a private repository, and GitHub expects a personal access token
where a password would go. `ssh` expects a key instead, which is the subject of
[ssh keys](../11-security/ssh-keys.md). Unverified: both authenticated forms,
because they need a real remote and a real credential, and the credential
prompt differs between Git versions.

## Variations

### macOS (BSD) versus GNU/Linux

Git behaves the same on both. The differences around it are the ones to know:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Credential store | the macOS Keychain, through `osxkeychain` | `libsecret` or a file in the home folder |
| Certificate store | the system keychain | `/etc/ssl/certs` |
| Case in file names | APFS is usually case insensitive | usually case sensitive |
| Homebrew tools next to Git | `g` prefixed names such as `grep` | the top level names |

On macOS, `git config --global credential.helper osxkeychain` stores the
credential in the login keychain, and `git credential-osxkeychain` ships with
the Apple Git. Unverified: that the helper is present and working on every
macOS 14 install, because it needs a signed in login keychain. Without a helper,
Git asks every time, and the answer is a token.

A clone also carries file mode bits for the executable flag only. Ownership,
ACLs and extended attributes, including the quarantine flag, do not travel in
Git.

### zsh versus bash

`git` is an external program, so both shells pass the same arguments. Points
that change what you type:

- Quote a URL. `?`, `&` and `#` have a meaning to the shell in some positions,
  and an unquoted URL with `&` starts a background job.
- An unmatched glob stops zsh with `no matches found`, and bash passes the
  pattern through. Clone paths rarely need globs, but `git clone repo*` in an
  empty folder is the same trap.
- `file://"$PWD/source"` keeps the absolute path in one word in both shells.
  Without the quotes a space in the path splits the argument.

## Common mistakes and safety

- **Cloning into a folder that already has files.** Git refuses with
  `destination path already exists and is not an empty directory`, and nothing
  is overwritten. Choose another name, or move the old folder aside first.
- **Putting a token in the URL.** `git clone https://TOKEN@example.com/x.git`
  writes the token into `.git/config` in clear text, where it stays, and into
  the shell history. Use the credential helper, and never paste a token into a
  document, a script or a chat. If it did go into a URL, revoke the token.
- **A shallow clone you later need the history from.** `git log`, `git blame`
  and comparing with a tag all stop at the shallow boundary. `git fetch
  --unshallow` fixes it if the remote still exists.
- **Cloning a repository you already have.** It makes a second copy in a second
  folder. To update an existing one, use `git pull`, or read
  [fetch-and-pull](fetch-and-pull.md) first.
- **Expecting the default branch to be `main`.** A repository can use any name.
  `git branch --show-current` after the clone tells you which one you got.
- **Committing inside a clone without your own identity.** The clone carries the
  source repository's settings only if they were committed, which they are not.
  Set `user.name` and `user.email` as on [init](init.md).
- **Cloning anything large into a synced folder.** A clone is a full copy of the
  history, and a folder that iCloud or Dropbox also syncs turns one download
  into many. Keep repositories outside synced folders.

## Related commands

- [init](init.md) for a new repository that is not a copy.
- [remote](remote.md) for what `origin` means and for changing it.
- [fetch-and-pull](fetch-and-pull.md) for updating a clone you already have.
- [switch-and-checkout](switch-and-checkout.md) for the detached HEAD a tag
  clone leaves you in.
- [ssh keys](../11-security/ssh-keys.md) for the `ssh` form of a clone URL.
- [the category index](README.md) and [manual checks](../manual-checks.md).
