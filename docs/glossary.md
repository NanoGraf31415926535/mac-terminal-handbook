# Glossary

Terms used across the handbook, in plain language. Links go to the page that
explains the term in practice where one is written.

- **Absolute path**: a path that starts at the root of the file system, such as
  `/usr/bin`. See [cd](01-navigation/cd.md) and [pwd](01-navigation/pwd.md).
- **Alias**: a short name for a longer command, stored in your shell startup
  file. It is text substitution, not a program.
- **Apple silicon**: the Arm based chips Apple has used since the M1. Homebrew
  installs to `/opt/homebrew` there, and to `/usr/local` on Intel Macs.
- **APFS**: the default macOS file system since High Sierra. It supports
  snapshots and clones, which is why copying a large file can be instant.
- **Argument**: a value you give a command after its name, such as the file name
  in `cat notes.txt`.
- **Background job**: a command started with `&` or suspended and resumed with
  `bg`, so the shell can take new input while it runs.
- **bash**: the Bourne Again shell. macOS ships version 3.2 as `/bin/bash`, which
  is old. See [bash versus zsh](bash-vs-zsh.md).
- **BSD**: the family of Unix that macOS tools come from. Its flags differ from
  GNU in places. See [BSD versus GNU](bsd-vs-gnu.md).
- **Built-in**: a command that lives inside the shell rather than as a program,
  such as `cd`, `type` or `export`. `type` tells you which one you have.
- **Cask**: a Homebrew package that installs a macOS application rather than a
  command line tool, installed with `brew install --cask`.
- **Checksum**: a short value computed from a file, used to check it arrived
  intact. `shasum -a 256` is the common choice.
- **Code signing**: the signature on an app or binary that macOS checks before
  running it. `codesign` reads and writes those signatures.
- **Command substitution**: putting the output of one command inside another,
  with `$(...)`.
- **Current working directory**: the directory your shell is in right now. `pwd`
  prints it, and every relative path starts from it.
- **Daemon**: a program that runs in the background without a window, usually
  started by `launchd`.
- **Disk image**: a file that behaves like a disk when mounted, usually a `.dmg`.
  `hdiutil` works with them.
- **Dotfile**: a file whose name starts with a dot, such as `.zshrc`. Finder hides
  them; the shell does not.
- **Environment variable**: a name and value passed to programs, such as `PATH`
  or `HOME`. `env` and `printenv` list them.
- **Exit code**: the number a command returns when it finishes. 0 means success
  and anything else means a problem. `$?` holds the last one.
- **Extended attribute**: extra metadata attached to a file, such as the
  quarantine flag on a download. `xattr` reads and writes them.
- **File descriptor**: a small number the system uses for an open file or stream.
  0 is standard input, 1 is standard output, 2 is standard error.
- **Filter**: a command that reads input and writes transformed output, such as
  `sort`, `grep` or `tr`. Filters are designed to sit in a pipe.
- **Formula**: a Homebrew recipe for a command line tool, installed with
  `brew install name`.
- **Full Disk Access**: a privacy permission in System Settings that lets a
  program read protected folders such as Mail data or other users' home folders.
- **Gatekeeper**: the macOS check that stops unsigned or unnotarised apps from
  opening without a warning. `spctl` reports its decisions.
- **Glob**: a pattern with `*`, `?` or `[...]` that the shell expands into file
  names.
- **GNU**: the project that supplies most Linux command line tools. Its flags
  differ from BSD in places. See [BSD versus GNU](bsd-vs-gnu.md).
- **Hard link**: a second name for the same file data. Removing one name leaves
  the data until every name is gone. `ln` creates them.
- **Home directory**: your own folder, `/Users/yourname`, available as `~` and
  as `$HOME`.
- **inode**: the record on disk that holds a file's metadata. Two hard links to
  the same file share one inode.
- **Job control**: the shell's handling of stopped and background commands:
  `Ctrl+Z`, `jobs`, `fg`, `bg`.
- **launchd**: the macOS service manager. `launchctl` talks to it. It replaces
  the `systemd` and `cron` habits from Linux.
- **Man page**: the built in reference for a command, read with `man command`.
  See [man](04-search/man.md).
- **Mount point**: the directory where a volume appears, such as `/Volumes/USB`.
- **PATH**: the list of directories the shell searches for a command. `echo
  $PATH` shows it, one directory per colon.
- **Pipe**: the `|` operator, which sends one command's output into the next
  command's input.
- **plist**: a property list, the XML or binary format macOS uses for
  preferences and service definitions. `plutil` reads and converts them.
- **POSIX**: the standard that describes how Unix like systems behave. Both BSD
  and GNU tools follow it, which is why the basics work everywhere.
- **Quarantine attribute**: the flag macOS puts on downloaded files, which
  triggers the "downloaded from the internet" warning. `xattr -d
  com.apple.quarantine` removes it.
- **Redirect**: sending output to a file with `>` or `>>`, or reading input from
  a file with `<`.
- **Relative path**: a path that starts from the current directory, such as
  `docs/index.md` or `../README.md`.
- **Root user**: the account with unrestricted rights, uid 0. `sudo` runs one command as
  root. The account is disabled by default on macOS; use `sudo` instead of
  enabling it.
- **Shebang**: the `#!` line at the top of a script that names the interpreter.
  See the scripting category when it is written.
- **Shell**: the program that reads your commands, on macOS usually zsh. See
  [bash versus zsh](bash-vs-zsh.md).
- **Shell function**: a named block of shell code you can call like a command.
  See the scripting category when it is written.
- **Signal**: a short message sent to a process, such as `SIGTERM` or `SIGINT`.
  `kill` sends them.
- **SIP**: System Integrity Protection, which stops even root from changing
  protected parts of macOS. `csrutil` reports and changes it in Recovery.
- **Sparse file**: a file with unwritten space that takes no room on disk until
  it is used. Disk images and some logs are sparse.
- **Standard error**: the stream for error and diagnostic messages, file
  descriptor 2. Redirect it with `2>`.
- **Standard input**: the stream a program reads by default, file descriptor 0.
  Usually your keyboard or the previous command in a pipe.
- **Standard output**: the stream a program writes its results to, file
  descriptor 1. Usually your terminal, or a file after `>`.
- **sudo**: run one command as root. It asks for your password and keeps a short
  session.
- **Symlink**: a small file that points at another path. Following it gives the
  target; deleting it leaves the target alone. `ln -s` creates one.
- **TCC**: Transparency, Consent and Control, the database behind the privacy
  prompts. `tccutil` resets entries.
- **Terminal**: the macOS application that gives you a shell window. Other
  terminal apps such as iTerm2 run the same shell.
- **umask**: the permissions a new file or directory does not get. `umask` prints
  and sets it.
- **unverified**: used in this handbook for behaviour that could not be checked
  on a real Mac at the time the page was written. It means "check this on your
  machine", not "probably false".
- **Volume**: a mounted file system, such as your startup disk or a USB stick.
  `diskutil list` shows them.
- **Wildcard**: the everyday name for a glob pattern.
- **zsh**: the Z shell, the default login shell on macOS since Catalina. See
  [bash versus zsh](bash-vs-zsh.md).
