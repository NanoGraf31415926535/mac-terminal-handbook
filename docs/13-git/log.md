# git log

Read the history of the repository, one commit at a time, in the terminal.

**Checked on:** written for macOS 14 (Sonoma) with zsh and the Git 2.39 that
ships with macOS 14. The commands were not run on a Mac in this environment;
flags and output come from the Git 2.39 documentation and the macOS 14 manual
pages. Anything that needs a remote, a credential or a real Mac is marked
unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
git log
git log --oneline -n 10
git log --oneline --all --graph
git log -- path
```

With no argument, `git log` prints the commits reachable from the current branch,
newest first: hash, author, date, message and an indented body. It stops when
the output ends, and the output goes through a pager, so the terminal waits for
a key. Press `q` to leave the pager and `Space` or `f` for the next screen.

`git log` shows the commits this repository has. It does not contact the remote,
so it cannot show what someone else pushed until you
[fetch](fetch-and-pull.md).

## Common flags and options

| Flag | What it does |
| --- | --- |
| `--oneline` | One line per commit: short hash and subject. |
| `--graph` | Draw the branch structure with `*`, `|` and `\` characters. |
| `--all` | Include every branch, not only the current one. |
| `-n 10` | Stop after 10 commits. `--max-count=10` is the long form. |
| `--stat` | One line per commit with the files and the line counts. |
| `-p` | Show the full diff of each commit. |
| `--follow` | Follow one file across a rename, so its older history appears. |
| `-S text` | Commits that changed the number of times this text appears, called the pickaxe. |
| `-G pattern` | Commits whose diff matches this regular expression. |
| `--author name` | Only commits by an author whose name matches. |
| `--since date` | Only commits after a date, as in `--since='2 weeks ago'`. |
| `--grep text` | Only commits whose message matches. |
| `--no-pager` | Print straight to the terminal and do not wait. |

`--follow` works with one file at a time. Put the path after `--` and name the
file, as in `git log --follow -- notes.txt`.

## Examples

### 1. The everyday overview

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
printf 'two\n' >> notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add second line"
git log --oneline --all --graph
```

This runs in a throwaway repository inside a temporary directory, so nothing
outside it is touched. Two commits print as two lines with the newest first, and
`*` marks each commit. `--all` matters on a repository with several branches,
because plain `git log` hides the commits on the other branches.

### 2. A few commits with the files

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git log -n 1 --stat
git log -1 -p
```

`-n 1` limits the output to the newest commit. `--stat` replaces the message body
with the list of files and a count of added and removed lines. `-p` prints the
full diff of that commit. Use these two before you open an old commit in an
editor.

### 3. Find a change by its text

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'alpha\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add alpha"
printf 'beta\n' >> notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add beta"
printf 'gamma\n' >> notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add gamma"
git log --oneline -S 'beta'
git log --oneline --grep 'Add gamma'
```

`-S 'beta'` finds the commit where the number of lines containing `beta`
changed, which is the commit that added it. `--grep` matches the message only.
The two answers are different tools for different questions, and `-G` is the
third: it matches the changed lines themselves rather than a count.

### 4. Follow one file

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > old-name.txt
git add old-name.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add file"
git mv old-name.txt new-name.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Rename file"
git log --oneline --follow -- new-name.txt
```

`git log -- new-name.txt` shows the rename and stops. `--follow` continues past
it and shows the earlier commits under the old name. That is the reason the page
mentions it: the history of a renamed file looks short until you add the flag.

### 5. Filter by author and date

```sh
cd "$(mktemp -d)"
git init -b main demo
cd demo
printf 'one\n' > notes.txt
git add notes.txt
git -c user.name=Demo -c user.email=demo@example.com commit -m "Add notes"
git log --author=Demo --since='1 week ago' --oneline
git log --since='1 week ago' --until='in 1 day' --oneline
```

Both dates are read by Git, not by the shell, so quote them. A spelling Git does
not understand stops the command with a message about the date, which is better
than guessing. `--author` matches the name or the email, as a pattern, so
`--author=demo@example.com` also works.

## Variations

### macOS (BSD) versus GNU/Linux

Git is not a BSD tool or a GNU tool, so `git log` behaves the same on macOS and
on Linux. The differences are in the pager and in the dates:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Pager | `less`, the Apple BSD build | `less`, the GNU build |
| Colour in `less` | needs the `-R` behaviour, which Git sets up for you | the same |
| Date text | follows the locale, so it can be translated | the same |
| Git build | Apple Git 2.39 | the distribution package |

Set `GIT_PAGER=cat` or pass `--no-pager` when you want to copy the output
without the pager. Unverified on macOS 14: the exact `less` keys for sideways
scrolling with very long lines, because the Apple build has its own set.

### zsh versus bash

`git log` is a program, so both shells pass the same arguments. Points that
matter:

- Quote any date, message or pattern with a space in it: `--since='2 weeks ago'`.
  Without quotes the shell passes four words and Git reads only the first.
- In zsh, a `*` in `--grep` or `-S` that you do not quote is expanded by the
  shell first, and an unmatched pattern stops the command. Quote patterns.
- `!` in zsh starts history expansion in an interactive shell. A pattern that
  contains `!` needs single quotes.
- A path after `--` is expanded by the shell unless you quote it. Quote it when
  you want Git to match the pattern in subfolders too.

## Common mistakes and safety

- **Reading the log as the remote state.** The log shows commits this clone has.
  Run [fetch](fetch-and-pull.md) first, then `git log --all`, to see what other
  people pushed.
- **Forgetting `--all`.** A commit you are looking for may be on another branch,
  where plain `git log` does not look. `git log --oneline --all --graph` is the
  one command to try first.
- **Stuck in the pager.** The `:` at the bottom of the screen is `less` waiting.
  Press `q`. If you typed something else, press `Esc` and then `q`.
- **`-S` and `-G` swapped.** `-S` counts occurrences of a fixed string and `-G`
  matches a regular expression against changed lines. If one finds nothing, try
  the other before you decide the change was never made.
- **Trusting a short hash from the log.** A short hash is unique in this
  repository today. Copy the full hash when you paste it into a message or a
  script, and check it with `git log` again after a fetch.
- **`--follow` with a folder.** It takes one file. For a folder, use
  `git log -- path/` and read the names.
- **A log that stalls on a huge repository.** Use `-n` and `--oneline`, and let
  the filters do the work rather than scrolling.

## Related commands

- [status](status.md) for the state of the working tree.
- [diff](diff.md) to compare two commits the log names.
- [commit](commit.md) to add a commit to the history.
- [branch](branch.md) to see which branches `--all` would include.
- [less](../03-text/less.md) for the pager keys.
- [bash versus zsh](../bash-vs-zsh.md) for the shell details behind the quoting.
- [13. Git](README.md) for the rest of this category.
