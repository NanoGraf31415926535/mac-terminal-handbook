# Scripting cheatsheet

The parts of a shell script people reach for most, grouped by task. Each line
links to the page with the full explanation. macOS runs zsh in Terminal, so say
in the `#!` line which shell the script needs.

## Starting a script

| Task | Command |
| --- | --- |
| zsh script | [`#!/bin/zsh`](../14-scripting/shebang.md) |
| bash script, 3.2 on macOS | `#!/bin/bash` |
| Find the shell without a path | `#!/usr/bin/env bash` |
| Make it runnable | `chmod +x script.sh` |
| Run it with its own shell | `./script.sh` |
| Run it with a different shell | `bash script.sh` |
| Remove the Windows line endings | `perl -pi -e 's/\r\n/\n/' script.sh` |

## Variables and quoting

| Task | Command |
| --- | --- |
| Set one, no spaces around `=` | [`name=value`](../14-scripting/variables-and-quoting.md) |
| Keep it literal | `'text $name'` |
| Allow expansion | `"text $name"` |
| Mark the end of a name | `"${name}.txt"` |
| Read a command's output | `today=$(date +%F)` |
| Cannot be changed later | `readonly name=value` |
| Local to a function | `local name=value` |
| Pass it to child processes | `export name=value` |
| Index an array | `${names[0]}` in bash, `${names[1]}` in zsh |

## Conditionals

| Task | Command |
| --- | --- |
| A file exists | [`[ -f notes.txt ]`](../14-scripting/conditionals.md) |
| A folder exists | `[ -d build ]` |
| A string is empty | `[ -z "$name" ]` |
| Two strings are equal | `[ "$a" = "$b" ]` |
| Two numbers | `[ "$n" -lt 10 ]` |
| Patterns and no word splitting | `[[ "$file" == *.txt ]]` |
| Either test | `if [ -f a ] \|\| [ -f b ]; then` |
| Multi way branch | `case "$1" in start) ... ;; esac` |

## Loops

| Task | Command |
| --- | --- |
| Over a list | [`for f in a.txt b.txt; do ...; done`](../14-scripting/loops.md) |
| Over a glob | `for f in *.txt; do ...; done` |
| Counted, bash and zsh | `for ((i = 1; i <= 3; i++)); do ...; done` |
| While a test passes | `while [ "$n" -gt 0 ]; do ...; done` |
| Read a file line by line | `while IFS= read -r line; do ...; done < list.txt` |
| Leave the loop | `break` |
| Skip to the next turn | `continue` |

## Functions

| Task | Command |
| --- | --- |
| Define one | [`greet() { printf '%s\n' "hi $1"; }`](../14-scripting/functions.md) |
| Keep a variable local | `local who="$1"` |
| Return a status | `return 1` |
| Return a value | `printf '%s' "$out"` then `value=$(greet Ada)` |
| Pass every argument on | `"$@"` |
| Delete it again | `unset -f greet` |

## Arguments

| Task | Command |
| --- | --- |
| The script name | [`$0`](../14-scripting/arguments-and-getopts.md) |
| The first three | `$1 $2 $3` |
| The tenth and later | `${10}`, `${11}` |
| How many | `$#` |
| All of them, each whole | `"$@"` |
| All of them as one word | `"$*"` |
| Drop the first one | `shift` |
| A short option | `while getopts "n:v" opt; do ... done` |
| An option's value | `$OPTARG` |

## Exit codes

| Task | Command |
| --- | --- |
| The last command's status | [`echo $?`](../14-scripting/exit-codes.md) |
| Succeed | `exit 0` |
| Fail, with a message first | `printf 'no such file\n' >&2` then `exit 1` |
| A usage error | `exit 2` |
| A code you know | 126 not executable, 127 not found, 130 interrupted |

## Strict mode

| Task | Command |
| --- | --- |
| All of it, near the top | [`set -euo pipefail`](../14-scripting/strict-mode.md) |
| Stop on a failed command | `set -e` |
| Stop on an unset variable | `set -u` |
| Stop on a failure inside a pipeline | `set -o pipefail` |
| Print each command | `set -x` |
| Turn tracing off again | `set +x` |
| Allow a command to fail | `command \|\| true` |

## Reading input

| Task | Command |
| --- | --- |
| Read one line | [`read -r name`](../14-scripting/reading-input.md) |
| With a prompt | `read -r -p "Name: " name` in bash |
| With a prompt in zsh | `read "name?Name: "` |
| Quietly, for a password | `read -s` |
| Two words from one line | `read -r first second` |
| Keep the whole line | `IFS= read -r line` |
| End of input | `while IFS= read -r line; do ...; done` |

## Checking and debugging

| Task | Command |
| --- | --- |
| Syntax only, bash | [`bash -n script.sh`](../14-scripting/writing-and-debugging.md) |
| Syntax only, zsh | `zsh -n script.sh` |
| Static checks | `shellcheck script.sh` |
| Install shellcheck | `brew install shellcheck` |
| Trace from here on | `set -x` |
| A clearer trace prefix | `PS4='+ $LINENO: '` |

## Remember

- **The `#!` line decides the shell.** `./script.sh` uses it, and
  `bash script.sh` ignores it. macOS has bash 3.2, so a script that needs a
  newer bash needs a Homebrew bash and its own path in the `#!` line.
- **Quote every variable.** `"$file"`, `"$@"`. An unquoted value splits on
  whitespace in bash, and zsh keeps it as one word, so the same script behaves
  differently in the two shells.
- **`[ ` needs spaces around it**, and `[[ ]]` is a bash and zsh feature, not a
  POSIX one. Use `[[ ]]` when you need patterns or a variable that may be empty.
- **`set -e` has gaps.** It does not stop on a failure inside an `if` condition,
  a `&&` list or a pipeline without `pipefail`, and it does not see a program
  that reported an error and still exited 0.
- **A loop on the right of a pipe runs in a subshell in bash**, so a variable it
  sets is gone afterwards. Redirect from the file instead.
- **Check the status of what matters.** `$?` is the last command only, and a
  script without an `exit` returns the status of its last command.
- **`set -x` prints values**, including a token or a password in an argument.
  Trace a copy, not the script that has the secret in it, and never put a token
  in a script, a document or a chat.
- **Read a script before you run it**, especially one you downloaded. `chmod +x`
  followed by `./script.sh` runs whatever the file says.
- Anything that needs a real Mac or an interactive Terminal window is unverified
  on the page and listed in [manual checks](../manual-checks.md).

Full details, including the zsh and bash differences, are on the
[scripting category index](../14-scripting/README.md).
