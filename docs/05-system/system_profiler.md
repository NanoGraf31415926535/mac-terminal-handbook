# system_profiler

Report the hardware and software configuration of the Mac.

**Checked on:** macOS 14 with zsh. The full report is slow, so the examples use one data type at a time. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
system_profiler [-listDataTypes]
system_profiler [-detailLevel level] [dataType ...]
system_profiler [-json | -xml] [dataType ...]
```

With no arguments, `system_profiler` collects everything, which can take a
while and prints thousands of lines. Name one or more data types to keep the
report small. `-listDataTypes` prints the names that this release accepts.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-listDataTypes` | List the data types available on this Mac. |
| `SPHardwareDataType` | Model name, model identifier, chip, memory and serial number. |
| `SPSoftwareDataType` | macOS version, kernel version, boot time and uptime. |
| `SPDisplaysDataType` | Displays, resolution and the graphics hardware. |
| `SPStorageDataType` | Volumes and their capacity. |
| `SPNetworkDataType` | Network services and their addresses. |
| `-detailLevel mini` | Short report with no personal information. |
| `-detailLevel basic` | Hardware and network information. |
| `-detailLevel full` | Everything available. This is the default. |
| `-json` | Print JSON instead of text. |
| `-xml` | Print XML, which System Information can open. |
| `-timeout seconds` | Limit the time spent collecting. `0` means no limit. |

The data type names are capitalised exactly as shown, and more of them exist
than this table lists. `-json` is documented in the macOS 14 manual; older
releases may not accept it (unverified).

## Examples

### 1. The hardware summary

```sh
system_profiler SPHardwareDataType
```

Prints the model name, the model identifier, the chip, the total memory, the
serial number and the hardware UUID. This is the block to paste into a bug
report when the question is about the machine rather than the software.

### 2. The software summary

```sh
system_profiler SPSoftwareDataType
```

Includes the macOS version, the kernel version, the boot volume, the boot mode
and the time since boot. It overlaps with [sw_vers](sw_vers.md) and
[uptime](uptime.md), and it gathers the three in one place.

### 3. A short report without personal details

```sh
system_profiler -detailLevel mini
```

`mini` leaves out the serial number and other identifying values, which makes
it the safer level to share in a public issue. It still describes the model and
the software, so it is usually enough for a compatibility question.

### 4. JSON for a script

```sh
system_profiler SPHardwareDataType -json | head -n 20
```

The JSON form is easier to parse than the text report. The object keys are
stable within a release but can change between releases, so check the shape on
the macOS version you target. On a release without `-json`, the command prints
a usage message (unverified).

### 5. Find the right data type

```sh
system_profiler -listDataTypes | grep -i display
```

The list is long. Searching it is faster than reading it. Use the exact name in
the next command, because a misspelled data type is reported as unknown and the
report is empty.

## Variations

### macOS versus GNU/Linux

There is no GNU counterpart with this name or this output. Linux tools such as
`lshw`, `lspci` and `lsblk` cover parts of the same ground, and their output
formats are different. On macOS, `system_profiler` is the supported way to get
the model identifier, the chip name and the display information together.

| Task | macOS | Linux |
| --- | --- | --- |
| Model and serial number | `system_profiler SPHardwareDataType` | `sudo dmidecode`, `lshw` |
| Displays and graphics | `system_profiler SPDisplaysDataType` | `lspci`, `xrandr`, `wlr-randr` |
| Volumes and capacity | `system_profiler SPStorageDataType` | `lsblk`, `df` |
| All hardware | `system_profiler` | `lshw` |

### zsh versus bash

`system_profiler` is a program and the shells run it the same way. The output
is large, so pipe it to `head`, `less` or a file. In zsh an unquoted glob in a
data type name is an error; the names contain no glob characters, so they need
no quotes, but quote them if you build the name in a variable.

## Common mistakes and safety

- Running `system_profiler` with no data type can take a minute or more and
  print tens of thousands of lines. Start with one data type.
- The full report includes the serial number, the hardware UUID and the list of
  installed applications. Read it before you paste it into a public issue.
  `-detailLevel mini` is the safer choice.
- `-detailLevel` takes a word, not a number. The accepted values are `mini`,
  `basic` and `full`.
- Data type names are case sensitive and end in `DataType`. A typo produces an
  error or an empty section rather than a suggestion.
- `system_profiler` reads the system, so it needs no `sudo` for the common
  types. Some sections can be incomplete without special permissions; the
  manual notes that progress and errors go to standard error, so redirect it
  when you want clean output.
- Do not run the full report in a loop or in a CI step. It is slow and its
  output changes with the machine.

## Related commands

- [sw_vers](sw_vers.md) for the macOS version and build in a small output.
- [uname](uname.md) for the kernel and architecture.
- [uptime](uptime.md) for the time since boot.
- [diskutil](https://ss64.com/mac/diskutil.html) for volumes and disks
  (external link).
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
