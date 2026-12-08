# plutil

Check, print and convert property list files, the format macOS uses for
preferences and configuration.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
plutil -lint file.plist
plutil -p file.plist
plutil -convert format file.plist
plutil -convert format -o output.plist file.plist
plutil -replace key -type value file.plist
plutil -extract key format -o - file.plist
```

A property list, or plist, is a file that holds keys and values. It can be stored
as XML text or in a binary form. The extension is usually `.plist`, but it is
not required, and an application bundle's `Info.plist` is the same format.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-lint` | Check that the file is a valid property list. Prints `OK` when it is. |
| `-p` | Print the file in a readable form, one key per line. |
| `-convert format` | Convert the file to `xml1`, `binary1` or `json`. |
| `-o path` | Write the result to this path. `-` means standard output. |
| `-replace key -type value` | Set one top level key to a value of the given type. |
| `-extract key format` | Print one key in the given format. |
| `-remove key` | Remove one top level key. |
| `-help` | Print the usage summary. |

`-convert` with no `-o` rewrites the file in place. That is the form to be
careful with: a bad conversion has no undo unless you made a copy first.

## Examples

### 1. Check a property list

```sh
cd "$(mktemp -d)"
cat > demo.plist <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.example.demo</string>
</dict>
</plist>
EOF
plutil -lint demo.plist
```

This runs in a temporary directory that you can delete. The command prints
`demo.plist: OK`. A broken file prints the line number and the reason instead,
which is the useful part.

### 2. Print a real preferences file

```sh
plutil -p ~/Library/Preferences/com.apple.dock.plist
```

`-p` prints keys and values in a readable form, even when the file is binary.
Reading is safe. The command fails if the file does not exist, which is normal
for an application that has never stored a setting.

### 3. Convert to JSON on standard output

```sh
plutil -convert json -o - demo.plist
```

This leaves `demo.plist` alone and prints JSON, which is convenient when the
next tool is `jq` or Python. Without `-o -`, the same command would rewrite the
file as JSON, and any other application that expects a plist could then fail to
read it.

### 4. Change one value, keeping a copy

```sh
cp demo.plist demo.plist.bak
plutil -lint demo.plist.bak
plutil -replace Label -string com.example.demo2 demo.plist
plutil -p demo.plist
```

The copy is the undo. The `-lint` line confirms the copy is readable before you
change anything. The last line prints the changed value, so you can compare it
with what you meant to write before you copy the file back.

### 5. Read one key without the rest

```sh
plutil -extract Label xml1 -o - demo.plist
```

This prints only the value of `Label`, in XML form. It is useful in a script that
needs one setting and not the whole file.

### 6. Convert a copy in both directions

```sh
plutil -convert binary1 -o demo.bin.plist demo.plist
plutil -lint demo.bin.plist
plutil -p demo.bin.plist
plutil -convert xml1 -o demo.back.plist demo.bin.plist
diff demo.plist demo.back.plist
```

The binary form is smaller and is what many applications write. `plutil -p`
still reads it, so you do not need to convert a file just to look at it. The
`diff` can show differences in whitespace and in key order, which is normal in
XML.

## Variations

### macOS (BSD) versus GNU/Linux

`plutil` is macOS only. On Linux, the nearest tools are separate packages and
they do not all exist on a default install:

| Task | macOS | Linux |
| --- | --- | --- |
| Validate a plist | `plutil -lint file.plist` | `plistutil` from libplist, or a Python library |
| Print a plist | `plutil -p file.plist` | `plistutil -i file.plist`, or `python3 -c 'import plistlib'` |
| Convert to JSON | `plutil -convert json -o - file.plist` | `plistutil`, or `plistlib` in Python |
| Read a preference | `defaults read domain key` | no equivalent |

A plist is still a documented format, so a file copied to Linux can be read
there with the right library. The commands themselves do not carry over.

### zsh versus bash

`plutil` is a program, so both shells run it the same way. The shell part is the
redirection in `-o -`:

- In both shells, `-o -` writes to standard output, so a pipe or a redirect
  works: `plutil -p demo.plist | head -n 5`.
- Quote a path with spaces in both shells. A `~` is expanded by the shell, not by
  `plutil`, so `-o ~/Desktop/x.plist` works in both, but `-o "~/Desktop/x.plist"`
  with quotes is a literal folder named `~`.

## Common mistakes and safety

- **Converting a real preferences file in place.** A wrong format can make an
  application or a login item fail to read its settings, and a login item that
  cannot read its file can stop working at the next login. Read the value first
  with `plutil -p`, keep a copy, and try the change on the copy.
- **Writing a value of the wrong type.** `-string 1` is not the same as
  `-integer 1`. The application reads what it expects, and a mismatch can make it
  ignore the setting or fail at startup.
- **No backup before `-replace`.** The old value is gone. `cp file file.bak`
  costs nothing and makes the undo one command.
- **Editing a system property list.** Files under `/System/Library` are
  protected, and changes there are undone by the next update. Copy the idea into
  your own file instead.
- **Assuming every plist is XML.** Many are binary, and `cat` shows unreadable
  bytes. Use `plutil -p`.
- **A `-replace` on a key inside a dictionary.** The key path uses dots, for
  example `-replace Settings.Theme -string dark`. A wrong path prints an error
  rather than creating the key.
- **Running `plutil` on a file that is being written.** The preferences daemon
  can write a file at any time. Quit the application first, or work on a copy.
- **`sudo plutil`.** It is almost never needed. It changes the file as root,
  which can leave a file that your user can no longer write.

## Related commands

- [defaults](defaults.md) to read and write the values inside a preferences
  domain.
- [pbcopy](pbcopy.md) and [pbpaste](pbpaste.md) to move a plist between
  applications.
- [cat](../03-text/cat.md) for the XML form, which is plain text.
- [diff](../03-text/diff.md) to compare a file with its backup.
- [xattr](../02-files/xattr.md) for the metadata stored beside a file.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
