# git init

Turn a folder into a Git repository, so Git starts recording the history of
the files in it.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git init
git init directory-name
git init -b main directory-name
```

`git init` creates a hidden `.git` folder in the current directory. Git keeps
the whole history there, along with the branch pointers and the settings for
this repository. The files you already have stay where they are: nothing is
moved, changed or removed. A folder with a `.git` folder in it is a repository,
and so is every folder below it.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-b name`, `--initial-branch name` | Set the name of the first branch instead of the default. Added in Git 2.28. |
| `--bare` | Make a repository with no working tree, for a server or a backup copy. |
| `--quiet` | Print less. |
| `--shared` | Set the group permissions, for one repository that several accounts use. |

The first branch is called `master` unless `init.defaultBranch` is set, and Git
prints a hint about that on the first commit. `git init -b main` chooses `main`
for one repository. `git init --help` opens the manual page for the version you
have.

## Examples

### 1. Start a repository in a folder you already have

```sh
cd "$(mktemp -d)"
mkdir notes
cd notes
git init
ls -a
```

This runs in a temporary directory, so nothing outside it is touched. The
`ls -a` shows the new `.git` folder next to your own files. From now on,
`git status` in this folder, or in any folder below it, reports on this
repository. `git init` is harmless on a folder that already has files: it adds
nothing to the index and removes nothing.

### 2. Set your name and email before the first commit

```sh
cd "$(mktemp -d)"
git init demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
git config --get user.email
```

Git writes a name and an email into every commit, and it refuses to commit
while either one is empty. Without `--global`, these two commands change only
this repository, in its own `.git/config`. For every repository on the Mac, use
the global form once:

```sh
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

The email is visible to anyone who can read the history, so use an address you
are willing to publish. A commit made with the wrong address cannot be fixed by
editing a file: it needs a rewrite of the history, which is why the setting
comes before the first commit and not after it.

If a service asks for a password and you have two factor authentication turned
on, the answer is a personal access token. A token is a password: it must never
be pasted into a document, a script or a chat, and never typed into a URL that
Git saves. The credential helper section on [remote](remote.md) says where a
token belongs instead.

### 3. Make the first commit

```sh
cd "$(mktemp -d)"
git init demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf '# Demo\n' > README.md
git add README.md
git commit -m "Add a readme"
git log --oneline
```

This also runs inside a temporary directory. `git add` puts the current content
of the file into the next commit, and `git commit` writes that commit with the
message. `git log --oneline` then prints one line per commit, the short hash
first and the message after it. A repository with no commits yet is a normal
state, and `git status` says so.

### 4. Choose the branch name while you initialize

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git branch --show-current
```

The last command prints `main`, which is the branch a commit will land on. Git
older than 2.28 has no `-b`: run `git init`, then `git branch -m main`. To make
`main` the default for every new repository, set it once with
`git config --global init.defaultBranch main`.

### 5. Check which repository you are in

```sh
cd "$(mktemp -d)"
git init demo
cd demo
mkdir -p src/lib
cd src/lib
git rev-parse --show-toplevel
```

`git rev-parse --show-toplevel` prints the top folder of the repository that
contains the current directory, which here is the `demo` folder and not
`src/lib`. That is the reliable way to answer "which repository am I in" after
you have changed directories a few times.

## Variations

### macOS (BSD) versus GNU/Linux

Git is one program, and Apple ships it with macOS. The command, the flags and
the files it writes are the same on both systems. The differences come from the
file system and from the tools you use next to Git:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Git version | 2.39 (Apple Git) | 2.13 to 2.45, depending on the distribution |
| Default file system | APFS, case insensitive unless you chose otherwise | ext4 or another, usually case sensitive |
| Line endings | no conversion unless you set `core.autocrlf` | no conversion unless you set it |
| Opening the manual in a browser | `git help --web init` uses `open` | `xdg-open` |
| Editing a file in place | `sed -i ''` | `sed -i` |

Because APFS usually ignores case, `README.md` and `readme.md` are the same file
on a default Mac volume and two different files on most Linux systems. A
repository cloned on one and edited on the other then shows changes nobody made.
Keep names that differ only in case out of the repository.

### zsh versus bash

`git` is an external program, so both shells pass it the same arguments. Three
details matter:

- Quote every path and every message that has a space in it. `git commit -m "Add
  a readme"` is one argument; without the quotes it is three.
- In an interactive shell, `!` can start a history expansion. A commit message
  with an exclamation mark is safest in single quotes: `git commit -m 'Fix the
  typo!'`.
- An unmatched glob stops zsh with `no matches found`, and bash passes the
  pattern through to Git. `git add *.txt` in a folder with no text files is the
  usual example. Name the files, or use `git add .`.

## Common mistakes and safety

- **Running `git init` in the wrong folder.** A `.git` folder makes everything
  below it part of that repository, and a repository inside another one is
  confusing to work in. `git rev-parse --show-toplevel` shows the root you are
  actually in.
- **Initializing the home folder.** `git init` in `~` followed by `git add .`
  puts private documents into a repository by accident. Keep a repository to
  its own project folder.
- **Deleting `.git`.** `rm -rf .git` throws away the whole history, and there is
  no undo. If you mean to start again, copy the folder first or move the `.git`
  folder aside instead of removing it.
- **Committing as the wrong person.** The name and email in a commit are
  published and are hard to change later. Set them before the first commit.
- **Pasting a token into a command or a file.** A token in a URL is written to
  `.git/config` in clear text, and a token in a command is kept in the shell
  history. Use the credential helper on [remote](remote.md).
- **Assuming the branch is `main`.** Check with `git branch --show-current`
  rather than guessing from a guide written for another Git version.
- **Using `--bare` in a folder you work in.** A bare repository has no working
  tree, so the files look deleted. Use it only for a copy on a server.

## Related commands

- [clone](clone.md) for a copy of a repository that already exists, with its
  history.
- [status](status.md) for what Git sees after the first `git init`.
- [add](add.md) and [commit](commit.md) for the next two steps.
- [remote](remote.md) for the credential helper and for storing a token safely.
- [the category index](README.md) for the rest of this category.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
