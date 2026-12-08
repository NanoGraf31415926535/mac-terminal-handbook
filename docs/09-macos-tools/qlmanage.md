# qlmanage

Show a Quick Look preview from the terminal, or write a thumbnail to a file.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
qlmanage -p file...
qlmanage -t [-s size] [-o dir] file...
qlmanage -m [name]
qlmanage -r [cache]
```

`qlmanage` is the command line front end to Quick Look, the service behind the
space bar preview in Finder. Apple describes it as a tool to test Quick Look
generators and manage the Quick Look server. It is useful for a preview and for
a thumbnail, but it is not an image converter.

Without `-o`, both `-p` and `-t` open a window and the command keeps running
until you close it. With `-o dir` the result is written to a directory and no
window opens, which is the form to use in a script.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-p` | Compute and show the Quick Look preview for each file. |
| `-t` | Compute a thumbnail for each file. |
| `-s size` | Size of the thumbnail in pixels, measured on the longest side. |
| `-o dir` | Write the thumbnail or preview into this directory instead of showing it. The directory must already exist. |
| `-x` | Use quicklookd, the Quick Look server, to do the work (remote computation). |
| `-f factor` | Scale factor for the thumbnail, for a larger or smaller image. |
| `-i` | Draw the thumbnail in icon mode, with a frame and shadow. |
| `-m [name]` | Print statistics about quicklookd, including the generator list with `-m plugins`. |
| `-r`, `-r cache` | Reload the generator list, or reset the thumbnail disk cache. |
| `-h` | Print the usage text. |

The `-x` flag does not hide a window. It sends the work to the Quick Look
server instead of doing it inside the `qlmanage` process. The two can produce
slightly different thumbnails, especially for text files, so compare both if a
thumbnail looks wrong.

## Examples

### 1. Preview a file

```sh
qlmanage -p notes.txt
```

This opens the same kind of window that the space bar opens in Finder. The
terminal stays busy while the window is open, so press `Ctrl+C` in the terminal
or close the window to get the prompt back. Unverified: this needs a desktop
session and the Quick Look services, and neither exists on a build machine.

You can pass several files at once: `qlmanage -p notes.txt photo.jpg report.pdf`.
The window shows them in order.

### 2. Write a thumbnail to a directory

```sh
cd "$(mktemp -d)"
mkdir thumbs
printf 'Quick Look test\n' > note.txt
qlmanage -t -s 512 -o thumbs note.txt
ls thumbs
```

The result is `thumbs/note.txt.png`: the original file name with `.png` added.
The directory must exist before the command runs, because `-o` does not create
it. This runs in a temporary directory, so the files are removed when you clean
up. Unverified: it still calls the Quick Look services, which a build machine
does not have.

### 3. Ask for a larger thumbnail

```sh
qlmanage -t -s 1024 -o thumbs photo.jpg
```

`-s` sets the longest side in pixels. Quick Look keeps the aspect ratio, so a
wide photo gets a wide thumbnail with a 1024 pixel long side. A thumbnail is
still a small preview: it is generated for display, and it is not the original
pixels at full quality.

If the result is too small on a high resolution screen, `-f 2` asks for twice
the scale. Use one or the other, not both, or the size becomes hard to predict.
Unverified: the size and the drawing come from the Quick Look generator of the
file type, which needs a real Mac.

### 4. Write a preview instead of showing it

```sh
qlmanage -p -o thumbs note.txt
ls thumbs
```

The preview is written as a directory named `note.txt.qlpreview`, and its
contents depend on the file type and the generator. For plain text it holds a
`Preview.url`, which points at the existing file rather than a copy. Some file
types produce an HTML preview instead. Unverified: the layout of the directory
differs between macOS releases and between generators.

### 5. Look at the Quick Look server

```sh
qlmanage -m plugins | head -n 20
```

This prints the content types and the generators that handle them. It is the
first command to run when a preview is missing for one file type and fine for
another. `qlmanage -m` alone prints more about the server, including memory and
thread statistics. Unverified: the list depends on the generators installed on
the Mac, so the output differs between releases.

### 6. Reset the thumbnail cache

```sh
qlmanage -r cache
```

This clears the shared thumbnail disk cache for your user, and the next Finder
window builds it again. `qlmanage -r` on its own reloads the generator list.
Both are safe, and both cost time on the next browse of a large folder.
Unverified: it changes shared state outside a temporary directory, so it is a
manual check rather than a test.

## Variations

### macOS (BSD) versus GNU/Linux

`qlmanage` is macOS only, and there is no single Linux command with the same
job. A Linux desktop builds thumbnails inside its file manager or its thumbnail
service, and the tools differ by desktop:

| Task | macOS | Linux |
| --- | --- | --- |
| Preview from the terminal | `qlmanage -p file` | no standard command; open the file in its application |
| Write a thumbnail | `qlmanage -t -s 512 -o dir file` | a desktop specific thumbnailer, not part of the base system |
| List preview handlers | `qlmanage -m plugins` | no shared list across desktops |

Do not treat a Linux thumbnail command as the same thing. The file types it
knows, the output names and the image quality all differ.

### zsh versus bash

`qlmanage` is an external program, so the flags are the same in both shells:

- `-o` needs an existing directory. A `mkdir` before it is the difference
  between a result and an error in both shells.
- In zsh, an unmatched glob such as `qlmanage -t -o thumbs *.png` stops with
  `no matches found`. In bash, the literal pattern is passed and `qlmanage`
  reports a problem with that name. Check the file first in a script.
- `qlmanage -p` holds the terminal in both shells. Do not put it in a script
  that expects to continue.

## Common mistakes and safety

- **Using `-p` in a script.** It opens a window and does not return until the
  window closes. A script that runs it appears to hang. Use `-t -o dir`, or keep
  `-p` for interactive use.
- **Letting `-o` create the directory.** It does not. Create it first with
  `mkdir`. With `-p`, a missing directory can produce an error message and still
  exit with status 0, so do not trust the exit code alone.
- **Expecting one output file per input name.** The thumbnail name has `.png`
  added, so `photo.png` becomes `photo.png.png`. A script that renames files
  needs to allow for that.
- **Treating a thumbnail as a converted image.** It is downscaled and drawn for
  display, with a background and possibly a frame. Use [sips](sips.md) for an
  image you want to keep or upload.
- **Running it over ssh or in CI.** Quick Look needs a logged in desktop
  session. Without one the command can fail, hang, or produce nothing. Treat
  every result on such a machine as unverified.
- **Resetting the cache to fix an unrelated problem.** `-r` and `-r cache` only
  affect Quick Look. They do not repair a damaged image or a missing file.
- **Passing a folder of private files.** A thumbnail of a document is an image
  of that document. Delete the output directory when you have finished, as the
  temporary directory in the examples does.
- **Reading `-x` as a window flag.** `-x` asks the Quick Look server to do the
  work. It does not close a window and it does not make the command quiet.

## Related commands

- [sips](sips.md) to resize or convert an image for real.
- [screencapture](screencapture.md) for a full screenshot rather than a
  thumbnail.
- [open](../01-navigation/open.md) to open the file in its own application.
- [file](../01-navigation/file.md) to see the type that Quick Look will use.
- [index](../index.md) for the rest of the macOS tools.
- [manual checks](../manual-checks.md) for the desktop and service checks.
