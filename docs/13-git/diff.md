# git diff

Show the line by line difference between what you have, what is staged and what
is committed.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that
ships with macOS 14. The commands were not run on a Mac in this environment;
flags and output come from the Git 2.39 documentation and the macOS 14 manual
pages. Anything that needs a remote, a credential or a real Mac is marked
unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git diff
git diff --staged
git diff HEAD
git diff main..feature
git diff -- path
```

With no argument, `git diff` compares the working tree with the staging area, so
it shows what you have changed and not staged. `git diff --staged` compares the
staging area with the last commit, so it shows what the next commit will hold.
Those two are different questions, and most confusion about `git diff` is
picking the wrong one.

`git diff` is not the `diff` command that ships with macOS. The output looks
similar and the flags are not the same. For two plain files outside a
repository, use [diff](../03-text/diff.md).

## Common flags and options

| Flag | What it does |
| --- | --- |
| `--staged` | Compare the staging area with `HEAD`. `--cached` is the older name. |
| `HEAD` | Compare the working tree with the last commit, staged and unstaged together. |
| `--stat` | One line per file with a count of changed lines, instead of the full diff. |
| `--name-only` | Only the paths that differ. |
| `--name-status` | The paths with a letter for added, modified, deleted or renamed. |
| `--word-diff` | Compare words inside a long line, which reads better for prose. |
| `--check` | Report whitespace errors such as trailing spaces. |
| `-U n` | Show n lines of context instead of the default three. |
| `-- path` | Limit the diff to this path or pathspec. |
| `--exit-code` | Return 1 when there is a difference, which a script can test. |

## Examples

### 1. See what you have not staged

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
printf 'two\n' >> notes.txt
git diff
```

This runs in a throwaway repository inside a temporary directory, so nothing
outside it is touched. The output names the file, then shows a hunk header such
as `@@ -1 +1,2 @@`, then one line starting with a space (unchanged), one with a
minus sign (removed) and one with a plus sign (added). Nothing was staged, so
this diff is the difference between the working tree and the staging area.

### 2. See what the next commit will hold

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
printf 'two\n' >> notes.txt
git add notes.txt
git diff
git diff --staged
```

The first `git diff` prints nothing, because the working tree and the staging
area now match. The second shows the added line. That silence is the usual
reason someone thinks `git diff` is broken. An empty result means no difference
between the two things being compared, not a missing change.

### 3. Reading the output

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
printf 'two\n' >> notes.txt
git diff
```

The lines below are what each part means:

- `diff --git a/notes.txt b/notes.txt` names the file. The `a/` and `b/` are
  fixed labels, not folders on disk.
- `@@ -1 +1,2 @@` says the old side had one line from line 1, and the new side
  has two lines from line 1.
- A line that starts with a space is context, kept in both versions.
- A line that starts with `-` was removed, and one that starts with `+` was
  added. A small change can look like a removed line and an added one.
- `\ No newline at end of file` means one version does not end with a newline.

### 4. A compact summary, and one path

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
printf 'keep\n' > other.txt
git add .
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add two files"
printf 'two\n' >> notes.txt
printf 'more\n' >> other.txt
git diff --stat
git diff --name-status
git diff -- notes.txt
```

`--stat` prints one line per file with `+` and `-` counts and a short bar, then
a total, which is the shape to read before you review a change. `--name-status`
prints only the paths and a letter. The last command limits the diff to one
path, which is how you stop a very large change from scrolling past.

### 5. Between two commits, or two branches

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git -c user.name=Demo -c user.email=demo@example.com switch -c feature
printf 'two\n' >> notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add second line"
git -c user.name=Demo -c user.email=demo@example.com switch main
git diff main..feature
git diff main..feature --stat
```

`git diff main..feature` shows what `feature` has that `main` does not. The
order matters: swapping the two names shows the difference the other way
around, as removals. This is the command to run before a
[merge](merge.md), so you know what will arrive.

### 6. Prose and whitespace

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'The quick brown fox jumps over the lazy dog.\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add sentence"
printf 'The quick brown fox leaps over the lazy dog. \n' > notes.txt
git diff --word-diff
git diff --check
```

`--word-diff` marks the changed word inside the line, which is easier to read
than a whole line removed and a whole line added. `--check` prints a warning
about the trailing space before the newline and exits non zero, which is a useful
check in a script. `--check` reads `core.whitespace`, so the exact set of
reported problems can differ between setups.

## Variations

### macOS (BSD) versus GNU/Linux

Git is not a BSD tool or a GNU tool, so `git diff` behaves the same on macOS and
on Linux. The differences are small and come from the build and the file system:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Git build | Apple Git 2.39 | the distribution package |
| Mode bits in the index line | `100644` or `100755` | the same |
| `chmod +x` | shows as a mode change | the same |
| Colour | on when the output goes to a terminal | the same |

`git diff --no-index a.txt b.txt` compares two files with no repository, which is
sometimes easier than the system `diff` when you want Git's hunk format.
Unverified on macOS 14: whether `--no-index` prints a mode change line on a case
insensitive volume, because it depends on the volume.

### zsh versus bash

`git diff` is a program, so both shells pass the same arguments. Three points
matter:

- Quote a pathspec when you want Git to expand it rather than the shell:
  `git diff -- '*.md'` finds Markdown files in subfolders too, because Git
  matches the pattern itself. Unquoted, the shell expands it first and only
  files in the current folder arrive.
- In zsh an unmatched pattern stops the command with `no matches found`. In
  bash the literal pattern is passed to Git. That difference changes what Git
  receives, so quoting the pathspec is the safe habit in both.
- `HEAD^` and `HEAD~1` are read by Git, not by the shell. In an interactive zsh
  with `setopt extendedglob`, an unquoted `^` can be treated as a pattern, so
  quote it or use `~1` if a revision suddenly fails to resolve.

## Common mistakes and safety

- **Forgetting `--staged`.** The empty `git diff` before a commit makes people
  think nothing changed, when in fact everything did and is already staged.
  Check both forms.
- **Expecting to see a new file.** `git diff` does not show untracked files.
  `git status` lists them, `git add` stages them, and `git diff --staged` then
  shows them. `git add -N path` marks a file as intended so it appears in the
  diff, and is easy to undo with `git restore --staged path`.
- **Piping a huge diff into the terminal.** Use `--stat` first, or
  `git diff | less`, so the output is readable. See [less](../03-text/less.md).
- **Reading a rename as a delete and an add.** Git pairs a rename only when the
  content is similar enough. `git diff -M` asks for rename detection explicitly,
  and `--name-status` then shows `R100` instead of `D` and `A`.
- **Binary files.** Git prints `Binary files a/x and b/x differ` and no lines.
  That is expected for images and archives.
- **Treating a diff as a backup.** A diff is a view. It does not save anything,
  and it does not let you restore a version. Commit, or
  [stash](stash.md), before you overwrite files.
- **`git diff` of a wrong pair.** `git diff main..main` prints nothing, and so
  does a path that matches no file. Check the names and the branch with
  [status](status.md) before you conclude there is no change.

## Related commands

- [status](status.md) for the summary of which files changed.
- [add](add.md) to stage what the diff shows.
- [commit](commit.md) to record it.
- [log](log.md) to see the commits behind a diff.
- [diff](../03-text/diff.md) for the system diff command, which is a different
  program with different flags.
- [less](../03-text/less.md) to read a long diff.
- [13. Git](README.md) for the rest of this category.
