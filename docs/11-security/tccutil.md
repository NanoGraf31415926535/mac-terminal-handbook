# tccutil

Reset the privacy permissions that macOS records for applications.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs `sudo`, a signed in keychain, a restart in Recovery mode, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

The database behind the switches in System Settings, Privacy and Security is
usually called TCC. Every time an app asks for the camera, the microphone, your
contacts or the contents of a folder, macOS writes the answer there. `tccutil`
has one job: it deletes answers, so the questions come back. It cannot grant a
permission, it cannot list what has one, and it has no undo. Read the whole page
before you run a reset, because the command clears your denials as well as your
grants.

## Syntax

```sh
tccutil reset service
tccutil reset service bundle-id
```

The word `reset` is required. After it comes a service name, such as `Camera`,
and then optionally the bundle identifier of one app. Without a bundle
identifier, the reset applies to every app that has a decision for that service.
Apple's `man tccutil` on your Mac is the authority for the service names your
release accepts.

## Common flags and options

| Flag or argument | What it does |
| --- | --- |
| `reset` | The only subcommand. It clears stored decisions for a service. |
| `All` | A service name meaning every protected resource. |
| `Accessibility` | Accessibility features, such as controlling the Mac from an app. |
| `AddressBook` | Contacts. |
| `Calendar` | Calendars. |
| `Camera` | The camera. |
| `Microphone` | The microphone. |
| `Photos` | The photo library. |
| `Reminders` | Reminders. |
| `ScreenCapture` | Screen Recording. |
| `AppleEvents` | Automation, the permission to send Apple events to another app. |
| `SystemPolicyAllFiles` | Full Disk Access. |
| `bundle-id` | Optional. Limits the reset to one app, for example `com.example.app`. |
| `sudo tccutil ...` | Apply the reset for all accounts on the Mac, not only yours. |

The capital letters and the spelling matter. `camera` is not `Camera`, and an
unknown service name is an error rather than a reset. Unverified: which names
are accepted on macOS 14, and whether every name above exists there.

## Examples

Every example on this page needs a real Mac and a person at the screen to answer
the prompts that follow. They are unverified here and listed in
[manual checks](../manual-checks.md). Nothing below prints a secret, and none of
them changes a file, but a reset does change what the Mac will ask.

### 1. See the usage

```sh
tccutil
```

With no arguments the tool prints a short usage line, which is the quickest way
to confirm it is installed and to see the shape of the command. Unverified: the
exact text on macOS 14.

### 2. Reset one service for every app

```sh
tccutil reset Camera
```

The next time any app asks for the camera, macOS shows the permission dialog
again. Apps that never asked are not affected. This is the usual first step when
one app's camera permission is stuck: reset, quit the app, open it again, and
answer the prompt.

### 3. Reset one service for one app

```sh
tccutil reset Camera com.example.app
```

Only that app's decision is deleted. The bundle identifier is the reverse domain
name the app declares, and you can read it in the app's Info.plist with
`plutil -p`. A wrong identifier produces an error or a reset that does nothing
visible, so check the name before you type it. Unverified: the message for a
wrong identifier on macOS 14.

### 4. Reset every permission for one app

```sh
tccutil reset All com.example.app
```

This is the cleanest way to start an app over: every decision it holds is gone,
and it asks again as it needs each resource. Apple's manual page shows this
form. Use it when you cannot tell which permission is the problem.

### 5. Reset everything on the account

```sh
tccutil reset All
```

This clears every privacy decision for every app in your account. Read that
sentence twice before you run it. Each app will ask again the next time it needs
something, including the apps you deliberately blocked, and including Terminal
and your browser. It is a troubleshooting step for a broken privacy database,
not routine cleaning. Unverified: the output, and whether macOS asks for
confirmation.

### 6. Reset for all accounts

```sh
sudo tccutil reset All
```

Apple documents `sudo` for a reset that applies to every user account on the
Mac. That is a larger change than most people mean, and it needs an administrator
password. Run it only when the Mac has one account, or when you are deliberately
fixing every account. Unverified: the behaviour on macOS 14.

## Variations

### macOS (BSD) versus GNU/Linux

There is no `tccutil` on Linux, and no single privacy database with one reset
command. The pieces are split between the desktop environments and the sandbox
systems:

| Task | macOS | Linux |
| --- | --- | --- |
| See which app may use the camera | System Settings, Privacy and Security, Camera | the desktop's own settings, or the portal configuration |
| Clear one app's permission | `tccutil reset service bundle-id` | remove the app's entry in the desktop settings, or its portal permission store |
| Ask again after a change | automatic, with a new prompt | depends on the desktop and the portal |

A Linux guide that resets "app permissions" is usually talking about Flatpak or
Snap overrides, which are not the same thing and do not exist on macOS.

### zsh versus bash

`tccutil` is a program, so both shells call it the same way. Three points:

- A service name has no spaces or glob characters, so quoting is not needed. A
  bundle identifier is safe unquoted as well, but quote it if you build it from a
  variable: `tccutil reset Camera "$bundle"`.
- In zsh, an unmatched glob stops the command with `no matches found`. That
  matters only if you pass something like `com.example.*`, which is not a valid
  identifier anyway.
- The command line goes into the history file in both shells. A bundle
  identifier is not a secret, but the history is still a record of what you
  changed. Do not paste it into an issue without reading it.

## Common mistakes and safety

- **Running `tccutil reset All` to fix one app.** It throws away every decision
  for every app on the account, so an app you had blocked asks again, and a
  hurried person may allow it. Reset the one service, or the one app.
- **Using `sudo` by habit.** Without it the reset affects your account only.
  With it, Apple documents the reset for every account on the Mac, so a command
  copied from a post can clear permissions for people who are not at the
  keyboard.
- **Expecting it to grant a permission.** It only deletes decisions. Full Disk
  Access and Screen Recording are granted in System Settings, Privacy and
  Security, and a reset can make those worse, not better.
- **Expecting it to fix a crash or a broken app.** A reset makes the app ask
  again. If the app is out of date, damaged, or missing its usage description,
  the prompt will not appear and the reset changes nothing useful.
- **Not restarting the app.** A running app may keep the answer it got at
  launch. Quit it fully, with Command and Q, then open it again.
- **Resetting everything while something depends on a permission.** Screen
  sharing, backup tools and automation scripts can stop working until each is
  answered again. Do it when you can sit in front of the Mac.
- **Treating it as a cleanup task.** The record of what had access is useful
  when you want to know what an app could reach. A reset removes that record.
- **Assuming the service list is fixed.** Apple adds and renames services
  between releases. Read `man tccutil` on the Mac in front of you instead of
  copying a list from a blog post.

## Related commands

- [csrutil](csrutil.md) for System Integrity Protection, the other system wide
  protection that limits what root may change.
- [sudo](sudo.md) before you add it to a `tccutil` line.
- [Gatekeeper and quarantine](gatekeeper-and-quarantine.md) for the check that
  runs when a downloaded app first opens.
- [spctl](../09-macos-tools/spctl.md) to ask Gatekeeper about an app.
- [security](../09-macos-tools/security.md) for the keychain, which is not the
  privacy database.
- [manual checks](../manual-checks.md) for the permission changes that need a
  person at the screen.
- [Security category index](README.md) and the
  [alphabetical index](../index.md).
