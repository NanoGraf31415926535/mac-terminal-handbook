# Reading input

`read` takes one line from the keyboard or from a file and puts the words into
variables, which is how a script asks a question.

**Checked on:** written for macOS 14 (Sonoma) with zsh 5.9 and the bash 3.2 that
ships as `/bin/bash`. The examples were run with bash 5 in a temporary directory
on Linux; the zsh behaviour comes from the zsh manual and is marked unverified
where it could not be confirmed here, and anything that needs the macOS default
files or a real Mac is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
read -r name
read -r first last
IFS= read -r line
read -r -p "Name: " name
read -r -s password
while IFS= read -r line; do
  printf '%s\n' "$line"
done < file.txt
```

`read` splits the line on the characters in `IFS`, which is space, tab and
newline by default. The first word goes to the first name, and the last name
gets everything that is left. With no name at all, both shells store the line in
`REPLY`. It returns 1 at end of file, which is how a `while` loop knows to stop.

## Common flags and options

| Flag | What it does | Shell |
| --- | --- | --- |
| `-r` | Take backslashes literally. Use it every time. | bash and zsh |
| `-p "text"` | Print the prompt on standard error before reading. | bash only |
| `"name?text"` | Print the prompt as part of the variable word. | zsh |
| `-s` | Do not echo what is typed. For a password. | bash and zsh |
| `-t 5` | Give up after about 5 seconds. | bash and zsh, with different details |
| `-a array` | Split the line into an array. | bash |
| `-A array` | Split the line into an array. | zsh |
| `-n 3` | Read at most 3 characters. | bash |
| `-k 3` | Read at most 3 characters. | zsh |
| `-d ''` | Read until a NUL character instead of a newline. | bash and zsh |
| `-u 3` | Read from file descriptor 3. | bash and zsh |
| `IFS=` before `read` | Turn off word splitting, so the whole line stays together. | bash and zsh |

The `-r` flag is the one to keep. Without it, a backslash at the end of a line
joins it to the next line, and backslashes in the text are removed, so a path
such as `C:\temp` arrives changed.

## Examples

### 1. Ask for one value

```sh
cd "$(mktemp -d)"
cat > ask.sh <<'EOF'
#!/bin/bash
read -r -p "Your name: " name
printf 'hello, %s\n' "$name"
EOF
chmod +x ask.sh
printf 'Ada\n' | ./ask.sh
```

This runs in a temporary directory, so nothing outside it is touched. The output
is `hello, Ada`. The prompt does not appear here, because the input came from a
pipe rather than a terminal: bash shows `-p` text only when the input is the
keyboard. Run `./ask.sh` on its own to see the prompt.

### 2. Ask for a value in zsh

```sh
zsh -c 'read -r "name?Your name: "; printf "hello, %s\n" "$name"' <<< 'Ada'
```

The prompt is part of the variable word, after a `?`. In zsh, `-p` does not mean
prompt: it means read from the coprocess, so `read -p "Name: " name` in a zsh
script does not read the keyboard and does not print anything. Unverified:
the exact zsh 5.9 behaviour of both forms on macOS 14, because zsh was not
available here. The prompt form in the zsh manual appears only when the shell is
interactive, so a zsh script run from a file may show no prompt at all and print
the question with `printf` instead.

### 3. Keep the spaces in the line

```sh
cat > keep.sh <<'EOF'
#!/bin/bash
read -r line
printf 'plain: [%s]\n' "$line"
IFS= read -r whole
printf 'whole: [%s]\n' "$whole"
EOF
chmod +x keep.sh
printf '  two spaces first\n' | ./keep.sh
```

The first line prints `plain: [two spaces first]`, with the leading spaces gone,
because the default `IFS` treats them as separators. The second prints `whole:
[  two spaces first]`. `IFS= read -r` is the form to use for a line you want
exactly as it was, such as a path or a line of a configuration file.

### 4. Read a password without echoing it

```sh
cat > secret.sh <<'EOF'
#!/bin/bash
printf 'Password: ' >&2
read -r -s password
printf '\n' >&2
if [ -z "$password" ]; then
  printf 'no password given\n' >&2
  exit 2
fi
printf 'read %d characters\n' "${#password}"
EOF
chmod +x secret.sh
printf 'example-value\n' | ./secret.sh
```

Both shells hide what is typed with `-s`. This prints `read 13 characters` and
never prints the value. Hiding the echo is not the same as keeping the value
safe: it sits in a variable, it appears in a `set -x` trace, and it may reach a
log. A password or a personal access token must never be pasted into a document,
a script or a chat, and a script should read it from the environment, from a
prompt, or from the keychain rather than from a literal in the file.

### 5. Read a file line by line

```sh
printf 'one\n\nthree\n' > list.txt
cat > lines.sh <<'EOF'
#!/bin/bash
count=0
while IFS= read -r line; do
  count=$((count + 1))
  printf '%d: [%s]\n' "$count" "$line"
done < list.txt
printf 'lines: %d\n' "$count"
EOF
chmod +x lines.sh
./lines.sh
```

The output is `1: [one]`, `2: []`, `3: [three]`, then `lines: 3`. The redirect
`< list.txt` feeds the loop, and the loop runs in the current shell, so `count`
survives it. Blank lines are read as empty values, which is correct. Do not write
`cat list.txt | while ...` for this: a loop fed by a pipe can lose its variables
in bash, because the loop runs in a subshell.

### 6. A last line with no newline

```sh
printf 'one\ntwo' > no-newline.txt
cat > last.sh <<'EOF'
#!/bin/bash
while IFS= read -r line || [ -n "$line" ]; do
  printf '[%s]\n' "$line"
done < no-newline.txt
EOF
chmod +x last.sh
./last.sh
```

The output is `[one]` and `[two]`. `read` returns 1 at end of file, so a file
that does not end in a newline loses its last line. The `|| [ -n "$line" ]` part
takes that last line and prints it. Keep the form when you read a file you did
not create. The same status test, `if ! IFS= read -r word; then`, is how a loop
that asks again and again notices that its input has closed instead of spinning.

## Variations

### macOS (BSD) versus GNU/Linux

`read` is a shell builtin, so it does not depend on BSD or GNU tools. What
differs is the shell that provides it, and the programs a script calls:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Default shell | zsh, with `read` of its own | bash |
| bash at `/bin/bash` | 3.2 | 5 and later |
| `read -p` | works in the bash on both systems | works |
| A prompt in zsh | `read "name?text"` | zsh is often not installed |
| Tools that read a line | BSD `head`, `tail`, `awk` | GNU versions |

If the script starts with `#!/bin/bash`, the `read` that runs is the bash 3.2
builtin on macOS. Test the script with `bash script.sh` on both systems, because
the same `read` line can behave differently under zsh.

### zsh versus bash

| Point | zsh 5.9 | bash 3.2 |
| --- | --- | --- |
| `read -r` | same | same |
| Prompt | `read "name?text"`, interactive shells only | `read -p text name`, prints when input is a terminal |
| `-p` | read from the coprocess | prompt |
| `-s` | supported | supported |
| Array | `read -A arr` | `read -a arr` |
| One character | `read -k 1` | `read -n 1` |
| No name given | stores the line in `REPLY` | stores the line in `REPLY` |
| End of file | returns 1 | returns 1 |

The prompt row is the one that breaks scripts moved between shells. A zsh script
with `read -p "Name: " name` does not print a prompt and does not read the
keyboard. A bash style prompt form inside a zsh script is a silent bug, so test
the script with the shell named on its first line.

## Common mistakes and safety

- **Leaving out `-r`.** A backslash at the end of a line joins two lines, and
  backslashes in a path are removed. Use `read -r` in every script.
- **Using `read -p` in a zsh script.** In zsh `-p` reads from the coprocess, so
  the script waits for nothing or reads the wrong stream. Use the `?` form, or
  print the question with `printf` and read without a prompt.
- **A prompt in a script that is not interactive.** Neither shell guarantees a
  visible prompt when the input is a pipe or a file. Print the question with
  `printf ... >&2` when the prompt must always show.
- **Forgetting that a loop from a pipe can lose its variables.** In bash the
  loop runs in a subshell. Redirect from a file with `< file`, or use process
  substitution `< <(command)` where the shell supports it.
- **One `read` for several words.** `read -r a b` splits on whitespace, so a
  name with a space arrives in two pieces. Use `IFS= read -r` and split the
  value yourself.
- **Assuming a value is not empty.** `read -r name` returns 0 even when the
  reader pressed Enter. Test with `[ -n "$name" ]` before you use it.
- **Trusting input as a path.** A value typed at a prompt can contain `..`, a
  leading `-`, or a newline. Quote it, and use `--` before it where the command
  accepts one.
- **The password trap.** `read -s` hides the echo, but the value is still in a
  variable, in the process memory, and in any `set -x` trace. Never put a real
  password or personal access token in a script, a document or a chat, and keep
  the trace off around a secret.
## Related commands

- [arguments and getopts](arguments-and-getopts.md) for values given on the
  command line instead of at a prompt.
- [variables and quoting](variables-and-quoting.md) for `"$line"` and `IFS`.
- [loops](loops.md) for `while` loops in more detail.
- [conditionals](conditionals.md) for the `[ -n ]` and `[ -z ]` tests used above.
- [exit codes](exit-codes.md) for the status 1 that `read` returns at end of
  file.
- [strict mode](strict-mode.md) for `set -u` and an empty variable.
- [writing and debugging](writing-and-debugging.md) for a worked script that
  asks a question.
- `read` is not a program of its own on macOS. Use `man bash` or `man
  zshbuiltins` for the builtin.
- [The scripting cheatsheet](../cheatsheets/14-scripting.md) for the one screen
  version.
