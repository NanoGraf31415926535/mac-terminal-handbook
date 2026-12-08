# git add

Put the current content of a file into the index, so the next commit will
contain it.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git add file
git add file1 file2
git add .
git add -A
```

The index is a staging area between your files and the history. `git add` copies
the current content of each named file into it. A commit then records the index,
not the working tree, which is why a change you did not stage stays out. Running
`git add` twice on the same file keeps the newest content.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-A`, `--all` | Stage every change in the whole repository, including new files and deletions. |
| `-u`, `--update` | Stage changes to files Git already tracks, and no new files. |
| `-p`, `--patch` | Ask about each hunk of a change, one at a time. |
| `-n`, `--dry-run` | Print what would be staged, and change nothing. |
| `-f`, `--force` | Add a file that `.gitignore` excludes. |
| `.` | The current folder and everything below it, as a pathspec rather than a flag. |

`git add .` and `git add -A` differ in scope: `.` covers the folder you are in,
and `-A` covers the whole repository. Guides that say `.` misses deletions
describe Git before 2.0. On Git 2.39, `git add .` stages a deletion below the
current folder as well.

## Examples

### 1. Stage one file

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > notes.txt
git add notes.txt
git status -s
```

This runs in a temporary directory with a throwaway repository, so nothing
outside it is touched. The status line is `A  notes.txt`: an `A` in the left
column, which means the file is staged as a new file. The next `git commit`
writes it.

### 2. Stage several files by name

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > one.txt
printf 'two\n' > two.txt
printf 'three\n' > three.txt
git add one.txt two.txt
git status -s
```

`three.txt` stays untracked, with `??` in front of it. Naming the files is the
habit to keep: you see each name in your command before it goes into a commit.
A folder can be named too, as in `git add notes`, and then every file below it
is staged.

### 3. The whole tree, new files, and a deletion

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
mkdir sub
printf 'a\n' > a.txt
printf 's\n' > sub/s.txt
git add .
git commit -m "Add two files"
rm sub/s.txt
printf 'new\n' > sub/new.txt
git add -A
git status -s
```

The status shows `A  sub/new.txt` and `D  sub/s.txt` at the same time. `git add
.` from the top folder would give the same result here. Run in a subfolder, `.`
covers only that folder, and `-A` still covers everything. `git add -u` would
stage the deletion and leave the new file untracked.

### 4. Stage part of a change

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'line one\n' > notes.txt
git add notes.txt
git commit -m "Add notes"
printf 'line two\n' >> notes.txt
printf 'line three\n' >> notes.txt
git add -p notes.txt
```

`-p` prints each hunk and waits for a key: `y` stages it, `n` leaves it, `s`
splits it into smaller hunks, and `q` stops. This is how a tidy commit gets only
the change it is about. It needs a person at the keyboard, so it is unverified
here and listed in [manual checks](../manual-checks.md); the keys are the ones
the prompt itself shows.

### 5. Take a file back out of the index

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > notes.txt
git add notes.txt
git restore --staged notes.txt
git status -s
```

The status line is `?? notes.txt`: the file is no longer staged, and its content
is untouched. `git restore --staged` is the current command, added in Git 2.23.
Older guides show `git reset HEAD notes.txt`, which does the same thing and is
still a form you will see; `git reset` alone has other modes, and one of them is
dangerous. See [undoing-changes](undoing-changes.md) before you type a bare
`git reset`.

### 6. Check a file before you force it in

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf '*.secret\n' > .gitignore
printf 'a key\n' > api.secret
git add api.secret
git check-ignore -v api.secret
git add -f api.secret
git status -s
```

The plain `git add` prints a hint and adds nothing. `git check-ignore -v` names
the pattern that matched, which is the question people actually have. `-f`
overrides the ignore file, and it is a deliberate act: the file goes into the
history, where a later delete does not remove it.

## Variations

### macOS (BSD) versus GNU/Linux

`git add` is the same command on both systems, and the index it writes has the
same format. What differs is what the file system reports to it:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Case in names | APFS is usually case insensitive, so a case only rename is easy to miss | usually case sensitive |
| Executable bit | recorded, and the only mode bit Git stores | recorded, the same |
| Quarantine flag and other extended attributes | not part of the index | not part of the index |
| Filesystem events | `.gitignore` rules are the same | the same |

A file that arrives with the quarantine flag is still added like any other, and
the flag does not travel with the commit. To change the case of a tracked name,
use `git mv old new` so the index records a rename.

### zsh versus bash

`git` is an external program, so both shells pass it the same arguments. Three
details matter:

- An unmatched glob stops zsh with `no matches found`, and bash passes the
  pattern on. `git add *.txt` in a folder with no text files behaves differently
  in the two shells. Name the files or use `git add .`.
- Quote a path with a space in it in both shells, or `git add` receives two
  arguments and adds two paths.
- `git add .` takes the folder you are in, in both shells. Check with `pwd` when
  a script has changed directory, because the same command then stages something
  else.

## Common mistakes and safety

- **`git add .` from the wrong folder.** It stages every untracked file below
  that folder, including a key, a log or a build output folder that `.gitignore`
  does not cover. Read `git status -s` after every add, and before every commit.
- **Adding a secret.** Anything added and committed is in the history, and
  removing it later means a rewrite. A token must never be pasted into a file,
  a document or a chat, and a key belongs in `.gitignore` before the first add.
- **Using `-f` to silence the hint.** `git add -f` on an ignored file is
  sometimes right and usually a mistake. Ask why the pattern exists first.
- **Expecting `git add` to commit.** It only fills the index. A file staged and
  then edited again has two versions, and the commit takes the staged one.
- **Losing work with the wrong reset.** `git reset --hard` and `git checkout --
  file` throw away uncommitted changes with no undo. `git restore --staged`
  moves a file out of the index and is safe.
- **Adding a folder that contains a repository.** `git add .` on a folder with
  its own `.git` gives a warning and a gitlink, not the files inside. Clone the
  inner repository separately, or remove its `.git` folder if it is not meant to
  be one.
- **Ignoring the index after a partial add.** `git add -p` leaves some hunks
  staged and some not. `git status` shows the file twice for a reason, and
  `git diff` and `git diff --staged` show the two halves.

## Related commands

- [status](status.md) for reading what is staged.
- [commit](commit.md) to write the index as a commit.
- [diff](diff.md) for `--staged`, which shows exactly what a commit would hold.
- [undoing-changes](undoing-changes.md) for taking a change back out, safely.
- [init](init.md) if there is no repository yet, and
  [the category index](README.md) for the rest of this category.
- [manual checks](../manual-checks.md) for the interactive check.
