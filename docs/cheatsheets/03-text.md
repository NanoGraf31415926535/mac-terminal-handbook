# Text cheatsheet

The text commands people reach for most, grouped by what you are trying to do.
Each command links to the page with the full explanation.

## Read

| Task | Command |
| --- | --- |
| Print a file | [`cat`](../03-text/cat.md) `file` |
| Print with line numbers | `cat -n file` |
| Page through a file | [`less`](../03-text/less.md) `file` |
| Follow a log | `less +F file`, or `tail -f file` |
| First ten lines | [`head`](../03-text/head.md) `file` |
| Last ten lines | [`tail`](../03-text/tail.md) `file` |
| Start at line 20 | `tail -n +20 file` |
| Count lines | [`wc`](../03-text/wc.md) `-l file` |

## Edit

| Task | Command |
| --- | --- |
| Small, menu driven editor | [`nano`](../03-text/nano.md) `file` |
| Modal editor | [`vim`](../03-text/vim.md) `file` |
| Save and quit in vim | `Esc`, then `:wq` |
| Quit vim without saving | `Esc`, then `:q!` |
| Replace text in a file, in place | [`sed`](../03-text/sed.md) `-i.bak 's/old/new/g' file` |
| Replace in place, no backup | `sed -i '' 's/old/new/g' file` on macOS |
| Read only in vim | `vim -R file` |

## Transform

| Task | Command |
| --- | --- |
| Replace a word | [`sed`](../03-text/sed.md) `'s/old/new/' file` |
| Delete matching lines | `sed '/pattern/d' file` |
| Print matching lines only | `sed -n '/pattern/p' file` |
| Print one field | [`awk`](../03-text/awk.md) `'{ print $2 }' file` |
| Sum a column | `awk '{ total += $2 } END { print total }' file` |
| Remove duplicate lines, keep order | `awk '!seen[$0]++' file` |
| Replace single characters | [`tr`](../03-text/tr.md) `'[:lower:]' '[:upper:]'` |
| Remove carriage returns | `tr -d '\r' < file` |
| Squeeze repeated spaces | `tr -s ' ' < file` |

## Sort and group

| Task | Command |
| --- | --- |
| Sort lines | [`sort`](../03-text/sort.md) `file` |
| Sort numbers | `sort -n file` |
| Sort by second field, numerically | `sort -k2,2n file` |
| Sort with a delimiter | `sort -t: -k3,3n file` |
| Unique lines | `sort -u file` |
| Count repeated lines | `sort file \| uniq -c` |
| Most common lines first | `sort file \| uniq -c \| sort -rn` |
| Only duplicated lines | `sort file \| uniq -d` |
| Reproducible byte order | `LC_ALL=C sort file` |

## Cut and join

| Task | Command |
| --- | --- |
| Second field, comma separated | [`cut`](../03-text/cut.md) `-d, -f2 file` |
| Fields 1 and 3 | `cut -d, -f1,3 file` |
| Characters 1 to 10 | `cut -c1-10 file` |
| Skip lines without the delimiter | `cut -d, -f2 -s file` |
| Change a delimiter | `tr ',' '\t' < file` |

## Compare

| Task | Command |
| --- | --- |
| Show differences | [`diff`](../03-text/diff.md) `old new` |
| Unified format | `diff -u old new` |
| Just ask whether they differ | `diff -q old new` |
| Compare directories | `diff -r dir1 dir2` |
| Ignore whitespace and case | `diff -i -w old new` |
| Compare command output | `diff <(cmd1) <(cmd2)` |

## Save and convert

| Task | Command |
| --- | --- |
| Save output and watch it | [`tee`](../03-text/tee.md) `file` |
| Append instead of replace | `cmd \| tee -a file` |
| Write a root owned file | `echo text \| sudo tee -a /etc/hosts` |
| Latin-1 to UTF-8 | [`iconv`](../03-text/iconv.md) `-f ISO-8859-1 -t UTF-8 file` |
| List encodings | `iconv -l` |
| Drop characters ASCII cannot hold | `iconv -f UTF-8 -t ASCII -c file` |

## Remember

- On macOS, `sed -i` needs a suffix: `-i ''` for none, `-i.bak` to keep a copy.
- `uniq` only compares adjacent lines, so sort first.
- `wc -l` counts newlines, not lines, and `-c` counts bytes rather than
  characters.
- `sort file > file` empties the file. Use `sort -o file file`.
