# csrutil

Read System Integrity Protection, and change it only from Recovery mode.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs `sudo`, a signed in keychain, a restart in Recovery mode, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

System Integrity Protection, usually shortened to SIP, is the check that limits
what even the root user may do. It is on by default on every Mac since OS X
10.11. This page explains what it protects, how to read its state, and what
turning it off takes away. Turning SIP off is not a normal step, and this page
does not suggest it as one.

## Syntax

```sh
csrutil status
csrutil authenticated-root status
csrutil disable
csrutil enable
csrutil enable --without kext
csrutil clear
```

The first word after `csrutil` is the action. `status` and
`authenticated-root status` only read the current state and work in a normal
Terminal window. The actions that change the state, `disable`, `enable` and
`clear`, are accepted only in Recovery mode, before macOS has started from the
disk. Unverified: the exact refusal message when you run them in a normal
window on macOS 14.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `status` | Print whether SIP is enabled, and any partial exceptions. |
| `authenticated-root status` | Print whether the Signed System Volume is authenticated. macOS 11 and later. |
| `disable` | Turn SIP off completely. Recovery mode only. |
| `enable` | Turn SIP on with the default policy. Recovery mode only. |
| `enable --without kext` | Turn SIP on but allow unsigned kernel extensions. |
| `enable --without debug` | Turn SIP on but allow a debugger to attach to protected processes. |
| `enable --without dtrace` | Turn SIP on but allow restricted `dtrace` use. |
| `enable --without nvram` | Turn SIP on but allow writes to protected NVRAM variables. |
| `enable --without fs` | Turn SIP on but allow changes to protected file system paths. |
| `enable --without all` | Turn SIP on with every partial exception above. |
| `clear` | Remove a custom configuration and return to the default policy. |

The partial forms exist so a developer can keep most of SIP while unblocking one
job, for example unsigned kernel extensions on a test machine. Each one weakens
the protection for that part of the system, and the weakening lasts until
someone changes it back. Unverified: the exact set of partial options on macOS
14, and whether your release prints them in `csrutil status`.

## Examples

### 1. Read the state

```sh
csrutil status
```

This is safe and needs no special rights. The answer is one line, for example
`System Integrity Protection status: enabled.` When SIP is partly relaxed, the
line is followed by the exceptions that are active. Unverified: the exact output
on macOS 14, including the wording for a partial mode.

### 2. Read the signed system volume state

```sh
csrutil authenticated-root status
```

macOS 11 and later start from a signed, sealed system volume. This line reports
whether that seal is intact. It is a read only check. Unverified: the output on
macOS 14, and whether the subcommand is present on every release from 11 on.

### 3. Turn SIP off, from Recovery mode

This changes the Mac, so do it only when a specific task needs it. Save your
work, then:

1. Restart the Mac.
2. On Apple silicon, hold the power button until the startup options appear,
   then choose Options. On an Intel Mac, hold Command and R until the Apple
   logo appears.
3. Open Utilities, then Terminal.
4. Run the command below, then restart.

```sh
csrutil disable
```

The tool asks for confirmation before it writes the new policy, because the
change is serious. Unverified: the prompt, the output, and the exact steps on
macOS 14, since this needs Recovery mode and a real Mac. The check is listed in
[manual checks](../manual-checks.md).

### 4. Turn it back on and confirm

Boot to Recovery mode again, open Terminal, and run:

```sh
csrutil enable
```

Then restart and run `csrutil status` in a normal window. It must say `enabled`
again. Do this as soon as the task that needed SIP off is finished. A Mac that
is left with SIP off is a Mac with a permanent hole in its defences.
Unverified: the output, for the same reason as above.

### 5. Check for a partial mode

```sh
csrutil status
```

If the answer names an exception such as `Kext Signing: disabled`, then someone
used one of the `--without` forms. Read the line carefully: the Mac is not fully
protected, and `enabled` at the start of the sentence does not mean what it
looks like. Unverified: the exact labels on macOS 14.

## Variations

### macOS (BSD) versus GNU/Linux

SIP is specific to macOS. Linux has no command that does the same job, and the
closest ideas are separate:

| Task | macOS | Linux |
| --- | --- | --- |
| Limit what root may change | SIP, read with `csrutil status` | SELinux or AppArmor policy, plus read only mounts |
| Verify the system volume | the Signed System Volume, `csrutil authenticated-root status` | dm-verity, or a package manager signature check |
| Refuse unsigned kernel code | SIP, and kernel extension signing | module signing enforced by the kernel |

SELinux and AppArmor restrict what a program may do while it runs. SIP restricts
what an administrator may change on disk. They are not replacements for each
other, and a Linux guide that talks about "disabling the security module" is not
describing SIP.

### zsh versus bash

`csrutil` is a program, so the shell does not change the command. Four points
still matter:

- In a normal Terminal window, `disable` and `enable` do not work, and no shell
  setting changes that. Recovery mode is the requirement, not `sudo`.
- A root shell from `sudo -s` does not help either. SIP limits root too, which
  is the whole point.
- Run the commands as they are written. Typing `csrutil --status` with two
  dashes is a different request and fails.
- The history file records the command you typed, in both shells. That is
  harmless here, but do not copy a long line that starts with `csrutil disable`
  from a blog post without reading all of it.

## Common mistakes and safety

- **Leaving SIP off after a repair.** The task ends, the Mac keeps working, and
  nobody turns SIP back on. Any process that gets root can then change system
  files, install a kernel extension, and hide where the usual checks do not
  look.
- **Following a post that disables SIP for a theme, a font tool or a patch.**
  Those tools ask for it because SIP stops them from editing Apple's files.
  Look for a version that does not need the change, or accept that the tool is
  not worth the hole.
- **Believing `csrutil disable` works in Terminal.** It needs Recovery mode. If
  it seems to succeed in a normal session, read the output again.
- **Confusing SIP with FileVault or Gatekeeper.** FileVault encrypts the disk.
  Gatekeeper checks downloaded apps before they run. SIP protects system files
  from changes, including by root. They solve different problems, and turning
  one off does not turn the others off.
- **Using a partial mode and forgetting it.** `--without fs` or `--without kext`
  stays in place across restarts. Write down why it is there, or you will find
  it months later and not remember.
- **Thinking SIP off is needed to delete a system file.** It is one way, and a
  bad one. Use the supported uninstaller or installer. A file removed under SIP
  off can leave the system volume in a state that only a reinstall repairs.
- **Assuming a Mac with SIP off has no security.** The rest still works. The
  point is that the layer which protects the system from root is gone, so a
  single mistake has a much larger effect.
- **Turning it off on a Mac you did not set up.** If a used Mac arrives with SIP
  off, set it right before you trust anything on it.

## Related commands

- [tccutil](tccutil.md) for the privacy permission database, which is a separate
  protection with its own reset command.
- [Gatekeeper and quarantine](gatekeeper-and-quarantine.md) for the check on
  downloaded apps, which SIP does not replace.
- [sudo](sudo.md) for running one command as root, which SIP still limits.
- [spctl](../09-macos-tools/spctl.md) to ask Gatekeeper about an app.
- [sw_vers](../05-system/sw_vers.md) to record the macOS version when a result
  differs from this page.
- [manual checks](../manual-checks.md) for the Recovery mode checks that need a
  person and a restart.
- [Security category index](README.md) and the
  [alphabetical index](../index.md).
