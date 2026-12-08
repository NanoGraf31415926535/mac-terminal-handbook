# date

Print the current date and time, or convert and calculate with dates.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
date [-u] [-j] [-f input_format] [-r seconds|file] [-v adjustment] [+output_format]
```

With no argument, `date` prints the local date and time in the default format.
A `+` argument chooses the output format. `-j` means "do not set the system
clock", which is required for the parsing and arithmetic forms.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `+format` | Print the date using this strftime format. |
| `-u` | Use UTC instead of the local time zone. |
| `-r seconds` | Print the date for a Unix timestamp. |
| `-r file` | Print the modification time of a file. |
| `-v adjustment` | Add or subtract a value, for example `-v+1d`. |
| `-f input_format` | Parse an input date in this format. |
| `-j` | Do not try to set the clock. Use with `-f` and `-v`. |

The adjustment letters are `y` for years, `m` for months, `w` for weeks, `d`
for days, `H` for hours, `M` for minutes and `S` for seconds. A leading `+`
adds and a leading `-` subtracts. Setting the clock with `date` needs `sudo`;
none of the examples here do that.

## Examples

### 1. The date in your own format

```sh
date '+%Y-%m-%d %H:%M:%S'
```

```text
2026-12-08 14:32:07
```

The format is the same strftime syntax that `date` uses on Linux. `%Y` is the
four digit year, `%m` the month, `%d` the day, `%H` the hour in 24 hour form,
`%M` the minute and `%S` the second. Quote the format so the shell does not
treat `%` specially; zsh is stricter than bash here.

### 2. UTC and a timestamp

```sh
date -u
date -r 1700000000
```

`-u` prints the same moment in UTC, which is what logs and servers usually
record. `-r` converts a Unix timestamp, the number of seconds since 1 January
1970 UTC, into a readable date. On Linux the same conversion is
`date -d @1700000000`.

### 3. Add or subtract time

```sh
date -v+1d
date -v-1m '+%Y-%m-01'
```

`-v+1d` is tomorrow at the same time. `-v-1m` is one month earlier, and the
format prints the first day of that month. Adjustments are applied one after
another when you use several `-v` flags, and the order matters at month
boundaries.

### 4. Parse a date you already have

```sh
date -j -f '%Y-%m-%d' '2026-12-08' '+%A'
```

`-f` gives the format of the input, the next argument is the input, and the
`+format` argument is the output. `-j` stops `date` from trying to set the
system clock. The result is the weekday name for that date. Without `-j`,
macOS may attempt a clock change and ask for permission.

### 5. A timestamp for a file name

```sh
stamp=$(date '+%Y%m%d-%H%M%S')
printf 'backup-%s.tar.gz\n' "$stamp"
```

Colons are not allowed in some file systems and are awkward in a shell, so the
compact form without separators is common. Sort the names as text and they are
also in time order.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Date from a timestamp | `date -r 1700000000` | `date -d @1700000000` |
| Add one day | `date -v+1d` | `date -d '+1 day'` |
| Parse an input format | `date -j -f '%Y-%m-%d' '2026-12-08'` | `date -d '2026-12-08'` |
| File modification time | `date -r file` | `date -r file` |
| UTC | `date -u` | `date -u` |
| Set the clock | `sudo date 122814322026` | `sudo date -s '2026-12-08 14:32'` |

The output format syntax is shared, so `+%Y-%m-%d` works on both. The input and
the arithmetic are where the flags part company. A Linux command with `-d` is
the one most often copied to macOS by mistake, and it fails with a usage
message.

### zsh versus bash

The command is a program, so the values are the same. The shell difference is
quoting. In zsh, an unquoted `%` in some contexts and an unquoted `!` in
interactive history expansion can change the argument. Always quote the format
string: `date '+%Y-%m-%d'`. In bash, `!` inside double quotes can also expand
from history, which is another reason to use single quotes.

## Common mistakes and safety

- `date -d` is GNU syntax and does not work on macOS. Use `-v` for arithmetic
  and `-j -f` for parsing.
- Forgetting `-j` with `-f` or `-v` can make `date` try to set the clock. It
  will fail without `sudo`, but the attempt is not what you wanted.
- Month arithmetic is not reversible: `date -v+1m -v-1m` is not always the same
  day, because months have different lengths. For billing or reporting dates,
  compute the first of the month and work from there.
- A date string without a time zone is interpreted in the local zone. Two
  machines in different zones can produce different timestamps from the same
  text.
- Do not use `date` to set the clock on a machine that synchronises its time
  automatically. Use the Date and Time settings, or `sudo sntp -sS
  time.apple.com`, and expect the change to be reverted otherwise.
- File names with `:` are legal on macOS but not on some other systems and are
  awkward in `scp` paths. Use `-` or no separator.

## Related commands

- [cal](cal.md) for a calendar view of the month or year.
- [uptime](uptime.md) for the time since boot.
- [stat](../01-navigation/stat.md) for file timestamps in a script.
- [sw_vers](sw_vers.md) to record the macOS version with a date.
- [bsd versus gnu](../bsd-vs-gnu.md) for the other flag families.
