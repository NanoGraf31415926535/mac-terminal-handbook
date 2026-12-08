# sed

Edit a stream of text with substitutions, deletions and printing, without opening an editor.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
sed [options] 'script' [file ...]
sed [options] -e 'command' -e 'command' [file ...]
```

With no file, `sed` reads standard input, so it works in a pipe. By default it
prints every line after applying the script; `-n` turns that off.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-n` | Do not print lines unless the script asks with `p`. |
| `-e script` | Add a script. Use one `-e` per command when there are several. |
| `-f file` | Read the script from a file instead of the command line. |
| `-E` | Use extended regular expressions, so `+`, `?`, `|` and `()` work without backslashes. |
| `-i suffix` | Edit the file in place, keeping a backup with `suffix`. On macOS the suffix is required. |

On macOS, `-i` always takes an argument. `-i ''` means no backup, and `-i.bak`
means keep a copy named `file.bak`. GNU sed treats the suffix as optional, which
is the difference that breaks scripts copied from Linux.

## Examples

### 1. Replace the first match on each line

```sh
printf 'apples and apples\n' > notes.txt
sed 's/apples/pears/' notes.txt
```

```text
pears and apples
```

The file on disk is unchanged. `sed` writes the result to standard output, which
is why the next example can safely inspect it before anything is overwritten.

### 2. Replace every match

```sh
sed 's/apples/pears/g' notes.txt
```

```text
pears and pears
```

Drop the `g` when only the first match on each line should change. That is the
difference between renaming one thing per line and renaming all of them.

### 3. Print only matching lines

```sh
printf 'ok\nERROR disk full\nok\nERROR timeout\n' > log.txt
sed -n '/ERROR/p' log.txt
```

```text
ERROR disk full
ERROR timeout
```

`-n` stops sed printing everything, and `/ERROR/p` prints the lines that match.
This is a small version of what `grep` does.

### 4. Delete lines by number or pattern

```sh
seq 1 10 > numbers.txt
sed '1,3d' numbers.txt
sed '/^#/d' notes.txt
```

The first removes lines 1 to 3, which is a common way to drop a header. The
second removes comment lines that start with `#`. `$d` removes the last line,
and `/pattern/d` removes every line matching a pattern.

### 5. Edit a file in place, with a backup

```sh
printf 'colour\n' > spelling.txt
sed -i.bak 's/colour/color/' spelling.txt
cat spelling.txt
cat spelling.txt.bak
```

```text
color
colour
```

`-i.bak` works on macOS and on GNU/Linux, and it is the form to prefer in a
script that has to run on both. On macOS, `sed -i '' 's/colour/color/' file`
edits without a backup. On Linux the same job is
`sed -i 's/colour/color/' file`.

The wrong form on macOS is worth seeing once, in a directory you do not mind:

```sh
printf 'colour\n' > typo.txt
sed -i 's/colour/color/' typo.txt
```

BSD sed reads `s/colour/color/` as the backup suffix, then treats `typo.txt` as
the script, and stops with an error such as `sed: 1: "typo.txt": invalid command code t`.
Nothing is changed, but the message does not mention the missing quotes.

### 6. Extended expressions with capture groups

```sh
printf '42.answer\n' > pair.txt
sed -E 's/^([0-9]+)\.(.*)$/\2 is \1/' pair.txt
```

```text
answer is 42
```

`-E` makes the parentheses and the `+` work without backslashes. `\1` and `\2`
refer to the captured groups. On GNU/Linux, older sed versions use `-r` for the
same thing, and newer ones accept `-E` as well.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Edit in place, no backup | `sed -i '' 's/a/b/' file` | `sed -i 's/a/b/' file` |
| Edit in place, keep a copy | `sed -i.bak 's/a/b/' file` | `sed -i.bak 's/a/b/' file` |
| Extended regex | `sed -E` | `sed -r`, and `-E` on newer releases |
| Several commands | `sed -e 's/a/b/' -e 's/c/d/'` | same |
| Null separated records | not supported | `sed -z` |
| Newline in a replacement | needs a literal backslash and newline | `\n` also works |

The newline difference is easy to hit. This form works on both, because the
backslash is followed by a real line break inside the single quotes:

```sh
sed 's/,/\
/g' list.txt
```

GNU sed also accepts `s/,/\n/g`, which BSD sed prints as the letter `n`. When a
script has to be portable, use the literal newline form or reach for `awk`.

BSD sed uses POSIX character classes rather than the GNU shorthands:
`[[:digit:]]` instead of `\d`, and `[[:space:]]` instead of `\s`. Those classes
work on both platforms.

### zsh versus bash

The quoting rules are the same, and both shells pass a single quoted script to
sed unchanged. Two differences show up in practice:

- In zsh, an unmatched glob such as `sed 's/a/b/' *.conf` stops with `no matches
  found`; in bash the literal pattern reaches sed, which reports a missing file.
- History expansion is on in interactive bash and zsh, so a literal `!` inside
  double quotes can expand. Keep sed scripts in single quotes.

## Common mistakes and safety

- On macOS, `sed -i` with no suffix is an error, and `sed -i 's/a/b/' file`
  misreads the script as the suffix. Always write `-i ''` or `-i.bak` on macOS.
- `-i` rewrites the file in place. Test the same script without `-i` first, and
  keep a backup until you have looked at the result.
- `sed 's/a/b/' file > file` empties the file before sed reads it. Use `-i`, or
  write to a different name and move it.
- `&` in the replacement means the whole match, so `s/error/[&]/` wraps every
  match in brackets. Escape it as `\&` when you want a literal ampersand.
- A dot matches any character. `s/1.0/2.0/` turns `1x0` into `2.0` as well. Use
  `s/1\.0/2.0/` for a literal dot.
- `-E` and `-r` are not interchangeable on old releases. Use `-E` on macOS and
  check the GNU sed version before relying on `-E` there.
- Anchors matter: `s/error//` removes the word anywhere, while
  `s/^error//` only removes it at the start of a line.
- Editing a system file with `sudo sed -i` is permanent and has no undo. Copy it
  first with `cp`, and use `-i.bak` so the original survives.

## Related commands

- [awk](awk.md) for field based work that sed makes awkward.
- [tr](tr.md) for single character translations.
- `grep` when you only need to find matching lines.
- [diff](diff.md) to check what a sed run changed.
- [sort](sort.md) and [uniq](uniq.md) for the common pipeline around sed output.
