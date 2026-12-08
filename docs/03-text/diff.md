# diff

Compare two files or directories line by line and show what differs.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
diff [options] file1 file2
diff [options] directory1 directory2
```

`diff` prints the differences and returns an exit code: 0 when the inputs are the
same, 1 when they differ, and 2 when there is a problem reading them.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-u` | Unified format, with a few lines of context. The format patch and git use. |
| `-c` | Context format, the older style with more surrounding lines. |
| `-q` | Report only whether the files differ, not how. |
| `-r` | Compare directories recursively. |
| `-i` | Ignore case. |
| `-w` | Ignore all whitespace. |
| `-b` | Ignore changes in the amount of whitespace. |
| `-N` | Treat a missing file as empty, which makes new files show as additions. |

## Examples

### 1. Compare two files

```sh
printf 'alpha\nbeta\ngamma\n' > old.txt
printf 'alpha\ndelta\ngamma\n' > new.txt
diff old.txt new.txt
```

```text
2c2
< beta
---
> delta
```

The `2c2` means line 2 of the first file was changed into line 2 of the second.
`<` marks a line from the first file and `>` a line from the second. The command
exits with 1 because the files differ.

### 2. Unified output

```sh
diff -u old.txt new.txt
```

```text
--- old.txt	2026-01-01 10:00:00
+++ new.txt	2026-01-01 10:00:00
@@ -1,3 +1,3 @@
 alpha
-beta
+delta
 gamma
```

This is the format to use when showing a change to another person, and the one
`patch` and `git diff` produce. The `-` and `+` prefixes make it clear which side
each line came from.

### 3. Only ask whether files differ

```sh
if diff -q old.txt new.txt > /dev/null; then
  echo "same"
else
  echo "different"
fi
```

`-q` prints one line and exits with the same codes as the normal form. In a
script, test the exit code rather than parsing the output.

### 4. Compare directories

```sh
mkdir -p before after
printf 'one\n' > before/a.txt
printf 'two\n' > after/a.txt
printf 'new\n' > after/b.txt
diff -r before after
```

```text
diff -r before/a.txt after/a.txt
1c1
< one
---
> two
Only in after: b.txt
```

`-r` walks both trees and reports files that exist on only one side. This is a
quick way to see what changed between two copies of a project before you reach
for git.

### 5. Ignore whitespace and case

```sh
printf 'Hello   World\n' > a.txt
printf 'hello world\n' > b.txt
diff -i -w a.txt b.txt
```

No output, and the exit code is 0, because the two lines are the same once case
and spacing are ignored. `-w` ignores whitespace entirely, while `-b` only
ignores a change in the amount of it.

### 6. Compare the output of two commands

```sh
printf 'c\na\nb\n' > one.txt
printf 'a\nb\nc\n' > two.txt
diff <(sort one.txt) <(sort two.txt)
```

No output, because both sorts produce the same lines. Process substitution,
`<(command)`, gives the shell's output a temporary file name that `diff` can
read. Bash and zsh both support it, and it saves writing temporary files by hand.

## Variations

### macOS (BSD) versus GNU/Linux

The common flags behave the same on both: `-u`, `-c`, `-q`, `-r`, `-i`, `-w`,
`-b` and `-N`. The differences are cosmetic and in the extras:

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Unified diff | `diff -u a b` | `diff -u a b` |
| Brief answer | `diff -q a b` | `diff -q a b` |
| Recursive directory diff | `diff -r dir1 dir2` | `diff -r dir1 dir2` |
| Coloured output | not documented, unverified | `diff --color=auto a b` |
| Side by side | `diff -y a b`, unverified | `diff -y a b` |
| Compare binary files | `cmp a b` | `cmp a b` |

GNU diff colours its output when asked, and macOS diff does not document a
colour option. For a coloured view of a git repository, use `git diff`, which
works the same on both platforms.

The `-y` side by side view exists in the BSD diff family and in GNU diff, but
whether the macOS build has it should be confirmed with `man diff` before you
rely on it.

### zsh versus bash

Process substitution works in both, which makes `diff <(cmd1) <(cmd2)` portable
between the shells. The trap is command substitution: `diff "$(cmd1)" "$(cmd2)"
passes the output as a path, and trailing newlines are stripped, so the
comparison can differ from what the commands really print. Use `<( )`.

Both shells expand globs before `diff` sees them, so `diff *.txt` with three
matching files is an argument error. Name the two files, or use a loop.

## Common mistakes and safety

- `diff` exits 1 when the files differ. With `set -e` in a script, that aborts
  the script even though nothing is broken. Test with `if` or add `|| true` when
  a difference is expected.
- Exit code 2 means a real problem, such as a missing file or a permission
  error. Do not treat 1 and 2 as the same thing.
- Piping `diff` into `head` can hide which files differed, because the header
  lines come first. Use `-q` when you only need the answer.
- `diff -r` on two large trees can produce a lot of output. Narrow it with a
  path argument: `diff -r before/src after/src`.
- Whitespace flags can hide real changes. `-w` intentionally ignores indentation,
  which matters for Python and YAML. Use it to compare content, not to check
  formatting.
- `diff` reads files only. It does not merge them and cannot resolve conflicts;
  that is `git merge` or `patch`.

## Related commands

- [sed](sed.md) to apply a change that diff showed you.
- [sort](sort.md) before comparing files whose line order should not matter.
- [vim](vim.md), whose `-d` flag opens two files in diff view.
- [tee](tee.md) to keep a copy of the output you are comparing.
- [cut](cut.md) to compare a single field rather than whole lines.
