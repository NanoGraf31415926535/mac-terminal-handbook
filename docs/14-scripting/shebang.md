# The shebang line

The first line of a script that names the program which should read the rest of
the file.

**Checked on:** written for macOS 14 (Sonoma) with zsh 5.9 and the bash 3.2 that ships as /bin/bash. The examples were run with bash and zsh on Linux in a temporary directory; the macOS specific behaviour comes from the macOS 14 manual pages and is marked unverified where it could not be confirmed, and anything that needs the macOS default files is listed in [manual checks](../manual-checks.md).

## Syntax

```sh
#!/bin/zsh
#!/bin/bash
#!/bin/sh
#!/usr/bin/env bash
```

`#!` must be the first two characters of the file. The rest of the line is the
path of an interpreter, which the kernel starts with the script as its
argument. The line is a comment to the shell once the script is running, so it
costs nothing and changes everything about which shell reads the file.

## Common flags and options

| Line | Which program runs the script |
| --- | --- |
| `#!/bin/zsh` | The zsh that ships with macOS, which is 5.9 on macOS 14. |
| `#!/bin/bash` | The bash that ships with macOS, which is 3.2.57 on macOS 14. |
| `#!/bin/sh` | bash 3.2 in POSIX mode on macOS 14. Unverified on later releases. |
| `#!/usr/bin/env bash` | The first `bash` in your `PATH`, which may be a newer Homebrew bash. |
| `#!/usr/bin/env zsh` | The first `zsh` in your `PATH`, usually the system one. |
| `#!/usr/bin/env python3` | The same idea for another language, not only for shells. |

The two styles differ in one way that matters. `/bin/bash` names one exact file,
and that file is 3.2 on macOS. `env bash` searches `PATH`, so the script picks up
whatever the reader has installed. A script with `#!/usr/bin/env bash` can behave
differently on two Macs that have different bash versions.

## Examples

### 1. A script that names zsh

```sh
cd "$(mktemp -d)"
cat > hello.sh <<'EOF'
#!/bin/zsh
printf 'Hello from %s\n' "$ZSH_VERSION"
EOF
chmod +x hello.sh
./hello.sh
```

This runs in a temporary directory, so nothing outside it is touched. `chmod +x`
adds the execute permission, which the file needs before the kernel will read
the first line. `./hello.sh` runs the file as a program, and the kernel then uses
the interpreter on the first line. On macOS 14 the output names zsh 5.9.

### 2. The same script with bash

```sh
cd "$(mktemp -d)"
cat > hello.sh <<'EOF'
#!/bin/bash
printf 'Hello from %s\n' "$BASH_VERSION"
EOF
chmod +x hello.sh
./hello.sh
```

Here `/bin/bash` is 3.2.57, so the output starts with `3.2.57`. That matters
before you copy a bash recipe from a Linux page: bash 3.2 has no associative
arrays, no `mapfile`, no `${name,,}` for lower case, and no `globstar` option.
A feature that bash 5 has will fail here with a syntax error, not with a warning.

### 3. Ask the script which shell is running it

```sh
cd "$(mktemp -d)"
cat > which.sh <<'EOF'
#!/bin/zsh
printf 'zsh: %s\n' "${ZSH_VERSION:-not zsh}"
printf 'bash: %s\n' "${BASH_VERSION:-not bash}"
EOF
chmod +x which.sh
./which.sh
bash which.sh
sh which.sh
```

This runs in a temporary directory. The first line of output shows a zsh
version. The second and third runs start the script with a program you named on
the command line, so the shebang is ignored, and the output shows a bash version
instead. That is the next example in one line: the shebang proposes, the command
line decides.

### 4. The command line beats the shebang

```sh
cd "$(mktemp -d)"
cat > report.sh <<'EOF'
#!/bin/bash
printf 'running in %s\n' "${BASH_VERSION:-something else}"
EOF
chmod +x report.sh
./report.sh
zsh report.sh
```

`zsh report.sh` reads a bash script with zsh. Sometimes that works, because the
two shells share most of their syntax, and sometimes it fails in the middle of a
loop or an array. Use `./script.sh` when you want the shell the file asks for,
and use `bash script.sh` only when you mean to override it on purpose.

### 5. A shebang is only valid on the first line

```sh
cd "$(mktemp -d)"
printf '\n#!/bin/zsh\nprintf "one\\n"\n' > late.sh
chmod +x late.sh
./late.sh
```

The file starts with an empty line, so the kernel sees no `#!` and hands the file
to `/bin/sh`. On macOS that is bash 3.2 in POSIX mode, and the script then runs
in a shell it did not ask for. Nothing warns you. On the first line, the same
script runs in zsh.

### 6. Windows line endings break the first line

```sh
cd "$(mktemp -d)"
printf '#!/bin/sh\r\nprintf "one\\n"\r\n' > crlf.sh
chmod +x crlf.sh
./crlf.sh
```

The carriage return at the end of the first line becomes part of the interpreter
path, so the kernel looks for a program called `/bin/sh` followed by a carriage
return and cannot find it. The message mentions `bad interpreter` and shows a
`^M` at the end of the path. Unverified: the exact wording on macOS 14, because
the message comes from the shell that reports the failure.

To fix a file like this, look at it with `cat -v` or `file`, then convert it. On
macOS the bundled `sed` needs an argument after `-i`, as in
`sed -i '' $'s/\r$//' crlf.sh`. GNU sed uses `sed -i 's/\r$//' crlf.sh` without
the empty argument. Change the file in place only when you have a copy.

## Variations

### macOS (BSD) versus GNU/Linux

The `#!` line is handled by the kernel, not by a BSD or GNU tool, so the rule is
the same on both systems. The differences come from what the interpreter is:

| Point | macOS 14 | Most Linux systems |
| --- | --- | --- |
| `/bin/sh` | bash 3.2 in POSIX mode | dash on Debian and Ubuntu |
| `/bin/bash` | 3.2.57 | 4 or 5 |
| `/bin/zsh` | 5.9 | present on some systems, missing on others |
| Long options inside a script | the BSD tools take short flags | GNU tools add long flags |

The last row is the one that bites. A script with `#!/bin/sh` that calls
`grep -P` or `sed -i` without the empty argument works on the Linux machine it
was written on and fails on the Mac. The [BSD versus GNU](../bsd-vs-gnu.md) page
has the table for the tools a script usually calls.

### zsh versus bash

| Point | zsh 5.9 | bash 3.2 |
| --- | --- | --- |
| A shebang of `#!/bin/zsh` | runs the script | ignores the line, the kernel already chose the shell |
| `#!/bin/sh` behaviour | bash in POSIX mode, not zsh | bash in POSIX mode |
| Arrays | numbered from 1 | numbered from 0 |
| Associative arrays | `typeset -A` | not available in 3.2 |
| Unmatched glob | error by default | pattern passed through |

Terminal on macOS starts zsh, so a line pasted at the prompt runs in zsh. A file
with `#!/bin/bash` runs in bash 3.2 even then. When a script behaves differently
from the same commands typed by hand, check the first line before you check the
commands.

## Common mistakes and safety

- **No `chmod +x`.** The kernel refuses to run a file without the execute bit,
  and the shell prints `permission denied`. `chmod +x script.sh` fixes it. This
  is the most common first problem with a new script.
- **No shebang at all.** The file is then read by the shell you are typing in,
  which is zsh for a Terminal window and something else for a scheduled job. Add
  the line, so the file says what it needs.
- **A blank line or a space before `#!`.** The kernel looks only at the first two
  bytes. Anything else means `/bin/sh` runs the file, usually in bash 3.2.
- **`#!/bin/sh` while using bash syntax.** `[[ ]]`, arrays and `local` are not
  POSIX. They may work on macOS because `sh` is bash there, and then fail on a
  Linux server where `sh` is dash. Use `#!/bin/bash` when you need bash.
- **`#!/bin/bash` and bash 5 syntax.** On macOS this is 3.2. Test the script with
  `/bin/bash script.sh` on the Mac rather than with a newer bash.
- **`$'\r'` and other Windows habits.** Check a script that came from a Windows
  editor with `file script.sh`. The word `CRLF` in the output means the first
  line is broken.
- **A shebang with arguments.** `#!/bin/bash -e` passes `-e` as one argument on
  some systems and is not portable. Put `set -e` on the second line instead.
- **Running a script with `sh` or `bash` by habit.** `sh script.sh` ignores the
  shebang and can run the file in the wrong shell. Use `./script.sh`.
- **Trusting a script you downloaded.** The shebang says which program runs the
  file, not that the file is safe. Read it first, and see
  [Gatekeeper and quarantine](../11-security/gatekeeper-and-quarantine.md).

## Related commands

- [variables and quoting](variables-and-quoting.md) for the next thing a new
  script needs.
- [exit codes](exit-codes.md) for what the script returns to its caller.
- [writing and debugging](writing-and-debugging.md) for `bash -n`, `zsh -n` and
  `set -x`.
- [strict mode](strict-mode.md) for the `set` line that follows the shebang.
- [bash versus zsh](../bash-vs-zsh.md) for the version differences in full.
- [shell startup files](../10-shell/startup-files.md) for what a login shell
  reads before the script starts.
- [14. Scripting](README.md) for the rest of this category.
