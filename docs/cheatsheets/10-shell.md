# Shell cheatsheet

The parts of the shell people reach for most, grouped by task. Each line links
to the page with the full explanation.

## Quoting

| Task | Command |
| --- | --- |
| Keep everything literal | [`'...'`](../10-shell/quoting-and-escaping.md) |
| Allow variables and commands | `"$name"`, `"$(command)"` |
| Escape one character | `my\ notes` |
| Escape sequences | `$'line one\nline two'` |
| Loop over files | `for f in *.txt; do printf '%s\n' "$f"; done` |
| Mark the end of a name | `"${name}.txt"` |

## Variables and PATH

| Task | Command |
| --- | --- |
| Set for this session | [`name=value`](../10-shell/environment-and-path.md) |
| Export to child processes | `export name=value` |
| Read one | `printenv HOME` |
| Read all | `env` |
| Show PATH as a list | `echo "$PATH"` then `tr ':' '\n'` |
| Append a directory | `PATH="$PATH:/opt/homebrew/bin"` |
| Put one first | `PATH="/opt/homebrew/bin:$PATH"` |
| zsh array form | `path+=(/opt/homebrew/bin)` |
| Find every copy | `which -a python3` |
| Make it last | add the line to `~/.zshrc` |

## Aliases and functions

| Task | Command |
| --- | --- |
| Define an alias | [`alias ll='ls -l'`](../10-shell/aliases-and-functions.md) |
| List aliases | `alias` |
| Remove one | `unalias ll` |
| Define a function | `name() { command; }` |
| Keep a variable local | `local name="$1"` |
| Pass all arguments | `"$@"` |
| Remove a zsh function | `unfunction name` |
| Remove a bash function | `unset -f name` |
| See what a name means | `type name` |
| Bypass an alias | `command ls` |

## Redirection and pipes

| Task | Command |
| --- | --- |
| Write to a file | [`command > file`](../10-shell/redirection-and-pipes.md) |
| Append | `command >> file` |
| Errors only | `command 2> err.txt` |
| Both streams | `command > file 2>&1` |
| Input from a file | `command < file` |
| Heredoc | `cat > file <<'EOF'` |
| Here string | `wc -l <<< 'one line'` |
| Pipeline | `sort file \| uniq -c` |
| File and screen | `command \| tee file` |
| Refuse to overwrite | `set -o noclobber` |

## Jobs

| Task | Command |
| --- | --- |
| Background | [`sleep 60 &`](../10-shell/job-control.md) |
| Its process ID | `$!` |
| List jobs | `jobs -l` |
| Bring to the front | `fg %1` |
| Continue in the background | `bg %1` |
| Suspend the foreground | `Ctrl+Z` |
| Interrupt it | `Ctrl+C` |
| Wait for one | `wait "$pid"` |
| Outlive the window | `nohup command > /dev/null 2>&1 &` |
| Leave the job table | `disown` |

## Startup files

| Task | Command |
| --- | --- |
| Shell and versions | [`echo "$SHELL"`](../10-shell/startup-files.md) |
| zsh interactive file | `~/.zshrc` |
| zsh login file | `~/.zprofile` |
| bash login file | `~/.bash_profile` |
| Read it now | `source ~/.zshrc` |
| Test a login shell | `zsh -l -c 'echo $PATH'` |
| Skip your files | `zsh -f` |
| Check the syntax | `zsh -n ~/.zshrc` |

## History and completion

| Task | Command |
| --- | --- |
| Last ten | [`fc -l -10`](../10-shell/history-and-completion.md) |
| Repeat the last one | `!!` |
| Last word of it | `!$` |
| Most recent with a prefix | `!grep` |
| Search backwards | `Ctrl+R` |
| The file | `echo "$HISTFILE"` |
| zsh sizes | `HISTSIZE`, `SAVEHIST` |
| Start completion | `autoload -Uz compinit && compinit` |
| Rebuild the command table | `rehash` in zsh, `hash -r` in bash |

## Remember

- Quote every variable: `"$file"`, `"$@"`. Unquoted values split on whitespace
  in bash, and zsh splits them only when you ask with `setopt sh_word_split`.
- Single quotes stop every expansion. Double quotes allow `$`, backticks and
  `\`. A backslash removes the special meaning of one character.
- `>` empties the file before the command starts. `sort list.txt > list.txt`
  loses the list.
- `command > file 2>&1` is the order that sends both streams to the file. The
  other order leaves the error on the terminal.
- zsh stops when a glob matches nothing, and bash passes the pattern through.
  `setopt null_glob` in zsh gives the quieter behaviour.
- `PATH` must include `$PATH`. Do not put `.` in it, and be careful with a
  directory you do not control at the front.
- A background job is not detached. Closing the window sends `SIGHUP`. Use
  `nohup` or `disown`, or a service for anything that must keep running.
- Aliases do not work in bash scripts. A function works in both shells.
- An error in `~/.zshrc` affects every new window. Keep a backup and use
  `zsh -f` to get a working shell.
- The macOS default is zsh, and bash is 3.2. Check `bash --version` before you
  copy a bash recipe.
- History records what you typed, including secrets in arguments. Read it before
  you share it.

Full details, including the zsh and bash differences, are on the
[shell category index](../10-shell/README.md).
