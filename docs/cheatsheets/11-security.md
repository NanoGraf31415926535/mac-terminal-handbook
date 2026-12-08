# Security cheatsheet

The security commands people reach for most, grouped by task. Each line links to
the page with the full explanation. This is the category where a copied command
does the most damage, so read the page before the first use, not after.

## sudo

| Task | Command |
| --- | --- |
| Run one command as root | [`sudo command`](../11-security/sudo.md) |
| See what you may run | `sudo -l` |
| Read a root only folder | `sudo ls /var/root` |
| Ask for the password again | `sudo -k` |
| Forget the approval now | `sudo -K` |
| Run as another user | `sudo -u user command` |
| A root login shell | `sudo -i`, and exit it when the job is done |
| Edit the sudo rules | `sudo visudo` |

## Code signatures

| Task | Command |
| --- | --- |
| Read a signature | [`codesign -dv --verbose=4 path`](../11-security/codesign.md) |
| Verify an app | `codesign --verify --deep --strict --verbose=2 path` |
| Read the entitlements | `codesign -d --entitlements :- path` |
| Ad hoc sign your own build | `codesign -s - ./hello` |
| Sign with an identity | `codesign -s "Developer ID Application: Name (TEAM)" path` |
| Ask Gatekeeper too | [`spctl --assess --verbose path`](../09-macos-tools/spctl.md) |

## System Integrity Protection and privacy

| Task | Command |
| --- | --- |
| Is SIP on | [`csrutil status`](../11-security/csrutil.md) |
| Is the signed system volume sealed | `csrutil authenticated-root status` |
| Turn SIP off, Recovery only | `csrutil disable`, then restart |
| Turn it back on | `csrutil enable`, then restart |
| Reset one permission | [`tccutil reset Camera`](../11-security/tccutil.md) |
| Reset one app's permissions | `tccutil reset All com.example.app` |
| Reset every permission | `tccutil reset All`, which is a large step |

## Gatekeeper and quarantine

| Task | Command |
| --- | --- |
| Is assessment on | [`spctl --status`](../09-macos-tools/spctl.md) |
| Read the quarantine flag | [`xattr -p com.apple.quarantine file`](../11-security/gatekeeper-and-quarantine.md) |
| Read every attribute | `xattr -l file` |
| Show it in a listing | `ls -l@ file` |
| Where the file came from | `mdls -name kMDItemWhereFroms file` |
| Remove the flag | `xattr -d com.apple.quarantine file`, only for software you trust |
| Allow one app once | System Settings, Privacy and Security, Open Anyway |

## Permission bits

| Task | Command |
| --- | --- |
| Read the fourth digit | [`ls -l file`](../11-security/setuid-and-sticky-bits.md) |
| Set setuid | `chmod u+s file` or `chmod 4755 file` |
| Remove setuid | `chmod u-s file` |
| Set setgid | `chmod g+s dir` |
| Sticky on a shared folder | `chmod 1777 shared` |
| Remove sticky | `chmod -t shared` |
| Find setuid files | `find . -perm -4000` |

## SSH keys

| Task | Command |
| --- | --- |
| Make a key with a passphrase | [`ssh-keygen -t ed25519 -C "you@example.com"`](../11-security/ssh-keys.md) |
| Fingerprint of the public half | `ssh-keygen -lf ~/.ssh/id_ed25519.pub` |
| Modes ssh requires | `chmod 700 ~/.ssh`, `chmod 600 ~/.ssh/id_ed25519`, `chmod 644 ~/.ssh/id_ed25519.pub` |
| Install the public key | `ssh-copy-id -i ~/.ssh/id_ed25519.pub user@host` |
| Skip the password prompt | `ssh user@host 'sw_vers -productVersion'` |
| Start the agent | `eval "$(ssh-agent -s)"` |
| Add the key, keep the passphrase | `ssh-add --apple-use-keychain ~/.ssh/id_ed25519` |
| List and remove | `ssh-add -l`, `ssh-add -d ~/.ssh/id_ed25519` |
| Remove an old host key | `ssh-keygen -R host` |

## Remember

- `sudo` runs as root with the checks removed. Read the whole line twice before
  you press Return, and do not paste one from a web page.
- Never put a password in an argument, in a pipe to `sudo`, or in a script. `sudo`
  asks for it, and it is not echoed.
- A root shell from `sudo -i` keeps the power after the command. Exit it.
- `sudo visudo` checks the sudo rules. Editing `/etc/sudoers` by hand can lock
  you out of `sudo`.
- A valid signature says who signed the app and that it is unchanged. It does not
  say the app is safe.
- SIP stays on. Turning it off lets root, and anything that becomes root, change
  system files and install kernel extensions. It is not an installation step, and
  it is not done from a normal Terminal window.
- `tccutil` only clears decisions. It cannot grant a permission, and a full reset
  makes every app ask again, including the ones you had blocked.
- The quarantine flag is the reason a first launch is checked. Removing it skips
  that check, and an app without the flag is not checked at all.
- The fourth permission digit is the dangerous one. A setuid root program is a
  permanent way in, and the kernel ignores setuid on scripts.
- Sticky on a shared folder stops other users deleting your files. It does not
  make the folder private.
- Only the `.pub` file of an SSH key is shared. The private key is never printed,
  never copied to a server, never committed, and never pasted into a chat. If it
  leaks, replace it.
- Anything that needs `sudo`, a restart in Recovery mode, a signed in keychain or
  a real server is unverified on the page and listed in
  [manual checks](../manual-checks.md).

Full details, including the macOS and GNU differences, are on the
[security category index](../11-security/README.md).
