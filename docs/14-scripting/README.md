# 14. Scripting

Writing shell scripts that other people can run: the `#!` line, variables and
quoting, conditionals, loops, functions, arguments, exit codes, strict mode,
reading input, and how to write and debug a small script from an empty file.

A script is a text file with two parts that matter more than the rest. The first
is the `#!` line, which decides whether the shell that runs it is zsh or bash.
The second is quoting, which decides whether a value stays one word or splits
into several. Most broken scripts on a Mac break on one of those two, or on a
third: the script declares `/bin/bash`, and macOS ships bash 3.2, so a feature
from a newer bash is simply not there.

macOS defaults to zsh, so a command you paste into Terminal is read by zsh. A
script that starts with `#!/bin/bash` is read by bash 3.2 instead, whichever
shell you type in. Every page here says which shell a piece of code needs, and
what changes when the other one reads it.

| Page | What it covers |
| --- | --- |
| [The shebang line](shebang.md) | Why `#!/bin/zsh` or `#!/bin/bash` matters, and the errors that come from the wrong one. |
| [Variables and quoting](variables-and-quoting.md) | Assignment, quotes, `$name`, `${name}`, arrays and `export`. |
| [Conditionals](conditionals.md) | `if`, `test`, `[ ]`, `[[ ]]` and `case`. |
| [Loops](loops.md) | `for`, `while`, `until`, `read`, and the subshell trap in a pipeline. |
| [Functions](functions.md) | Definitions, `local`, `return` as a status, and capturing output. |
| [Script arguments and getopts](arguments-and-getopts.md) | `$0`, `$1` to `$9`, `$#`, `"$@"`, `shift` and `getopts`. |
| [Exit codes](exit-codes.md) | `$?`, `exit`, and the status a script returns without one. |
| [Strict mode](strict-mode.md) | `set -euo pipefail`, what each setting catches, and what it misses. |
| [Reading input](reading-input.md) | `read`, prompts, silent input, and reading a file line by line. |
| [Writing and debugging a small script](writing-and-debugging.md) | Build one script end to end, then check it with `shellcheck`, `bash -n` and `set -x`. |

## Where to start

1. [The shebang line](shebang.md) and [Variables and quoting](variables-and-quoting.md),
   because a script that gets those two right is already half working.
2. [Exit codes](exit-codes.md) next, so you can tell a script that finished from
   one that failed.
3. [Conditionals](conditionals.md) and [Loops](loops.md), which are most of what
   a script does with its input.
4. [Script arguments and getopts](arguments-and-getopts.md) once the script
   takes input from the person who runs it.
5. [Reading input](reading-input.md) for prompts, and [Functions](functions.md)
   when the script grows past one screenful.
6. [Strict mode](strict-mode.md) before you hand the script to anyone else.
7. [Writing and debugging a small script](writing-and-debugging.md) last, as the
   worked example that puts all of it together.

## What needs care

- **`/bin/bash` on macOS is bash 3.2.** Much of what is written about bash
  assumes 4 or 5. There are no associative arrays, no `mapfile`, no `${var,,}`
  and no `globstar`, so `**` behaves like a single `*`. If a script needs a
  newer bash, install one with Homebrew and say so in the `#!` line.
- **The `#!` line decides the shell, not the window you type in.** Running
  `bash script.sh` ignores the `#!` line, and so does `zsh script.sh`. Use
  `./script.sh` when you want the declared shell.
- **A script you downloaded is a program.** Read it before `chmod +x`, and see
  [Gatekeeper and quarantine](../11-security/gatekeeper-and-quarantine.md) for
  what the quarantine flag does.
- **A secret in a script is a secret in the history.** A password, token or key
  pasted into a script, a chat or a document stays there. A personal access
  token is a password: keep it in the keychain or a password manager, and revoke
  it if it leaks. `set -x` also prints the values of variables, so do not trace
  a script that handles one.
- **`set -e` is not a proof that the script stops on every error.** The
  [strict mode](strict-mode.md) page lists the cases it misses.
- **An example that writes files runs inside a directory made with `mktemp -d`**,
  and the page says so. Anything that needs a real Mac, such as the exact error
  wording in Terminal, is marked unverified and listed in
  [manual checks](../manual-checks.md).

## Going further

- [Scripting cheatsheet](../cheatsheets/14-scripting.md) for the one screen
  version.
- [bash versus zsh](../bash-vs-zsh.md) for the differences between the two
  shells in one place.
- [BSD versus GNU](../bsd-vs-gnu.md) for the commands a script calls, where the
  flags differ more than the shell does.
- [Quoting and escaping](../10-shell/quoting-and-escaping.md) and
  [redirection and pipes](../10-shell/redirection-and-pipes.md) from the shell
  category, which these pages build on.
- [Shell startup files](../10-shell/startup-files.md) for the files a login
  shell reads before your script runs.
- [Manual checks](../manual-checks.md) for what needs a real Mac.
- Previous category: [Git](../13-git/README.md).
- Back to the [handbook index](../../README.md).
