# Search cheatsheet

One screenful for the jobs that come up most. Each page linked here has the
flags, the examples and the macOS versus GNU details.

## Find text in files

| Command | What it does |
| --- | --- |
| [grep](../04-search/grep.md) `word file` | Print the lines that contain a word |
| [grep](../04-search/grep.md) `-in word file` | Ignore case, show line numbers |
| [grep](../04-search/grep.md) `-rn word .` | Search a whole directory tree |
| [grep](../04-search/grep.md) `-rl word .` | Print only the names of matching files |
| [grep](../04-search/grep.md) `-c word file` | Count matching lines |
| [grep](../04-search/grep.md) `-v word file` | Print the lines that do not match |
| [grep](../04-search/grep.md) `-E 'error [0-9]+' file` | Extended regular expressions |
| [grep](../04-search/grep.md) `-w word file` | Whole words only |
| [grep](../04-search/grep.md) `-- -x file` | A pattern that starts with a dash |

## Find files

| Command | What it does |
| --- | --- |
| [find](../04-search/find.md) `. -name '*.md'` | Files by name, recursively |
| [find](../04-search/find.md) `. -type d -name build` | Directories only |
| [find](../04-search/find.md) `. -type f -size +10M` | Files larger than 10 MiB |
| [find](../04-search/find.md) `. -mtime -1` | Changed in the last day |
| [find](../04-search/find.md) `. -maxdepth 2 -type f` | Do not go deep |
| [find](../04-search/find.md) `. -name '*.tmp' -print` | Dry run before deleting |
| [find](../04-search/find.md) `. -name '*.txt' -print0` | Null separated, for xargs |
| [xargs](../04-search/xargs.md) `-0 wc -l` | Read those null separated names |
| [xargs](../04-search/xargs.md) `-n 1 basename` | One run per item |
| [xargs](../04-search/xargs.md) `-p rm` | Ask before each run |

## Spotlight, macOS only

| Command | What it does |
| --- | --- |
| [mdfind](../04-search/mdfind.md) `-name "file.pdf"` | Find a file by name |
| [mdfind](../04-search/mdfind.md) `-onlyin ~/Docs word` | Search one folder |
| [mdfind](../04-search/mdfind.md) `-count word` | Count the matches |
| [mdls](../04-search/mdls.md) `file` | Show the metadata attributes |
| [mdls](../04-search/mdls.md) `-name kMDItemFSSize -raw file` | One value, for a script |
| [mdutil](../04-search/mdutil.md) `-s /` | Is the volume indexed |
| [mdutil](../04-search/mdutil.md) `-a -s` | Status for every volume |

Changing indexing with `mdutil` needs admin rights and rebuilding takes time.

## Which command is this

| Command | What it does |
| --- | --- |
| [which](../04-search/which.md) `name` | First match in PATH |
| [which](../04-search/which.md) `-a name` | Every match in PATH |
| [type](../04-search/type.md) `name` | How the shell resolves it, aliases included |
| [type](../04-search/type.md) `-t name` | One word: alias, builtin, function, file |
| [whereis](../04-search/whereis.md) `name` | Fixed standard directories only |
| `command -v name` | Portable shell builtin for scripts |

## Documentation

| Command | What it does |
| --- | --- |
| [man](../04-search/man.md) `ls` | Read the manual page, `q` quits |
| [man](../04-search/man.md) `5 passwd` | Read a page from section 5 |
| [man](../04-search/man.md) `-k compress` | Search descriptions |
| [man](../04-search/man.md) `-f grep` | One line description |
| [man](../04-search/man.md) `-w grep` | Path of the page |
| [man](../04-search/man.md) `-a printf` | Every page with that name |
| [apropos](../04-search/apropos.md) `copy` | Search descriptions by keyword |
| `MANPAGER=cat man ls` | Send the page to standard output |

## Safe habits

- Print the list before you delete it: `find ... -print`, read it, then delete.
- Use `find -print0 | xargs -0` for names with spaces.
- Quote patterns in `-name` and in `grep`, or the shell expands them first.
- Treat an empty `mdfind` result as "not indexed or not found", not as proof the
  file is gone.
