# Contributing

Thanks for helping. This handbook is meant to be accurate first and friendly
second, and it is small enough that a careful pull request is quick to review.

## What is welcome

- Corrections: a wrong flag, wrong output, or behaviour that changed in a recent
  macOS release.
- New command pages for the commands listed in the [README](README.md).
- Test cases that exercise an example safely inside a temporary directory.
- Shorter sentences, clearer wording, better examples.

Please open an issue before writing several new pages, so two people do not work
on the same command.

## Style rules

These rules are enforced by `scripts/check-style.sh`, which runs in CI.

1. No emojis, anywhere: not in markdown, shell scripts, workflow files, commit
   messages or program output. Use words and punctuation instead.
2. No em dash and no en dash. Use a comma, a full stop, or the word "to" for a
   range of values.
3. Plain, calm language. Write as a patient colleague would explain the command
   to someone sitting next to them.
4. No marketing words. `scripts/check-style.sh` holds the list, and it is the
   usual set of words that praise software instead of describing it. Describe
   what the command does instead.
5. Do not overstate. If behaviour depends on the macOS version, the shell, or
   Apple silicon versus Intel, say so plainly.
6. Mark what you could not check. Write "unverified" and say why, for example
   "unverified: could not test on macOS 14".
7. Keep lines readable. Long lines are fine in tables and code, but wrap prose
   near 80 columns.
8. Use relative links only, so the repository works from a clone and from
   GitHub. The link checker verifies files and heading anchors.

## Command page template

Create `docs/NN-category/command-name.md`, with a lowercase name and hyphens
instead of spaces, for example `docs/02-files/cp.md`. Use exactly these
sections, in this order.

````markdown
# cp

Copy files and directories.

**Checked on:** macOS 14 with zsh. Behaviour that could not be checked on macOS
is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
cp [options] source target
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-R` | Copy directories and everything inside them. |

## Examples

### 1. Copy one file

```sh
cp notes.txt notes.backup.txt
```

### 2. Copy a directory

...

### 3. Keep permissions and timestamps

...

## Variations

### macOS (BSD) versus GNU/Linux

...

### zsh versus bash

...

## Common mistakes and safety

...

## Related commands

- [mv](mv.md)
````

Rules for the sections:

- The first line is the command name as a level one heading, and the next line is
  one plain sentence.
- The syntax block shows the general form, not every flag.
- The flags table lists the flags a reader will actually use, with a short
  explanation each. Do not invent flags. If you are not sure a flag exists on
  macOS, leave it out or mark it unverified.
- Examples go from simple to advanced, at least three of them. Say what each one
  does and what it prints where that helps. Destructive examples must run inside
  a temporary directory, and the text must say so.
- Variations name the BSD flag and the GNU flag next to each other, for example
  `sed -i ''` on macOS and `sed -i` on Linux. Mention shell differences only
  where they change what the reader types.
- Common mistakes covers the ways people break things: `rm -rf` on the wrong
  path, `chmod -R` on a home directory, `dd` to the wrong device, and anything
  similar for that command. Mark the commands that need `sudo`, Full Disk
  Access, or a particular macOS version.
- Related commands links to other pages with relative links, for example
  `[mv](mv.md)`. The link checker verifies them.

## Category index pages

Each `docs/NN-category/README.md` starts with the category name, then a short
paragraph on what the category covers, then a table of the pages with one line
each, then a link to the category cheatsheet and to the previous and next
category.

## Cheatsheets

One page per category in `docs/cheatsheets/`, named after the folder, for
example `docs/cheatsheets/02-files.md`. Keep it to one screenful of the commands
people reach for most, grouped by task, with a link to the full page.

## Tests

- One test script per category: `tests/test-01-navigation.sh` and so on.
- Source `tests/helpers.sh`, which provides the counters and the checks.
- Work inside a directory made with `mktemp -d` and remove it with a
  `trap ... EXIT`. Never touch the reader's files.
- Print one line per check through `pass`, `fail` or `skip`, and finish with
  `summary`.
- A check that needs macOS uses `skip_if_macos_only` so it reports as skipped on
  Linux instead of failing.
- A check that needs a tool that may be missing uses `require_command`.
- Anything that needs a GUI, a signed in account, sudo, real hardware or a change
  to system state does not belong in a test. Add it to
  [docs/manual-checks.md](docs/manual-checks.md) with the reason.

## Before you open a pull request

```sh
bash scripts/run-all-tests.sh
bash scripts/check-style.sh
bash scripts/check-links.sh
```

All three must pass. If a check is skipped on your machine, say so in the pull
request rather than leaving it out.

## Commit messages

Short, natural, imperative mood, no emojis and no dashes of the long kind. For
example:

```text
Add grep documentation and tests
Fix sed in place example for BSD
Correct find size example units
```

One logical change per commit is easier to review than one large commit.
