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
| [chown](02-files/chown.md), [chgrp](02-files/chgrp.md) | Changing ownership of a file you own to another user | Needs root or administrator rights, so a test would need sudo |
| [chmod](02-files/chmod.md) | Setting and reading an ACL entry with `chmod +a` and `ls -le` on an APFS volume | Needs a volume with ACLs enabled and administrator rights |
| [cp](02-files/cp.md) | That `cp -c` clones data blocks on a real APFS volume | Clone behaviour shows up in disk usage, so it needs a real APFS volume |
| [mv](02-files/mv.md) | Moving a file between two volumes and confirming it is a copy then a delete | Needs a second mounted volume |
| [sort](03-text/sort.md) | Whether `sort -h` and `sort -V` exist on your release | Both flags are release dependent and marked unverified |
| [cut](03-text/cut.md) | Whether `cut -c` counts characters or bytes for UTF-8 text | Depends on the Apple build and on the locale |
| [tail](03-text/tail.md) | That `tail -r` reverses lines and `tail -F` follows a rotated file | `-r` is BSD only and `-F` behaviour depends on the release |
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
| [top](05-system/top.md), [history](05-system/history.md), [jobs](05-system/jobs.md), [fg and bg](05-system/fg-bg.md) | The interactive display and the job control keys in zsh and bash | Full screen or interactive shell programs cannot be driven reliably from a script |
| [kill](05-system/kill.md), [killall](05-system/killall.md), [pkill](05-system/pkill.md) | Signalling a process owned by another user, and the `killall -s` dry run | Needs another user's process or `sudo` |
| [launchctl](05-system/launchctl.md) | Loading, restarting and unloading a user agent | Changes running services |
| [system_profiler](05-system/system_profiler.md) | That `-json` and the full report work on your release | Slow, and `-json` availability depends on the release |
| [date](05-system/date.md) | That `-v` arithmetic and `-j -f` parsing match your release | The flags and the accepted input are release dependent |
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

## Checks for pages that are not written yet

These are listed now so the list stays in one place as the handbook grows.

| Page | What a person should check | Why it cannot run in CI |
| --- | --- | --- |
| defaults | Reading and writing a preference, then reading it back | Changes user preferences |
| plutil | Converting a real preferences file | Reads files outside the project and touches user data |
| pbcopy and pbpaste | Copying between Terminal and another app | Needs a GUI pasteboard session |
| say | That speech is produced | Needs audio output |
| screencapture | A screenshot of a window and of the screen | Needs Screen Recording permission and a desktop |
| qlmanage | Generating a Quick Look thumbnail | Needs the Quick Look services and a desktop session |
| caffeinate | Keeping a Mac awake for a set time | Changes power behaviour on the machine |
| softwareupdate | Listing and installing updates | Installs software and needs administrator rights |
| pmset | Reading and changing power settings | The setters need sudo and change system state |
| spctl | Assessing a signed app | Needs real signed and notarised apps |
| codesign | Signing and verifying a test binary | Needs a signing identity in the keychain |
| csrutil | Reading and changing SIP status | Requires Recovery mode and a restart |
| tccutil | Resetting a privacy permission | Changes the privacy database |
| security | Reading and writing keychain items | Prompts for keychain access |
| mas | Installing from the App Store | Needs a signed in Apple ID |
| diskutil erase | Erasing a volume | Destroys data |
| hdiutil attach | Attaching a disk image | Mounts a volume on the machine |
| tmutil | Listing and running backups | Needs a configured backup destination |
| sudo | The password prompt and the timeout | Needs an administrator password and a person |
| ssh keys | Adding a key to the agent and to a server | Needs a real key and a remote account |
| gzip, bzip2, tar, zip, ditto | Round tripping a real archive with Finder | The archive contents and metadata come from real files |

## Reporting a failed manual check

Open an issue using the page problem template and include the macOS version, the
command, the output, and what you expected. That is enough to fix the page
without guessing.
