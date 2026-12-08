# Redirection and pipes

Send a command's input and output to files, and join commands so one feeds the
next.

**Checked on:** written for macOS 14 with zsh. The patterns were run with bash 5 on Linux, and the zsh behaviour comes from the zsh manual; anything that needs a Terminal window, a login session or the macOS default files is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
command > file          # standard output to a file, replacing the file
command >> file         # append standard output to the file
command 2> file         # standard error to a file
command > file 2>&1     # standard output and standard error to one file
command < file          # standard input from a file
command1 | command2     # output of the first becomes input of the second
```

Every program that runs from the shell starts with three open streams:
standard input (0), standard output (1) and standard error (2). The shell sets
them up before the program starts, which is why a redirection belongs to the
shell and not to the command.

## Common flags and options

| Operator or command | What it does |
| --- | --- |
| `> file` | Send standard output to `file`, emptying it first. |
| `>> file` | Send standard output to `file`, keeping what is there. |
| `2> file` | Send standard error to `file`. |
| `2>&1` | Make standard error go where standard output goes. |
| `&> file` | Send both streams to `file` (both shells accept it). |
| `< file` | Read standard input from `file`. |
| `<< 'EOF'` | Read input from the lines that follow, up to `EOF`. |
| `<<< text` | Read input from a string (here string). |
| `\|` | Connect the output of one command to the input of the next. |
| `\|&` | Connect both streams to the next command (not in bash 3.2). |
| `tee file` | Copy the stream to `file` and to the terminal. |
| `set -o noclobber` | Make `>` refuse to overwrite an existing file. |

The `>` family and `\|` are part of the shell, so their meaning does not depend
on which program you run, only on which shell you use.

## Examples

### 1. Save output in a temporary directory

```sh
cd "$(mktemp -d)"
printf 'banana\napple\ncherry\n' > fruit.txt
sort fruit.txt > sorted.txt
cat sorted.txt
```

This runs inside a temporary directory, so nothing in your own folders changes.
`sort` writes its result to `sorted.txt`, and nothing appears in the terminal
until `cat` reads the file. The file is created if it does not exist and
emptied if it does.

### 2. Keep the error separate

```sh
ls /no/such/place > out.txt 2> err.txt
cat err.txt
```

`out.txt` ends up empty, because there was no normal output. `err.txt` holds the
message about the missing path. Keeping the two apart is what lets a script test
one without reading the other.

### 3. Put both streams in one file

```sh
ls /no/such/place > both.txt 2>&1
cat both.txt
```

The order matters. `> both.txt` is set up first, then `2>&1` points standard
error at whatever standard output currently points at, which is the file. The
other order, `2>&1 > both.txt`, points the error at the terminal first and the
error stays there. Write `> file 2>&1` when the goal is one file with both.

### 4. Feed a command from a file or a string

```sh
cat > note.txt << 'EOF'
HOME is $HOME
EOF
cat note.txt
wc -l <<< 'one line'
```

The quotes around `EOF` stop the shell from expanding `$HOME`, so the file
contains the literal text. Without the quotes the line would contain your home
directory instead. A here string, `<<<`, sends one line of text as standard
input; `wc -l` counts it as one line.

### 5. Build a pipeline

```sh
printf 'b\na\nb\n' | sort | uniq -c | sort -rn
```

Each command reads from the one before it. The result is a count of repeated
lines, largest first:

```text
   2 b
   1 a
```

The three commands start at the same time and run together. Data moves through
them in order, but the shell does not wait for `sort` to finish before it starts
`uniq`. If an early command writes a lot and a later one stops reading, the
early command can be ended by `SIGPIPE`.

### 6. Watch the output and keep a copy

```sh
printf 'first\n' | tee copy.txt
ls /no/such/place 2>&1 | tee run.log
```

`tee` writes to the file and to the terminal at once. It is the usual way to
keep a log of something you also want to read. The second form records both the
normal output and the error, in the order they arrived.

## Variations

### macOS (BSD) versus GNU/Linux

The redirection syntax is the shell's, so it is the same on both systems. The
programs in the pipeline are not:

- `grep --line-buffered` is a GNU option. The BSD `grep` that ships with macOS
  does not have it, so `tail -f log | grep error` can show lines late on a Mac.
  Unverified: needs a growing log file to see the delay.
- `stdbuf` is a GNU coreutils program and is not part of macOS.
- The default shell differs. macOS has used zsh since Catalina, and many Linux
  systems use bash, so a copied recipe may use a bash form such as `&>` where a
  zsh reader would write `>&`.
- `sudo echo value > /etc/file` fails on both systems for the same reason: the
  shell opens the file as your user, before `sudo` runs. The portable fix is
  `sudo tee /etc/file`. Unverified: needs `sudo`.

### zsh versus bash

| Task | zsh | bash |
| --- | --- | --- |
| Both streams to a file | `command &> file`, or `command >& file` | `command &> file` |
| Both streams into a pipe | `command1 \|& command2` | `command1 2>&1 \| command2` |
| Write to two files at once | `command > one > two` | Not supported, use `tee` |
| Refuse to overwrite | `setopt noclobber` | `set -o noclobber` |
| Overwrite once on purpose | `>|` | `>|` |
| Keep a failed pipeline status | `setopt pipe_fail` | `set -o pipefail` |
| Exit status of a pipeline | the last command, by default | the last command, by default |

The `> one > two` form in zsh is the `MULTIOS` option, which is on by default:
the output is written to every target. bash does not do this. `\|&` arrived in
bash 4, and the bash that ships with macOS is 3.2, so use `2>&1 \|` in a script
that must run there.

## Common mistakes and safety

- `>` empties the target before the command reads anything. `sort list.txt >
  list.txt` leaves an empty file and no way back, because the shell truncated
  the file before `sort` opened it. Write to a new name, then move it, or use
  `sort list.txt > sorted.txt`.
- The order of `2>&1` and `>` decides where the error goes. Put the file first,
  as in `command > file 2>&1`.
- `set -o noclobber`, or `set -C`, makes `>` refuse to overwrite. It is a guard,
  not a backup: a file that existed before the session is still the only copy.
  Use `>|` when you really mean to replace a file.
- A pipeline reports the exit status of its last command. `false | true` reports
  success, and `command | head` can hide a failure in `command`. Turn on
  `pipefail` when the status matters.
- `command > out.txt 2>&1 &` sends a background job's output to the file, which
  is how you stop it mixing with your prompt. Without a redirection, a
  background job still writes to the terminal.
- A heredoc with an unquoted delimiter expands variables, backticks and `$( )`.
  That is fine for a template and wrong for a script you want copied exactly;
  quote the delimiter in the second case.
- Writing to a file in a loop with `>` keeps only the last pass. Use `>>` when
  the goal is one file with every result.
- `cat file | grep pattern` reads the file through a pipe for no gain. `grep
  pattern file` does the same work with one fewer process, which also makes the
  exit status easier to read.
- Do not test a redirection on a file you care about. Make a copy in a temporary
  directory, as the examples above do, and run it there first.

## Related commands

- [tee](../03-text/tee.md) to write to a file and the terminal together.
- [less](../03-text/less.md) to page through a long pipeline.
- [grep](../04-search/grep.md) for the most common thing at the end of a pipe.
- [sort](../03-text/sort.md), [uniq](../03-text/uniq.md) and
  [head](../03-text/head.md) for the other common pipe stages.
- [job control](job-control.md) for what `&` does to a command.
- [quoting and escaping](quoting-and-escaping.md) for why `$HOME` changes inside
  a heredoc.
- [tail](../03-text/tail.md) for following a log while you filter it.
- [manual checks](../manual-checks.md) for the checks that need a live log,
  `sudo` or a real Mac.
