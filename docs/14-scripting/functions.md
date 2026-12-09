# Functions

Give a block of commands a name, so a script can run it more than once without
copying it.

**Checked on:** written for macOS 14 (Sonoma) with zsh 5.9 and the bash 3.2 that ships as /bin/bash. The examples were run with bash and zsh on Linux in a temporary directory; the macOS specific behaviour comes from the macOS 14 manual pages and is marked unverified where it could not be confirmed, and anything that needs the macOS default files is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
name() {
  local value="$1"
  printf '%s\n' "$value"
}

function name {
  printf '%s\n' "$1"
}

name one
```

Both forms define a function, and both shells accept both of them. The `name()
{ }` form is the one that also works in POSIX `sh`, so it is the form to write.
The body is a list of commands between braces, and there must be a space or a
newline after `{` and a `;` or a newline before `}`.

## Common flags and options

| Form | What it does |
| --- | --- |
| `name() { ...; }` | Define a function. The name needs no prefix. |
| `local name=value` | Make the variable local to this function. |
| `return 1` | End the function with status 1. Only 0 to 255 are meaningful. |
| `return` | End the function with the status of the last command. |
| `$1`, `$2` | The arguments of the function, not of the script. |
| `"$@"` | All arguments of the function, each one whole. |
| `$#` | How many arguments the function got. |
| `shift` | Drop the first argument, for a loop over the rest. |
| `unset -f name` | Remove the function. |
| `type name` | Show whether a name is a function, an alias or a program. |

A function runs in the current shell, so a `cd` inside it changes the directory
of the caller afterwards. That is different from a script, which runs in its own
process, and it is one reason to keep functions small and predictable.

## Examples

### 1. Define, call, and keep variables local

```sh
cd "$(mktemp -d)"
greet() {
  local who="$1"
  printf 'Hello, %s\n' "$who"
}
greet Ada
greet "Grace Hopper"
```

This runs in a temporary directory. The function takes one argument, keeps it in
a variable marked `local`, and prints it. Without `local`, `who` would stay set
in the script after the call, and a later function could see the wrong value.
Quote `"$who"` so a name with a space stays one word.

### 2. Use the return status as the result

```sh
cd "$(mktemp -d)"
printf 'one\n' > notes.txt
have_notes() {
  [ -f "$1" ]
}
if have_notes notes.txt; then
  printf 'found the file\n'
fi
if have_notes missing.txt; then
  printf 'this line does not print\n'
else
  printf 'no such file\n'
fi
```

`return` sets the status a caller can test, which is what `if` reads. It cannot
carry a string back. Here the function returns the status of the `[ -f ]` test,
0 for true and 1 for false, and the second call takes the `else` branch. Statuses
above 255 are cut down to 8 bits, and status 1 is the usual way to say no.

### 3. Return a string by printing it and capturing it

```sh
cd "$(mktemp -d)"
upper_name() {
  printf '%s\n' "$1" | tr '[:lower:]' '[:upper:]'
}
result="$(upper_name ada)"
printf 'result: %s\n' "$result"
```

A function gives a value back by printing it, and the caller takes the text with
`$(...)`. Here the result is `ADA`. Two things to keep in mind: the trailing
newline is removed, so a value that ends with a newline loses it, and the
function runs in a subshell in this form, so any variable it sets is gone
afterwards. When a function must change a variable of the caller, do not capture
its output.

### 4. Pass the arguments through

```sh
cd "$(mktemp -d)"
show_args() {
  printf 'count: %s\n' "$#"
  for arg in "$@"; do
    printf 'arg: [%s]\n' "$arg"
  done
}
show_args one "two words" three
```

The function sees the arguments it was called with, not the arguments of the
script, so `show_args` prints a count of 3 and each value on its own line.
`"$@"` keeps `two words` as one argument. The loop over `"$@"` is the safe way to
walk arguments, because `for arg in $@` without quotes splits them again.

### 5. A function is not visible to a child process

```sh
cd "$(mktemp -d)"
only_here() { printf 'inside\n'; }
only_here
bash -c 'only_here'
```

This runs in a temporary directory. The first call prints `inside`. The second
prints `only_here: command not found`, because the new bash has its own set of
functions and the definition was never passed to it. To share code with a child,
put the function in a file and load it with `. ./lib.sh` from both scripts, or
put the file in your `PATH` and run it as a program. bash alone has
`export -f name`, and zsh does not have it, so a script that must work in both
shells should not use it.

### 6. Check what a name means, and take a function away

```sh
cd "$(mktemp -d)"
ls() { printf 'not the real ls\n'; }
ls
type ls
unset -f ls
ls > /dev/null
```

This runs in a temporary directory. After the definition, `ls` calls the function
and prints the message, and `type` says it is a function. After `unset -f`, `ls`
is the program again. A function shadows a command with the same name for the
rest of the script, which is useful for a small wrapper and confusing when it
happens by accident. Use `command ls` inside a wrapper to reach the real program.

## Variations

### macOS (BSD) versus GNU/Linux

Functions are shell syntax, so the rules do not come from a BSD or GNU tool.
What changes is the shell and the commands inside the body:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| `/bin/sh` and the `name() { }` form | works, because `sh` is bash | works under dash too |
| `/bin/sh` and the `function name` form | works | fails under dash |
| `/bin/bash` | 3.2.57, no `export -f` problems | 4 or 5 |
| A tool with a BSD flag in the body | `sed -i ''` and `date -v` | `sed -i` and `date -d` |

A function is a good place to hide a platform difference: write one version of
the body per system, and let the rest of the script call the same name.

### zsh versus bash

| Point | zsh 5.9 | bash 3.2 |
| --- | --- | --- |
| `name() { ...; }` | supported | supported |
| `function name { ...; }` | supported | supported |
| `local` inside a function | supported | supported |
| `local` outside a function | accepted by zsh, unverified on 5.9 | error, "can only be used in a function" |
| `export -f name` | not supported | supported |
| Removing a function | `unfunction name`, and `unset -f` works too | `unset -f name` |
| Arrays in the body | numbered from 1 | numbered from 0 |

`unset -f` works in both shells, which is why the examples use it. Keep the
array numbering in mind when a function takes a list: `"$@"` behaves the same in
both, and a named array does not.

## Common mistakes and safety

- **Forgetting `local`.** The function then changes a variable that other parts
  of the script use, and the symptom appears far from the cause. Mark every
  variable inside a function `local` unless it is meant to escape.
- **Expecting `return` to carry text.** `return "hello"` is an arithmetic
  expression, not a string return. Print the value and capture it, or set a
  variable in the caller.
- **Calling a function before it is defined.** The definition must run before the
  call, because the shell reads a script from top to bottom. Put the definitions
  at the top, or load them from a file.
- **`$1` inside a function when you meant the script argument.** The function has
  its own `$1`. Save the script argument in a variable before the first call, or
  pass it in.
- **`for arg in $@`.** This splits each argument again. Use `"$@"`, as in
  example 4.
- **A function that shadows a command by accident.** A function called `test`,
  `cd` or `ls` changes every later call in the script. Use a clearer name, or
  `command name` to reach the real program.
- **Capturing output from a function that also prints errors.** `$(...)` takes
  standard output only, so an error printed to standard error still reaches the
  terminal, which is usually what you want. Do not merge the two streams unless
  you mean to.
- **A function that hides a failure with `|| true`.** The caller then sees status
  0 and cannot tell what happened. Return the real status, or print a message
  and return a status that matches.
- **A function long enough to need a page.** When the body scrolls, it is usually
  two functions or a separate script. Short functions are easier to test on their
  own.

## Related commands

- [variables and quoting](variables-and-quoting.md) for `local` and for reading a
  value back.
- [conditionals](conditionals.md) for testing the status a function returns.
- [loops](loops.md) for a body that walks `"$@"` or a glob.
- [arguments and getopts](arguments-and-getopts.md) for the arguments of the
  script as opposed to those of a function.
- [exit codes](exit-codes.md) for the difference between `return` and `exit`.
- [aliases and functions](../10-shell/aliases-and-functions.md) for the same
  idea at the prompt, where a function lasts for the session.
- [14. Scripting](README.md) for the rest of this category.
