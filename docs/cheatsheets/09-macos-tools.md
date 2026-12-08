# macOS tools cheatsheet

The commands that exist only on macOS, grouped by what you are trying to do.
Each command links to the page with the full explanation.

## Preferences and property lists

| Task | Command |
| --- | --- |
| Read a domain | [`defaults`](../09-macos-tools/defaults.md) `read com.apple.dock` |
| Read one key | `defaults read com.apple.dock tilesize` |
| Read the type first | `defaults read-type com.apple.dock tilesize` |
| Write a boolean | `defaults write domain key -bool true` |
| Write a number | `defaults write domain key -int 48` |
| Remove one key | `defaults delete domain key` |
| Find where a setting lives | `defaults find tilesize` |
| Print a plist | [`plutil`](../09-macos-tools/plutil.md) `-p file.plist` |
| Check a plist | `plutil -lint file.plist` |
| Convert a copy | `plutil -convert json -o out.json file.plist` |

## Pasteboard and speech

| Task | Command |
| --- | --- |
| Copy a file to the pasteboard | [`pbcopy`](../09-macos-tools/pbcopy.md) `< notes.txt` |
| Copy command output | `ls -1 \| pbcopy` |
| Read the pasteboard | [`pbpaste`](../09-macos-tools/pbpaste.md) |
| Save it | `pbpaste > pasted.txt` |
| Speak text | [`say`](../09-macos-tools/say.md) `"Build finished."` |
| List voices | `say -v '?'` |
| Choose a voice | `say -v Samantha "Tests passed."` |
| Write audio to a file | `say -o out.aiff "Hello."` |

## Images, screenshots and Quick Look

| Task | Command |
| --- | --- |
| Image properties | [`sips`](../09-macos-tools/sips.md) `-g all photo.jpg` |
| Convert on a copy | `sips -s format jpeg in.png --out out.jpg` |
| Resize, keep the shape | `sips -Z 1024 photo.jpg --out small.jpg` |
| Exact size | `sips -z 600 800 photo.jpg --out card.jpg` |
| Rotate | `sips -r 90 photo.jpg --out turned.jpg` |
| Whole screen | [`screencapture`](../09-macos-tools/screencapture.md) `shot.png` |
| Choose an area | `screencapture -i area.png` |
| Window without shadow | `screencapture -i -w -o window.png` |
| To the clipboard | `screencapture -c` |
| Delayed JPEG, no sound | `screencapture -x -t jpg -T 5 shot.jpg` |
| Preview a file | [`qlmanage`](../09-macos-tools/qlmanage.md) `-p notes.txt` |
| Write a thumbnail | `qlmanage -t -s 512 -o thumbs notes.txt` |

## Power and updates

| Task | Command |
| --- | --- |
| Keep awake for ten minutes | [`caffeinate`](../09-macos-tools/caffeinate.md) `-d -t 600` |
| Keep awake while a job runs | `caffeinate -i make` |
| What holds a sleep assertion | `pmset -g assertions` |
| Read the power settings | [`pmset`](../09-macos-tools/pmset.md) `-g` |
| Read battery and charger apart | `pmset -g custom` |
| Change one setting | `sudo pmset -b displaysleep 5` |
| Scheduled sleep and wake | `pmset -g sched` |
| List updates | [`softwareupdate`](../09-macos-tools/softwareupdate.md) `--list` |
| Install all updates | `sudo softwareupdate --install --all` |
| Install the recommended ones | `sudo softwareupdate --install --recommended` |

## Gatekeeper, keychain and App Store

| Task | Command |
| --- | --- |
| Is Gatekeeper on | [`spctl`](../09-macos-tools/spctl.md) `--status` |
| Assess an app | `spctl --assess --verbose /Applications/Some.app` |
| More detail | `spctl --assess -vv /Applications/Some.app` |
| Assess a package | `spctl --assess --type install ~/Downloads/Some.pkg` |
| Keychain search list | [`security`](../09-macos-tools/security.md) `list-keychains` |
| Item attributes, no secret | `security find-generic-password -s service-name` |
| Certificates | `security find-certificate -c "Apple Development"` |
| Signing identities | `security find-identity -v -p codesigning` |
| App Store apps installed | [`mas`](../09-macos-tools/mas.md) `list` |
| Find an app | `mas search xcode` |
| Updates | `mas outdated`, then `mas upgrade` |

## Scripts and documents

| Task | Command |
| --- | --- |
| Run a statement | [`osascript`](../09-macos-tools/osascript.md) `-e 'return 1 + 1'` |
| Ask an app for a value | `osascript -e 'tell application "Finder" to get name of startup disk'` |
| JavaScript for Automation | `osascript -l JavaScript -e '1 + 1'` |
| Document information | [`textutil`](../09-macos-tools/textutil.md) `-info file` |
| Convert to plain text | `textutil -convert txt -output out.txt file.rtf` |
| Convert to HTML | `textutil -convert html -output out.html file.txt` |

## Remember

- Read a preference before you write it: `defaults read domain key`, then
  `defaults read-type domain key`. A wrong value or a wrong type can break an
  app.
- Quit the application before you write a setting, and open it again after. A
  running app can write its own copy back over yours.
- `defaults delete domain` removes every key in that domain, not one. Use the
  form with a key unless you mean it.
- `plutil -convert` with no `-o` rewrites the file in place. Keep a copy.
- `pmset -g` first, always. A wrong value can stop the Mac sleeping properly, and
  the setters need `sudo`.
- `-b` is battery, `-c` is charger, `-a` is both. `sleep 10` is ten minutes.
- `pmset` writes lasting settings. `caffeinate` asks for an exception for a
  while. Use `caffeinate -t` for a long job.
- `sips` writes back to the file it read unless you give `--out`. `-Z` keeps the
  shape, `-z` is height then width.
- `screencapture` needs Screen Recording permission. Without it the result can
  be a black image.
- `security` must never be used to print a password. No `-w`, no `-g`, and do
  not paste keychain output into an issue.
- `spctl` rejection is not proof of malware, and turning Gatekeeper off lowers
  protection for every app. Use a signed build from the vendor.
- `mas` only sees App Store applications. It needs a signed in account, and you
  sign in from the App Store app, not from `mas`.
- Anything that needs `sudo`, a desktop session, audio output or a signed in
  account is unverified on the page and listed in
  [manual checks](../manual-checks.md).

Full details, including the BSD and GNU differences, are on the
[macOS tools category index](../09-macos-tools/README.md).
