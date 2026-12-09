# Exit codes

Every command finishes with a number that says whether it worked, and a script
passes that number on to whatever started it.

**Checked on:** written for macOS 14 (Sonoma) with zsh 5.9 and the bash 3.2 that
ships as `/bin/bash`. The examples were run with bash 5 in a temporary directory
on Linux; the zsh behaviour comes from the zsh manual and is marked unverified
where it could not be confirmed here, and anything that needs the macOS default
files or a real Mac is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
command
printf '%s\n' "$?"

exit
exit 0
exit 1
exit 2

if ! command; then
  printf 'command failed\n' >&2
  exit 1
fi
```

The exit status is a number from 0 to 255. Zero means success. Anything else
means a failure of some kind, and the meaning of the number is up to the
program. `$?` holds the status of the command that ran most recently. A script
that does not call `exit` returns the status of its last command.

## Common flags and options

| Form | What it does |
| --- | --- |
| `$?` | The status of the last command, as a number. |
| `exit` | Leave the script with the status of the last command. |
| `exit 0` | Leave with success, whatever ran before. |
| `exit 1` | Leave with a general failure. |
| `exit 2` | Leave with a usage or syntax failure. This is the usual choice for bad arguments. |
| `printf 'msg\n' >&2` | Write the error message to standard error, not to the output. |
| `return 1` | Leave a function with status 1. Keys off the function, not the script. |
| `command \|\| exit 1` | Stop when the command fails, on the same line. |
| `if command; then ...` | Test the status without stopping the script. |
| `! command` | Reverse the test: true when the command failed. |

The codes below are the ones a beginner meets. They come from the shell and from
POSIX, not from any one program.

| Code | Meaning |
| --- | --- |
| 0 | Success. |
| 1 | General failure. Most programs use this for "it did not work". |
| 2 | Wrong usage: a bad option, a missing argument, or a shell builtin used wrongly. |
| 126 | The command was found but could not be run, for example because it is not executable. |
| 127 | The command was not found. A typo in a program name gives this. |
| 130 | Stopped by `Ctrl+C` (signal 2, so 128 + 2). |
| 137 | Killed by signal 9, which `kill -9` sends (128 + 9). |
| 143 | Killed by signal 15, the normal `kill` (128 + 15). |

## Examples

### 1. Read the status of the last command

```sh
cd "$(mktemp -d)"
ls /no/such/path
printf 'status: %s\n' "$?"
printf 'again:  %s\n' "$?"
```

This runs in a temporary directory. `ls` prints an error and the first `printf`
prints `status: 1`. The second prints `again:  0`, because the first `printf`
succeeded and `$?` now describes the `printf`, not the `ls`. Save the value in a
variable when you need it after another command.

### 2. A script that reports its own failure

```sh
cat > check.sh <<'EOF'
#!/bin/bash
if [ ! -f "$1" ]; then
  printf 'check: no such file: %s\n' "${1-}" >&2
  exit 1
fi
printf 'check: found %s\n' "$1"
EOF
chmod +x check.sh
./check.sh missing.txt
printf 'status: %s\n' "$?"
```

The output is `check: no such file: missing.txt` on standard error and `status:
1`. The message goes to `>&2` so that a caller who redirects the output of the
script to a file still sees the error on the terminal. Use `exit 2` for a
missing argument, which is a usage error rather than a failed task.

### 3. The status of the last command is the status of the script

```sh
cat > last.sh <<'EOF'
#!/bin/bash
printf 'one\n'
printf 'two\n'
grep -q two /dev/null
EOF
chmod +x last.sh
./last.sh
printf 'status: %s\n' "$?"
```

The script prints two lines and exits 1, because its last command was a `grep`
that found nothing. That is easy to miss: the two `printf` lines worked, and the
script still reports failure. Add an explicit `exit 0` at the end only when you
mean it, and put the failure you care about where a reader can see it.

### 4. Distinguish a missing command from one that cannot run

```sh
cd "$(mktemp -d)"
printf '#!/bin/bash\nprintf "hi\\n"\n' > tool.sh
chmod 644 tool.sh
./tool.sh
printf 'not executable: %s\n' "$?"
./tool.sh --nowhere
printf 'never runs:    %s\n' "$?"
nosuchtool
printf 'not found:     %s\n' "$?"
```

This runs in a temporary directory. `./tool.sh` with mode 644 prints
`Permission denied` and status 126. The second call never runs, because the file
is still not executable, so the status is 126 again. `nosuchtool` gives 127 and
the shell prints `command not found`. Checking for 126 and 127 tells you whether
the problem is the script or the name you typed.

### 5. A signal becomes 128 plus the number

```sh
sleep 30 &
pid=$!
kill -INT "$pid"
wait "$pid"
printf 'after SIGINT: %s\n' "$?"
```

This starts a `sleep` in the background, sends it an interrupt, and waits for it.
The output is `after SIGINT: 130`. A script killed by a signal returns 128 plus
the signal number, so a status above 128 is not a normal failure. Do not run this
against a process you did not start.

Running a command inside an `if` is how you test a status without `set -e`
stopping the script. The status of the whole `if` statement is the status of the
branch that ran.

## Variations

### macOS (BSD) versus GNU/Linux

The shell owns the exit status, so the numbers and `$?` are the same on both
systems. The programs that choose the numbers are where the differences sit:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| The shell | zsh 5.9, bash 3.2 | bash 5 and dash |
| BSD tools | their own codes, usually 1 or 2 | GNU tools, usually 1 or 2 |
| `ls` on a missing path | status 1 | status 2 on GNU coreutils |
| A command that is not executable | 126 | 126 |

The `ls` row is the one that breaks a script. A test written as `[ "$?" -eq 2 ]`
after `ls` passes on Linux and fails on macOS. Test the output or use `[ -e
"$path" ]` instead of the number.

### zsh versus bash

| Point | zsh 5.9 | bash 3.2 |
| --- | --- | --- |
| `$?` | same | same |
| `exit` with no argument | status of the last command | status of the last command |
| `$pipestatus` / `$PIPESTATUS` | `pipestatus`, numbered from 1 | `PIPESTATUS`, numbered from 0 |
| A command inside `if` | status is not fatal | status is not fatal |
| `exit` inside a function | leaves the shell | leaves the shell |

Use `return` to leave a function. `exit` in a function ends the whole script in
both shells, which surprises people who expect a function to return a status the
way other languages do. Unverified: the `pipestatus` numbering was read from the
zsh manual and was not run here.

## Common mistakes and safety

- **Reading `$?` too late.** Any command resets it, including `printf` and `[`.
  Save it with `status=$?` on the next line if you need it later.
- **Checking 1 for everything.** A missing command gives 127, a permission
  problem gives 126, and a signal gives a number above 128. Test for the codes
  you care about, and fail on any other non-zero value.
- **Exit 0 at the end of a script that failed.** It hides the failure from every
  caller, including `make` and CI. Let the status come from the last command, or
  set it from a check you made.
- **An error message on standard output.** `printf 'error: ...'` without `>&2`
  lands in the output file and is missed. Errors belong on standard error.
- **`exit` inside a subshell.** `(exit 1)` leaves the subshell, not the script.
  The status of the subshell is 1, and the script carries on.
- **Exit codes outside 0 to 255.** `exit 256` becomes 0, and `exit -1` becomes
  255. Pick a small number and keep its meaning in a comment.
- **Assuming a silence means success.** A program that reports an error and still
  exits 0 cannot be caught by a status check. Read the output, or use a flag such
  as `--fail` where the program offers one.
- **A pipeline with a hidden failure.** `sort file | head` returns the status of
  `head` unless `pipefail` is set. Read [strict mode](strict-mode.md) before you
  rely on the status of a pipeline.
- **A secret in a message.** An error message can end up in a log or a chat.
  Print what failed, not the token or password that was in the argument.

## Related commands

- [strict mode](strict-mode.md) for `set -e`, `set -u` and `set -o pipefail`,
  which turn a failure into a stop.
- [conditionals](conditionals.md) for `if`, `[` and `[[ ]]` around a status.
- [functions](functions.md) for `return` and the status of a function.
- [arguments and getopts](arguments-and-getopts.md) for exit 2 after a usage
  error.
- [writing and debugging](writing-and-debugging.md) to see a status while you
  work on a script.
- [The scripting cheatsheet](../cheatsheets/14-scripting.md) for the one screen
  version.
