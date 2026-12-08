# sw_vers

Print the macOS product name, version and build number.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
sw_vers
sw_vers -productName
sw_vers -productVersion
sw_vers -buildVersion
```

With no options, `sw_vers` prints three labelled lines. The flags print one
value each, with no label, which is the form to use in a script.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-productName` | Print the product name, such as `macOS`. |
| `-productVersion` | Print the version, such as `14.6.1`. |
| `-buildVersion` | Print the build, such as `23G93`. |

`sw_vers` has no option for the hardware model. Use
[system_profiler](system_profiler.md) or `uname -m` for that. The command needs
no `sudo`.

## Examples

### 1. The full report

```sh
sw_vers
```

```text
ProductName:		macOS
ProductVersion:		14.6.1
BuildVersion:		23G93
```

The tabs line the values up. This is the output to paste into a bug report,
because the build number identifies the exact release.

### 2. One value in a script

```sh
version=$(sw_vers -productVersion)
printf 'macOS %s\n' "$version"
```

The flag prints only the number, so no parsing is needed. Comparing versions as
strings is unreliable: `14.10` sorts before `14.9` as text. Convert the parts to
numbers, or compare only the major version with `cut -d. -f1`.

### 3. Check for a minimum version

```sh
major=$(sw_vers -productVersion | cut -d. -f1)
if [ "$major" -ge 14 ]; then
  echo "macOS 14 or later"
else
  echo "older than macOS 14"
fi
```

This is enough when a page or a script only needs the major release. For a
finer test, compare each of the three numbers in turn.

### 4. Record the build with other details

```sh
printf '%s %s\n' "$(sw_vers -productVersion)" "$(sw_vers -buildVersion)"
```

The pair is compact and unambiguous. Some tools report a version with a letter
suffix for a rapid security response; keep the whole string rather than
trimming it.

## Variations

### macOS versus GNU/Linux

Linux has no `sw_vers`. The nearest files are `/etc/os-release` and
`uname -r`, and the details differ between distributions. On macOS the
`ProductVersion` is the user facing release, while `uname -r` reports the Darwin
kernel version, which is a different number. For example, macOS 14 runs a
Darwin 23 kernel.

| Task | macOS | Linux |
| --- | --- | --- |
| Distribution name and version | `sw_vers` | `cat /etc/os-release` |
| Kernel release | `uname -r` | `uname -r` |
| Build identifier | `sw_vers -buildVersion` | depends on the distribution |

### zsh versus bash

`sw_vers` is a program and its output is the same in both shells. Command
substitution with `$(...)` works in both. The only shell difference is
quoting: the output contains no spaces in the flag forms, so no quoting is
needed there, but quote the result anyway when you store it.

## Common mistakes and safety

- `sw_vers` does not print the hardware model or the chip. A report that only
  says `14.6.1` can still be missing the detail someone needs. Add
  `uname -m` and the model from [system_profiler](system_profiler.md).
- Do not compare version strings with `<` or `sort` as if they were numbers.
  Split on the dots and compare each part.
- The build number changes with security updates even when the product version
  looks the same. Use both when you report a problem.
- `sw_vers` is read only. It changes nothing and needs no special rights.

## Related commands

- [uname](uname.md) for the kernel and the processor architecture.
- [system_profiler](system_profiler.md) for the hardware model and more.
- [uptime](uptime.md) for how long the machine has been running.
- [date](date.md) to record when a check was made.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
