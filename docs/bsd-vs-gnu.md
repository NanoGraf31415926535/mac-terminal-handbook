# BSD commands on macOS versus GNU commands on Linux

macOS ships the BSD family of command line tools. Most Linux distributions ship
the GNU family, from projects such as coreutils, findutils, grep, sed and gawk.
Both families follow POSIX closely enough that simple examples work on either
side. The flags are where they part company, and a copied Linux command can
either stop with a usage message or, worse, quietly do something different.

Two rules follow from this for the handbook:

- Each page describes the version Apple ships with macOS, not the GNU version.
- When a page writes `sed -i ''`, the empty pair of quotes is part of the macOS
  command. On Linux the same job needs `sed -i` with no quotes.

## Checking which version you have

```sh
man sed
sed --version
```

GNU tools answer `--version` with a version line. Most macOS tools answer it with
an error such as `sed: illegal option -- -`, and that error is the answer: you
have the BSD tool. The `man` page is the other clue, because the macOS pages
name the BSD version in their history section.

Do not assume that a tool with the same name behaves the same way. Where the two
families differ in a way that changes your command, the command pages in this
handbook show both forms side by side.

## The differences that catch people out

| Task | macOS (BSD) | Linux (GNU) |
| --- | --- | --- |
| Edit a file in place with sed | `sed -i '' 's/a/b/' file` | `sed -i 's/a/b/' file` |
| Extended regex in sed | `sed -E` | `sed -r`, and `-E` on newer releases |
| File size with stat | `stat -f %z file` | `stat -c %s file` |
| Date from a Unix timestamp | `date -r 1700000000` | `date -d @1700000000` |
| Date arithmetic | `date -v+1d` | `date -d '+1 day'` |
| Colour in ls | `ls -G` | `ls --color=auto` |
| Extended attributes in ls | `ls -l@` | not available |
| Find with extended regex | `find . -E -regex ...` | `find . -regextype posix-extended -regex ...` |
| Print details from find | not available | `find . -printf '%s %p\n'` |
| xargs with a fixed number of arguments | `xargs -n 2` | `xargs -n 2` |
| xargs replacing a string | `xargs -J % ...` | `xargs -I % ...` |
| xargs splitting on null bytes | `xargs -0` | `xargs -0` |
| Install software | `brew install` | `apt install`, `dnf install`, `pacman -S` |
| List disks | `diskutil list` | `lsblk` |
| Manage services | `launchctl` | `systemctl` |
| Memory use | `vm_stat` | `free -h` |
| Open a file with its app | `open file.pdf` | `xdg-open file.pdf` |
| Copy to the clipboard | `pbcopy` | `xclip`, `wl-copy` |
| Search an index of files | `mdfind` | `locate`, `plocate` |
| Network sockets | `netstat`, `lsof -i` | `ss`, `lsof -i` |
| List installed package files | `brew list` | `dpkg -L` |

Some of these are the same on both sides and are in the table only because
people expect them to differ, such as `xargs -0` and `find -E` style regex.

## sed

The in place edit is the most common source of broken scripts:

```sh
# macOS
sed -i '' 's/old/new/' notes.txt

# Linux
sed -i 's/old/new/' notes.txt
```

On macOS, `-i` takes its next argument as a backup suffix. Leaving it empty
means "no backup". If you forget the quotes, `sed` eats the next argument as the
suffix and then complains about a missing file, or writes a file with a strange
name.

If you want a backup, the suffix attaches directly to the flag on both:

```sh
sed -i.bak 's/old/new/' notes.txt
```

BSD sed also uses `-E` for extended regular expressions, where older GNU sed uses
`-r`. Both accept `-E` on current releases. BSD sed has no `-z`, so it cannot
work on null separated records. Multiple commands work in both, separated by a
semicolon or by one `-e` per command. One `-e` per command is the clearest form
when a script has to run on both:

```sh
sed -E -e 's/a/b/' -e 's/c/d/' notes.txt
```

## grep

BSD grep supports `-E`, `-F`, `-r`, `-i`, `-v`, `-n`, `-l`, `-c` and `-o`, which
covers most daily use. It does not support `-P` for Perl regular expressions.
On macOS use `grep -E` for extended expressions, or hand the job to perl:

```sh
grep -E 'error [0-9]+' log.txt
perl -ne 'print if /\berror\s+\d+/' log.txt
```

GNU `grep` can also print context with `-A`, `-B` and `-C`. BSD grep accepts the
same three flags. Where the two differ is in long options and in colour handling,
and in the exact set of file selection flags such as `--include`.

## awk

macOS ships a version of awk based on the one from FreeBSD. It handles the
language in POSIX awk and the common `-F`, `-v` and `-f` flags. GNU awk (gawk,
available from Homebrew as `gawk`) adds `gensub`, `asort`, `BEGINFILE` and other
extensions that plain macOS awk does not have. If a script uses one of those, it
fails on macOS with a syntax error. The portable path is to stay with POSIX awk,
or to install gawk and call it by name.

## find and xargs

Most of what people do with `find` works the same way on both. The differences
are in the extras:

- `-printf` is GNU only. On macOS, pipe to `xargs` and use `stat`, or use
  `find ... -exec stat -f '%z %N' {} +`.
- `-regex` on macOS is a BSD regular expression. Use `-E` before the expression
  to make it an extended one. GNU uses `-regextype`.
- `-delete` exists on both, and it is just as final on both.
- `-newermt` and the date based tests differ in the accepted date formats. Use
  `-newer reference-file` when you need something portable.

`xargs` differs in two useful flags. BSD xargs uses `-J` to place the input
where a distinct marker argument stands, while GNU uses `-I` to replace the
marker inside the arguments and run the command once per line. BSD xargs uses
`-0` for null separated input, as does GNU. GNU adds `-d` for an arbitrary
delimiter, which BSD does not have.

```sh
# Both: handle file names with spaces or newlines
find . -name '*.log' -print0 | xargs -0 wc -l

# BSD: place the whole list at the marker in one command
find . -name '*.jpg' -print0 | xargs -0 -J % sips -g pixelWidth %

# GNU: the same idea
find . -name '*.jpg' -print0 | xargs -0 -I % identify %
```

## date and stat

`date` is the command whose flags differ most visibly:

```sh
# macOS
date -r 1700000000
date -v+1d
date -v-1m +%Y-%m-01

# Linux
date -d @1700000000
date -d '+1 day'
date -d 'last month' +%Y-%m-01
```

`stat` uses a format string on both sides, but the format syntax is different:

```sh
stat -f '%z bytes, modified %Sm' -t '%Y-%m-%d %H:%M' notes.txt   # macOS
stat -c '%s bytes, modified %y' notes.txt                        # Linux
```

The macOS version also has the friendly `stat -x`, which prints a labelled block
of information instead of a format string.

## ls

Both versions colour their output, but the flag differs: `ls -G` on macOS,
`ls --color=auto` on GNU. macOS adds flags that read Apple specific metadata,
such as `-@` for extended attributes and `-O` for file flags. GNU `ls` has no
equivalent, because those concepts come from the macOS file system and Finder.

## ps and process tools

`ps aux` works on both. Sorting is where they differ:

```sh
ps aux -m          # macOS, sorted by memory use
ps aux -r          # macOS, sorted by current CPU use
ps aux --sort=-%mem  # GNU
```

Linux has `/proc`, `free`, `ss`, `systemctl` and `lsblk`. macOS has none of them.
The macOS equivalents are `ps`, `vm_stat`, `netstat` and `lsof`, `launchctl`, and
`diskutil`.

## tar

macOS ships bsdtar, which reads and writes the common formats and accepts most of
the flags people use: `-c`, `-x`, `-t`, `-z`, `-j`, `-f`, `-v`, `-C`,
`--exclude` and `--strip-components`. GNU tar adds options such as
`--transform` and different compression defaults. Archives made by either one
unpacks on the other for the usual cases.

`tar --version` says which one you have.

## readlink and realpath
GNU `readlink -f` resolves a path through every symlink. macOS has `readlink`, but
whether it accepts `-f` depends on the release: recent versions do, older ones do
not. `realpath` is present on some recent releases and missing on others. Neither
case is worth guessing about in a script, so the portable form is:

```sh
cd /path/to/thing && pwd -P
```

The [realpath](01-navigation/realpath.md) page records what we could confirm and
what we could not.

## Tools that exist on only one side

These have no counterpart with the same name, so a Linux tutorial will not
mention them and a macOS one will assume them:

- `open`, `pbcopy`, `pbpaste`, `say`, `sips`, `qlmanage`, `mdfind`, `mdls`,
  `diskutil`, `hdiutil`, `tmutil`, `launchctl`, `networksetup`, `scutil`,
  `softwareupdate`, `pmset`, `caffeinate`, `spctl`, `codesign`, `security`.
- On Linux, the other direction: `lsblk`, `ss`, `systemctl`, `free`, `apt`,
  `xdg-open`, `xclip`.

## Getting GNU tools on macOS

Homebrew installs them next to the Apple versions, usually with a `g` prefix so
both can coexist:

```sh
brew install coreutils findutils gnu-sed gawk grep
```

That gives you `gsed`, `gfind`, `gdate`, `gls`, `gawk`, `ggrep` and the rest. You
can put the unprefixed names first in your PATH, but do that with care: scripts
that expect BSD behaviour, including some Apple supplied ones, may then break.
The handbook always shows the Apple version, so if you switch, read the GNU man
pages as well.

## The shell itself is different too

The default shell on macOS has been zsh since Catalina, and `/bin/bash` is still
version 3.2 from 2007. A script with `#!/bin/bash` on macOS therefore lacks
`mapfile`, associative arrays, `${var,,}` and the `globstar` option. See
[bash versus zsh](bash-vs-zsh.md) for the details, including the parts of zsh
that behave differently from bash even for simple commands.

## What is unverified on this page

- Whether `readlink -f` and `/usr/bin/realpath` exist on your exact macOS
  release. Check with `man readlink` and `ls -l /usr/bin/realpath`.
- `sort -h` on older macOS releases.
- The exact set of long options accepted by the Apple build of `grep`.

Each of these is marked unverified rather than assumed, and the related command
page says the same thing.
