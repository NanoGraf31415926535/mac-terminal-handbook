# Conditionals

Run one part of a script when a test succeeds, and another part when it does
not.

**Checked on:** written for macOS 14 (Sonoma) with zsh 5.9 and the bash 3.2 that ships as /bin/bash. The examples were run with bash and zsh on Linux in a temporary directory; the macOS specific behaviour comes from the macOS 14 manual pages and is marked unverified where it could not be confirmed, and anything that needs the macOS default files is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
if [ "$1" = "start" ]; then
  printf 'starting\n'
elif [ "$1" = "stop" ]; then
  printf 'stopping\n'
else
  printf 'usage: %s start|stop\n' "$0"
  exit 1
fi

if [[ -f "$file" ]]; then printf 'found\n'; fi

case "$1" in
  start) printf 'starting\n' ;;
  stop)  printf 'stopping\n' ;;
  *)     printf 'usage: %s start|stop\n' "$0" ;;
esac
```

`if` runs the command between it and `then`, and takes the branch when that
command exits with status 0. `[` is a command, not part of the syntax, which is
why the spaces matter. `[[` is part of the shell in bash and zsh, so it gets a
few rules of its own.

## Common flags and options

| Test | True when |
| --- | --- |
| `-e path` | The path exists, whatever its type. |
| `-f path` | The path exists and is a regular file. |
| `-d path` | The path exists and is a directory. |
| `-r path` | The path is readable by you. |
| `-w path` | The path is writable by you. |
| `-x path` | The path is executable by you, or a directory you can enter. |
| `-s path` | The path exists and is not empty. |
| `-z "$name"` | The string is empty. |
| `-n "$name"` | The string is not empty. |
| `"$a" = "$b"` | The strings are equal. `!=` is the opposite. |
| `"$a" -eq "$b"` | The integers are equal. Also `-ne`, `-lt`, `-gt`, `-le`, `-ge`. |
| `"$a" -lt "$b"` | Less than, compared as numbers, so `9` is less than `10`. |
| `! test` | The test is false. |
| `test a && test b` | Both are true. `||` is either one. |

Inside `[[ ]]` the same tests work, plus pattern matching with `==` and `!=`, and
`&&` and `||` that need no extra brackets around each test.

## Examples

### 1. Test a file before you use it

```sh
cd "$(mktemp -d)"
printf 'one\n' > notes.txt
if [ -f notes.txt ]; then
  printf 'the file is there\n'
else
  printf 'no such file\n'
fi
if [ -d notes.txt ]; then
  printf 'a directory\n'
else
  printf 'not a directory\n'
fi
```

This runs in a temporary directory. `-f` is true for a regular file, so the first
test prints the first message. `-d` is false, so the second prints `not a
directory`. Check the type before you read a path a user gave you, because a
directory passed to a command that wants a file gives a confusing error.

### 2. Compare strings, and the empty value

```sh
cd "$(mktemp -d)"
mode=start
if [ "$mode" = "start" ]; then printf 'ok\n'; fi
if [ -z "${mode:-}" ]; then printf 'empty\n'; fi
```

The first test is true and prints `ok`. The second is false and prints nothing.
`${mode:-}` is not necessary here, but it is the habit to keep: with
`set -u` from [strict mode](strict-mode.md), a bare `$mode` stops the script
when the variable is unset.

### 3. Compare numbers, not text

```sh
cd "$(mktemp -d)"
count=9
if [ "$count" -lt 10 ]; then printf 'less than ten\n'; fi
if [[ "$count" < 10 ]]; then printf 'also less\n'; fi
```

This runs in a temporary directory. The first test prints its line and the
second prints nothing. `-lt` compares integers, so 9 is less than 10. Inside
`[[ ]]`, a bare `<` compares text in the current locale, and as text `9` sorts
after `10`, because the first character `9` is greater than `1`. Use `-lt` and
its relatives whenever the values are numbers, and check the value first if a
person typed it.

### 4. Pattern matching with `[[ ]]`

```sh
cd "$(mktemp -d)"
cat > pattern.sh <<'EOF'
#!/bin/bash
name="report-2026.txt"
if [[ $name == *.txt ]]; then
  printf 'text file\n'
fi
if [[ $name == report-* ]]; then
  printf 'a report\n'
fi
EOF
chmod +x pattern.sh
./pattern.sh
```

The pattern on the right of `==` is matched as a glob, not compared as text, so
`*.txt` means "ends in .txt". Do not quote the pattern, or it becomes a literal
`*.txt` and never matches. The value on the left may stay unquoted inside
`[[ ]]`, because the shell does not split words there. `[[ ]]` works in bash 3.2
and in zsh, and not in POSIX `sh`, so a script with `#!/bin/sh` cannot use it.

### 5. Several branches, and `case` for many of them

```sh
cd "$(mktemp -d)"
cat > choose.sh <<'EOF'
#!/bin/bash
choice="${1:-}"
case "$choice" in
  start) printf 'starting\n' ;;
  stop)  printf 'stopping\n' ;;
  restart) printf 'stopping then starting\n' ;;
  "") printf 'no argument given\n' ;;
  *) printf 'unknown choice: %s\n' "$choice" ;;
esac
EOF
chmod +x choose.sh
./choose.sh start
./choose.sh ""
./choose.sh sideways
```

This runs in a temporary directory. Each pattern ends with `)`, each branch ends
with `;;`, and `*` catches anything left. `case` is easier to read than a chain
of `elif` once there are more than three choices, and the trailing `*)` branch
means an unexpected value is handled instead of ignored.

## Variations

### macOS (BSD) versus GNU/Linux

The tests in the table are shell syntax, so the shell decides them and not a BSD
or GNU tool. Two things to keep apart:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| `/bin/sh` | bash 3.2 in POSIX mode, so `[[ ]]` is accepted | dash on Debian and Ubuntu, where `[[ ]]` fails |
| `/bin/bash` | 3.2.57, `[[ ]]` and `=~` present | 4 or 5, same features |
| `[ ... ]` as a program | `/bin/[`, same rules | `/usr/bin/[`, same rules |
| `-a` and `-o` inside `[ ]` | accepted, deprecated | accepted, deprecated |

A test with `[[ ]]` that passes on the Mac can fail on a Linux server under
`/bin/sh`. Use `#!/bin/bash` in such a script, or rewrite the test with `[ ]`.

### zsh versus bash

| Point | zsh 5.9 | bash 3.2 |
| --- | --- | --- |
| `[[ ]]` | supported | supported |
| `=~` for a regular expression | supported, with its own capture variable | supported, captures in `BASH_REMATCH` |
| Unquoted `$var` inside `[[ ]]` | not split | not split |
| `[ $var = a ]` with an empty `$var` | error about the arguments | error about the arguments |
| `(( ... ))` arithmetic | supported | supported |
| A test that returns 2 for a usage error | same | same |

Inside `[[ ]]` both shells treat an unquoted variable as one value, so the
quoting habit matters less there than it does inside `[ ]`. The errors from a
malformed `[ ` test differ in wording, so read the message rather than matching
it in another script. Unverified: the exact zsh 5.9 wording for `=~` failures.

## Common mistakes and safety

- **No spaces inside `[ ]`.** `[ -f "$file"]` and `[ -f "$file" ]` are different:
  the first has no closing `]` and the shell reports a missing bracket. Always
  write a space before `]`.
- **An unquoted variable in `[ ]`.** When the variable is empty, the test gets
  too few arguments and prints `unary operator expected` or `too many
  arguments`. Use `"$var"`, or `${var:-}` when it may be unset.
- **`=` and `==` in `[ ]`.** POSIX `[ ]` knows `=` only. bash accepts `==`
  inside `[ ]`, and a script moved to another system may not.
- **`-lt` on a value that is not a number.** `[ "abc" -lt 10 ]` prints a
  `integer expression expected` error and returns status 2, which an `if` reads
  as false. If a person typed the value, check it with a `case` pattern first.
- **A quoted glob inside `[[ ]]`.** `[[ $name == "*.txt" ]]` compares text and is
  false for `report.txt`. Leave the pattern unquoted.
- **`[[ ]]` in a `/bin/sh` script.** It works on macOS and fails on a Linux
  server where `/bin/sh` is dash. Use `#!/bin/bash`, or write `[ ]`.
- **Forgetting `fi`, `then` or `;;`.** The shell keeps reading until the keyword
  arrives, so a missing `fi` looks like a script that hangs. Check the file with
  `bash -n script.sh` before you run it.
- **An `else` that hides a failure.** A test that fails because of a typo, such
  as a missing file, takes the `else` branch and looks like a normal result.
  Print the reason, or use an explicit `exit` with a message.
- **Deciding on `$?` after several commands.** `if [ $? -eq 0 ]` reads the status
  of the command just before it, which is easy to disturb. Test the command
  directly: `if command; then ...`.

## Related commands

- [variables and quoting](variables-and-quoting.md) for the values these tests
  read.
- [loops](loops.md) for repeating a block, and for `break` out of one.
- [functions](functions.md) for the `return` status a function can test.
- [exit codes](exit-codes.md) for what a test returns and how a script reports
  it.
- [strict mode](strict-mode.md) for `set -u`, which changes how an unset
  variable behaves in a test.
- [case in the bash manual](https://keith.github.io/xcode-man-pages/bash.1.html)
  for the shell grammar behind these forms (external link).
- [14. Scripting](README.md) for the rest of this category.
