# git remote

List, add, change and remove the short names your repository uses for other
copies of itself.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git remote
git remote -v
git remote add origin <url>
git remote set-url origin <url>
git remote rename origin upstream
git remote remove origin
git remote show origin
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global credential.helper osxkeychain
```

A remote is a short name for a URL, stored in `.git/config`. The name `origin`
is only a convention: it is the name `git clone` gives to the copy you cloned
from. Nothing stops you from calling a remote `upstream` or `work`, or from
having several.

The `git config` lines belong to this page because a new clone has no identity
until you set one. Your name and email go into every commit you make, and the
email is visible to anyone who can read the repository.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-v` | Print the URL next to each name, once for fetch and once for push. |
| `add name url` | Add a remote under a new name. |
| `set-url name url` | Point an existing remote at a different URL. |
| `get-url name` | Print the URL one remote uses. Added in Git 2.7. |
| `rename old new` | Rename a remote and its tracking branches. |
| `remove name` | Remove a remote. `rm` is the same command. |
| `show name` | Ask the remote for its branch list and its default branch. |
| `-h` | Print the short help for `git remote`. |

The settings that matter for a first setup:

| Setting | What it does |
| --- | --- |
| `user.name` | The name written into each commit. |
| `user.email` | The address written into each commit. Use one you are willing to publish. |
| `init.defaultBranch` | The branch name `git init` creates. `main` is the common choice. Git 2.28 and later. |
| `credential.helper` | The program that stores a password or token, so Git does not ask every time. On macOS the value is `osxkeychain`. |
| `core.editor` | The editor `git commit` opens when you give no message. |

Add `--global` to write to `~/.gitconfig` once for every repository on the Mac,
`--local` to write to one repository, or `--list` to read all of them back.
`--show-origin` says which file a value came from, which is the fastest way to
find the file that sets it.

## Examples

### 1. See which remotes a repository has

```sh
cd "$(mktemp -d)"
git init demo
cd demo
git remote
git remote -v
```

This runs in a temporary directory, in a throwaway repository, so nothing
outside it is touched. Both commands print nothing here, because a repository
made with `git init` has no remote yet. `git remote` prints one name per line,
and `-v` adds the two URLs.

### 2. Add a remote

The stand-in for a server here is a bare repository in the same temporary
directory. A bare repository has no working tree, so it holds commits and
branches only, which is what a server does.

```sh
cd "$(mktemp -d)"
git init --bare --initial-branch=main origin.git
git init demo
cd demo
git remote add origin ../origin.git
git remote -v
```

`git remote -v` prints two lines, one labelled `(fetch)` and one labelled
`(push)`, both showing `../origin.git`. The name `origin` is what every later
`git fetch`, `git pull` and `git push` uses. A real remote over HTTPS or SSH
is unverified here, because it needs a network and an account.

### 3. Change the URL, rename the remote, then remove it

```sh
cd "$(mktemp -d)"
git init --bare --initial-branch=main origin.git
git init --bare --initial-branch=main mirror.git
git init demo
cd demo
git remote add origin ../origin.git
git remote set-url origin ../mirror.git
git remote -v
git remote rename origin upstream
git remote remove upstream
git remote -v
```

`set-url` keeps the name and changes where it points. `rename` keeps the URL
and changes the name, and it updates the branch settings that mention the old
name. `remove` deletes the name and the copy of the remote's branches under
`refs/remotes/origin`, but not your own commits, and it changes nothing on the
server. Use it when a URL is wrong or a project moved, not as a way to delete a
repository.

### 4. Set your name and email for one repository

```sh
cd "$(mktemp -d)"
git init demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
git config --list --local
git config --show-origin --get user.name
```

Without `--global`, the values go into `demo/.git/config`, which is inside the
temporary directory, so this example changes nothing outside it. What most
people want is the same two commands with `--global`, run once:

```text
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global credential.helper osxkeychain
```

`--show-origin` answers the question "which file set this?", which matters once
a repository, `~/.gitconfig` and `/etc/gitconfig` all set the same key.

### 5. Store a credential with the macOS keychain

```text
git config --global credential.helper osxkeychain
```

With this set, the first `git push` or `git pull` over HTTPS asks for a user name
and a password or token, and the helper saves it in the login keychain. Later
commands do not ask. The token is typed at the prompt, never into a file.

Unverified: that the keychain helper is present and chosen by default on
macOS 14, because it needs a real keychain, a credential prompt and a remote
that accepts the credential. Check the setting with
`git config --show-origin --get credential.helper` after you set it.

## Variations

### macOS (BSD) versus GNU/Linux

Git is the same program on both systems, so the remote commands are identical.
What differs is the build of Git and the place a credential is stored.

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Git build | Apple Git 2.39, from the Command Line Tools | The distribution's own build |
| `/usr/bin/git` | A shim that offers to install the tools | The real program |
| Credential store | `credential.helper osxkeychain` | `libsecret` or `store`, unverified here |
| Default file system | APFS, case insensitive by default | Often case sensitive |

The case insensitive default matters for remotes: two branches whose names
differ only in case can be one branch on a default APFS volume and two branches
on a Linux server. Use names that differ by more than case.

### zsh versus bash

`git` is a program, so both shells pass the same arguments. Quote the URL:

- A URL with `&` in it, such as a query string, ends the command at the `&` in
  both shells and starts a background job with the rest. Put single quotes
  around the whole URL.
- A `?` in a URL is a glob character. With an unmatched glob, zsh stops with
  `no matches found` before Git runs, and bash passes the word through. Quotes
  remove the difference.
- Both shells write the command to history, including any URL with a token in
  it. Do not put a token in a URL on a shared machine.

## Common mistakes and safety

- **Treating `origin` as part of Git.** It is a name that `git clone` chose.
  `git remote rename` is safe; nothing needs `origin` in particular.
- **Putting a personal access token in the URL.** A token is a secret. Never
  paste it into a document, a script, a chat message or a commit, and never
  write it into a remote URL that ends up in `.git/config`. Type it only at the
  password prompt, store it with the keychain helper, and revoke it from the
  host's settings the moment it leaks or a machine is lost.
- **Wrong email.** Commits keep the address that was set when they were made.
  Fix the setting for later commits; the old ones do not change.
- **`git remote remove` on the wrong name.** The tracking branches for that
  remote disappear from `git branch -r`. Your branches stay, and re-adding the
  remote with `git fetch` brings the tracking branches back.
- **`git remote show origin` when the remote is unreachable.** It asks the
  remote for its branch list, so it fails without a network and may prompt for
  a credential. `git remote -v` reads the local config only and always works.
- **Two remotes, one branch name.** With `origin` and `upstream` in one
  repository, a push uses the remote the branch was set up with. Check with
  `git branch -vv` before you push.
- **Rewriting history is not a normal step.** Changing a remote's URL, name or
  tracking branches is routine and changes no history at all. Changing the
  commits that other people already have is a separate decision.

## Related commands

- [clone](clone.md) for the command that creates `origin` for you.
- [init](init.md) for starting a repository with no remote at all.
- [fetch-and-pull](fetch-and-pull.md) for reading from a remote.
- [push](push.md) for sending your commits to one.
- [branch](branch.md) for the tracking branches a fetch creates.
- [ssh keys](../11-security/ssh-keys.md) for the other way to authenticate,
  which avoids the token prompt entirely, and [ssh](../06-networking/ssh.md)
  for the connection the SSH form uses.
- [git cheatsheet](../cheatsheets/13-git.md) for the one screen version, and
  [the category index](README.md) for the rest of this category.
- [manual checks](../manual-checks.md) for what needs a real remote and a
  credential.
