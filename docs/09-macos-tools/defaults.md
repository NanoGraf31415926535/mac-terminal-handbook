# defaults

Read and write the preference settings that macOS applications store in property
lists.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
defaults read domain
defaults read domain key
defaults read-type domain key
defaults write domain key -type value
defaults delete domain
defaults delete domain key
defaults domains
defaults find word
```

`domain` is usually the bundle identifier of an application, such as
`com.apple.dock`, or one of the special names `NSGlobalDomain` for settings that
apply to every application. `-g` is a short form of `NSGlobalDomain`.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `read domain` | Print every key and value in the domain. |
| `read domain key` | Print one value. |
| `read-type domain key` | Print the type of one value, such as string, boolean or integer. |
| `write domain key -type value` | Set one value. The type is one of `-string`, `-bool`, `-int`, `-float`, `-array-add` or `-dict-add`. |
| `delete domain` | Remove the whole domain. |
| `delete domain key` | Remove one key. |
| `domains` | List the domains that have a preferences file for this user. |
| `find word` | Search keys and values in every domain for a word. |
| `-g` | The same as `NSGlobalDomain`. |
| `export domain file` | Write the domain to a property list file. |

The `write` command replaces one key. For a value that is a list, `-array-add`
appends an item instead of replacing the list. For a dictionary, `-dict-add`
sets one member of it.

To find the bundle identifier of an application, read its `Info.plist`:

```sh
defaults read /Applications/Safari.app/Contents/Info CFBundleIdentifier
```

That command only reads. The answer is `com.apple.Safari` on a standard install.

## Examples

### 1. Read the settings of an application

```sh
defaults read com.apple.dock
```

This prints a dictionary of every key the Dock has stored, with the value and
its type. Reading is safe. The list is long, so pipe it into
[less](../03-text/less.md) if you want to page through it.

### 2. Read one value and its type

```sh
defaults read com.apple.dock tilesize
defaults read-type com.apple.dock tilesize
```

The first line prints the number. The second prints the type, for example
`Type is integer`. Read the type before you write, because a value written with
the wrong type can be ignored by the application or can change how it behaves.

### 3. Write a value in a domain of your own

```sh
defaults write com.example.mth-demo Greeting -string "hello"
defaults read com.example.mth-demo Greeting
```

This uses a domain name that belongs to no application, so nothing outside your
own preferences folder changes. It creates
`~/Library/Preferences/com.example.mth-demo.plist`. Preferences are not files in
a temporary directory, and this made up domain is the safe place to practise.

Undo it with:

```sh
defaults delete com.example.mth-demo
```

### 4. Write each type

```sh
defaults write com.example.mth-demo Enabled -bool true
defaults write com.example.mth-demo Count -int 3
defaults write com.example.mth-demo Ratio -float 0.5
defaults write com.example.mth-demo Recent -array-add "first"
defaults write com.example.mth-demo Recent -array-add "second"
defaults write com.example.mth-demo Settings -dict-add Theme dark
defaults read com.example.mth-demo
```

`-bool` accepts `true`, `false`, `yes` and `no`. The two `-array-add` lines leave
a list with two items. `-dict-add` sets one key inside a dictionary without
removing the other members. Read the domain afterwards and compare it with what
you expected.

### 5. Change a setting and put the old value back

```sh
defaults write com.example.mth-demo Size -int 64
old=$(defaults read com.example.mth-demo Size)
printf 'old value: %s\n' "$old"
defaults write com.example.mth-demo Size -int 48
defaults write com.example.mth-demo Size -int "$old"
defaults read com.example.mth-demo Size
```

The second command saves the current value in a shell variable, so the last
write can put it back exactly. The same three steps are the safe way to change
a real preference: read, note the old value, write, then read again. Quit the
application before you write and open it again after, because a running
application can keep its own copy of a setting and write it back over your
change. Unverified: changing a real user domain needs a desktop session, so it
is listed in [manual checks](../manual-checks.md) instead of being shown here.

### 6. Find where a setting lives

```sh
defaults find tilesize
```

`defaults find` searches every domain for the word and prints the domain, the
key and the value. It is the quickest way to learn which domain holds a setting
whose name you know but whose owner you do not. It can be slow, because it reads
every preferences file.

## Variations

### macOS (BSD) versus GNU/Linux

`defaults` is macOS only. Linux has no shared preference database:

| Task | macOS | Linux |
| --- | --- | --- |
| Read an application setting | `defaults read com.apple.dock tilesize` | depends on the desktop, for example `gsettings get org.gnome.desktop.interface` |
| Write one | `defaults write domain key -int 48` | `gsettings set`, or edit the application's own config file |
| Find a setting | `defaults find word` | `grep -r` in `~/.config` |
| List what exists | `defaults domains` | no single list |

A guide that says `gsettings` or edits `~/.config` will not work on a Mac, and
`defaults` will not work on Linux.

### zsh versus bash

`defaults` is an ordinary program, so both shells run it the same way. Two
points matter:

- The shell removes the quotes before `defaults` sees the value. Use quotes for
  a value with spaces in both shells: `defaults write domain Name -string "two words"`.
- `$old` in example 5 is expanded by the shell. Quote it, because a value can
  contain a space.

## Common mistakes and safety

- **Writing without reading first.** This is how a setting is lost. Run
  `defaults read domain key`, note the value, then write. If the result is
  wrong, write the old value back.
- **The wrong type.** `-string 48` and `-int 48` are different values. An
  application that expects an integer may ignore a string, and one that expects
  a string may show the wrong text. `defaults read-type` tells you what the key
  is now.
- **A wrong value can break an app.** Some keys control window layout, file
  paths or login behaviour. A wrong value can make an application start with a
  broken window, refuse to open, or behave oddly until the key is fixed. A wrong
  value in a system domain can also stop the Mac sleeping properly or stop a
  feature you rely on.
- **Writing to a running application.** Quit the app first, write, then open it.
  Otherwise the app can save its own copy of the setting over yours.
- **`defaults delete domain` without the key.** This removes every setting for
  that application, not one. Use `defaults delete domain key` unless you mean
  the whole domain.
- **`sudo defaults`.** With `sudo`, `defaults` writes the root user's
  preferences, not yours. It is almost never what you want, and it can leave a
  root owned file in `/var/root`.
- **Assuming the bundle identifier.** A domain that does not exist gives an
  error, or a new empty domain on write. Check the identifier in `Info.plist`
  before you write, and check `defaults domains` to see the names that exist.
- **Settings are cached.** The preferences daemon keeps values in memory and
  writes them to disk later. A read immediately after a write normally shows the
  new value, but another program that already read the old one can write it back.
  Logging out and in is the reliable reset.
- **Copying a setting from a blog post.** The key may have been renamed or
  removed in your macOS version. Run `defaults read` for the key first. An error
  means the key is not there, and writing it may create a setting that nothing
  reads.

## Related commands

- [plutil](plutil.md) to read and convert the property list files that
  `defaults` writes.
- [pbcopy](pbcopy.md) and [pbpaste](pbpaste.md) to move a value to another app.
- [osascript](osascript.md) for settings that are easier to change through an
  application's scripting interface.
- [env](../05-system/env.md) for shell variables, which are not preferences.
- [xattr](../02-files/xattr.md) for the metadata that is stored on a file rather
  than in a preferences domain.
- [manual checks](../manual-checks.md) for the checks that need a real Mac.
