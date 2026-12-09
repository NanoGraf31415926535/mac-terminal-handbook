# Variables and quoting

Store a value under a name, and decide exactly which characters the shell
changes before the command runs.

**Checked on:** written for macOS 14 (Sonoma) with zsh 5.9 and the bash 3.2 that ships as /bin/bash. The examples were run with bash and zsh on Linux in a temporary directory; the macOS specific behaviour comes from the macOS 14 manual pages and is marked unverified where it could not be confirmed, and anything that needs the macOS default files is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
name=value
readonly name=value
local name=value
export name=value
printf '%s\n' "$name"
printf '%s\n' "${name}suffix"
files="$(ls)"
names=(one two three)
```

There is no space on either side of `=` in an assignment. The word before `=`
is the name, and the rest of the line is the value, with one exception: an
unquoted space starts a second command. That is why `name = value` fails.

## Common flags and options

| Form | What it does |
| --- | --- |
| `name=value` | Set a shell variable in the current shell. |
| `"$name"` | The value as one word, even when it holds spaces. |
| `'$name'` | The literal text `$name`, because single quotes stop expansion. |
| `"${name}"` | The same value with a clear end for the name. |
| `"${name:-default}"` | Use `default` when the variable is unset or empty. |
| `"$(command)"` | Replace this with the output of the command, minus trailing newlines. |
| `readonly name=value` | Refuse any later assignment to this name. |
| `local name=value` | Make the name local to the function it is set in. |
| `export name=value` | Pass the variable to child processes as well. |
| `unset name` | Remove the variable. |
| `names=(one two)` | An array. bash numbers from 0, zsh from 1. |

The quotes in the right hand column are not decoration. `"$name"` and `$name`
are different instructions, and the difference is the subject of most of this
page.

## Examples

### 1. Assignment and reading it back

```sh
cd "$(mktemp -d)"
name=notes
printf '%s\n' "$name"
name = notes
```

The first three lines run in a temporary directory. The third prints `notes`.
The fourth line fails: the shell reads `name` as a command, then `=` as its first
argument. bash prints `name: command not found`, and zsh prints
`command not found: name`. The spacing is the whole rule.

### 2. Single quotes and double quotes

```sh
amount=3
printf '%s\n' 'cost: $amount'
printf '%s\n' "cost: $amount"
```

The first prints `cost: $amount` and the second prints `cost: 3`. Single quotes
keep every character literal, including `$` and `\`. Double quotes allow `$`,
`$(...)` and a backslash before `$`, a backtick, a double quote or a newline.
When the text must stay as written, use single quotes: a prompt, a pattern, a
code sample.

### 3. Where a name ends

```sh
name=report
printf '%s\n' "$nameX"
printf '%s\n' "${name}X"
```

The first prints an empty line, because the shell looks for a variable called
`nameX`, which is unset. Braces mark the end of the name, so the second prints
`reportX`. A dash or a dot already ends the name, so `"$name-final.txt"` works
without braces. A letter or a digit after the name does not.

### 4. Command substitution

```sh
cd "$(mktemp -d)"
printf 'one\ntwo\n' > list.txt
count="$(wc -l < list.txt)"
printf 'lines: %s\n' "$count"
unset count
printf 'lines: %s\n' "${count:-0}"
```

This runs in a temporary directory. `$(...)` runs the command and replaces the
text with its output. The trailing newline is removed, which is why `count` holds
`2` and not `2` followed by a line break. Put double quotes around the result
unless you want the shell to split it into words. The `${count:-0}` form gives a
default when the variable is empty or unset, which is the safe way to use a
variable a script does not control.

### 5. Variables that should not change

```sh
cd "$(mktemp -d)"
readonly limit=10
printf '%s\n' "$limit"
limit=20
printf '%s\n' "$limit"
```

On macOS this runs in a temporary directory, and nothing there matters after the
block. The fourth line prints an error such as `limit: readonly variable` and the
assignment does not happen, so the last line still prints `10`. The error text
comes from the shell, and bash 3.2 and zsh word it slightly differently.
Unverified: the exact message on macOS 14 for each shell.

`export` is a separate idea. A variable set in a script is visible to that script
only. `export name` marks it for child processes, which is what a program you
start from the script needs. A script cannot export a variable to the shell that
started it: the child cannot change the parent.

### 6. Arrays, and the numbering difference

```sh
cd "$(mktemp -d)"
cat > arrays.sh <<'EOF'
#!/bin/bash
names=(ada grace alan)
printf 'first: %s\n' "${names[0]}"
printf 'all: %s\n' "${names[@]}"
EOF
chmod +x arrays.sh
./arrays.sh

cat > arrays-zsh.sh <<'EOF'
#!/bin/zsh
names=(ada grace alan)
printf 'first: %s\n' "${names[1]}"
printf 'all: %s\n' "${names[@]}"
EOF
chmod +x arrays-zsh.sh
./arrays-zsh.sh
```

This runs in a temporary directory. In bash the first element is `names[0]`, and
in zsh it is `names[1]`. In zsh, `$names` with no subscript is the whole array,
while bash gives only the first element. Both shells accept `"${names[@]}"` for
all elements, which is the form to prefer when the script must work in both. An
array is not available in POSIX `sh`, so a script that declares `#!/bin/sh`
should not use one.

### 7. Why quoting changes the number of arguments

```sh
cd "$(mktemp -d)"
cat > words.sh <<'EOF'
#!/bin/bash
value="one two"
printf 'unquoted: %s\n' $value
printf 'quoted: %s\n' "$value"
EOF
chmod +x words.sh
./words.sh
```

This runs in a temporary directory and prints two lines. The unquoted form gives
`printf` two arguments, so the format string is used twice. The quoted form gives
one argument, so the value stays whole. zsh does not split an unquoted variable
by default, which makes the same script print the quoted result twice. That is
the difference that breaks scripts moved between the two shells, and quoting
removes it.

## Variations

### macOS (BSD) versus GNU/Linux

Variables and quoting are handled by the shell, so the rules do not come from a
BSD or GNU tool. What changes is the shell that reads the file and the tools it
starts:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Login shell | zsh | bash |
| `/bin/sh` | bash 3.2 in POSIX mode | dash on Debian and Ubuntu |
| `/bin/bash` | 3.2.57 | 4 or 5 |
| `local` in a POSIX script | works, because `sh` is bash | may fail under dash |
| GNU only forms such as `${name^^}` | not available | bash 4 and later |

`${name^^}` for upper case is a bash 4 feature, so on macOS it fails even in
bash. Use `tr '[:lower:]' '[:upper:]'` instead, which is a separate program and
works in both shells. Unverified: whether every macOS 14 release reports the
missing bash 4 form the same way.

### zsh versus bash

| Point | zsh 5.9 | bash 3.2 |
| --- | --- | --- |
| Unquoted variable | one word, not split | split on spaces, tabs and newlines |
| `name = value` | `command not found: name` | `name: command not found` |
| Array numbering | from 1 | from 0 |
| `$array` alone | all elements | first element |
| `setopt sh_word_split` | gives the bash splitting | already the default |
| `echo "$name"` with a backslash in the value | the backslash may be read as an escape | printed as a backslash |

The first row is the one to remember. A script that relies on splitting works in
bash and quietly stops working in zsh. Quote every variable, and both shells
behave the same way.

## Common mistakes and safety

- **Spaces around `=`.** `name = value` runs a command called `name`. Write
  `name=value`, then use `printf` to check it.
- **An unquoted variable in a `rm` or a `mv`.** A value with a space becomes two
  arguments, and the command acts on the wrong path. Quote it, and read
  [rm](../02-files/rm.md) before you remove anything.
- **A variable name in capitals.** Names like `PATH`, `HOME` and `IFS` are
  reserved by the shell. Use lower case for your own variables, so a new script
  cannot overwrite `PATH` by accident.
- **`export` inside a script that sets up the environment.** It reaches the
  children of that script only. To change your interactive shell, put the line
  in `~/.zshrc`, as [shell startup files](../10-shell/startup-files.md)
  explains.
- **Forgetting `local` in a function.** The assignment then changes a variable
  outside the function, which is a common cause of a value that "changes itself"
  later in the script.
- **Reading a value with `$value` where a word is needed.** `[ $value = on ]`
  fails when the value is empty or has a space, because the test gets the wrong
  number of arguments. Use `[ "$value" = on ]` or `[[ $value == on ]]`.
- **A password or a token in an assignment.** It stays in the shell history and
  in the process list, and in a script it stays in the file. Read it with
  [reading input](reading-input.md) instead.
- **`$(...)` when the output is large.** The whole output is held in memory, and
  trailing newlines are removed. For a large file, read it line by line with a
  loop instead.
- **Relying on a variable that may be unset.** With `set -u` an unset variable
  stops the script, and without it the variable silently becomes empty. Write
  `${name:-}` or `${name:-default}` when the value is optional.

## Related commands

- [the shebang line](shebang.md) for the line that decides which shell reads the
  assignment.
- [conditionals](conditionals.md) for testing a value once it is set.
- [loops](loops.md) for reading a list of values one at a time.
- [functions](functions.md) for `local` and for passing values as arguments.
- [reading input](reading-input.md) for values that come from a person rather
  than from the script.
- [quoting and escaping](../10-shell/quoting-and-escaping.md) for the same rules
  at the prompt.
- [environment variables and PATH](../10-shell/environment-and-path.md) for
  exported variables and the search path.
- [14. Scripting](README.md) for the rest of this category.
