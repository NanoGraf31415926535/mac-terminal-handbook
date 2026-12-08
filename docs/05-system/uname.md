# uname

Print the kernel name, release, host name and processor architecture.

**Checked on:** macOS 14 with zsh. Behaviour that could not be verified is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
uname [options]
```

With no option, `uname` prints the kernel name, which is `Darwin` on macOS. The
flags select one field each, and `-a` prints them all on one line.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-s` | Print the kernel name, the default. |
| `-r` | Print the kernel release, such as `23.6.0`. |
| `-m` | Print the machine hardware, such as `arm64` or `x86_64`. |
| `-n` | Print the host name. |
| `-v` | Print the kernel build version. |
| `-p` | Print the processor type. |
| `-a` | Print all of the fields, in the order `-s -n -r -v -m -p`. |

`-m` is the flag to use when a script needs the architecture. `-p` is less
useful, because its value depends on the release and does not always name the
chip the way people expect.

## Examples

### 1. The kernel name

```sh
uname
```

```text
Darwin
```

macOS is built on Darwin, and that is the kernel name it reports. The marketing
name of the release is what [sw_vers](sw_vers.md) prints.

### 2. The architecture

```sh
uname -m
```

```text
arm64
```

`arm64` means Apple silicon, and `x86_64` means an Intel Mac. This is the check
to use in a script that installs the right build of a tool, or that chooses
between `/opt/homebrew` and `/usr/local` for Homebrew.

### 3. The kernel release

```sh
uname -r
```

```text
23.6.0
```

The Darwin release is a different number from the macOS version. The major
Darwin number maps to a macOS release: 23 to macOS 14, 22 to macOS 13, 21 to
macOS 12. The mapping is stable enough to look up, but do not derive the
marketing version from it in a script when `sw_vers` can tell you directly.

### 4. Everything on one line

```sh
uname -a
```

```text
Darwin MacBook-Pro.local 23.6.0 Darwin Kernel Version 23.6.0: ... arm64
```

The order is kernel, host, release, version, machine and processor. The exact
version text changes with every kernel build, so do not match on it.

### 5. Use the host name in a script

```sh
host=$(uname -n)
printf 'running on %s\n' "$host"
```

`-n` is the same name that `hostname` prints. On macOS the local host name is
usually the Bonjour name with `.local` added, and it can differ from the
computer name in System Settings.

## Variations

### macOS (BSD) versus GNU/Linux

| Task | macOS (BSD) | GNU/Linux |
| --- | --- | --- |
| Kernel name | `uname -s` prints `Darwin` | `uname -s` prints `Linux` |
| Architecture | `uname -m` | `uname -m` |
| All fields | `uname -a` | `uname -a` |
| Kernel version | `uname -v` | `uname -v` |
| Operating system name | no such flag | `uname -o` |

The flags above exist on both. GNU adds `-o` for the operating system and
`--all`, and its `-p` and `-i` output depends on the build. Scripts that test
for macOS usually check `uname -s` for `Darwin`, because the Linux value is
`Linux`.

### zsh versus bash

`uname` is a program, so both shells print the same values. In zsh, `uname -m`
is safe in a command substitution, but an unquoted `$(uname -m)` in a context
that expects a glob is not a problem here because the result contains no
spaces. Quote it anyway when you store it.

## Common mistakes and safety

- `uname -r` is the kernel release, not the macOS version. Use `sw_vers` for
  the version people recognise.
- `uname -a` is a single line with fields separated by spaces, and the version
  field itself contains spaces. Do not parse it by column position. Ask for the
  one field you need instead.
- `uname -m` reports the architecture of the running kernel. A binary running
  under Rosetta still reports `x86_64` for itself, so check the process rather
  than the machine when that matters.
- The host name from `-n` can change when you join a different network. Do not
  use it as a permanent identifier.
- `uname` is read only and needs no special rights.

## Related commands

- [sw_vers](sw_vers.md) for the macOS version and build.
- [system_profiler](system_profiler.md) for the model and chip details.
- [whoami](whoami.md) and [id](id.md) for the current user.
- [uptime](uptime.md) for the load and how long the machine has run.
- [hostname](https://ss64.com/mac/hostname.html) for setting or printing the
  host name (external link).
