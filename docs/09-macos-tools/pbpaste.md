# pbpaste

Print what the macOS pasteboard holds, so a command can use text you copied in
another application.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
pbpaste
pbpaste > file
pbpaste | command
pbpaste -pboard general
```

`pbpaste` writes the pasteboard contents to standard output. It is the
counterpart of [pbcopy](pbcopy.md): one command reads the pasteboard, the other
writes it. The pasteboard belongs to the logged in graphical session.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-pboard general` | Read the general pasteboard, which is the one Command V uses. This is the default. |
| `-pboard ruler` | Read the ruler pasteboard. |
| `-pboard find` | Read the find pasteboard. |
| `-pboard font` | Read the font pasteboard. |

An empty pasteboard prints nothing and exits 0. That is not an error, and the
blank screen is easy to mistake for a command that did nothing.

## Examples

### 1. Read the pasteboard

```sh
pbpaste
```

This prints whatever you copied last, without opening an application. Copy a line
of text in a browser, then run this in Terminal. Unverified: `pbpaste` needs a
logged in graphical session, and a build machine has none.

### 2. Save the pasteboard to a file

```sh
cd "$(mktemp -d)"
pbpaste > pasted.txt
wc -l pasted.txt
```

This runs in a temporary directory that you can delete. The file holds the text
as it was on the pasteboard. Use `pbcopy < pasted.txt` to put it back.

### 3. Count or filter what you copied

```sh
pbpaste | wc -l
pbpaste | grep -c 'error'
```

The first line counts lines, the second counts matching lines. This is handy when
a log was copied from a console window that does not offer a download.

### 4. Feed the pasteboard to a command

```sh
pbpaste | sort | uniq -c | sort -nr | head -n 10
```

This is the usual pipeline for a copied list: sort it, count adjacent repeats,
order by the count and show the ten most common lines. Read
[sort](../03-text/sort.md) and [uniq](../03-text/uniq.md) for the details of each
step.

### 5. Move text from one application to another

```sh
cd "$(mktemp -d)"
pbpaste > draft.txt
cat draft.txt
```

Copy in the first application, then run these lines in Terminal. This runs in a
temporary directory that you can delete. This is the plain text route, so
formatting and images are not kept. Run the lines again after a new copy to
replace the file.

### 6. Read the find pasteboard

```sh
pbpaste -pboard find
```

This prints the text shared with search fields. It is empty in most sessions,
because few applications write to it.

## Variations

### macOS (BSD) versus GNU/Linux

`pbpaste` is macOS only. On Linux the tool depends on the display server:

| Task | macOS | Linux with X11 | Linux with Wayland |
| --- | --- | --- | --- |
| Print the clipboard | `pbpaste` | `xclip -selection clipboard -o` | `wl-paste` |
| Save it | `pbpaste > file` | `xclip -selection clipboard -o > file` | `wl-paste > file` |
| A named pasteboard | `pbpaste -pboard find` | not available | not available |

`pbpaste` also converts rich text to plain text. A Linux clipboard tool usually
returns the richest format available, which can include markup.

### zsh versus bash

`pbpaste` is a program, so both shells run it the same way. Points that matter:

- A copied line normally ends with a newline, and `pbpaste` writes the text as
  it is. `wc -c` counts that newline, so a count is often one more than the
  visible characters.
- `x=$(pbpaste)` in both shells removes trailing newlines but keeps inner ones.
  Quote `"$x"` when you use it.
- In zsh, `pbpaste > *.txt` is an error because the glob is checked before the
  redirect happens. Name the file explicitly.

## Common mistakes and safety

- **Expecting the clipboard to be unchanged.** Reading does not change it, so
  `pbpaste` is safe to run. A copy in another application does change it, and
  the next `pbpaste` shows the new text.
- **Confusing rich text with plain text.** A copied paragraph with bold text and
  links comes back as plain text, and tables lose their columns. Copy the source
  value instead of the display.
- **Trusting an empty result.** An empty pasteboard prints nothing at all.
  Check with `pbpaste | wc -c` before you assume the copy failed: a count of 0
  means there was nothing there.
- **Running it over SSH.** The command reads the pasteboard of the Mac's logged
  in session, not the clipboard of the computer in front of you. Unverified: the
  result depends on how the session was started.
- **Pasting secrets into a command.** A password on the pasteboard becomes
  visible in the terminal and in the shell history. Read
  [security](security.md) before you handle a keychain item.
- **Hanging on a pipe.** `pbpaste | command` where `command` never reads all of
  its input can look stuck. Press `Ctrl+C` and check the command's own options.
- **A missing graphical session.** In a launchd job or a remote shell with no
  window server session, `pbpaste` can return nothing. Unverified: this depends
  on the session type.

## Related commands

- [pbcopy](pbcopy.md) to write the pasteboard.
- [cat](../03-text/cat.md) to print a file instead of the pasteboard.
- [tee](../03-text/tee.md) to save output and see it at the same time.
- [history](../05-system/history.md) because pasted commands are recorded there.
- [manual checks](../manual-checks.md) for the pasteboard checks that need a
  desktop session.
