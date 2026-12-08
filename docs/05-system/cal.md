# cal

Print a calendar for a month, a year, or the months around today.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
cal [options] [[month] year]
cal -m month [year]
```

With no argument, `cal` prints the current month with today highlighted. Two
numbers are read as a month and a year; one number is read as a year.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-y` | Print the whole year. |
| `-3` | Print the previous, current and next month side by side. |
| `-m month` | Print this month of the current year. |
| `-j` | Number the days from 1 January, instead of by day of month. |
| `-h` | Do not highlight today. |
| `-A number` | Print this many months after the chosen month. |
| `-B number` | Print this many months before the chosen month. |

The month can be a number from 1 to 12 or a name such as `December`. `-A` and
`-B` count additional months around the one you asked for.

## Examples

### 1. This month

```sh
cal
```

The current day is shown in reverse video in Terminal. The week starts on
Sunday, even when your locale starts it on Monday. `-h` turns the highlight off
for a clean copy.

### 2. A month and a year

```sh
cal 12 2026
```

Prints December 2026. The order is month then year. A single number is a year,
so `cal 2026` prints all twelve months, which is usually what you want when you
typed the year on its own.

### 3. The months around today

```sh
cal -3
```

Prints last month, this month and next month next to each other. This is the
quick way to plan something that crosses a month boundary without running the
command three times.

### 4. A whole year with day numbers

```sh
cal -j -y
```

`-y` prints the current year and `-j` numbers each day from 1 to 365 or 366.
The day of year is useful when a log or a report uses that number instead of a
date.

### 5. Months before and after a chosen one

```sh
cal -B 1 -A 2 6 2026
```

Prints May, June, July and August 2026. `-B 1` adds one month before and `-A 2`
adds two after. The chosen month is still included.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Current month | `cal` | `cal` or `ncal` |
| Three months | `cal -3` | `cal -3` |
| Whole year | `cal -y` | `cal -y` |
| Monday as first day | not available in `cal` | `cal -m` |
| No highlight | `cal -h` | `cal -h` |
| Vertical layout | `ncal` | `ncal`, when installed |

macOS ships both `cal` and `ncal`, and the two manuals are shared. The biggest
difference is the first day of the week: macOS `cal` starts on Sunday and has
no option to change it, while GNU `cal -m` starts on Monday. The `-A` and `-B`
options are present on both.

### zsh versus bash

`cal` is a program, so both shells print the same calendar. There is nothing in
the arguments that the shell expands. In zsh, a bare `cal 2026` is the same as
in bash.

## Common mistakes and safety

- `cal 2026` is a year, not a month. To see December 2026, write `cal 12 2026`.
- The highlight is terminal styling, not part of the text. Copying the output
  can include escape characters. Use `cal -h` when the output goes into a file.
- The week starts on Sunday on macOS even in locales that start on Monday. Do
  not use `cal` to settle a question about ISO week numbers.
- `cal` prints the Gregorian calendar. Dates before the calendar change and
  dates far in the future are not a good fit for planning.
- `cal` is read only and needs no special rights.

## Related commands

- [date](date.md) for the current date, timestamps and arithmetic.
- [uptime](uptime.md) for the time since boot.
- [history](history.md) when you want to replay a command from earlier.
- [ncal](https://ss64.com/mac/cal.html) for the vertical layout (external
  link).
- [manual checks](../manual-checks.md) for checks that need a real Mac.
