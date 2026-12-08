# Navigation cheatsheet

Where you are, and how to move.

## Move around

```sh
cd Documents           # into a folder below this one
cd /Users/you/project  # absolute path
cd ..                  # up one level
cd ../..               # up two levels
cd                     # home
cd -                   # back to the previous folder
cd "My Project"        # quote names with spaces
cd "$(dirname "$0")"   # a script's own folder
```

## Keep a stack

```sh
pushd /tmp             # move there, remember this folder
dirs -v                # numbered stack, 0 is current
pushd +2               # rotate to entry 2
pushd                  # swap the top two
popd                   # go back one entry
```

## Look at a directory

```sh
ls                     # names only
ls -la                 # all entries, long format
ls -lh                 # human readable sizes
ls -lt                 # newest first
ls -l@ notes.txt       # extended attributes (macOS)
ls -d */               # directories only
tree -L 2              # indented tree, two levels (needs brew install tree)
```

## Where am I, really

```sh
pwd                    # logical path
pwd -P                 # physical path, symlinks resolved
realpath shortcut      # resolve a path (not on every macOS release)
```

## Split a path

```sh
basename /a/b/notes.txt    # notes.txt
basename report.tar.gz .gz # report.tar
dirname /a/b/notes.txt     # /a/b
dirname notes.txt          # .
```

## Inspect a file

```sh
file notes.txt          # ASCII text
file -I report.pdf      # application/pdf
stat -f '%z %N' notes.txt   # size in bytes and name (macOS)
stat -x notes.txt       # labelled block (macOS)
```

## Open things

```sh
open .                  # this folder in Finder
open report.pdf         # default application
open -a "Visual Studio Code" .
open -R downloads.zip   # reveal in Finder
```

Full details, including the BSD and GNU differences, are on the
[navigation category index](../01-navigation/README.md).
