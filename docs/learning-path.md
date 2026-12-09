# Learning path

The pages build on each other, so this is an order to read them in. Each step
says what it teaches and what to try before moving on. The first twelve
categories are about the machine. The last two, Git and scripting, are about
work you keep: a history of your files, and commands you can run again.

If you are new to Terminal, start with the navigation category. It covers moving
around, seeing where you are, and opening things, which is most of what the first
week needs.

1. [Navigation](01-navigation/README.md), then the
   [navigation cheatsheet](cheatsheets/01-navigation.md).
2. [Files](02-files/README.md), then the
   [files cheatsheet](cheatsheets/02-files.md).
3. [Text](03-text/README.md), then the [text cheatsheet](cheatsheets/03-text.md).
4. [Search](04-search/README.md), then the
   [search cheatsheet](cheatsheets/04-search.md).
5. [System](05-system/README.md), then the
   [system cheatsheet](cheatsheets/05-system.md).
6. [Networking](06-networking/README.md), then the
   [networking cheatsheet](cheatsheets/06-networking.md).
7. [Disk](07-disk/README.md), then the [disk cheatsheet](cheatsheets/07-disk.md).
   Start with `df -h` and `du -sh`, and leave the erase verbs alone until you
   have read the mistakes section.
8. [Packages](08-packages/README.md), then the
   [packages cheatsheet](cheatsheets/08-packages.md). The order that works is
   the command line tools first, Homebrew second, and a virtual environment or
   a project folder before the first install of a language package.
9. [macOS tools](09-macos-tools/README.md), then the
   [macOS tools cheatsheet](cheatsheets/09-macos-tools.md). Read `defaults` and
   `plutil` first: they are the two tools for settings, and the safe half of each
   page is reading. Leave `pmset`, `softwareupdate` and `mas` until you have a
   reason to change the machine or install an application.
10. [Shell](10-shell/README.md), then the
    [shell cheatsheet](cheatsheets/10-shell.md). Start with quoting and
    redirection, because most broken commands are one of those two. Startup
    files come last, after you have run the patterns by hand.
11. [Security](11-security/README.md), then the
    [security cheatsheet](cheatsheets/11-security.md). Read `sudo` first, then
    the Gatekeeper and quarantine page. Leave `csrutil` and `tccutil` until a
    real problem sends you to them: both change something that protects the Mac,
    and neither is a first week command.
12. [Archives](12-archives/README.md), then the
    [archives cheatsheet](cheatsheets/12-archives.md). Start with `tar` and
    `unzip`, and learn the habit of listing before extracting. Then read
    `shasum -a 256`, which is the one command here that checks a download you
    cannot see.
13. [Git](13-git/README.md), then the [Git cheatsheet](cheatsheets/13-git.md).
    Do the first four commands in a throwaway folder made with `mktemp -d`:
    `init`, `status`, `add` and `commit`. Then read
    [undoing changes](13-git/undoing-changes.md) before you need it, because it
    is the page that says which commands throw work away. Leave the remote
    pages until the local ones are automatic, and read
    [push](13-git/push.md) before the first force push you are tempted by.
14. [Scripting](14-scripting/README.md), then the
    [scripting cheatsheet](cheatsheets/14-scripting.md). Start with the
    [shebang line](14-scripting/shebang.md) and
    [quoting](14-scripting/variables-and-quoting.md), write one small script
    with an argument and an exit code, then read
    [strict mode](14-scripting/strict-mode.md) and
    [writing and debugging](14-scripting/writing-and-debugging.md).

That is every category. From here the way forward is a real job: pick a task
you do by hand twice a week and turn it into a script, and keep a project in
Git from the first file rather than adding it later.

Do the examples yourself in a scratch directory rather than only reading them.
That is where the commands stick.
