# 10. Shell

The shell itself, rather than a single command: the program that reads a line in
Terminal, expands it, and starts what you asked for. These pages explain the
parts of that job a beginner meets in the first weeks, and the parts that behave
differently in zsh and bash.

Terminal on macOS starts a login zsh, and bash 3.2 is still installed. A recipe
that works at the prompt can fail in a script, and a Linux guide usually assumes
bash. The pages here say which shell they mean at each step.

| Page | What it covers |
| --- | --- |
| [What a shell is and how zsh differs from bash on macOS](what-a-shell-is.md) | Builtins, functions, external programs, login and interactive shells. |
| [The prompt and PS1](prompt-and-ps1.md) | The prompt string, the zsh and bash sequences, colour and the right prompt. |
| [Environment variables and PATH](environment-and-path.md) | Shell variables, exported variables, and the search path. |
| [Aliases and functions](aliases-and-functions.md) | Short names for a command line, and small functions with arguments. |
| [Quoting and escaping](quoting-and-escaping.md) | Single quotes, double quotes, backslashes and the splitting rules. |
| [Redirection and pipes](redirection-and-pipes.md) | The three streams, `>` and its relatives, heredocs and pipelines. |
| [Job control and background processes](job-control.md) | `&`, `jobs`, `fg`, `bg`, `wait`, `nohup` and `disown`. |
| [Shell startup files](startup-files.md) | `.zshrc`, `.zprofile`, `.bash_profile` and the order they load in. |
| [History and completion](history-and-completion.md) | Recall, search, the history file, and Tab completion. |

## Where to start

1. [What a shell is and how zsh differs from bash on macOS](what-a-shell-is.md)
   first, so the rest of the pages have a frame.
2. [Quoting and escaping](quoting-and-escaping.md) next. Most broken commands
   are a quoting mistake, and the fix is easier to learn than the symptom.
3. [Environment variables and PATH](environment-and-path.md) and
   [Aliases and functions](aliases-and-functions.md), which are the two changes
   people make to their own shell.
4. [Redirection and pipes](redirection-and-pipes.md), then
   [Shell startup files](startup-files.md), where those lines go to last.
5. [Job control](job-control.md), [history and completion](history-and-completion.md)
   and [the prompt](prompt-and-ps1.md) as you need them.

## What needs care

- An edit to a startup file affects every new Terminal window. Keep a copy, and
  test with `zsh -n` or in a `zsh -f` shell first.
- `>` empties the target before the command runs. A pipeline reports the status
  of its last command unless `pipefail` is on.
- A `PATH` that replaces instead of extends stops most commands from being
  found. A directory you do not control at the front of `PATH` can shadow a real
  command.
- History and the pasteboard record secrets that were typed or copied. Do not
  paste either into an issue.
- The interactive parts, such as `Ctrl+R`, the job control keys and the prompt
  as it is drawn, cannot be checked by a script. They are marked unverified on
  the page and listed in [manual checks](../manual-checks.md).

## Reference pages

- [bash versus zsh](../bash-vs-zsh.md) for the differences in more detail.
- [BSD versus GNU](../bsd-vs-gnu.md) for the tools the shell starts.

## Going further

- [Shell cheatsheet](../cheatsheets/10-shell.md) for the one screen version.
- [Manual checks](../manual-checks.md) for the checks that need a person.
- Previous category: [macOS tools](../09-macos-tools/README.md).
- Next category: [Security](../11-security/README.md), which is not written yet.
- Back to the [handbook index](../../README.md).
