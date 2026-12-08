# 09. macOS tools

The commands that come with macOS and have no direct counterpart on Linux:
preferences and property lists, the pasteboard, speech, image conversion, Quick
Look, screenshots, power and sleep, software updates, Gatekeeper, AppleScript
from the shell, the App Store, text conversion, and the keychain.

Many of these act on the whole Mac rather than on a file in front of you, so
read the mistakes section of a page before the examples. Every page says which
parts could not be checked on a Mac.

| Page | What it covers |
| --- | --- |
| [defaults](defaults.md) | Read and write the preference settings that applications store. |
| [plutil](plutil.md) | Check, print and convert property list files. |
| [pbcopy](pbcopy.md) | Copy standard input to the pasteboard. |
| [pbpaste](pbpaste.md) | Print the pasteboard so a command can use it. |
| [say](say.md) | Speak text, or write the speech to an audio file. |
| [sips](sips.md) | Read and change the size, format and rotation of images. |
| [qlmanage](qlmanage.md) | A Quick Look preview or thumbnail from the shell. |
| [screencapture](screencapture.md) | Capture the screen, a window or a selection. |
| [caffeinate](caffeinate.md) | Stop the Mac, or one process, from sleeping for a while. |
| [softwareupdate](softwareupdate.md) | List and install macOS updates. |
| [pmset](pmset.md) | Read and change the power and sleep settings. |
| [spctl](spctl.md) | Ask Gatekeeper about an app, a package or a document. |
| [osascript](osascript.md) | Run AppleScript or JavaScript for Automation from the shell. |
| [mas](mas.md) | Install and update App Store applications from the shell. |
| [textutil](textutil.md) | Convert documents between text, rich text, HTML and Word formats. |
| [security](security.md) | Keychain and certificate lookups, without printing secrets. |

## Where to start

The pages with the least risk are the best first ones, because a wrong command
on them changes nothing outside a temporary directory:

1. [defaults](defaults.md) and [plutil](plutil.md). They are the two tools for
   preferences, and `defaults read` and `plutil -p` are the safe half. Read first,
   write second, and keep the old value.
2. [pbcopy](pbcopy.md) and [pbpaste](pbpaste.md) for moving text between Terminal
   and another application. They need a desktop session.
3. [sips](sips.md) and [textutil](textutil.md) for files you already have. Work
   on copies with `--out` or `-output`.
4. [say](say.md), [caffeinate](caffeinate.md) and [screencapture](screencapture.md)
   when you want to see or hear the result. Each needs a real Mac with a session.
5. The system wide ones last: [softwareupdate](softwareupdate.md),
   [pmset](pmset.md), [spctl](spctl.md) and [mas](mas.md) change the machine or
   install software.

## What needs care

- `defaults` and `plutil` write settings that applications read at launch. A
  wrong value can break an app, and a wrong type can be ignored until it is not.
  Both pages show how to read the current value and how to put it back.
- `pmset` writes power settings for the whole machine and needs `sudo`. A wrong
  value can stop the Mac sleeping properly, or keep a laptop awake until the
  battery is empty. Read `pmset -g` before you write, and keep one change at a
  time.
- `softwareupdate --install` needs an administrator account, can take a long time
  and can restart the Mac. Do not interrupt it.
- `mas` installs and updates real applications, and it needs a signed in App
  Store account.
- [security](security.md) is for lookups only. The page says clearly that the
  tool must never be used to print a password, and it does not show the options
  that would.
- `screencapture`, `qlmanage` and `osascript` need a desktop session or a
  permission that a build machine does not have. Their results on such a machine
  are meaningless, and the pages say so.

Anything that needs `sudo`, Full Disk Access, a signed in App Store account, a
real audio output or a real Mac is marked unverified on the page and listed in
[manual checks](../manual-checks.md).

## Going further

- [macOS tools cheatsheet](../cheatsheets/09-macos-tools.md) for the one screen
  version.
- [Manual checks](../manual-checks.md) for the checks that need a person.
- Previous category: [Packages](../08-packages/README.md).
- Next category: [Shell](../10-shell/README.md).
- Back to the [handbook index](../../README.md).
