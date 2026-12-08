# git status

Show what has changed since the last commit, and what is staged for the next
one.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that ships with macOS 14. The commands were not run on a Mac in this environment; flags and output come from the Git 2.39 documentation and the macOS 14 manual pages. Anything that needs a remote, a credential or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git status
git status -s
git status -sb
```

With no argument, `git status` prints the long form: the branch, then one block
for each kind of change. It reads the working tree and the index on this Mac and
asks the network nothing, so it never shows commits that exist on a server and
not here.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-s`, `--short` | One line per file, with two status columns. |
| `-b`, `--branch` | Add the branch line to the short form. `-sb` is the usual pair. |
| `--ignored` | Also list files that `.gitignore` hides. |
| `--porcelain` | A format for scripts: same columns as `-s`, and the format is kept stable across Git versions. |
| `-z` | With `--porcelain`, separate entries with a null byte, so a file name with a space or a newline stays intact. |
| `--untracked-files=mode` | `no`, `normal` or `all`. `all` lists each file inside an untracked folder instead of the folder name. |

Colors appear only in a terminal. Piped into a file or another command, the
output is plain text, which is what you want when you compare it in a script.

## Examples

### 1. The long form, read from the top

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > tracked.txt
git add tracked.txt
git commit -m "Add a file"
printf 'changed\n' > tracked.txt
printf 'new\n' > untracked.txt
git status
```

This runs in a temporary directory with a throwaway repository, so nothing
outside it is touched. The output has a header, `On branch main`, then
`Changes not staged for commit:` with `modified: tracked.txt`, then `Untracked
files:` with `untracked.txt`. The difference matters: a modified file is one Git
already knows about, and an untracked file is one it has never recorded. A
commit takes neither until you stage them.

### 2. Stage one file and read the change

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > tracked.txt
git add tracked.txt
git commit -m "Add a file"
printf 'changed\n' > tracked.txt
printf 'new\n' > untracked.txt
git add tracked.txt
git status
```

Now `tracked.txt` appears under `Changes to be committed:` with `modified:` in
front of it, and the other file is still untracked. The long form is the one to
read while you learn, because it names each block in words.

### 3. The short form and its two columns

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > a.txt
printf 'two\n' > b.txt
git add a.txt b.txt
git commit -m "Add two files"
printf 'changed\n' > a.txt
printf 'new\n' > c.txt
git rm b.txt
git status -s
```

The output has three lines, and each line has two positions before the name:

| Code | Meaning |
| --- | --- |
| ` M` | Modified in the working tree, not staged. |
| `M ` | Modified and staged. |
| `A ` | New file, staged. |
| `D ` | Deleted and staged. |
| ` D` | Deleted in the working tree, not staged. |
| `??` | Untracked. |
| `R ` | Renamed, in the short form with two names. |
| `!!` | Ignored, and only with `--ignored`. |

The left position is the index, which is what the next commit will contain, and
the right position is the working tree. A letter on the left with a space on the
right means the change is staged and nothing more has happened to the file since.

### 4. The branch line

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > one.txt
git add one.txt
git commit -m "Add a file"
git status -sb
```

The first line is `## main`. When the branch has an upstream, the line reads
`## main...origin/main` and adds `[ahead 1]`, `[behind 2]` or `[ahead 1,
behind 2]`. Ahead means you have commits the remote does not, and behind means
the remote has commits you have not fetched. Unverified: the exact text of the
ahead and behind form, which depends on the Git version and needs a real remote.

### 5. Files that `.gitignore` hides

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf '*.log\n' > .gitignore
printf 'noise\n' > debug.log
git status -s
git status -s --ignored
git check-ignore -v debug.log
```

The first `git status -s` prints only `?? .gitignore` and says nothing about
`debug.log`. The second adds `!! debug.log`. `git check-ignore -v` names the
pattern and the line in `.gitignore` that matched, which is the fastest way to
answer "why is my file not in the commit".

### 6. The form a script should read

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
git config user.name "Demo User"
git config user.email "demo@example.com"
printf 'one\n' > one.txt
git add one.txt
git commit -m "Add a file"
printf 'changed\n' > one.txt
git status --porcelain
```

`--porcelain` prints ` M one.txt`, the same columns as `-s`, in a format the Git
project keeps stable between versions. Parse that in a script, not the long
form, whose wording changes. Add `-z` when a file name may contain a newline.

## Variations

### macOS (BSD) versus GNU/Linux

`git status` is the same command on both. What differs is what the file system
reports:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Case in names | APFS is usually case insensitive, and `core.ignorecase` is set to true by the clone | usually case sensitive, and `core.ignorecase` is false |
| Permissions shown | the executable bit only | the executable bit only |
| Extended attributes | not part of the status | not part of the status |
| Line ending noise | none unless `core.autocrlf` is set | none unless it is set |

Because a case insensitive volume treats `Readme.md` and `readme.md` as one
file, a change to the case of a tracked name is easy to miss. Rename with
`git mv old new` so Git records it. Unverified: exactly how `git status` shows a
case change on each macOS 14 release.

### zsh versus bash

`git` is an external program, so both shells pass the same arguments. Points
that matter:

- The output is the same in both shells, and the colors stop when you pipe it.
  `git status -s | wc -l` counts the lines on either.
- An unmatched glob stops zsh with `no matches found`, and bash passes the
  pattern on. `git status *.txt` in a folder with none is a small example.
- Quote a path with a space in it in both shells. The status output quotes such
  a name itself, and the quotes are not part of the file name.

## Common mistakes and safety

- **Reading only the first block.** The untracked files at the bottom are the
  ones people forget, and a commit then misses a new file that the code needs.
- **Treating a clean tree as up to date.** `git status` does not contact the
  remote. `git status -sb` shows ahead and behind as of the last fetch, so run
  `git fetch` before you believe it.
- **Trusting a silent status while `.gitignore` hides something.** A file you
  meant to commit can match a pattern, including a broad one such as `*.txt`.
  `git status --ignored` and `git check-ignore -v file` answer the question.
- **Using `git add .` to make the status look tidy.** It stages every untracked
  file below the current folder, including a key or a log you did not mean to
  share. Stage by name first, and read the status again before you commit.
- **Expecting a commit to hold everything.** A commit holds the index. Files
  that are untracked or unstaged stay out, and the next `git status` still shows
  them.
- **Running it in the wrong folder.** In a subfolder of a repository, status
  shows the whole repository, not just that folder. `git status .` limits it.
- **Copying the long form output into a script.** The wording is not stable.
  Use `--porcelain`, and check the exit code rather than the text.

## Related commands

- [add](add.md) to move a change from the working tree into the index.
- [commit](commit.md) to write the index as a commit.
- [diff](diff.md) for what changed inside a modified file, which status does not
  show.
- [switch-and-checkout](switch-and-checkout.md) and
  [undoing-changes](undoing-changes.md) for the commands status itself suggests.
- [fetch-and-pull](fetch-and-pull.md) for the ahead and behind numbers.
- [the category index](README.md) and [manual checks](../manual-checks.md).
