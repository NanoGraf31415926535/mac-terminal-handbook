# screencapture

Capture the screen, a window or a selection to a file or the clipboard.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
screencapture [options] file
screencapture -i file
screencapture -c
```

`screencapture` takes one file argument, and writes one image for each screen.
With `-i` it waits for you to choose the area or the window. The tool is part of
macOS; the manual page itself says it is not very well documented, so the list
of options below is the set the page describes.

Screen capture on a modern macOS needs Screen Recording permission for the
application that runs the command. Without it, the command can still run and
produce an empty or black picture.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-i` | Choose the area or the window with the mouse. |
| `-c` | Send the capture to the clipboard instead of a file. |
| `-x` | Do not play the shutter sound. |
| `-t format` | File format: `png` by default, also `jpg`, `pdf`, `tiff` and others. |
| `-o` | In window mode, leave out the shadow behind the window. |
| `-w` | Only allow window selection, not an area. |
| `-W` | Start the interactive capture in window selection mode. |
| `-l windowid` | Capture the window with this window id. |
| `-R x,y,width,height` | Capture this rectangle of the screen. |
| `-T seconds` | Wait this many seconds before taking the picture. |
| `-D display` | Capture from this display: 1 is the main screen, 2 the next, and so on. |
| `-m` | Capture only the main display. |

The interactive mode has its own keys. Space switches between area selection
and window selection. Escape cancels and leaves no file. Holding Control sends
the result to the clipboard, the same as `-c`.

## Examples

### 1. The whole screen to a file

```sh
cd "$(mktemp -d)"
screencapture shot.png
ls -l shot.png
```

This runs in a temporary directory, so the screenshot lands there rather than in
your home folder. The file name you give is used as it is: no extension is added
and no date is put in the name, so a script should build a name it can find
again. Unverified: this needs a logged in desktop session and Screen Recording
permission for the terminal application.

### 2. Choose an area with the mouse

```sh
screencapture -i selected.png
```

The pointer turns into a crosshair. Drag a rectangle, and the image is written
when you release the mouse. Press Escape to cancel, or Space and then click to
capture one window instead. Unverified: it needs a desktop and a person at the
mouse, so it cannot run unattended.

The command waits for the selection, so a script that calls it hangs until
someone clicks. There is no timeout flag for the interactive mode itself.

### 3. Capture one window without the shadow

```sh
screencapture -i -w -o window.png
```

`-w` restricts the selection to windows, so a stray drag cannot take a whole
area of the screen. `-o` leaves the shadow out, which gives a clean rectangle
with no transparent border. This is the form to use for a screenshot that will
go into a document. Unverified: it needs a desktop session and a window server.

### 4. Put the image on the clipboard

```sh
screencapture -c
```

There is no file. Paste the result into an application that accepts images, for
example Preview with `File > New from Clipboard`. `pbpaste` is not the tool for
this: it prints text, and an image on the clipboard is not text. Unverified:
the clipboard belongs to the graphical session.

### 5. A delayed JPEG with no sound

```sh
screencapture -x -t jpg -T 5 delayed.jpg
```

`-T 5` waits five seconds, which gives you time to open a menu or move the
pointer away. `-t jpg` chooses JPEG, and `-x` silences the shutter. A JPEG is
smaller but has no transparency and loses some detail, so use `png` for a
screenshot you will edit. Unverified: the delay and the shutter behaviour need a
real desktop session.

### 6. One display or one rectangle

```sh
screencapture -D 2 second-screen.png
screencapture -R 0,0,800,600 corner.png
```

The first command captures the second display, which is the one with the number
2 in the display arrangement. The second captures a rectangle measured from the
top left corner, in points, with the width and height after it. Both are for a
repeated capture where you already know the area. Unverified: display numbers
and rectangle coordinates depend on the real arrangement of the screens.

## Variations

### macOS (BSD) versus GNU/Linux

`screencapture` is macOS only. Linux desktops each bring their own tool, and
their flags do not carry over:

| Task | macOS | Linux |
| --- | --- | --- |
| Full screen | `screencapture shot.png` | `gnome-screenshot`, `spectacle`, or `grim` on Wayland |
| Area selection | `screencapture -i area.png` | `gnome-screenshot -a`, or a desktop shortcut |
| Clipboard | `screencapture -c` | `gnome-screenshot -c`, or `wl-copy` with `grim` |
| Window only | `screencapture -i -w window.png` | depends on the desktop or the window manager |

Some of those tools are not installed by default, and on a Wayland session a
screen capture may need an extra permission step as well. Check what your
desktop provides before you copy a command from a guide.

### zsh versus bash

`screencapture` is an external program, so the flags are the same in both
shells. The differences that matter are in the arguments:

- Quote a path with a space in it in both shells: `screencapture "shot 1.png"`.
- A file name built from `$(date +%Y-%m-%d)` works in both, but the format of
  `date` matters. On macOS, see [date](../05-system/date.md) for the flags.
- zsh stops on an unmatched glob. If you capture with a pattern in the name,
  check the directory first.
- zsh has `~` expansion inside `-R` values as well, but the value is a rectangle
  and should be quoted anyway to keep the commas together.

## Common mistakes and safety

- **Forgetting Screen Recording permission.** Terminal needs it in System
  Settings, under Privacy and Security, then Screen Recording. After you grant
  it, quit and reopen the terminal application. Unverified: this needs the
  graphical settings window.
- **Capturing over ssh or from a background agent.** The command can succeed
  and still write a black or empty image, because it cannot reach the window
  server of the logged in session. Unverified: the manual page describes a
  `launchctl bsexec` workaround, which needs `sudo` and the loginwindow PID.
- **Sharing a screenshot without looking at it.** A screenshot can contain
  messages, notification banners, file names, an address bar and tokens in a
  browser tab. Open the file and check the whole frame before you send it.
- **Capturing a password field or a private window.** Some windows are excluded
  from capture by the system, and some are not. Do not rely on the system to
  hide what you did not want to show.
- **Using `-c` and then `pbpaste`.** `pbpaste` prints text. To save an image
  from the clipboard, paste it into an image application first.
- **Assuming `-x` makes the capture private.** It only stops the sound. It does
  not change what is in the frame.
- **Leaving out `-o` for a window capture.** The shadow around the window is
  included, with transparent pixels. That is fine on screen and awkward in a
  document.
- **Writing to a protected folder.** A path inside another user's home, or in
  `~/Desktop` when the terminal has no access, fails or is redirected. Write to
  a temporary directory you made, as the examples do.
- **Expecting a PDF to be searchable.** `screencapture -t pdf` writes a picture
  of the screen inside a PDF. The text is not text.

## Related commands

- [qlmanage](qlmanage.md) for a preview or a thumbnail rather than a full
  screenshot.
- [sips](sips.md) to resize or convert a screenshot after the capture.
- [pbcopy](pbcopy.md) and [pbpaste](pbpaste.md) for text on the clipboard.
- [open](../01-navigation/open.md) to view the result in Preview.
- [index](../index.md) for the rest of the macOS tools.
- [manual checks](../manual-checks.md) for the permission and desktop checks.
