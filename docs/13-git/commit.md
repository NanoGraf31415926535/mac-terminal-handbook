# git commit

Record what is staged as one entry in the history, with a message that says why.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that
ships with macOS 14. The commands were not run on a Mac in this environment;
flags and output come from the Git 2.39 documentation and the macOS 14 manual
pages. Anything that needs a remote, a credential or a real Mac is marked
unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git commit -m "message"
git commit -am "message"
git commit --amend
```

A commit takes what is in the staging area, not what is in the working tree.
That is the idea to hold on to: `git add` chooses the content, `git commit`
records it. The command prints the branch, the short commit hash and the
subject, for example `[main 3f2a1bc] Add notes` and a count of changed files.
A commit is local. Nothing leaves this Mac until you
[push](push.md).

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-m "message"` | Use this text as the message, and do not open an editor. |
| `-a` | Stage changes to files Git already tracks, then commit. New files are not included. |
| `--amend` | Replace the last commit with a new one, message or content. |
| `--no-edit` | With `--amend`, keep the existing message. |
| `-v` | Show the staged diff in the editor, as comments, while you write. |
| `-F file` | Read the message from a file. |
| `--allow-empty` | Make a commit with no changes, for a marker or a rerun. |
| `-q` | Print nothing on success. |

Two `-m` flags make a subject and a body. The blank line between them is added
for you:

```sh
git commit -m "Add notes" -m "Second paragraph of the message."
```

## Examples

### 1. Stage one file and commit it

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git log --oneline
```

This runs in a throwaway repository inside a temporary directory, so nothing
outside it is touched. The `-c` flags supply a name and an email for this one
command only. Without them, Git refuses to commit and asks you to set
`user.name` and `user.email`. The log shows one line with the subject.

### 2. A subject and a body

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com \
  commit -m "Add notes file" -m "The file holds one line. A later commit adds more."
git log --format='%s%n%b'
```

The first paragraph is the subject and it is what `--oneline` shows. The second
is the body, and `git log --format='%s%n%b'` prints both. Keep the subject in the
imperative mood, as in "Add notes", not "Added notes". The repository you are
reading follows that style in its own history.

### 3. `-a` and what it leaves out

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > tracked.txt
git add tracked.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add tracked file"
printf 'two\n' >> tracked.txt
printf 'new\n' > untracked.txt
git -c user.name=Demo -c user.email=demo@example.com commit -am "Update tracked file"
git status --short
```

`-a` stages the change to `tracked.txt` and commits it. `untracked.txt` stays
untracked and the status line starts with `??`. That is the usual surprise: `-a`
means "files Git already knows", not "every file in the folder". Stage new files
with `git add` first, then read [add](add.md).

### 4. Fix the last commit with `--amend`

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add note"
git -c user.name=Demo -c user.email=demo@example.com commit --amend -m "Add notes file"
git log --oneline
```

`--amend` replaces the last commit instead of adding a second one, so the log
still has one line. Use it to correct a typo in a message or to add a file you
forgot, and only while the commit is local. Amending changes the commit hash,
so a copy that other people already have no longer matches.

If the commit is already pushed, amending it turns the push into a force push.
A force push can destroy other people's work, and rewriting shared history is
not a normal step. Leave the pushed commit alone and correct it with a new
commit, or read [undoing changes](undoing-changes.md) for `git revert`.

### 5. Read what you are about to record

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
printf 'two\n' >> notes.txt
git add notes.txt
git diff --staged --stat
git diff --staged
```

This runs in a temporary directory. `git diff --staged` shows exactly the
content of the next commit, and it is the check to run before every commit that
matters. If the output is empty, the staging area matches the last commit and
`git commit` would stop and ask what you meant. See [diff](diff.md).

## Variations

### macOS (BSD) versus GNU/Linux

Git is not a BSD tool or a GNU tool, so the command is the same on macOS and on
Linux. What differs is around it.

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Git build | Apple Git 2.39 with the Command Line Tools | the distribution package, often newer |
| Default editor | whatever `core.editor` says, otherwise `vi` | the same rule, often `nano` |
| Credential store | `osxkeychain` | `libsecret` or `cache` |
| File name case | insensitive on APFS by default | usually sensitive |

`git commit` with no `-m` opens an editor. On a fresh Mac that is `vi`, and a
reader who does not know how to leave it can feel stuck: press `Esc`, then type
`:wq` and press Return. Set `core.editor` to `nano` if that is easier.
Unverified on macOS 14: which editor a fresh install picks.

### zsh versus bash

`git commit` is a program, so both shells pass the same message. The message
text is where the shell matters:

- Double quotes expand `$` and backticks. A message with a dollar amount or a
  command name in backticks is changed before Git sees it. Use single quotes for
  text you want as written.
- A single quote inside a single quoted message needs the close, escape, open
  form: `'It'\''s fixed'`. Double quotes are simpler unless the text has a `$`.
- In zsh, `!` starts history expansion in an interactive shell. Inside double
  quotes, `!` can be replaced before the command runs. Single quotes avoid it.
- A message with several lines is easier through `-F` with a file, or through
  two `-m` flags, than through a quoted block in the terminal.

## Common mistakes and safety

- **Committing a secret.** A token, a password or a private key in a commit stays
  in the history, and `git commit --amend` and `git reset` do not remove it from
  the objects. Never paste a personal access token into a file, a script or a
  chat. If you do it by accident, revoke the token first, then get help with the
  history.
- **`git commit -am` on a fresh file.** `-a` does not see new files, so the
  commit succeeds and the file stays untracked. Read `git status` before you
  commit.
- **Committing a whole folder.** `git add .` in a home directory can stage
  documents, caches and key files. Add `.gitignore` first, and stage paths you
  named.
- **One huge commit.** A commit that changes fifty unrelated things cannot be
  reviewed or reverted in parts. Make one commit per idea.
- **An empty or useless message.** "fix" and "update" describe nothing. Say why
  the change exists.
- **`--amend` on a pushed commit.** It rewrites a commit other people may have.
  The fix is then a force push, which can destroy their work. Do not do it as a
  habit.
- **Committing on a detached HEAD.** After `git checkout` of a commit or a tag,
  a commit is not on any branch and is easy to lose. Check the first line of
  `git status` before you commit. See [switch and checkout](switch-and-checkout.md).
- **Committing a large file once.** A big file stays in the history and in every
  clone. Remove it before the commit.

## Related commands

- [add](add.md) to choose what goes into the commit.
- [status](status.md) to see what is staged and what is not.
- [diff](diff.md) to read the staged content first.
- [log](log.md) to see the commits you made.
- [undoing-changes](undoing-changes.md) for `reset`, `restore` and `revert`.
- [push](push.md) to send the commits to a remote.
- [13. Git](README.md) for the rest of this category.
