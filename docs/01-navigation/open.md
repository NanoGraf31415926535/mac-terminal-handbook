# open

Open a file, a folder or a URL with the application macOS associates with it.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
open [options] [file ...]
```

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-a application` | Open with a named application instead of the default one. |
| `-e` | Open with TextEdit. |
| `-t` | Open with the default text editor. |
| `-R` | Reveal the file in Finder instead of opening it. |
| `-n` | Open a new instance of the application, even if one is running. |
| `-g` | Do not bring the application to the front. |
| `-W` | Wait until the application exits before returning. |

`open` is a macOS command. There is no BSD or GNU version to compare it with,
and it needs a desktop session, so it does not work over a plain SSH connection.

## Examples

### 1. Open the current folder in Finder

```sh
open .
```

This is the quickest way to move from Terminal to Finder without losing your
place. `open ..` opens the parent folder.

### 2. Open a file with its default application

```sh
open ~/Documents/report.pdf
```

The file opens in Preview, or whatever you have set as the default for PDFs. The
command returns immediately, before the application has finished opening.

### 3. Open a folder in a specific editor

```sh
open -a "Visual Studio Code" .
```

The application name is matched against the applications in `/Applications` and
your user Applications folder. Quote names that contain spaces. If the name is
ambiguous, use the bundle identifier, for example
`open -b com.microsoft.VSCode .` (unverified for every third party application).

### 4. Reveal a file in Finder without opening it

```sh
open -R ~/Downloads/archive.zip
```

Finder opens with the file selected. This is handy when you want to drag the file
somewhere, or check where it landed.

### 5. Open a URL in the default browser

```sh
open https://example.com
```

The URL is handed to the default handler, which is your browser for `http` and
`https`. The same works for `mailto:` addresses.

### 6. Wait for the application to finish

```sh
open -W -t notes.txt
```

`-W` keeps the command running until the application quits, which is what you
want in a script that must not continue while the file is being edited.

## Variations

### macOS (BSD) versus GNU/Linux

There is no BSD or GNU variation, because `open` is specific to macOS. On Linux,
the closest equivalent is `xdg-open`, which takes a file or URL and hands it to
the desktop's default application. `xdg-open` does not have `-R` or `-a`, because
those depend on Finder and the macOS application model.

### zsh versus bash

`open` is a program, so both shells call it the same way. The shell only matters
for quoting application names and paths with spaces.

## Common mistakes and safety

- `sudo open` starts the application as root, with root's permissions and
  preferences. Do not do it. If a file will not open because of permissions,
  fix the permissions or open it as your own user.
- Opening a downloaded file runs the applications registered for that type. A
  `.command`, `.app` or installer from an unknown source is code, not a
  document. Check the file first with `file` and `xattr`, and prefer `-R` when
  you only want to look at it.
- `open -a` with the wrong name opens the wrong application or fails with
  "Unable to find application". Use tab completion inside the quotes, or check
  the exact name in `/Applications`.
- `open -W` blocks the shell. Use `Ctrl+C` if you started it by accident, and
  remember that it waits for the whole application, not just the window.
- `open` returns before the application has read the file, so a script that
  writes a file and then opens it can open a half written version. Write to a
  temporary name, then rename it, then open it.

## Related commands

- [pwd](pwd.md) to print the folder you are about to open.
- [ls](ls.md) to see what is there before you open it.
- [file](file.md) to check what kind of file it is.
- [stat](stat.md) to read its size and dates.
