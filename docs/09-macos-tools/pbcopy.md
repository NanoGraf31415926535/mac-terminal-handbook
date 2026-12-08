# pbcopy

Copy standard input to the macOS pasteboard, so you can paste it in another
application.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
pbcopy < file
command | pbcopy
pbcopy -pboard general < file
```

`pbcopy` reads everything you give it on standard input and replaces the
contents of the pasteboard with it. It prints nothing when it succeeds. The
pasteboard belongs to the logged in graphical session, so the next paste in any
application uses the new contents.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-pboard general` | Use the general pasteboard, which is the one Command V uses. This is the default. |
| `-pboard ruler` | Use the ruler pasteboard, which carries a unit and a scale. |
| `-pboard find` | Use the find pasteboard, which is the one the search field shares. |
| `-pboard font` | Use the font pasteboard. |

There is no flag to add to the pasteboard: each run replaces the whole contents.
To combine two pieces of text, put them together first and copy once.

## Examples

### 1. Copy the contents of a file

```sh
cd "$(mktemp -d)"
printf 'first line\nsecond line\n' > notes.txt
pbcopy < notes.txt
pbpaste
```

This runs in a temporary directory that you can delete. The last command prints
the text back, which shows that the copy worked. Unverified: `pbcopy` and
[pbpaste](pbpaste.md) need a logged in graphical session, and a build machine or
an SSH session has no pasteboard.

### 2. Copy the output of a command

```sh
ls -1 | pbcopy
```

The pipe sends the file names, one per line, to the pasteboard. This is the
everyday use: run a command whose output you want, then paste it into a
document, a chat window or an issue.

### 3. Copy text without a file

```sh
printf 'https://example.com/docs' | pbcopy
```

`printf` adds no newline here, so the pasted text is exactly the URL. Use
`echo` only when a trailing newline is acceptable, and read
[echo and print](../bash-vs-zsh.md#echo-and-print) before you rely on escape
sequences.

### 4. Copy a single column of output

```sh
ps -eo pid,comm | tail -n +2 | awk '{print $1}' | pbcopy
```

This copies only the process IDs, one per line. The `tail -n +2` removes the
header, and [awk](../03-text/awk.md) prints the first field. Read the output on
the screen first, because `pbcopy` gives no confirmation.

### 5. Use the find pasteboard

```sh
printf 'release notes' | pbcopy -pboard find
```

A search field that supports the find pasteboard can then use this text without
touching what Command V will paste. Most applications do not use it, so the
general pasteboard is the one to reach for.

## Variations

### macOS (BSD) versus GNU/Linux

`pbcopy` is macOS only. The Linux equivalent depends on the display server, and
neither tool exists on a machine without a graphical session:

| Task | macOS | Linux with X11 | Linux with Wayland |
| --- | --- | --- | --- |
| Copy into the clipboard | `pbcopy < file` | `xclip -selection clipboard < file` | `wl-copy < file` |
| Paste from the clipboard | `pbpaste` | `xclip -selection clipboard -o` | `wl-paste` |
| A named pasteboard | `pbcopy -pboard find` | not available | not available |

`pbcopy` writes to the pasteboard of the logged in session on the Mac where it
runs. An SSH session may have no such session, so the command can fail there,
and it never reaches the clipboard of the computer you are typing on.
Unverified: which SSH setups reach a pasteboard.

### zsh versus bash

`pbcopy` is a program, so both shells run it the same way. Points that matter:

- In zsh, `pbcopy < notes.txt` and `cat notes.txt | pbcopy` behave the same.
  The redirect is the shorter form.
- In bash, a trailing newline from `echo` is included in the copy. `printf` gives
  you control over it in both shells.
- An unquoted glob that matches nothing is an error in zsh. If a file name is
  built from a pattern, quote it or check that it exists.

## Common mistakes and safety

- **Expecting a message.** `pbcopy` prints nothing on success. Check with
  `pbpaste` or paste into a document.
- **Copying a large file.** The pasteboard holds the data in memory for the
  session. A very large file can be slow or can fail to paste in an application
  that expects text.
- **Assuming the copy reached another machine.** The pasteboard is local to the
  logged in session. Universal Clipboard can share it between your own Apple
  devices when they are signed in to the same account, but that is a separate
  feature and unverified here.
- **Copying secrets.** Anything you copy stays on the pasteboard until something
  else replaces it, and clipboard history tools can keep a copy. Do not copy a
  password or a token unless you need it, and clear it afterwards by copying a
  short harmless word.
- **Running it over SSH without a session.** On a Mac with no logged in user, or
  from a service that has no window server session, `pbcopy` can fail or write
  nowhere useful. Unverified: this depends on how the session was started.
- **Copying binary data.** `pbcopy` passes bytes through, but whether the
  receiving application accepts an image or a file promise depends on the
  application. Use Finder or the application itself for images.
- **Forgetting the redirect.** `pbcopy notes.txt` with no `<` waits for standard
  input, which looks like a hang. Press `Ctrl+D` or `Ctrl+C`, then add the `<`.

## Related commands

- [pbpaste](pbpaste.md) to read the pasteboard back.
- [tee](../03-text/tee.md) to write output to a file and the screen at once.
- [defaults](defaults.md) to store a setting instead of a one time copy.
- [say](say.md) for output that is read aloud rather than pasted.
- [manual checks](../manual-checks.md) for the pasteboard checks that need a
  desktop session.
