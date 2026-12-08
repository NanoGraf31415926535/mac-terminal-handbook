# osascript

Run an AppleScript or JavaScript for Automation script from the shell.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
osascript [-l language] [-e statement] [-s flags] [script file] [argument ...]
```

`osascript` runs the script in the order it finds it: the `-e` lines if there
are any, then the script file named on the command line, then standard input.
Arguments after the script are passed to the script's `run` handler as a list
of strings.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-e statement` | Add one line of a script. Repeat the flag to build a longer script. |
| `-l language` | Choose the language for plain text scripts: `AppleScript` or `JavaScript`. `osalang` lists what is installed. |
| `-s flags` | Change the output style. `h` is human readable and is the default, `s` is recompilable source, `e` sends script errors to stderr and is the default, `o` sends them to stdout. |
| `-i` | Interactive mode, one line at a time. |
| `-` | Read the script from standard input instead of a file. |

The flags for `-s` come in pairs. `h` and `s` are one pair, `e` and `o` are the
other, and the last one on the command line wins.

## Examples

### 1. A script that touches nothing

```sh
osascript -e 'return 1 + 1'
```

This prints `2`. It is the first thing to run on a new Mac, because it proves
that `osascript` itself works without asking for permission to control an
application.

### 2. Ask an application for one value

```sh
osascript -e 'tell application "Finder" to get name of startup disk'
```

This prints the name of the disk, for example `Macintosh HD`. The command only
reads a value. Unverified: the first run opens a dialog that asks whether
Terminal may control Finder, so it needs a desktop session and a person to
answer. If the answer is no, every later run fails with an Apple event error
until the choice is changed in System Settings, Privacy and Security,
Automation.

### 3. Output that you can read back

```sh
osascript -e 'return {"foo", "bar"}'
osascript -s s -e 'return {"foo", "bar"}'
```

The first line prints `foo, bar`, which is easy to read but loses the
structure. The second prints `{"foo", "bar"}`, which could be compiled again as
the same list. Use `-s s` when a script or a test has to compare the result.

### 4. Run a script file with an argument

```sh
cd "$(mktemp -d)"
cat > hello.applescript <<'EOF'
on run argv
  return "hello, " & item 1 of argv & "."
end run
EOF
osascript hello.applescript world
```

This prints `hello, world.` Everything is written inside a fresh temporary
directory, so the example leaves nothing behind.

### 5. Several lines on one command

```sh
osascript -e 'set theDate to current date' \
  -e 'return year of theDate'
```

Each `-e` adds one line to the same script. The backslash continues the command
on the next line, which is a shell feature rather than an `osascript` one.

### 6. JavaScript instead of AppleScript

```sh
osascript -l JavaScript -e '1 + 1'
```

This prints `2` as well. `-l JavaScript` selects JavaScript for Automation,
which is installed with macOS. The language has its own rules, so an
AppleScript example cannot be pasted into a JavaScript one.

## Variations

### macOS (BSD) versus GNU/Linux

`osascript` is part of macOS and has no GNU counterpart:

| Task | macOS | Linux |
| --- | --- | --- |
| Run a GUI scripting language | `osascript` | none built in, each desktop has its own tools |
| Ask an application for a value | Apple events through `osascript` | a command line tool for that application, if it has one |
| Open a file or a folder | `open` | `xdg-open` |

Apple events are a macOS protocol. A Linux machine has no Finder, so there is
nothing for the same script to talk to.

### zsh versus bash

`osascript` is a program, so the shells start it the same way. The difference is
in quoting:

- An AppleScript statement usually contains double quotes, so wrap the whole
  statement in single quotes in both shells. That stops the shell from
  expanding `$`, backticks and `!` inside it.
- In an interactive bash or zsh session, history expansion can act on `!`
  inside double quotes. Single quotes are the safe form in both shells.
- A script file with spaces in its name needs quotes in both shells. zsh also
  stops with an error when a glob matches nothing, so name the file rather
  than relying on `*.applescript` in a script.

## Common mistakes and safety

- **Running a script that changes files before you know what it returns.** Start
  with a read only statement such as `get name of startup disk`, check the
  result, and only then try a statement that writes.
- **`tell application "SomeApp" to quit` is not a test.** It quits a real
  application and can lose unsaved work. Use `get name of` or another query
  while you learn.
- **The Automation prompt is easy to dismiss for good.** If Terminal is not
  allowed to control an application, the script fails with an Apple event
  error. The fix is in System Settings, Privacy and Security, Automation, not
  in the script.
- **`do shell script` runs a command, not your shell setup.** It uses `/bin/sh`
  and the environment of the process, so aliases and `~/.zshrc` do not apply.
  It can also run a destructive command, so read the string before you run it.
- **Quoting breaks first.** Most "syntax error" reports from `osascript` come
  from the shell removing quotes before AppleScript sees them. Put the script in
  a file and run the file when the one line form gets long.
- **Output is not proof.** A script can succeed and print nothing, and a script
  can print an error and still have changed something. Check the real state
  with a normal command.
- **Unverified: scripts that drive another application.** They need a desktop
  session and permission, so they are listed in
  [manual checks](../manual-checks.md).

## Related commands

- [defaults](defaults.md) to read and write preferences without AppleScript.
- [pbcopy](pbcopy.md) and [pbpaste](pbpaste.md) to move text to and from the
  clipboard.
- [say](say.md) for speech from the shell.
- [open](../01-navigation/open.md) to open a file or a folder in its app.
- [bash versus zsh](../bash-vs-zsh.md) for the quoting differences between the
  two shells.
- [manual checks](../manual-checks.md) for the checks that need a person.
