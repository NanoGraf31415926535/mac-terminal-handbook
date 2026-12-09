# Manual checks

Some behaviour cannot be checked by a script on a build machine. It needs a
person in front of a Mac: a desktop session, an administrator password, a signed
in account, real hardware, or a change to system state that should not happen
unattended on a shared runner. Those checks live here instead of being skipped
quietly in the test scripts.

Every item below is either skipped by `scripts/run-all-tests.sh` with a printed
reason, or absent from the tests on purpose. If you work through an item, note
the macOS version and the output, and open a pull request if the page needs
correcting.

## How to record a result

1. Note the macOS version with `sw_vers -productVersion` and the chip with
   `uname -m`.
2. Run the command exactly as the page shows it.
3. Copy the command and its output, including any error.
4. Say whether the page was right, wrong, or unclear, and in which direction.

## Checks for the finished categories

| Page | What a person should check | Why it cannot run in CI |
| --- | --- | --- |
| [open](01-navigation/open.md) | That a folder opens in Finder and a file opens in the expected app | Launches GUI applications, and a runner has no desktop session |
| [tree](01-navigation/tree.md) | That the installed version prints the tree shown on the page | Not part of macOS, so the tests skip it when it is missing |
| [realpath](01-navigation/realpath.md) | Whether `/usr/bin/realpath` exists and resolves a symlink on your release | The command is release dependent and its presence is unverified |
| [pushd, popd and dirs](01-navigation/pushd-popd-dirs.md) | That the stack prints in the order shown in an interactive zsh | The printed format is interactive shell behaviour and differs from bash |
| [basename](01-navigation/basename.md) | The exit status of `basename ""` on macOS, which the GNU page documents and the macOS page does not | The Apple build documents no status for the empty case, so the test only checks the printed line |
| [cd](01-navigation/cd.md) | Whether `cd ""` returns success in bash 3.2 and in zsh, which the page lists as unverified | Depends on the shell build, and bash 3.2 is only on macOS |
| [dirname](01-navigation/dirname.md) | How many paths one `dirname` call accepts on your release, since older releases took one | Accepting several paths is release dependent |
| [file](01-navigation/file.md) | The Apple formats `file` names, such as disk images and compiled property lists | The descriptions come from the magic database of each release |
| [ls](01-navigation/ls.md) | That `-@` and `-O` still print attributes and flags on your release | Both flags are specific to the macOS version of `ls` and are unverified on old releases |
| [chown](02-files/chown.md), [chgrp](02-files/chgrp.md) | Changing ownership of a file you own to another user | Needs root or administrator rights, so a test would need sudo |
| [chmod](02-files/chmod.md) | Setting and reading an ACL entry with `chmod +a` and `ls -le` on an APFS volume | Needs a volume with ACLs enabled and administrator rights |
| [cp](02-files/cp.md) | That `cp -c` clones data blocks on a real APFS volume | Clone behaviour shows up in disk usage, so it needs a real APFS volume |
| [mv](02-files/mv.md) | Moving a file between two volumes and confirming it is a copy then a delete | Needs a second mounted volume |
| [ln](02-files/ln.md) | Whether `/usr/bin/realpath` on macOS accepts `--relative-to`, which the page offers as the replacement for GNU `ln -r` | The flag is release dependent and marked unverified on the page |
| [sort](03-text/sort.md) | Whether `sort -h` and `sort -V` exist on your release | Both flags are release dependent and marked unverified |
| [cut](03-text/cut.md) | Whether `cut -c` counts characters or bytes for UTF-8 text | Depends on the Apple build and on the locale |
| [tail](03-text/tail.md) | That `tail -r` reverses lines and `tail -F` follows a rotated file | `-r` is BSD only and `-F` behaviour depends on the release |
| [head](03-text/head.md) | Whether `head -c` exists, which the page marks unverified before macOS 13 | The flag is release dependent |
| [diff](03-text/diff.md) | Whether the Apple build has `-y` side by side output and `--color` | Both are undocumented in the macOS manual and marked unverified |
| [vim](03-text/vim.md) | Whether the Apple build has clipboard support | Check `vim --version` for plus or minus clipboard, the build differs |
| [xattr](02-files/xattr.md) | Reading the quarantine flag from a file downloaded in a browser | Needs a file that a browser actually downloaded |
| [rsync](02-files/rsync.md) | Which rsync your release ships, and whether the flags on the page exist there | Recent macOS releases changed the bundled rsync, so the version matters |
| [nano](03-text/nano.md), [vim](03-text/vim.md), [less](03-text/less.md) | Interactive editing, paging and key bindings | Interactive full screen programs cannot be driven reliably from a script |
| [iconv](03-text/iconv.md) | Converting a real file from a legacy encoding | Depends on the encodings installed and on locale settings |
| [mdfind](04-search/mdfind.md), [mdls](04-search/mdls.md) | Querying Spotlight in an indexed home folder | Spotlight may be off on a runner, and indexing takes time |
| [mdutil](04-search/mdutil.md) | Turning indexing off and on for a volume | Changes system state and needs administrator rights for some volumes |
| [apropos](04-search/apropos.md) | That the whatis database is populated on a fresh install | Depends on which man pages are installed |
| [man](04-search/man.md) | Reading pages for tools that come with Xcode or Command Line Tools | Those pages are absent until the developer tools are installed |
| [whereis](04-search/whereis.md) | The exact output for a command that is in several places | Output format changed between macOS releases |
| [grep](04-search/grep.md) | Which long options such as `--include`, `--exclude` and `--color` the Apple build accepts, and whether `-r` follows symbolic links | The accepted options changed between releases, and the page marks the set and the link behaviour unverified |
| [type](04-search/type.md) | Whether `type -p` works in zsh, which the page marks unverified | Depends on the zsh build shipped with the release |
| [top](05-system/top.md), [history](05-system/history.md), [jobs](05-system/jobs.md), [fg and bg](05-system/fg-bg.md) | The interactive display and the job control keys in zsh and bash | Full screen or interactive shell programs cannot be driven reliably from a script |
| [kill](05-system/kill.md), [killall](05-system/killall.md), [pkill](05-system/pkill.md) | Signalling a process owned by another user, and the `killall -s` dry run | Needs another user's process or `sudo` |
| [launchctl](05-system/launchctl.md) | Loading, restarting and unloading a user agent | Changes running services |
| [system_profiler](05-system/system_profiler.md) | That `-json` and the full report work on your release | Slow, and `-json` availability depends on the release |
| [date](05-system/date.md) | That `-v` arithmetic and `-j -f` parsing match your release | The flags and the accepted input are release dependent |
| [printenv](05-system/printenv.md) | That the macOS `printenv` still has no `-0`, which the page marks unverified | An Apple build could add the option, so only the release in front of you settles it |
| [ifconfig](06-networking/ifconfig.md) | Changing an address and taking an interface down and up | Needs `sudo` and cuts connectivity |
| [networksetup](06-networking/networksetup.md) | Reading and setting DNS, and the Wi-Fi commands on your release | Needs administrator rights and changes connectivity |
| [netstat](06-networking/netstat.md) | That TCP statistics need `sudo` | The counters are zero without root |
| [lsof](06-networking/lsof.md) | Reading another user's processes and files in protected folders | Needs `sudo` or Full Disk Access |
| [nc](06-networking/nc.md) | Listening and scanning on a real network | Needs a network and a free port |
| [ssh](06-networking/ssh.md), [scp](06-networking/scp.md), [sftp](06-networking/sftp.md) | Connecting and transferring to a real host | Needs a remote machine and credentials |
| [tcpdump](06-networking/tcpdump.md) | Capturing on a real interface | Needs `sudo` or BPF access |
| [nettop](06-networking/nettop.md) | The interactive view and the per process figures | Interactive, and needs a signed in session |
| [scutil](06-networking/scutil.md) | The `--dns` output and `--set` on your release | `--set` needs `sudo` and changes system state |
| [ping](06-networking/ping.md), [traceroute](06-networking/traceroute.md), [dig](06-networking/dig.md), [host](06-networking/host.md), [nslookup](06-networking/nslookup.md), [whois](06-networking/whois.md) | Results against the live network | Network access differs by machine and is not deterministic |
| [curl](06-networking/curl.md) | Requests, redirects and HTTP errors against a real server | Needs a live network |
| [df](07-disk/df.md) | Free space on an external disk, and the shared free space of an APFS container with several volumes | Needs a second disk to plug in |
| [du](07-disk/du.md) | That `du` reads a folder under `~/Library` after Terminal gains Full Disk Access | Needs Full Disk Access and a desktop session to grant it |
| [diskutil](07-disk/diskutil.md) | Erasing and repairing a real external volume, and `verifyVolume` on a disk with a known problem | Destroys data, and needs a second disk |
| [hdiutil](07-disk/hdiutil.md) | Attaching a real installer image read-only, and detaching it while a file on it is open | Mounts a volume on the machine, and needs a real installer |
| [mount](07-disk/mount.md) | `mount -t msdos` and `-o ro` on a real disk | Needs `sudo` and a disk that holds real data |
| [umount](07-disk/umount.md) | A volume that is busy, and what `-f` does to it | Needs a mounted volume and can lose data |
| [tmutil](07-disk/tmutil.md) | `listbackups`, `startbackup --block` and `setdestination` with a real destination | Needs a configured Time Machine disk and, for the setters, `sudo` |
| [brew](08-packages/brew.md) | Installing, upgrading and cleaning up on a real Homebrew install, including the `g` prefixed GNU tools | Homebrew is not part of macOS and is not installed on a build machine |
| [xcode-select](08-packages/xcode-select.md) | `--install`, `-s` and `--reset` | Opens a graphical installer, and the setters need `sudo` |
| [pip3](08-packages/pip3.md) | Installing from an index, and the refusal from an externally managed Python | Needs a network and a real Python install |
| [npm](08-packages/npm.md) | `npm install`, `npm ci` and a global install, and where the global prefix is | Needs Node, a lock file and a network |
| [python3 -m venv](08-packages/python3-venv.md) | Creating an environment and installing into it | The install needs a network, and the module can be missing on Linux |
| [defaults](09-macos-tools/defaults.md) | Reading a value, writing it back, and confirming the app sees the change after a restart | Changes real user preferences and needs a desktop session |
| [plutil](09-macos-tools/plutil.md) | Converting and replacing a key in a real application property list | Reads and writes user data outside the project |
| [pbcopy](09-macos-tools/pbcopy.md) | Pasting copied text into another application | Needs a logged in GUI pasteboard session |
| [pbpaste](09-macos-tools/pbpaste.md) | Reading text copied in a browser, and the empty pasteboard case | Needs a logged in GUI pasteboard session |
| [say](09-macos-tools/say.md) | That speech plays, and that `-o` writes a playable AIFF file | Needs a real audio output |
| [sips](09-macos-tools/sips.md) | Converting a real photo, and checking transparency and metadata in the result | Writes files and changes image pixels, so it cannot run unattended |
| [qlmanage](09-macos-tools/qlmanage.md) | That `-p` opens a window, and that `-t -o dir` writes the thumbnail | Needs the Quick Look services and a logged in desktop session |
| [screencapture](09-macos-tools/screencapture.md) | A full screen shot, a selection, a window with `-o`, and the black frame over ssh | Needs Screen Recording permission, a desktop session and a person to select |
| [caffeinate](09-macos-tools/caffeinate.md) | That a shot keeps the display awake, and that `pmset -g assertions` lists it | Changes power behaviour on the real machine |
| [softwareupdate](09-macos-tools/softwareupdate.md) | That `--list` shows the current updates, and that `--install --all` finishes | Installs software, needs administrator rights and may restart the Mac |
| [pmset](09-macos-tools/pmset.md) | The `-g custom` blocks, a `-b` write, and a scheduled wake event that fires | The setters need `sudo` and change power behaviour |
| [spctl](09-macos-tools/spctl.md) | The `--status` and `--assess` output for a signed notarised app and for an unsigned one | Needs real signed and notarised apps, and the output is release dependent |
| [osascript](09-macos-tools/osascript.md) | A read only AppleScript query against Finder, and the Automation permission prompt | Needs a desktop session and a person to answer the prompt |
| [mas](09-macos-tools/mas.md) | `mas list`, `search` and `outdated`, and an install of a free app | Needs a signed in App Store account and changes installed applications |
| [textutil](09-macos-tools/textutil.md) | Converting an RTFD file and an HTML file that has images | Some conversions need the Cocoa text system and a window server connection |
| [security](09-macos-tools/security.md) | Listing keychains and reading a certificate in a locked keychain, including the unlock prompt | Needs a keychain unlock prompt and a signed in desktop session |
| [What a shell is and how zsh differs from bash on macOS](10-shell/what-a-shell-is.md) | That a new Terminal window is a login shell, and which startup files it reads | Needs a Terminal window and a login session |
| [The prompt and PS1](10-shell/prompt-and-ps1.md) | That the default prompt, one colour change and `RPS1` render correctly | Needs a Terminal window and a login session |
| [Environment variables and PATH](10-shell/environment-and-path.md) | The default PATH, and the order of the entries from `/etc/paths` and `/etc/paths.d` | Depends on the macOS install and its path files |
| [Aliases and functions](10-shell/aliases-and-functions.md) | That a definition added to `~/.zshrc` appears in a new window | Needs a login shell and the real startup files |
| [Redirection and pipes](10-shell/redirection-and-pipes.md) | That a followed log filtered through `grep` shows lines promptly, and that `sudo tee` writes a root owned file | Needs a growing log and a real Mac, so the buffering and the `sudo` case cannot run in CI |
| [Job control and background processes](10-shell/job-control.md) | `Ctrl+Z`, `bg`, `fg`, `disown`, and the `SIGHUP` when a Terminal window closes | The keys and the signal to a closing window need an interactive session and a real Mac |
| [Job control and background processes](10-shell/job-control.md) | That `kill %1` ends a background job started by a script, and the status `wait` reports for it | The status a killed job leaves depends on the shell and on the runner, so the test checks the job table and `wait` by process ID instead |
| [Shell startup files](10-shell/startup-files.md) | The order a fresh macOS 14 login shell reads, and the contents of `/etc/zprofile` | Needs a login session and the system files of a real Mac |
| [History and completion](10-shell/history-and-completion.md) | `Ctrl+R`, the Tab completion after `compinit`, and the default `HISTSIZE` and `SAVEHIST` values | Interactive keys and completion need a Terminal window, and the defaults come from the system files |
| [sudo](11-security/sudo.md) | The password prompt, the `sudo -l` output, the cached timestamp and the timeout | Needs an administrator password and a person at the keyboard |
| [codesign](11-security/codesign.md) | Signing a test binary with a Developer ID, verifying it, and an ad hoc signature | Needs a signing identity in the keychain |
| [csrutil](11-security/csrutil.md) | `status`, then `disable` and `enable` in Recovery mode on Apple silicon and on Intel | Requires Recovery mode and a restart |
| [tccutil](11-security/tccutil.md) | Resetting one service and the `All` form, and the prompt the app gets next | Changes the privacy database and needs a person to answer the prompts |
| [Gatekeeper and quarantine](11-security/gatekeeper-and-quarantine.md) | The first run dialog for a real download, the Open Anyway path, and the fields in the flag | Needs a real browser download and a desktop session |
| [setuid and sticky bits](11-security/setuid-and-sticky-bits.md) | That the kernel ignores setuid on a script, and a sticky folder used by two accounts | Needs a second user account and a real Mac |
| [ssh keys](11-security/ssh-keys.md) | A key with a passphrase, `ssh-copy-id` to a real server, and the keychain agent | Needs a passphrase prompt, a remote account and a signed in keychain |
| [tar](12-archives/tar.md), [zip](12-archives/zip.md), [unzip](12-archives/unzip.md), [gzip](12-archives/gzip.md), [bzip2](12-archives/bzip2.md), [ditto](12-archives/ditto.md) | Round tripping an archive made with Finder, including the metadata and the `._` files | The archive contents and metadata come from real files |
| [shasum](12-archives/shasum.md), [md5](12-archives/md5.md) | Comparing a real download with a value a vendor published | Depends on the vendor page and on a real download |
| [git init](13-git/init.md), [git clone](13-git/clone.md), [git remote](13-git/remote.md) | Cloning and pushing over HTTPS with a personal access token, and the `osxkeychain` helper storing it | Needs a real remote account, a credential prompt and the login keychain |
| [git fetch and git pull](13-git/fetch-and-pull.md), [git push](13-git/push.md) | A push to a real remote, the non-fast-forward rejection, and `--force-with-lease` on a branch a second account also uses | Needs a real remote and a second account |
| [git status](13-git/status.md) | How a case only rename appears on a default APFS volume | Depends on the case sensitivity of the volume |
| [git branch](13-git/branch.md) | The exact error text for a branch rename that changes only the case | Depends on the volume format, and the page marks the wording unverified |
| [git commit](13-git/commit.md) | Which editor a fresh Mac opens when `git commit` has no `-m` | Depends on `core.editor` and on what the release installs |
| [git diff](13-git/diff.md) | Whether `--no-index` prints a mode change line on a case insensitive volume | Depends on the volume, and the page marks it unverified |
| [git log](13-git/log.md) | The `less` keys that scroll sideways through very long lines | The Apple build ships its own `less` key set |
| [git add](13-git/add.md) | The prompts of `git add -p` | Needs a person to answer them |
| [git switch, git restore and git checkout](13-git/switch-and-checkout.md) | `git switch --discard-changes` on a file with real edits, and the detached HEAD warning | Throws uncommitted work away, and needs a person to read the output |
| [Undoing changes in Git](13-git/undoing-changes.md) | `git reset --hard`, `git clean -f` and the reflog after a dropped commit | The point of the check is the loss of work, so it must not run unattended |
| [git merge](13-git/merge.md) | A conflict resolved in a real editor, and `git mergetool` with a configured tool | Needs an interactive editor |
| [The shebang line](14-scripting/shebang.md) | That `./script.sh` runs under `/bin/zsh` and under `/bin/bash`, and the message after a CRLF checkout | Needs the macOS shells and the default file system |
| [Variables and quoting](14-scripting/variables-and-quoting.md), [Loops](14-scripting/loops.md), [Functions](14-scripting/functions.md) | The zsh behaviour shown beside the bash one, including arrays and the loop on the right of a pipe | zsh 5.9 is not installed in this environment |
| [Conditionals](14-scripting/conditionals.md) | The exact zsh 5.9 wording of a `=~` failure | zsh is not installed here, and the wording is the part the page marks unverified |
| [Script arguments and getopts](14-scripting/arguments-and-getopts.md), [Exit codes](14-scripting/exit-codes.md) | The zsh `getopts` defaults, and the code a signal leaves in a real Terminal window | zsh and real signals are not available in this environment |
| [Strict mode](14-scripting/strict-mode.md) | That `set -euo pipefail` behaves as the page shows in zsh 5.9, and that `pipefail` exists in `/bin/sh` | zsh is not installed, and the `/bin/sh` behaviour is release dependent |
| [Reading input](14-scripting/reading-input.md) | `read -s`, `read -p` and the zsh prompt form in a real Terminal window | Needs an interactive terminal |
| [Writing and debugging a small script](14-scripting/writing-and-debugging.md) | `brew install shellcheck`, and the output of shellcheck on macOS | Homebrew and a network are not part of a build machine |

## Reporting a failed manual check

Open an issue using the page problem template and include the macOS version, the
command, the output, and what you expected. That is enough to fix the page
without guessing.
