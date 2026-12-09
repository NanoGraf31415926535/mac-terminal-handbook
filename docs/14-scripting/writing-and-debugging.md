# Writing and debugging a small script

Build one small script from an empty file to something you would keep, and use
the three checks that find most mistakes: the shell's own syntax check,
`set -x`, and shellcheck.

**Checked on:** written for macOS 14 (Sonoma) with zsh 5.9 and the bash 3.2 that
ships as `/bin/bash`. The examples were run with bash 5 in a temporary directory
on Linux; the zsh behaviour comes from the zsh manual and is marked unverified
where it could not be confirmed here, and anything that needs the macOS default
files or a real Mac is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
bash -n script.sh
zsh -n script.sh

bash -x script.sh
zsh -x script.sh

shellcheck script.sh
```

`-n` reads the script and reports syntax errors without running anything. `-x`
runs the script and prints each command before it runs. `shellcheck` is a
separate program that reads the script and reports patterns known to cause
trouble. None of the three replaces running the script.

## Common flags and options

| Command or flag | What it does |
| --- | --- |
| `#!/bin/bash` | Run the script with the bash that ships with macOS, which is 3.2. |
| `#!/bin/zsh` | Run the script with zsh, the default shell on macOS. |
| `chmod +x script.sh` | Make the file runnable as `./script.sh`. |
| `bash -n script.sh` | Syntax check only. Prints nothing and exits 0 when the file parses. |
| `zsh -n script.sh` | The same syntax check under zsh. Use the shell named on the first line. |
| `bash -x script.sh` | Run with a trace, without editing the file. |
| `set -x` and `set +x` | Turn the trace on and off inside the script. |
| `PS4` | The trace prefix. The default is `+ `. |
| `printf '%s\n' "$?"` | Print the exit status of the command before. |
| `shellcheck script.sh` | Report suspicious patterns with a code such as SC2086. |

## Examples

### 1. Plan the script before you type

Say what the script is for in one sentence, and answer four questions:

- What does it take? One directory, as `$1`.
- What does it print? The number of `.txt` files and their total line count.
- What does it return? 0 on success, 2 for a usage error.
- What must it never do? Write, move or delete a file.

That last question decides the rest. A script that only reads cannot lose data,
which makes it a good first tool. Write the plan into the file as a comment, so
the next reader sees it:

```sh
cd "$(mktemp -d)"
cat > report.sh <<'EOF'
#!/bin/bash
# report.sh: count .txt files and their lines in one directory.
# Usage: report.sh directory
# Prints two numbers, never writes a file. Exit 2 on a usage error.
set -euo pipefail
EOF
ls -l report.sh
```

This runs in a temporary directory, so nothing outside it is touched. The file
exists and is not executable yet. In practice you write it in an editor such as
`nano report.sh`, which is the same file with the same first line.

### 2. Add the shebang line and run it

```sh
cat >> report.sh <<'EOF'

printf 'report.sh is running\n'
EOF
chmod +x report.sh
./report.sh
```

The output is `report.sh is running`. The `#!` line is what lets `./report.sh`
work: the kernel reads it and starts the named shell. Without the line, or
without `chmod +x`, the shell either refuses the file or runs it with whatever
shell you typed at the prompt. Read [shebang](shebang.md) before you choose
between `/bin/bash` and `/bin/zsh`.

### 3. Add a check, a variable, a function and an exit code

```sh
cat > report.sh <<'EOF'
#!/bin/bash
# report.sh: count .txt files and their lines in one directory.
set -euo pipefail

count_lines() {
  local file=$1
  wc -l < "$file" | tr -d ' '
}

if [ "$#" -ne 1 ]; then
  printf 'usage: report.sh directory\n' >&2
  exit 2
fi

dir=$1
if [ ! -d "$dir" ]; then
  printf 'report.sh: not a directory: %s\n' "$dir" >&2
  exit 2
fi

files=0
total=0
for file in "$dir"/*.txt; do
  [ -e "$file" ] || continue
  lines=$(count_lines "$file")
  files=$((files + 1))
  total=$((total + lines))
done

printf 'files: %d\n' "$files"
printf 'lines: %d\n' "$total"
EOF
chmod +x report.sh
printf 'one\ntwo\n' > a.txt
printf 'three\n' > b.txt
./report.sh .
./report.sh
printf 'status: %s\n' "$?"
```

The first call prints `files: 2` and `lines: 3`. The second prints the usage line
and `status: 2`. Three details carry the safety: `set -euo pipefail` stops at a
failure, `[ -e "$file" ] || continue` handles a folder with no `.txt` file, where
the pattern stays as it was written, and the function keeps `file` local so the
loop variable is not overwritten.

### 4. Check the syntax before you run it

```sh
cat > broken.sh <<'EOF'
#!/bin/bash
if [ "$#" -eq 1 ]; then
  printf 'one\n'
EOF
bash -n broken.sh
printf 'status: %s\n' "$?"
```

The output is `broken.sh: line 4: syntax error: unexpected end of file` and
`status: 2`. The `if` has no `fi`. `bash -n` found it without running the script,
which matters when the script moves files. Add the `fi` and the same command
prints nothing and exits 0.

Syntax checking does not need the script to be runnable, and it does not check
the commands you call. A misspelled `wc` line and a wrong flag both pass `-n`.

### 5. Run it with a trace

```sh
cat > traced.sh <<'EOF'
#!/bin/bash
PS4='+ ${BASH_SOURCE}:${LINENO}: '
set -x
name="Ada"
printf 'hello, %s\n' "$name"
set +x
printf 'done\n'
EOF
chmod +x traced.sh
./traced.sh
```

The output is:

```text
+ traced.sh:4: name=Ada
+ traced.sh:5: printf 'hello, %s\n' Ada
+ traced.sh:6: set +x
hello, Ada
done
```

The trace goes to standard error and shows each command after expansion, which
is what you need: `printf 'hello, %s\n' Ada` shows the value that arrived, not
the variable name. `PS4` adds the script name and the line number. Without it
each line starts with `+ ` only. Use `set +x` to stop the trace before output
you want to read. Running `bash -x traced.sh` does the same without editing.

Trace only the part you doubt. A trace of a long script is harder to read than
the script, and it prints secrets: a password or a personal access token appears
in the trace as plain text.

### 6. Find a bug the trace shows

```sh
printf 'x\n' > 'my notes.txt'
printf 'y\n' > other.txt
cat > loop.sh <<'EOF'
#!/bin/bash
for f in $(ls *.txt); do
  printf 'file: [%s]\n' "$f"
done
EOF
chmod +x loop.sh
./loop.sh
```

The output has four lines, ending with `file: [my]` and `file: [notes.txt]`. One
file with a space became two words, because `$(ls)` is split on whitespace before
the loop starts. Replace the loop with the pattern form:

```sh
cat > loop.sh <<'EOF'
#!/bin/bash
for f in *.txt; do
  [ -e "$f" ] || continue
  printf 'file: [%s]\n' "$f"
done
EOF
./loop.sh
```

Now there are two lines, `file: [my notes.txt]` and `file: [other.txt]`. This is
the bug that makes a script work when you paste it into Terminal and fail when
you save it as bash: zsh does not split an unquoted `$(ls)` by default, so the
same line is harmless in an interactive zsh and wrong under bash. Always run a
saved script with the shell named on its first line.

A related bug appears when a value is empty. A trace of `[ $name = "all" ]` with
`name=""` shows `+ '[' = all ']'`, the shell prints `[: =: unary operator
expected`, and the script still exits 0. Quote it as `[ "$name" = "all" ]`.

### 7. Run shellcheck

```sh
brew install shellcheck
shellcheck loop.sh
```

`shellcheck` is not part of macOS. It comes from Homebrew, and the install is
unverified here because Homebrew is not on a build machine. The command reads the
script and reports a code per finding, for example SC2086 for an unquoted
variable that will be split, SC2155 for `local x=$(command)`, which hides the
status of the command, and SC2034 for a variable that is set and never read. Each
finding comes with a link to a page that explains the fix.

A worked pair. If the function in step 3 had been written without the quotes,
`wc -l < $file`, shellcheck reports it like this:

```text
In report.sh line 7:
  wc -l < $file | tr -d ' '
           ^-- SC2086 (info): Double quote to prevent globbing and word splitting.
```

The fix is one character pair: `wc -l < "$file"`. The same checker flags
`local lines=$(count_lines "$file")` with SC2155, because `local` succeeds even
when the command fails, so `set -e` never sees the failure. Write the two
statements apart:

```sh
local lines
lines=$(count_lines "$file")
```

Use `shellcheck -s bash` or `-s sh` to tell it which dialect to expect. It is a
reader of the text: it cannot know what your data looks like, so it misses a
wrong regular expression, a bad path and a logic error that uses the right
syntax. It also reports style warnings you may decide to keep, so read each one
instead of changing the script until the output is empty. Unverified: the exact
message numbers and wording in the shellcheck version Homebrew installs today.

### 8. Run it as a user will

```sh
./report.sh .
./report.sh /no/such/dir
printf 'status: %s\n' "$?"
```

The second call prints `report.sh: not a directory: /no/such/dir` and `status:
2`. Run the paths a real user takes before you send the script to anybody, and
read the output as the reader will see it.

Before you keep a script: `bash -n` or `zsh -n` prints nothing, the first line
names a shell the script was really tested with, `set -euo pipefail` is on or
each status is checked on purpose, and no secret is in the file, a comment or
an example.

## Variations

### macOS (BSD) versus GNU/Linux

A shell script runs on the shell, not on the C library, so the differences come
from the programs it calls:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| `sed -i` | needs an argument after it: `sed -i ''` | `sed -i` |
| `date -d` | not available | available |
| `grep -P` | not available | available |
| `readlink -f` | not available; use `realpath` | available |
| `wc -l` output | padded with spaces | padded with spaces |
| `#!/bin/sh` | bash 3.2 in POSIX mode | dash on Debian and Ubuntu |

The last row catches people who test a script on Linux and ship it to a Mac, or
the other way round. If the script starts with `#!/bin/sh` and uses `pipefail`,
it fails under dash. Read [BSD versus GNU](../bsd-vs-gnu.md) before you use a
flag you know from Linux.

### zsh versus bash

| Point | zsh 5.9 | bash 3.2 |
| --- | --- | --- |
| `-n` syntax check | `zsh -n file` | `bash -n file` |
| Trace | `zsh -x file`, `set -x` | `bash -x file`, `set -x` |
| `PS4` with line numbers | `%N:%i` by default | add `$LINENO` yourself |
| Unquoted `$(command)` | one word, not split | split on whitespace |
| Unmatched glob | the script stops with `no matches found` | the pattern is passed as written |
| Arrays | numbered from 1 | numbered from 0 |

The unquoted substitution row is why a script can pass an interactive test in zsh
and fail in bash. It is also why `[ -e "$file" ] || continue` appears in the loop
above: zsh stops on an unmatched pattern, bash does not, and the same line
survives both. Unverified: the zsh rows, which were read from the zsh manual and
not run here.

## Common mistakes and safety

- **Testing in the wrong shell.** Pasting lines into a zsh Terminal and then
  saving them as a bash script tests neither the file nor the shell it names.
  Run `bash script.sh` and `sh script.sh` as well when the script must work in
  more than one.
- **No shebang, or the wrong one.** `./script.sh` then runs in an unexpected
  shell, or fails with `Permission denied` when the execute bit is missing.
- **`bash -n` as a test of the logic.** It checks the grammar, not the flags,
  the paths or the data. A script that passes and deletes the wrong folder still
  passes.
- **A trace left on.** `set -x` in a finished script fills the log and prints
  every secret it handles. Remove it, or put it behind a `-v` flag.
- **Trusting shellcheck for everything.** It reads the text. It cannot see the
  input, the environment or the effect of the script, and it has nothing to say
  about a wrong algorithm.
- **A script that writes without a dry run.** Add a `-n` flag that prints what
  would happen and changes nothing, and run that first. For destructive work,
  test inside a directory made with `mktemp -d`, never in a real folder.
- **A secret in the file.** No password, personal access token or private key
  belongs in a script, a comment, a document or a chat. Read it from the
  environment or from a prompt, and keep it out of the trace.
- **`printf` and `echo` mixed.** `echo` treats backslashes and a leading `-n`
  differently in the two shells. Use `printf '%s\n'` for anything that matters.
- **No exit code on a usage error.** A script that prints `usage:` and then
  exits 0 tells every caller that it worked. Use `exit 2` for bad arguments.

## Related commands

- [shebang](shebang.md) for choosing between `/bin/bash` and `/bin/zsh`.
- [strict mode](strict-mode.md) for `set -euo pipefail` and its limits.
- [variables and quoting](variables-and-quoting.md) for the quoting that fixes
  the loop bug above.
- [conditionals](conditionals.md) for `[` against `[[ ]]`.
- [loops](loops.md) for the pattern form that replaces `$(ls)`.
- [functions](functions.md) for `local` and `return`.
- [arguments and getopts](arguments-and-getopts.md) for the `$1` check.
- [exit codes](exit-codes.md) for status 2 and `$?`.
- [reading input](reading-input.md) for a prompt in the same script.
- [bash versus zsh](../bash-vs-zsh.md) for the version of bash on macOS.
- [BSD versus GNU](../bsd-vs-gnu.md) for flags that differ between systems.
- [The scripting cheatsheet](../cheatsheets/14-scripting.md) for the one screen
  version.
