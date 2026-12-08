# mdfind

Ask Spotlight for files that match a metadata query.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is
marked unverified and listed in [manual checks](../manual-checks.md). This
command does not exist on Linux.

`mdfind` asks the Spotlight index rather than walking the disk, which makes it
very fast and also means it can only find files that have been indexed. On a new
Mac, an external disk, or a folder excluded in System Settings, the same query
can return nothing.

## Syntax

```sh
mdfind [-live] [-count] [-onlyin directory] query
mdfind [-onlyin directory] -name filename
```

A query is either a plain word or phrase, or a metadata expression such as
`kMDItemFSName == '*.pdf'`. Plain words are matched against the indexed content
and attributes, which is convenient but less predictable than an explicit
attribute.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-onlyin dir` | Search only below this directory. |
| `-name name` | Match the file name, as a shortcut for a name query. |
| `-count` | Print the number of matches instead of the paths. |
| `-live` | Keep running and print new matches as they appear. Stop with Ctrl+C. |
| `-literal` | Treat the query as literal text instead of parsing the query syntax. |
| `-interpret` | Interpret the query as a full Spotlight query. This is the default. |
| `-s` | Sort the results. Unverified on macOS 14. |

## Examples

### 1. Find files by name

```sh
mdfind -name "budget.xlsx"
```

Prints the full path of every indexed file with that name. This searches names
only, not contents, and it is the closest thing to a fast `find` on a large home
directory.

### 2. Search file contents

```sh
mdfind "invoice"
```

A bare word is matched against the indexed text and the metadata. It finds
documents whose content contains the word, plus files whose name or other
attributes contain it. The result can be broad, and it depends on which file
types Spotlight can read.

### 3. Restrict the search to one folder

```sh
mdfind -onlyin ~/Documents "kMDItemFSName == '*.pdf'"
```

`-onlyin` keeps the query inside one directory. The attribute
`kMDItemFSName` is the file name, and the `*.pdf` pattern is a Spotlight pattern,
not a shell glob, so keep it in quotes.

### 4. Combine two conditions

```sh
mdfind "kMDItemContentType == 'public.plain-text' && kMDItemTextContent == 'TODO'"
```

Spotlight query syntax accepts `&&`, `||` and `!=`, and attributes can be
compared with plain values. This example looks for plain text files whose indexed
content contains `TODO`, which is a fast way to search a large notes folder.

### 5. Count the matches

```sh
mdfind -count -onlyin ~/Pictures "kMDItemContentTypeTree == 'public.image'"
```

Prints a number. `kMDItemContentTypeTree` includes the type and the types it
belongs to, so this counts images of any format that Spotlight understands.

### 6. Watch for new matches

```sh
mdfind -live -onlyin ~/Downloads "kMDItemFSName == '*.dmg'"
```

Keeps the query open and prints new matches as files appear. This is a
person-at-the-terminal command; stop it with Ctrl+C. It is not something to put
in a script.

## Variations

### macOS (BSD) versus GNU/Linux

There is no `mdfind` on Linux, because there is no Spotlight. The nearest
equivalents are `locate` and `plocate`, which search a periodically rebuilt file
name database rather than file contents and metadata. A `locate` database often
includes paths that no longer exist until it is rebuilt, while Spotlight updates
as files change.

`mdfind` also differs from `grep` in an important way: it searches an index, so
it can find a word inside a PDF or a photo's metadata, but it cannot search a
file type Spotlight does not index, and it can miss a file that was created
seconds ago and not yet indexed. For exact, current results in a known folder,
`grep -r` is the safer choice.

### zsh versus bash

The shell only affects quoting:

- The query string almost always needs quotes, because `*`, `?`, `&&` and
  parentheses mean something to the shell. Single quotes are safest for a
  Spotlight expression with attributes.
- In an interactive zsh, `!` starts history expansion, so a query containing
  `!` needs single quotes.
- `mdfind` prints absolute paths, so it is safe to pipe into `while read` and
  other commands. In zsh, `read -r` does not split on whitespace by default, so a
  path with spaces still arrives as one value.

## Common mistakes and safety

- An empty result is not proof that the file is missing. Spotlight may be off for
  that volume, the folder may be excluded in System Settings, or the index may
  still be building. Check with `mdutil -s /` before concluding anything.
- Some folders, such as other users' home folders and parts of `~/Library`, need
  Full Disk Access for the terminal app before `mdfind` can see them. The result
  is a short list, not an error.
- `mdfind` is not a text search tool for arbitrary files. If the file type is not
  indexed, the content is invisible to it even though `grep` would find the text.
- A query with shell wildcards that you forgot to quote is expanded by the shell
  first and returns nonsense. Quote the whole query.
- `mdfind -live` never exits on its own. In a script it looks like a hang.
- `mdfind` is read only, so nothing here is destructive. The risk is trusting a
  stale or incomplete result when deleting or backing up.

## Related commands

- [mdls](mdls.md) to see the attributes that a query can use
- [mdutil](mdutil.md) to check and change whether a volume is indexed. Needs
  admin rights for changes.
- [find](find.md) for a search that walks the file system and always sees the
  current state
- [grep](grep.md) to search file contents exactly
- [xargs](xargs.md) to act on the paths that `mdfind` prints
