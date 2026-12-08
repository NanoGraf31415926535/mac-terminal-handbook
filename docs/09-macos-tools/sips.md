# sips

Read and change the size, format, rotation and properties of raster images.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
sips -g key image...
sips -s key value image... --out output
sips -Z pixels image... --out output
sips -z pixelsH pixelsW image... --out output
```

`sips` takes one or more image files, applies the functions in the order you
give them, and writes the result. Without `--out` it writes back to the file it
read, which is why the examples below always name an output file. The tool is
part of macOS and is not the same as ImageMagick.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-g key` | Print one property, for example `pixelWidth`. `-g all` prints every property. |
| `-s key value` | Set a property, for example `format` or `formatOptions`. |
| `-Z pixels` | Resample so the longest side is at most this many pixels, keeping the aspect ratio. |
| `-z pixelsH pixelsW` | Resample to an exact height and width. The aspect ratio can change. |
| `--resampleWidth pixelsW` | Resample to an exact width and keep the height in proportion. |
| `-c pixelsH pixelsW` | Crop to this height and width, from the centre. |
| `--cropOffset offsetY offsetX` | Move the crop away from the centre. |
| `-r degrees` | Rotate clockwise by this many degrees. |
| `-f horizontal`, `-f vertical` | Flip the image on that axis. |
| `-o path`, `--out path` | Write the result to this file, or into this directory. |
| `--formats` | List the formats this Mac can read and write. |

The order matters. `-Z` resamples the whole image, `-z` forces a height and a
width, and `-c` cuts pixels away, so a chain of them acts in the order typed.

## Examples

### 1. Read the size and format

```sh
sips -g pixelWidth -g pixelHeight -g format photo.jpg
```

The output is one line per property, each with the file name and the value:

```text
/Users/me/photo.jpg
  pixelWidth: 4032
  pixelHeight: 3024
  format: jpeg
```

`sips -g all photo.jpg` prints every property it knows, including the colour
space, the bits per sample and the DPI. Read this before you change anything,
so you can see what the original was.

### 2. Convert to another format, on a copy

```sh
cd "$(mktemp -d)"
cp ~/Pictures/example.png .
sips -s format jpeg -s formatOptions 80 example.png --out example.jpg
```

This runs in a temporary directory on a copy, so the original picture is not
touched. `-s format` takes a format from `sips --formats`, such as `jpeg`,
`png`, `tiff` or `pdf`. `-s formatOptions` sets the quality for formats that
have one: `low`, `normal`, `high`, `best`, or a percentage such as `80`.

Replace the path with a file you actually have. A PNG with transparency loses
that transparency in a JPEG, so compare the two before you delete anything.

### 3. Make a smaller copy that keeps the shape

```sh
sips -Z 1024 example.jpg --out example-1024.jpg
```

`-Z` is the safe resize for a photo. It sets the longest side to 1024 pixels
and keeps the aspect ratio, so a 4032 by 3024 photo becomes 1024 by 768. The
short side follows. No pixels are added and none are stretched, which is why
this is the flag to reach for first.

### 4. Ask for an exact height and width

```sh
sips -z 600 800 example.jpg --out example-card.jpg
```

The first number is the height and the second is the width, in pixels. This is
the opposite order from the width by height order most other tools use. The
image is resampled to fit those numbers exactly, so an image that was not that
shape becomes stretched. Use `-Z` when you want the shape kept, and `-z` only
when the target really is that size.

### 5. Rotate and flip

```sh
sips -r 90 example.jpg --out example-rotated.jpg
sips -f horizontal example-rotated.jpg --out example-flipped.jpg
```

`-r` turns the image clockwise by the number of degrees, and `-f` mirrors it on
one axis. Both are applied to the pixels, not stored as a setting, so the result
is a new image. This is the usual fix for a photo that arrived sideways.

### 6. Crop to a square without guessing the numbers

```sh
sips -g pixelHeight -g pixelWidth example.jpg
sips -c 800 800 example.jpg --out example-square.jpg
```

Read the size first, then choose a crop that is smaller than both sides. The
crop is taken from the centre, so keep the subject there or move the crop with
`--cropOffset`. A crop deletes the pixels outside the rectangle, and the file
you read is only safe because `--out` writes a new one.

## Variations

### macOS (BSD) versus GNU/Linux

`sips` is a macOS tool. Linux has no copy of it in a default install, and the
usual Linux answer is ImageMagick, which uses different names and flags:

| Task | macOS | Linux with ImageMagick |
| --- | --- | --- |
| Image information | `sips -g all image.jpg` | `identify image.jpg` |
| Resize, keep ratio | `sips -Z 1024 image.jpg --out small.jpg` | `convert image.jpg -resize 1024x small.jpg` |
| Exact size | `sips -z 600 800 image.jpg --out card.jpg` | `convert image.jpg -resize 800x600! card.jpg` |
| Convert format | `sips -s format jpeg in.png --out out.jpg` | `convert in.png out.jpg` |
| Edit in place | `sips -Z 1024 image.jpg` | `mogrify -resize 1024x image.jpg` |

ImageMagick is not part of macOS. If it is installed with Homebrew, its command
is `magick` in recent versions, with `convert` kept as an older name. Do not
assume either is present.

### zsh versus bash

`sips` is an external program, so the shell does not change the flags. The shell
parts that matter:

- Quote a path with a space in it in both shells: `sips -Z 1024 "my photo.jpg"`.
- zsh stops with `no matches found` when a glob matches nothing, while bash
  passes the pattern to `sips`, which then reports a missing file. Both are
  errors, with different messages.
- `~(N)` is a zsh qualifier for a glob that may match nothing. It has no bash
  form, so leave it out of a script that must run in both.
- `--out` takes the directory as a normal argument, so `--out ~/Desktop` expands
  the same way in both shells.

## Common mistakes and safety

- **Leaving out `--out`.** Then `sips` rewrites the file you read, in place,
  with no undo and no backup. Always name an output file, at least until you are
  sure of the result.
- **Swapping the numbers in `-z`.** It is height then width. A 600 by 800
  request typed the other way gives an image stretched the wrong way.
- **Using `-z` when you meant `-Z`.** `-z` ignores the aspect ratio. `-Z` is the
  one that keeps the photograph looking right.
- **Assuming a conversion is free of loss.** A JPEG loses some detail when it
  is written again, and a JPEG cannot store transparency. Keep the original
  until you have looked at the result.
- **Editing in place on a file you need.** Work on a copy in a temporary
  directory, as example 2 does, or use `--out` with a new name.
- **Editing images in a system folder.** Files under `/System` and some files in
  `/Library` are protected and restored by macOS updates. Copy the file out
  first.
- **Using `sips` for an animated GIF or a video.** It reads still images. A GIF
  is reduced to one frame, and a movie needs a different tool.
- **Forgetting the JPEG quality.** A default conversion can produce a much
  larger or much softer file than expected. Set `formatOptions` and compare the
  size.
- **Writing into a folder you do not own.** `--out` to a path inside another
  user's home fails with a permission error, which is the system protecting
  their files, not a fault in `sips`.

## Related commands

- [file](../01-navigation/file.md) to see what a file is before you convert it.
- [qlmanage](qlmanage.md) for a Quick Look thumbnail, which is not the same as
  a resized copy.
- [screencapture](screencapture.md), because its screenshots are PNG files that
  `sips` can resize afterwards.
- [open](../01-navigation/open.md) to look at the result in Preview or Photos.
- [du](../07-disk/du.md) to see whether a batch of converted images changed the
  space they use.
- [index](../index.md) for the rest of the macOS tools.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
