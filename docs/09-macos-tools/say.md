# say

Read text aloud with the speech synthesiser that is built into macOS.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs a desktop session, `sudo`, audio output, a signed in account or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
say "text"
say -v voice "text"
say -f file
say -o output.aiff "text"
```

`say` sends the text to a voice and plays it through the current audio output.
With `-o` it writes the audio to a file instead of playing it, which needs no
speaker.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-v voice` | Use this voice, for example `-v Samantha`. |
| `-v '?'` | List the installed voices and exit. |
| `-r rate` | Speak at this rate, in words per minute. The default is about 175. |
| `-f file` | Read the text from this file instead of the command line. |
| `-o file` | Write the audio to a file instead of playing it. |
| `-o file --data-format=LEF32@22050` | Write uncompressed audio in a chosen sample format. |

The list from `-v '?'` shows one line per voice with its language and the
example sentence. A voice that is not installed cannot be used, and macOS offers
extra voices as downloads in System Settings, under Accessibility and then Spoken
Content.

## Examples

### 1. Say a sentence

```sh
say "The build finished."
```

This plays the sentence through the default output device and returns when the
speech ends. Unverified: it needs a real audio output, and a build machine or a
remote shell has none.

### 2. List the voices

```sh
say -v '?' | head -n 20
```

The output is a table of voices, one per line, with the language code. The full
list is long. Pipe it into [grep](../04-search/grep.md) to find a language, for
example `say -v '?' | grep en_US`.

### 3. Choose a voice and a rate

```sh
say -v Samantha "The tests passed."
say -r 140 -v Samantha "The tests passed."
```

`-r 140` is slower than the default, which helps when the text has numbers or
names. A rate that is too high is hard to follow, and a rate that is too low is
annoying to wait for.

### 4. Read a file

```sh
cd "$(mktemp -d)"
printf 'Line one.\nLine two.\n' > notes.txt
say -f notes.txt
```

This runs in a temporary directory that you can delete. `-f` reads the whole
file, so a long log can take minutes. Unverified: needs a real audio output.

### 5. Write audio to a file

```sh
say -o greeting.aiff "Hello, this is a test."
file greeting.aiff
```

This writes an AIFF file in the current directory and prints the type with
[file](../01-navigation/file.md). Unverified: playback still needs an audio
device, but the file writing itself works without one. Use `afplay
greeting.aiff` to hear it later.

### 6. Speak the result of another command

```sh
say "Disk use is $(df -h / | tail -n 1 | awk '{print $5}')"
```

The shell runs the command in `$()` first and puts its output into the sentence.
The [df](../07-disk/df.md) page explains the columns. Keep the sentence short,
because a number read aloud without context is hard to follow.

## Variations

### macOS (BSD) versus GNU/Linux

`say` is macOS only. The command name also exists on Linux systems from other
vendors, so check that you have the Apple one:

| Task | macOS | Linux |
| --- | --- | --- |
| Speak text | `say "text"` | `spd-say "text"` with speech-dispatcher, or `espeak-ng "text"` |
| List voices | `say -v '?'` | `spd-say -L`, or `espeak-ng --voices` |
| Write audio to a file | `say -o out.aiff "text"` | `espeak-ng -w out.wav "text"` |
| Chosen sample rate | `say -o out.aiff --data-format=LEF32@22050` | depends on the tool |

The Linux tools are separate packages and may not be installed. Their flags do
not match `say`.

### zsh versus bash

`say` is a program, so both shells run it the same way. Points that matter:

- Quote the text in both shells. An unquoted `say hello world` speaks only
  `hello`, and `world` is treated as another argument, which `say` ignores or
  reports as an error.
- `!` in double quotes can trigger history expansion in an interactive zsh or
  bash. Use single quotes for a sentence with an exclamation mark, or add the
  mark after the quote.
- The `$()` form in example 6 works in both shells. In zsh, an unquoted `$()`
  is not split into words, so the whole result stays in one argument.

## Common mistakes and safety

- **Assuming it is silent.** `say` uses the current output device. A meeting, a
  shared office or a paired headset changes who hears it. Check the volume and
  the output device before you run a long text.
- **Leaving it running.** A long file keeps speaking after you close the
  terminal window, because the process is not tied to the window. Stop it with
  `killall say`, and check with [pgrep](../05-system/pgrep.md) first.
- **Speaking secrets.** The text is played out loud and remains in the shell
  history. Never pass a password, a token or a keychain value to `say`.
- **A missing voice.** `-v` with a voice that is not installed fails with a
  message that names the voice. Run `say -v '?'` and use a name from that list.
- **Assuming the audio file is small.** AIFF is uncompressed. A minute of speech
  is several megabytes. Convert it with `afconvert` if you need a smaller file.
- **Running it in a script with no session.** On a Mac with no logged in user, or
  in a job that has no audio session, `say` can fail. Unverified: this depends on
  the session type.
- **Using `-o` and expecting playback.** `-o` writes a file and plays nothing.
  Run `afplay` on the file to hear it.
- **Long text on the command line.** The shell has a limit on the length of a
  command. For a long document use `-f file` rather than one very long argument.

## Related commands

- [pbcopy](pbcopy.md) to copy text instead of speaking it.
- `afplay`, the player that comes with macOS: `afplay greeting.aiff` plays a
  file that `say -o` wrote. There is no page for it in this handbook yet.
- [osascript](osascript.md) for speech from an AppleScript, including a voice
  chosen per sentence.
- [caffeinate](caffeinate.md) to keep the Mac awake during a long job.
- [manual checks](../manual-checks.md) for the audio checks that need a real Mac.
