# The macOS Terminal Handbook

A reference of the commands people use in Terminal on macOS: what each one does,
how it is called, the flags worth knowing, worked examples, and the places where
macOS differs from Linux. It is written for someone who has just opened Terminal
for the first time, and for developers who know the basics and want one place to
check the details.

Every command page has the same seven sections, so you always know where to
look. Every destructive example runs only inside a temporary directory, and the
page says so.

## What the examples were checked against

- macOS 14 (Sonoma) and later, with zsh as the login shell.
- Apple silicon and Intel Macs. Where behaviour differs between them, the page
  says so.
- The tools that ship with macOS, plus Homebrew only where a page says so.

The pages are written from the macOS man pages, `--help` output, and the
documented behaviour of these tools. Anything that could not be confirmed on a
real Mac is marked unverified on the page, and everything that cannot run in CI
is listed in [manual checks](docs/manual-checks.md). If you find a page that is
wrong for your macOS version, an issue with the version and the output is the
most useful report you can send.

## How to read this repo

1. New to the terminal? Read [learning path](docs/learning-path.md) after you
   have looked at the first two categories. It puts the pages in an order that
   builds up.
2. Looking for one command? Use the table of contents below, or the
   [alphabetical index](docs/index.md).
3. Coming from Linux? Read [BSD versus GNU](docs/bsd-vs-gnu.md) first. Several
   flags you know will not work, and a few will do something different.
4. Not sure whether a page applies to your shell? Read
   [bash versus zsh](docs/bash-vs-zsh.md). macOS has used zsh by default since
   Catalina, but plenty of guides still assume bash.
5. Want a task rather than a command? [Scenarios](docs/scenarios.md) collects
   recipes such as freeing disk space and finding what is using a port.
6. Short on time? The [cheatsheets](docs/cheatsheets/README.md) are one page per
   category.

Each command page follows the same order: name and one line description,
syntax, common flags, at least three examples from basic to advanced,
variations between macOS and GNU/Linux and between zsh and bash, common mistakes
and safety warnings, and related commands.

## Table of contents

### 1. Navigation

[Category index](docs/01-navigation/README.md) and
[cheatsheet](docs/cheatsheets/01-navigation.md)

[cd](docs/01-navigation/cd.md),
[pwd](docs/01-navigation/pwd.md),
[ls](docs/01-navigation/ls.md),
[tree](docs/01-navigation/tree.md),
[open](docs/01-navigation/open.md),
[pushd, popd and dirs](docs/01-navigation/pushd-popd-dirs.md),
[realpath](docs/01-navigation/realpath.md),
[basename](docs/01-navigation/basename.md),
[dirname](docs/01-navigation/dirname.md),
[file](docs/01-navigation/file.md),
[stat](docs/01-navigation/stat.md)

### 2. Files

[Category index](docs/02-files/README.md) and
[cheatsheet](docs/cheatsheets/02-files.md)

[cp](docs/02-files/cp.md),
[mv](docs/02-files/mv.md),
[rm](docs/02-files/rm.md),
[mkdir](docs/02-files/mkdir.md),
[rmdir](docs/02-files/rmdir.md),
[ln](docs/02-files/ln.md),
[touch](docs/02-files/touch.md),
[chmod](docs/02-files/chmod.md),
[chown](docs/02-files/chown.md),
[chgrp](docs/02-files/chgrp.md),
[xattr](docs/02-files/xattr.md),
[rsync](docs/02-files/rsync.md)

### 3. Text

[Category index](docs/03-text/README.md) and
[cheatsheet](docs/cheatsheets/03-text.md)

[cat](docs/03-text/cat.md),
[less](docs/03-text/less.md),
[head](docs/03-text/head.md),
[tail](docs/03-text/tail.md),
[wc](docs/03-text/wc.md),
[nano](docs/03-text/nano.md),
[vim](docs/03-text/vim.md),
[sed](docs/03-text/sed.md),
[awk](docs/03-text/awk.md),
[sort](docs/03-text/sort.md),
[uniq](docs/03-text/uniq.md),
[cut](docs/03-text/cut.md),
[tr](docs/03-text/tr.md),
[diff](docs/03-text/diff.md),
[tee](docs/03-text/tee.md),
[iconv](docs/03-text/iconv.md)

### 4. Search

[Category index](docs/04-search/README.md) and
[cheatsheet](docs/cheatsheets/04-search.md)

[grep](docs/04-search/grep.md),
[find](docs/04-search/find.md),
[xargs](docs/04-search/xargs.md),
[mdfind](docs/04-search/mdfind.md),
[mdls](docs/04-search/mdls.md),
[mdutil](docs/04-search/mdutil.md),
[which](docs/04-search/which.md),
[type](docs/04-search/type.md),
[whereis](docs/04-search/whereis.md),
[apropos](docs/04-search/apropos.md),
[man](docs/04-search/man.md)

### 5. System

[Category index](docs/05-system/README.md) and
[cheatsheet](docs/cheatsheets/05-system.md)

[ps](docs/05-system/ps.md),
[top](docs/05-system/top.md),
[kill](docs/05-system/kill.md),
[killall](docs/05-system/killall.md),
[pgrep](docs/05-system/pgrep.md),
[pkill](docs/05-system/pkill.md),
[launchctl](docs/05-system/launchctl.md),
[sw_vers](docs/05-system/sw_vers.md),
[uname](docs/05-system/uname.md),
[system_profiler](docs/05-system/system_profiler.md),
[uptime](docs/05-system/uptime.md),
[whoami](docs/05-system/whoami.md),
[id](docs/05-system/id.md),
[env](docs/05-system/env.md),
[printenv](docs/05-system/printenv.md),
[date](docs/05-system/date.md),
[cal](docs/05-system/cal.md),
[history](docs/05-system/history.md),
[jobs](docs/05-system/jobs.md),
[fg and bg](docs/05-system/fg-bg.md),
[time](docs/05-system/time.md)

### 6. Networking

[Category index](docs/06-networking/README.md) and
[cheatsheet](docs/cheatsheets/06-networking.md)

[curl](docs/06-networking/curl.md),
[ping](docs/06-networking/ping.md),
[traceroute](docs/06-networking/traceroute.md),
[dig](docs/06-networking/dig.md),
[host](docs/06-networking/host.md),
[nslookup](docs/06-networking/nslookup.md),
[whois](docs/06-networking/whois.md),
[ifconfig](docs/06-networking/ifconfig.md),
[networksetup](docs/06-networking/networksetup.md),
[netstat](docs/06-networking/netstat.md),
[lsof](docs/06-networking/lsof.md),
[nc](docs/06-networking/nc.md),
[ssh](docs/06-networking/ssh.md),
[scp](docs/06-networking/scp.md),
[sftp](docs/06-networking/sftp.md),
[tcpdump](docs/06-networking/tcpdump.md),
[nettop](docs/06-networking/nettop.md),
[scutil](docs/06-networking/scutil.md)

### 7. Disk

[Category index](docs/07-disk/README.md) and
[cheatsheet](docs/cheatsheets/07-disk.md)

[df](docs/07-disk/df.md),
[du](docs/07-disk/du.md),
[diskutil](docs/07-disk/diskutil.md),
[hdiutil](docs/07-disk/hdiutil.md),
[mount](docs/07-disk/mount.md),
[umount](docs/07-disk/umount.md),
[tmutil](docs/07-disk/tmutil.md)

### 8. Packages

[Category index](docs/08-packages/README.md) and
[cheatsheet](docs/cheatsheets/08-packages.md)

[brew](docs/08-packages/brew.md),
[xcode-select](docs/08-packages/xcode-select.md),
[pip3](docs/08-packages/pip3.md),
[npm](docs/08-packages/npm.md),
[python3 -m venv](docs/08-packages/python3-venv.md)

### 9. macOS tools

[Category index](docs/09-macos-tools/README.md) and
[cheatsheet](docs/cheatsheets/09-macos-tools.md)

[defaults](docs/09-macos-tools/defaults.md),
[plutil](docs/09-macos-tools/plutil.md),
[pbcopy](docs/09-macos-tools/pbcopy.md),
[pbpaste](docs/09-macos-tools/pbpaste.md),
[say](docs/09-macos-tools/say.md),
[sips](docs/09-macos-tools/sips.md),
[qlmanage](docs/09-macos-tools/qlmanage.md),
[screencapture](docs/09-macos-tools/screencapture.md),
[caffeinate](docs/09-macos-tools/caffeinate.md),
[softwareupdate](docs/09-macos-tools/softwareupdate.md),
[pmset](docs/09-macos-tools/pmset.md),
[spctl](docs/09-macos-tools/spctl.md),
[osascript](docs/09-macos-tools/osascript.md),
[mas](docs/09-macos-tools/mas.md),
[textutil](docs/09-macos-tools/textutil.md),
[security](docs/09-macos-tools/security.md)

### 10. Shell

[Category index](docs/10-shell/README.md) and
[cheatsheet](docs/cheatsheets/10-shell.md)

[what a shell is](docs/10-shell/what-a-shell-is.md),
[the prompt and PS1](docs/10-shell/prompt-and-ps1.md),
[environment variables and PATH](docs/10-shell/environment-and-path.md),
[aliases and functions](docs/10-shell/aliases-and-functions.md),
[quoting and escaping](docs/10-shell/quoting-and-escaping.md),
[redirection and pipes](docs/10-shell/redirection-and-pipes.md),
[job control](docs/10-shell/job-control.md),
[startup files](docs/10-shell/startup-files.md),
[history and completion](docs/10-shell/history-and-completion.md)

### 11. Security

[Category index](docs/11-security/README.md) and
[cheatsheet](docs/cheatsheets/11-security.md)

[sudo](docs/11-security/sudo.md),
[codesign](docs/11-security/codesign.md),
[csrutil](docs/11-security/csrutil.md),
[tccutil](docs/11-security/tccutil.md),
[Gatekeeper and quarantine](docs/11-security/gatekeeper-and-quarantine.md),
[setuid and sticky bits](docs/11-security/setuid-and-sticky-bits.md),
[ssh keys](docs/11-security/ssh-keys.md)

### 12. Archives

[Category index](docs/12-archives/README.md) and
[cheatsheet](docs/cheatsheets/12-archives.md)

[tar](docs/12-archives/tar.md),
[zip](docs/12-archives/zip.md),
[unzip](docs/12-archives/unzip.md),
[gzip](docs/12-archives/gzip.md),
[bzip2](docs/12-archives/bzip2.md),
[ditto](docs/12-archives/ditto.md),
[shasum](docs/12-archives/shasum.md),
[md5](docs/12-archives/md5.md)

### 13. Git

[Category index](docs/13-git/README.md) and
[cheatsheet](docs/cheatsheets/13-git.md)

[git init](docs/13-git/init.md),
[git clone](docs/13-git/clone.md),
[git status](docs/13-git/status.md),
[git add](docs/13-git/add.md),
[git commit](docs/13-git/commit.md),
[git diff](docs/13-git/diff.md),
[git log](docs/13-git/log.md),
[git branch](docs/13-git/branch.md),
[git switch, restore and checkout](docs/13-git/switch-and-checkout.md),
[undoing changes](docs/13-git/undoing-changes.md),
[git merge](docs/13-git/merge.md),
[git remote](docs/13-git/remote.md),
[git fetch and git pull](docs/13-git/fetch-and-pull.md),
[git push](docs/13-git/push.md),
[git stash](docs/13-git/stash.md)

### 14. Scripting

[Category index](docs/14-scripting/README.md) and
[cheatsheet](docs/cheatsheets/14-scripting.md)

[the shebang line](docs/14-scripting/shebang.md),
[variables and quoting](docs/14-scripting/variables-and-quoting.md),
[conditionals](docs/14-scripting/conditionals.md),
[loops](docs/14-scripting/loops.md),
[functions](docs/14-scripting/functions.md),
[script arguments and getopts](docs/14-scripting/arguments-and-getopts.md),
[exit codes](docs/14-scripting/exit-codes.md),
[strict mode](docs/14-scripting/strict-mode.md),
[reading input](docs/14-scripting/reading-input.md),
[writing and debugging a small script](docs/14-scripting/writing-and-debugging.md)

That is all fourteen categories, and every page linked above exists. The
[alphabetical index](docs/index.md) lists the same pages by name.

### Reference pages

- [Alphabetical index](docs/index.md)
- [Learning path](docs/learning-path.md)
- [Scenarios](docs/scenarios.md)
- [BSD versus GNU](docs/bsd-vs-gnu.md)
- [bash versus zsh](docs/bash-vs-zsh.md)
- [Glossary](docs/glossary.md)
- [Manual checks](docs/manual-checks.md)
- [Cheatsheets](docs/cheatsheets/README.md)

## How to run the tests

The test scripts exercise the non destructive examples on the machine you run
them on and print one pass, fail or skip line per check. macOS only checks are
skipped with a message when they run on Linux; things that need a human are
listed in [manual checks](docs/manual-checks.md) rather than skipped quietly.

```sh
git clone https://github.com/NanoGraf31415926535/mac-terminal-handbook.git
cd mac-terminal-handbook
bash scripts/run-all-tests.sh
```

The runner keeps going after a failing script and exits non zero if anything
failed. Two checkers run as well, locally and in CI:

```sh
bash scripts/check-style.sh   # emojis, dashes, marketing words
bash scripts/check-links.sh   # relative links and heading anchors
```

Continuous integration runs all three on a `macos-latest` runner for every push
and pull request. See [.github/workflows/tests.yml](.github/workflows/tests.yml).

## Known limitations

- Examples were written for macOS 14 and later with zsh. Older releases differ
  in places, and the pages call those out only where they are known.
- Tools installed with Homebrew, such as GNU versions of `sed` or `grep`, behave
  differently from the versions Apple ships. Each page describes the Apple
  version.
- Much of macOS specific behaviour cannot be exercised on a Linux build machine
  or without a signed in desktop session. Those checks are marked unverified on
  the page and listed in [manual checks](docs/manual-checks.md).
- The Git and scripting categories were added last, so their examples have had
  less review than the earlier ones. The Git pages need a real remote and a
  credential before every example can be checked, and the scripting pages that
  depend on zsh 5.9 could only be read from the manual, not run.
- Terminal output can differ with the macOS version, the terminal application,
  and locale settings, especially for messages that are translated.

## Contributing

Corrections and new pages are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md)
and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) first. The short version is: no
emojis, no dashes of the long kind, and check your examples on a real Mac.

## Licence

MIT. See [LICENSE](LICENSE).
