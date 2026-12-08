# Shell startup files

The files a new shell reads before it shows you a prompt, the order it reads
them in, and which one to edit on macOS.

**Checked on:** written for macOS 14 with zsh. The patterns were run with bash 5 on Linux, and the zsh behaviour comes from the zsh manual; anything that needs a Terminal window, a login session or the macOS default files is marked unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
cp ~/.zshrc ~/.zshrc.backup   # copy before you edit
$EDITOR ~/.zshrc              # make the change by hand
source ~/.zshrc               # read the file into this shell
```

The file names themselves are listed below. They are read in a fixed order, and
the order is the part people get wrong.

## Common flags and options

| File or option | What it does |
| --- | --- |
| `~/.zshenv` | Read by every zsh, interactive or not. Keep it small and silent. |
| `~/.zprofile` | Read by a login zsh, before the interactive files. |
| `~/.zshrc` | Read by an interactive zsh. The usual place for PATH and aliases. |
| `~/.zlogin` | Read by a login zsh, after `~/.zshrc`. |
| `~/.zlogout` | Read when a login zsh exits. |
| `/etc/zshenv`, `/etc/zshrc` | System wide versions. Leave them alone. |
| `~/.bash_profile` | Read by a login bash, if it exists. |
| `~/.bash_login` | Read by a login bash only if `~/.bash_profile` is missing. |
| `~/.profile` | Read by a login bash only if the two files above are missing. |
| `~/.bashrc` | Read by an interactive bash that is not a login shell. |
| `/etc/profile` | Read by a login bash before your own files. |
| `source file` | Read a file into the current shell now. |
| `zsh -f` | Start zsh without the user startup files. |

For an interactive login shell, which is what a new Terminal window starts,
zsh reads these files in this order:

1. `/etc/zshenv`
2. `~/.zshenv`
3. `/etc/zprofile`
4. `~/.zprofile`
5. `/etc/zshrc`
6. `~/.zshrc`
7. `/etc/zlogin`
8. `~/.zlogin`

A zsh that is interactive but not a login shell, such as a subshell started by
`zsh` inside a session, reads `/etc/zshenv`, `~/.zshenv`, `/etc/zshrc` and
`~/.zshrc`. A zsh that runs a script reads only `/etc/zshenv` and `~/.zshenv`.

bash on macOS reads `/etc/profile`, then the first of `~/.bash_profile`,
`~/.bash_login` and `~/.profile` that exists. For an interactive shell that is
not a login shell it reads `~/.bashrc` instead. That difference is why advice
written for Linux, which often puts everything in `~/.bashrc`, does not work in
a macOS Terminal window.

## Examples

### 1. See which shell you have and which files exist

```sh
echo "$SHELL"
echo "$ZSH_VERSION"
echo "$BASH_VERSION"
ls -a ~ | grep -E '^\.(zsh|bash)'
```

`$SHELL` is your login shell from the user record. The two version variables
tell you which shell is actually running: one of them is empty. The `ls` line
lists the startup files you have, and a file that is missing is simply never
read.

### 2. Test what a new shell reads

```sh
zsh -l -c 'echo $PATH'
zsh -i -c 'echo $PATH'
```

The first command starts a login shell, which reads the login files including
`~/.zprofile` and `~/.zlogin`, and skips `~/.zshrc` because it is not
interactive. The second starts an interactive shell, which reads `~/.zshrc` but
not the login files. Running both shows which file holds the setting you are
looking for. Unverified: zsh was not
installed where this page was written, so the two values were not compared on
macOS 14. Run both on your Mac and compare.

### 3. Add a directory to PATH by hand

```sh
cp ~/.zshrc ~/.zshrc.backup
$EDITOR ~/.zshrc
```

Add one line by hand, then save:

```sh
export PATH="$HOME/bin:$PATH"
```

Then read the file into the current window:

```sh
source ~/.zshrc
```

`source` changes only the shell you type it in. A new window reads the file on
its own. Use `$HOME`, not `~`, inside quotes, because a tilde inside double
quotes is not expanded. Check the result with `echo "$PATH"` before you rely on
it.

### 4. Recover from a startup file that breaks every window

```sh
/bin/zsh -f
/usr/bin/nano ~/.zshrc
```

`zsh -f` skips every startup file except `/etc/zshenv`, so you get a working
shell even when `~/.zshrc` has an error. Use full paths for the editor, because
a broken `PATH` can hide `nano`. Fix the file, exit, and open a new window. The
same idea works for bash with `bash --noprofile --norc`.

### 5. Check a file before the next window reads it

```sh
zsh -n ~/.zshrc
bash -n ~/.bash_profile
```

`-n` reads the file and reports syntax errors without running anything. It does
not catch a wrong path or a misspelled command, but it catches the unclosed
quote or missing `fi` that would otherwise greet you in every new window.

### 6. Give bash a file it actually reads

```sh
cp ~/.bash_profile ~/.bash_profile.backup
```

Then add this to `~/.bash_profile` by hand:

```sh
if [ -f ~/.bashrc ]; then
  . ~/.bashrc
fi
```

A login bash reads `~/.bash_profile` and never reads `~/.bashrc` on its own.
This short block makes a `~/.bashrc` that you already have take effect in
Terminal, and it is the usual fix for an alias that works in a script but not
at the prompt.

## Variations

### macOS (BSD) versus GNU/Linux

- macOS has used zsh as the login shell since Catalina. Many Linux systems use
  bash, so the first file to edit is different.
- macOS runs `/usr/libexec/path_helper` from `/etc/zprofile`. It rebuilds
  `PATH` from `/etc/paths` and the files in `/etc/paths.d`, so a `PATH` line in
  `~/.zshenv` can be reordered later in the same login. Unverified: `/etc/zprofile`
  was not read on a Mac for this page. Check it with `cat /etc/zprofile`, and
  put `PATH` in `~/.zshrc` or `~/.zprofile` if the order matters.
- Linux keeps system wide shell settings in `/etc/profile` and
  `/etc/profile.d`, and sometimes `/etc/environment`. macOS ships `/etc/profile`
  and `/etc/bashrc` for bash, and `/etc/zshrc` and `/etc/zshenv` for zsh.
- The file names are not interchangeable. A `~/.profile` that Linux reads may
  be ignored by a macOS zsh login shell.

### zsh versus bash

| Question | zsh | bash |
| --- | --- | --- |
| Login shell files | `~/.zshenv`, `~/.zprofile`, `~/.zshrc`, `~/.zlogin` | `/etc/profile`, then one of `~/.bash_profile`, `~/.bash_login`, `~/.profile` |
| Interactive non-login | `~/.zshrc` | `~/.bashrc` |
| PATH and aliases | `~/.zshrc` | `~/.bash_profile` |
| Where to put login only setup | `~/.zprofile` | `~/.bash_profile` |
| Skip user files | `zsh -f` | `bash --noprofile --norc` |
| Syntax check | `zsh -n file` | `bash -n file` |

zsh reads every file in its list that exists. bash reads only the first of the
three login files, which is why a `~/.bash_login` can sit there unused for
years. zsh also reads `~/.zshrc` in a login window, so one file is enough for
most people there.

## Common mistakes and safety

- An error in a startup file affects every new window at once. Keep a copy
  before an edit, and test with `zsh -n` or in a `zsh -f` shell first.
- Do not print anything from `~/.zshenv`. Every zsh reads it, including the
  non-interactive ones that `scp` and `rsync` start, and extra output can break
  the transfer. The same rule applies to any file that a non-interactive shell
  reads. Unverified: needs a real remote copy.
- `source ~/.zshrc` in bash, or `source ~/.bash_profile` in zsh, runs syntax the
  other shell does not understand. Use the file for the shell you are in.
- A `PATH` line added on every `source` adds duplicate entries. Read `echo
  "$PATH" | tr ':' '\n'` after a few edits and remove the repeats.
- `PATH="~/bin:$PATH"` does not work, because the tilde stays literal inside
  double quotes. Write `"$HOME/bin:$PATH"`.
- Editing your own startup file with `sudo` creates a file owned by root. Your
  shell may then be unable to write to it or to the history file next to it.
  Edit as yourself.
- Do not put `PATH` only in `~/.zshenv` and then wonder why the order changes.
  `/etc/zprofile` runs later and can rebuild it.
- Aliases belong in an interactive file. A script does not expand aliases, and
  a login only file is not read by every shell you start.
- Keep system files such as `/etc/zshrc` unchanged. A system update can replace
  them, and the change affects every account on the Mac.
- Unverified: the exact file order on a real macOS 14 login. The order above is
  from the zsh manual; a change to `/etc/zprofile` or to a Terminal setting
  could alter the result on your machine. Check with `zsh -l -c 'echo $PATH'`.

## Related commands

- [what a shell is](what-a-shell-is.md) for the difference between login and
  other shells.
- [environment variables and PATH](environment-and-path.md) for the variables
  these files set.
- [aliases and functions](aliases-and-functions.md) for what belongs in
  `~/.zshrc`.
- [prompt and PS1](prompt-and-ps1.md) for the prompt that a startup file often
  sets.
- [bash versus zsh](../bash-vs-zsh.md) for the same comparison in more detail.
- [env](../05-system/env.md) to read the environment a shell ended up with.
- [manual checks](../manual-checks.md) for the checks that need a login session.
