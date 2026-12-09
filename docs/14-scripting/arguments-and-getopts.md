# Script arguments and getopts

A script reads what the caller typed after its name through the positional
parameters, and `getopts` reads the options among them one at a time.

**Checked on:** written for macOS 14 (Sonoma) with zsh 5.9 and the bash 3.2 that
ships as `/bin/bash`. The examples were run with bash 5 in a temporary directory
on Linux; the zsh behaviour comes from the zsh manual and is marked unverified
where it could not be confirmed here, and anything that needs the macOS default
files or a real Mac is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
script.sh first second third

printf '%s\n' "$0" "$1" "$#"

shift
shift 2

while getopts ":vo:" opt; do
  case "$opt" in
    v) verbose=1 ;;
    o) outfile=$OPTARG ;;
    \?) printf 'unknown option: %s\n' "$OPTARG" >&2; exit 2 ;;
    :) printf '%s needs a value\n' "$OPTARG" >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
```

The shell splits the words after the script name into positional parameters
`$1`, `$2` and so on. `getopts` walks the ones that start with a dash and sets
one variable per option. Both shells build this in, so a script that uses only
`getopts` runs the same in bash and in zsh.

## Common flags and options

These are not flags of a program. They are the names the shell fills in, and the
options of the `getopts` builtin.

| Name | What it holds |
| --- | --- |
| `$0` | The script as it was called, for example `./report.sh` or `tools/report.sh`. |
| `$1` to `$9` | The first nine arguments. |
| `${10}` | The tenth and later. Braces are required, because `$10` means `$1` followed by `0`. |
| `$#` | How many arguments there are. |
| `"$@"` | Every argument, each one kept whole as a separate word. |
| `"$*"` | Every argument joined into one word, with the first character of `IFS` between them. |
| `$@` and `$*` without quotes | Every argument, split again on whitespace. Do not use these. |
| `shift` | Drop `$1` and move the others down one place. |
| `shift n` | Drop the first n arguments. |
| `$OPTARG` | The value of the option `getopts` just read, or the bad letter in an error. |
| `$OPTIND` | The index of the next argument for `getopts` to look at. |
| `getopts "ab:" opt` | Reads options into `opt`. A colon after a letter means the option takes a value. |
| `getopts ":ab:" opt` | A leading colon makes `getopts` quiet, so your `case` can print the error. |

`getopts` stops at the first argument that does not start with a dash, or at
`--`. It has no support for long options such as `--verbose`, and neither shell
adds that. Long options need a `case` loop of your own, or the GNU `getopt`
program, which is not part of macOS.

## Examples

### 1. Read the first argument and the script name

```sh
cd "$(mktemp -d)"
cat > greet.sh <<'EOF'
#!/bin/bash
printf 'script: %s\n' "$0"
printf 'first:  %s\n' "$1"
EOF
chmod +x greet.sh
./greet.sh Ada
```

This runs in a temporary directory, so nothing outside it is touched. The output
is `script: ./greet.sh` and `first:  Ada`. `$0` is the path the shell used, not
the full path on disk. Run the same script as `bash greet.sh` and `$0` is
`greet.sh`.

### 2. Count the arguments and pass them on

```sh
cat > count.sh <<'EOF'
#!/bin/bash
printf 'count: %d\n' "$#"
for arg in "$@"; do
  printf 'arg: [%s]\n' "$arg"
done
EOF
chmod +x count.sh
./count.sh "one file.txt" two
```

The output is `count: 2`, then `arg: [one file.txt]` and `arg: [two]`. The quotes
around `"$@"` keep the first argument whole even though it has a space in it.
With plain `$@` the loop would print three lines.

### 3. What happens after the ninth argument

```sh
cat > many.sh <<'EOF'
#!/bin/bash
printf '$9 is %s\n' "$9"
printf '${10} is %s\n' "${10}"
printf '${11} is %s\n' "${11}"
EOF
chmod +x many.sh
./many.sh 1 2 3 4 5 6 7 8 9 ten eleven
```

The output is `$9 is 9`, `${10} is ten` and `${11} is eleven`. Without the braces,
`$10` is the value of `$1` with a `0` after it. This is the mistake that makes a
script read the wrong argument from the tenth one onwards.

### 4. shift to take a subcommand first

```sh
cat > tasks.sh <<'EOF'
#!/bin/bash
if [ "$#" -eq 0 ]; then
  printf 'usage: tasks.sh add|list [name]\n' >&2
  exit 2
fi

command=$1
shift

case "$command" in
  add) printf 'adding: %s\n' "${1-}" ;;
  list) printf 'no tasks yet\n' ;;
  *) printf 'unknown command: %s\n' "$command" >&2; exit 2 ;;
esac
EOF
chmod +x tasks.sh
./tasks.sh add "buy milk"
./tasks.sh list
```

This runs in a temporary directory. The output is `adding: buy milk`, then `no
tasks yet`. After `shift`, `$1` is the first argument of the subcommand, so each
branch reads its own arguments from a clean start. `${1-}` prints nothing instead
of failing when the argument is missing.

### 5. Read flags with getopts

```sh
cat > opts.sh <<'EOF'
#!/bin/bash
verbose=0
outfile=""

while getopts ":vo:" opt; do
  case "$opt" in
    v) verbose=1 ;;
    o) outfile=$OPTARG ;;
    \?) printf 'unknown option: %s\n' "$OPTARG" >&2; exit 2 ;;
    :) printf 'option -%s needs a value\n' "$OPTARG" >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

printf 'verbose=%s outfile=%s rest=%s\n' "$verbose" "$outfile" "$*"
EOF
chmod +x opts.sh
./opts.sh -v -o report.txt extra words
./opts.sh -o
./opts.sh -q
```

The output is `verbose=1 outfile=report.txt rest=extra words`, then `option -o
needs a value` and exit status 2, then `unknown option: q` and status 2. The
`shift $((OPTIND - 1))` removes the options, so `$@` holds only the plain
arguments. Skip that line and the loop arguments stay in place.

## Variations

### macOS (BSD) versus GNU/Linux

The positional parameters and `getopts` belong to the shell, so they are the
same on both systems. The differences come from the tools that parse options:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| `/usr/bin/getopt` | BSD getopt, short options only | GNU getopt, long options with `--` |
| Long options from a shell script | `getopts` cannot, `getopt` cannot | GNU `getopt -o vo: --long verbose,output:` |
| `getopts` | shell builtin | shell builtin |
| Default shell | zsh | bash |

Do not copy a GNU `getopt --long` line into a script that has to run on a Mac.
It fails there unless the reader installs `gnu-getopt` from Homebrew and calls
the new name, which is unverified here.

### zsh versus bash

| Point | zsh 5.9 | bash 3.2 |
| --- | --- | --- |
| `"$@"`, `$#`, `${10}` | same | same |
| `$0` inside a function | the function name | the script name |
| `OPTIND` inside a function | set to 1 on entry, restored on exit | unchanged |
| Arrays | numbered from 1 | numbered from 0 |
| `getopts` | builtin, accepts `+x` as well as `-x` | builtin, `-x` only |

The `$0` row matters for a function that prints a script name. zsh sets the
`FUNCTION_ARGZERO` option by default, which gives the function its own `$0`.
`unsetopt functionargzero` gives the bash behaviour. The `OPTIND` row matters
for a function that calls `getopts` and runs twice: zsh starts it fresh each
time, bash keeps the old value, so a bash function has to set `OPTIND=1` itself.
Unverified: both rows were read from the zsh manual and were not run here.

## Common mistakes and safety

- **`$@` without quotes.** Each argument is split again, so a file name with a
  space becomes two arguments and a wrapper script loses the difference.
  Write `"$@"` every time.
- **`$10` for the tenth argument.** It is `$1` followed by `0`. Write `${10}`.
- **Leaving the options in `$@`.** Without `shift $((OPTIND - 1))` the loop
  reads the flags again later, and `case` sees `-v` where it expects a file
  name.
- **`$*` where `"$@"` was meant.** `"$*"` joins everything into one word, which
  a function that passes arguments on cannot undo.
- **Reading `$1` when it may be missing.** With `set -u` this stops the script,
  and without it the value is empty. Write `"${1-}"` or check `$#` first.
- **Long options with `getopts`.** There is no such support. `--verbose` arrives
  as `-` followed by `-verbose`, and `getopts` reports the first letter. Parse
  long options with a `case` loop of your own, or do not offer them.
- **A silent failure from `getopts`.** Without a leading colon in the optstring,
  `getopts` prints its own message and sets `opt` to `?`. With the colon, your
  `case` must handle both `\?` and `:`, or a bad option becomes a no-op.
- **Resetting `OPTIND` in bash.** A function that parses options keeps the last
  value between calls. Start the function with `OPTIND=1`.
- **A secret as an argument.** `./deploy.sh -t "$token"` puts the token in the
  process list (`ps`) and in your shell history. Read it from the environment
  or from a prompt, and never paste a personal access token into a script.
## Related commands

- [shebang](shebang.md) for the first line that chooses the shell.
- [variables and quoting](variables-and-quoting.md) for the quoting rules that
  `"$@"` depends on.
- [loops](loops.md) for the `while` loop around `getopts`.
- [functions](functions.md) for `local`, `return` and `$0` inside a function.
- [exit codes](exit-codes.md) for the status 2 that a usage error returns.
- [strict mode](strict-mode.md) for why `${1-}` is safer than `$1`.
- [reading input](reading-input.md) for arguments that come from the keyboard.
- [writing and debugging](writing-and-debugging.md) to test a script that takes
  options.
- [The scripting cheatsheet](../cheatsheets/14-scripting.md) for the one screen
  version.
