# Scenarios

Recipes for common jobs, written as a sequence of commands with an explanation
of each step. Every category is now written, so each job below points at the
pages that do the work rather than at a plan.

## Freeing disk space

Read the space before you delete anything.

1. [df](07-disk/df.md) `-h` shows the free space on each volume.
2. [du](07-disk/du.md) `-d 1 -h ~` finds the large folders in your home folder,
   and `du -sh` gives one folder's total.
3. [tmutil](07-disk/tmutil.md) `listlocalsnapshots /` shows the space that
   Time Machine snapshots hold.
4. Only then remove something, with [rm](02-files/rm.md), and check the path
   twice.

Do not start with a delete. Read the space first, then the folder, then the
file.

## Finding large files under a directory

[find](04-search/find.md) with `-size` selects them, [sort](03-text/sort.md)
orders them and [head](03-text/head.md) trims the list to the worst few. Read the
page for the exact size units on macOS, which differ from what Linux guides
show.

## Bulk renaming, the safe version

1. List the matches with [find](04-search/find.md) or a glob, and read the list.
2. Pass them on with [xargs](04-search/xargs.md) and move each one with
   [mv](02-files/mv.md).
3. Print the moves before you make them, with `printf` rather than `mv`, and run
   the real command only when the list is right.

Read the safety section of the [xargs](04-search/xargs.md) page before you run it
on real files.

## Finding the process on a port

[lsof](06-networking/lsof.md) `-i :3000` shows the process that holds the port,
[ps](05-system/ps.md) shows its command line, and [grep](04-search/grep.md)
filters the output. To stop it, read [kill](05-system/kill.md) first, and pass
the signal before the process ID.

## Moving text between Terminal and another application

Copy with [pbcopy](09-macos-tools/pbcopy.md), edit, and read it back with
[pbpaste](09-macos-tools/pbpaste.md). This needs a desktop session, so it does
not work over a plain `ssh` connection.

## Finding out why a Mac will not sleep

[pmset](09-macos-tools/pmset.md) `-g assertions` lists what is holding the
machine awake, and [caffeinate](09-macos-tools/caffeinate.md) explains the
temporary case where you asked it to stay awake.

## Checking a download before you open it

[shasum](12-archives/shasum.md) with `-a 256` gives a digest, and you compare it
with the value the vendor published. A match is not proof that the file is safe,
only that it is the file the value belongs to, so read
[Gatekeeper and quarantine](11-security/gatekeeper-and-quarantine.md) as well.

## Sending a folder to someone

[tar](12-archives/tar.md) `-czf` or [zip](12-archives/zip.md) `-r` makes one file
out of the folder. List it with `tar -tf` or `unzip -l` before you send it, and
check the listing for a private file before the message goes out.

## Unpacking an archive without damage

List it, make a new empty directory, and extract into that directory with
`tar -xzf archive.tar.gz -C fresh` or `unzip -q archive.zip -d fresh`. Never
extract over the folder you already have, because files with the same name are
replaced and nothing asks. The [archives category](12-archives/README.md) covers
the rest.

## Logging in to a server without a password

[ssh keys](11-security/ssh-keys.md) covers the key, its file modes and the agent,
and [ssh](06-networking/ssh.md) covers the connection. The private key never
leaves your Mac.

## Starting a project in Git

1. Make the folder, then run [git init](13-git/init.md) inside it.
2. Set `user.name` and `user.email` before the first commit, as the
   [init](13-git/init.md) page shows. The email goes into every commit.
3. Add the files with [git add](13-git/add.md) and commit with
   [git commit](13-git/commit.md).
4. Run [git status](13-git/status.md) before and after every change. It is the
   cheapest command in Git and the one that prevents most mistakes.
5. Add a `.gitignore` before the first commit, not after a key is already in the
   history.

## Undoing a Git change without losing work

1. Read [git status](13-git/status.md) first, so you know what you have.
2. Edits you never committed: [undoing changes](13-git/undoing-changes.md)
   starts with `git restore` and `git restore --staged`, which are the two safe
   forms.
3. A commit you already pushed: `git revert <hash>`, which makes a new commit
   and leaves the old one in place.
4. A commit only you have: `git reset --soft HEAD~1` keeps the change staged.
5. Do not reach for `git reset --hard` or `git clean -f` until you have read the
   warnings on that page. Neither one has an undo.

## Sharing a branch without breaking someone else's work

1. [git remote](13-git/remote.md) `-v` shows where `origin` points.
2. [git fetch and git pull](13-git/fetch-and-pull.md): fetch first, read what
   arrived, then `git pull --ff-only`.
3. [git push](13-git/push.md) sends your commits. Read the force push warning on
   that page before the first time you are tempted by it: a force push can
   remove commits that another person already pushed.

## Writing your first script

1. Start with the [shebang line](14-scripting/shebang.md), then
   `chmod +x script.sh` and `./script.sh`.
2. Add [variables and quoting](14-scripting/variables-and-quoting.md), then
   [conditionals](14-scripting/conditionals.md) and
   [loops](14-scripting/loops.md).
3. Take input from the person who runs it with
   [script arguments and getopts](14-scripting/arguments-and-getopts.md), and
   return a status with [exit codes](14-scripting/exit-codes.md).
4. Read [strict mode](14-scripting/strict-mode.md) before you give the script to
   anyone else.
5. [Writing and debugging a small script](14-scripting/writing-and-debugging.md)
   puts the whole thing together and shows how to check it with `shellcheck`,
   `bash -n` and `set -x`.

## When something is wrong with a command

That is not a scenario but a habit, and [manual checks](manual-checks.md) is
where the checks that need a real Mac live. Note the macOS version with
`sw_vers -productVersion`, the shell with `echo "$SHELL"`, and the exact output.
Those three lines make a report that can be fixed.
