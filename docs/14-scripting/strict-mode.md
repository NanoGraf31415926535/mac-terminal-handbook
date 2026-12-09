# Strict mode

The four settings `set -e`, `set -u`, `set -o pipefail` and `set -x` make a
script stop or talk when something goes wrong, and each one has a gap you should
know about.

**Checked on:** written for macOS 14 (Sonoma) with zsh 5.9 and the bash 3.2 that
ships as `/bin/bash`. The examples were run with bash 5 in a temporary directory
on Linux; the zsh behaviour comes from the zsh manual and is marked unverified
where it could not be confirmed here, and anything that needs the macOS default
files or a real Mac is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
set -e
set -u
set -o pipefail
set -x

set -euo pipefail

set +e
set +x
```

`set -euo pipefail` is the same settings on one line: `-e` and `-u` are single
letters, and `-o pipefail` names an option. A `+` turns a setting off again.
Put the line near the top of the script, after the `#!` line and a comment about
what the script does.

## Common flags and options

| Setting | What it does |
| --- | --- |
| `set -e` | Stop when a command fails, with some exceptions listed below. Also written `set -o errexit`. |
| `set -u` | Stop when the script reads a variable that was never set. Also written `set -o nounset`. |
| `set -o pipefail` | Make a pipeline return the first failure in it, not the status of the last command. |
| `set -x` | Print each command to standard error before it runs, with a `+` prefix. |
| `set +e`, `set +u`, `set +o pipefail`, `set +x` | Turn the same setting off. |
| `PS4` | The prefix for `set -x` lines. The default is `+ `. |
| `trap 'code' ERR` | Run code when `set -e` would have stopped. A way to log a failure, in bash only. |

`set -e` stops at the first failing command but it does not undo anything. A
script that has already moved a file stays half done. Stopping early is safer
than carrying on, not safe by itself.

## Examples

### 1. A script with and without set -e

```sh
cd "$(mktemp -d)"
cat > loose.sh <<'EOF'
#!/bin/bash
printf 'start\n'
false
printf 'end\n'
EOF
cat > tight.sh <<'EOF'
#!/bin/bash
set -e
printf 'start\n'
false
printf 'end\n'
EOF
chmod +x loose.sh tight.sh
./loose.sh
printf 'loose status: %s\n' "$?"
./tight.sh
printf 'tight status: %s\n' "$?"
```

This runs in a temporary directory. The loose script prints `start` and `end`
and exits 0. The tight script prints `start`, stops at `false`, and exits 1.
Nothing printed an error, because `false` produces no message: `set -e` stops
quietly, which is why a message before the failing command helps.

### 2. set -u and a variable that was never set

```sh
cat > unset.sh <<'EOF'
#!/bin/bash
set -u
printf 'home: %s\n' "$HOME"
printf 'missing: %s\n' "$NOT_SET_ANYWHERE"
printf 'never printed\n'
EOF
chmod +x unset.sh
./unset.sh
printf 'status: %s\n' "$?"
```

The script prints `home:` with the real home directory, then stops with
`NOT_SET_ANYWHERE: unbound variable` and status 1. Use `"${NOT_SET_ANYWHERE-}"`
when a value is allowed to be empty. `set -u` catches a name that was never set,
not one that was set to an empty string, so `name=""` passes.

### 3. set -o pipefail and a failure inside a pipeline

```sh
cat > pipe.sh <<'EOF'
#!/bin/bash
printf 'without pipefail:\n'
false | true
printf 'status: %s\n' "$?"
set -o pipefail
printf 'with pipefail:\n'
false | true
printf 'status: %s\n' "$?"
EOF
chmod +x pipe.sh
./pipe.sh
```

The output is `without pipefail:`, `status: 0`, `with pipefail:`, `status: 1`.
Without it, the pipeline returns the status of its last command, so the failure
of `false` disappears. Add `-e` and the second pipeline stops the script. This
is the gap that lets a broken `grep` in a pipeline look like success.

### 4. What set -e does not catch

```sh
cat > gaps.sh <<'EOF'
#!/bin/bash
set -e

if false; then
  printf 'if branch\n'
fi
printf 'after if\n'

false || printf 'after ||\n'

! false
printf 'after !\n'

f() {
  local value=$(false)
  printf 'local masked the failure: [%s]\n' "$value"
}
f

printf 'script end\n'
EOF
chmod +x gaps.sh
./gaps.sh
printf 'status: %s\n' "$?"
```

Everything prints and the status is 0. A command used as a condition is allowed
to fail. A command before `||` is allowed to fail, because the `||` handles it.
A negated command is allowed to fail, because `!` turns the failure into a
success. And `local value=$(false)` masks the failure, because `local` itself
succeeds. Write those two lines apart:

```sh
local value
value=$(false)
```

That form stops the script, as the gap in `local` suggests it should.

### 5. The full line, in a script you would keep

```sh
cat > strict.sh <<'EOF'
#!/bin/bash
set -euo pipefail

target=${1-}
if [ -z "$target" ] || [ ! -d "$target" ]; then
  printf 'usage: strict.sh directory\n' >&2
  exit 2
fi

count=$(find "$target" -type f | wc -l | tr -d ' ')
printf 'files: %s\n' "$count"
EOF
chmod +x strict.sh
./strict.sh .
./strict.sh
printf 'status: %s\n' "$?"
```

This runs in a temporary directory and counts the files in the current one. The
first call prints a number. The second prints the usage line and exits 2. With
`set -u`, `$1` alone would stop the script on a bare call, so the script reads
`${1-}` and checks it. `pipefail` matters here too: if `find` fails, the pipeline
fails even though `wc` succeeds. The full walkthrough is on
[writing and debugging](writing-and-debugging.md), which also shows `set -x`, a
worked trace and `bash -n`.

## Variations

### macOS (BSD) versus GNU/Linux

These are shell settings, not program flags, so they behave the same on both
systems when the shell is the same. The shell is what differs:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| Login shell | zsh 5.9 | bash 5 |
| `/bin/sh` | bash 3.2 in POSIX mode | dash on Debian and Ubuntu |
| `set -o pipefail` in `/bin/sh` | works, because sh is bash | fails in dash |
| `set -e` in `/bin/sh` | POSIX behaviour | POSIX behaviour |
| Programs a script calls | BSD tools | GNU tools |

A script written for `/bin/sh` cannot rely on `pipefail`, because dash has no
such option. If the script must run on a Mac and on a Linux machine, use
`#!/bin/bash` and accept that Linux users may have a newer bash, or test for the
option before you set it.

### zsh versus bash

| Point | zsh 5.9 | bash 3.2 |
| --- | --- | --- |
| `set -e`, `set -u` | same | same |
| `set -o pipefail` | supported | supported |
| `set -x` output | standard error, with `PS4` | standard error, with `PS4` |
| `trap ... ERR` | not the same: zsh uses `TRAPZERR` | works |
| `$LINENO` in `PS4` | not used; zsh has `%i` | works |

Both shells support the three safety settings, which is why `set -euo pipefail`
appears at the top of scripts written for either one. The `trap` row is the one
that breaks a copied script: a function named `TRAPZERR` in zsh, a `trap` on
`ERR` in bash. Unverified: that difference was read from the zsh manual and was
not run here.

## Common mistakes and safety

- **Typing `set -e` in a Terminal window.** It applies to your interactive shell,
  so the next failing command can close the window with no way to see why. Put
  the settings inside the script, or run `bash -e script`.
- **Expecting `set -e` to catch everything.** It does not see a command used as
  a condition, a command handled with `||`, a negated command, a masked failure
  in `local x=$(...)`, or a program that prints an error and exits 0.
- **`set -u` with `$1` and no check.** A bare call stops the script with an
  unbound variable message. Write `"${1-}"`, or check `$#` first.
- **Thinking `set -u` catches an empty value.** `name=""` is set, so it passes.
  Test with `[ -z "$name" ]` when empty is a problem.
- **No `pipefail` with `set -e`.** `set -e` alone sees the last command of a
  pipeline only, so a failure earlier in the pipe is lost.
- **`set -x` on a script that handles a secret.** The trace prints every command
  after expansion, so a password or a personal access token lands on standard
  error and often in a log. Turn the trace off around those lines, and never
  paste a token into a script or a chat.
- **Leaving `set -x` in a finished script.** It makes the output hard to read and
  can fill a log. Remove it, or keep it behind a `-v` flag.
- **Using `set -e` as a substitute for checking.** A half finished script can
  still leave a file moved and its backup deleted. Stop early, and write the
  steps so that a stop leaves the work in a state you can repeat.

## Related commands

- [writing and debugging](writing-and-debugging.md) for `set -x`, `bash -n` and
  shellcheck in a worked session.
- [exit codes](exit-codes.md) for the status that `set -e` reacts to.
- [conditionals](conditionals.md) for the `if` and `||` forms that switch
  `set -e` off.
- [variables and quoting](variables-and-quoting.md) for `"${name-}"` and the
  quoting rules that `set -u` works with.
- [arguments and getopts](arguments-and-getopts.md) for reading arguments
  without tripping `set -u`.
- [bash versus zsh](../bash-vs-zsh.md) for the version of bash that ships with
  macOS.
- [The scripting cheatsheet](../cheatsheets/14-scripting.md) for the one screen
  version.
