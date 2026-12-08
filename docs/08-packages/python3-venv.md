# python3 -m venv

Make an isolated Python environment for one project.

**Checked on:** macOS 14 with zsh. Creating and using an environment in a
temporary directory is standard Python behaviour; any step that installs from
the network is unverified and listed in
[manual checks](../manual-checks.md).

## Syntax

```sh
python3 -m venv .venv
. .venv/bin/activate
python3 -m venv --clear .venv
```

`venv` is part of Python 3 and needs no separate install. The argument is the
directory to create; `.venv` is the usual name, and the leading dot keeps it out
of a plain `ls`.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `--clear` | Empty the directory first, then create the environment again. |
| `--upgrade` | Update the copy of Python inside an existing environment. |
| `--system-site-packages` | Let the environment also see the packages of the parent Python. |
| `--without-pip` | Do not install pip in the environment. |

The environment itself has no other settings. Its behaviour comes from the
`bin` directory it creates and from the `pyvenv.cfg` file next to it.

## Examples

### 1. Create an environment

```sh
cd ~/Projects/thing
python3 -m venv .venv
ls .venv/bin
```

The directory holds a copy of the interpreter, the `activate` scripts and an
empty `site-packages`. Nothing is installed into the system Python, and the
download, if the system Python needs one, is only the standard library pieces
Python already has.

### 2. Activate it

```sh
. .venv/bin/activate
python3 -c 'import sys; print(sys.prefix)'
```

The prompt gains `(.venv)` and `python3` now means the copy inside the
environment. `sys.prefix` prints the environment path, which is the proof that
the shell uses it. `.` is the POSIX form of `source` and works in zsh and bash.

### 3. Install into it

```sh
python3 -m pip install requests
python3 -m pip freeze > requirements.txt
```

Inside an active environment, `pip` writes to `.venv/lib/.../site-packages`, so
the package is available to this project only. The freeze then records exactly
what this project uses. Unverified: needs a network.

### 4. Leave it

```sh
deactivate
python3 -c 'import sys; print(sys.prefix)'
```

`deactivate` is a shell function that the activate script defines, so it exists
only in a shell that has run the script. The second line prints the system
prefix again, which confirms the environment is out of the way.

### 5. Start over

```sh
python3 -m venv --clear .venv
. .venv/bin/activate
python3 -m pip install -r requirements.txt
```

`--clear` empties the directory and makes a fresh environment in place, which is
the fastest fix for one that has collected a broken package. Deleting `.venv`
and running the plain create command does the same job, and is easier to
remember.

### 6. Keep a test directory clean

```sh
cd "$(mktemp -d)"
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install --upgrade pip
deactivate
cd / && rm -rf "$OLDPWD"
```

Everything, including the environment, is inside a temporary directory that the
last line removes. Use this shape when you want to try a package without
touching a real project.

### 7. Use it from a script without activating

```sh
.venv/bin/python3 -m pip install requests
.venv/bin/python3 script.py
```

Activation only changes `PATH` and a few variables. Naming the interpreter
directly is clearer in a script, and it cannot be left active by mistake in the
shell that runs it. This is the form to use in CI.

## Variations

### macOS (BSD) versus GNU/Linux

`venv` is part of Python and behaves the same on both systems:

| Task | macOS | GNU/Linux |
| --- | --- | --- |
| Create | `python3 -m venv .venv` | `python3 -m venv .venv` |
| Activate | `. .venv/bin/activate` | `. .venv/bin/activate` |
| Interpreter path | `.venv/bin/python3` | `.venv/bin/python3` |
| Extra package needed | none, the Apple Python includes `venv` | some distributions need `python3-venv` first |
| Windows | not applicable | `.venv\Scripts\activate` |

On macOS the Python at `/usr/bin/python3` comes with the command line tools and
includes `venv` and pip. A Homebrew Python also includes it. A Linux
distribution sometimes splits it into a separate package, which is the only
common place where the command fails with `No module named venv`.

### zsh versus bash

The command is the same, and the activate script supports both shells:

- `.` is the portable form; `source` is a bash and zsh builtin with the same
  effect. The activate script prints a reminder if it is run as a program
  instead of sourced.
- In zsh, `setopt auto_cd` or a directory alias can move you out of the project
  without changing the environment. Activation is not tied to a directory, only
  to the shell.
- A new terminal window starts with no environment active, even if the previous
  one was. That is expected.

## Common mistakes and safety

- **Committing `.venv` to git.** It is large, it holds machine specific paths
  and binaries, and `requirements.txt` is what other people need. Add `.venv`
  to `.gitignore`.
- **Forgetting to activate.** Then `pip3 install` writes to the system Python
  and the import fails later. Watch the prompt, or use
  `.venv/bin/python3` explicitly.
- **Activating the wrong environment.** Two shells, two projects, and one
  prompt that says `(.venv)` in both. Use `python3 -c 'import sys;
  print(sys.prefix)'` when you are not sure.
- **Moving the environment folder.** The scripts contain the absolute path of
  the environment, so a moved or renamed directory gives a broken `python3`.
  Delete it and create a new one in the new place.
- **Deleting the Python it was made from.** After a Homebrew upgrade removes a
  Python version, the environment's `python3` is a link to nothing. Recreate the
  environment.
- **`--system-site-packages` by default.** It lets system packages leak into the
  environment, which defeats the isolation you made it for. Use it only when a
  package cannot be installed locally.
- **`sudo` inside an environment.** It does not make an install more reliable,
  and it can leave root owned files in the environment or in the system Python.
- **An environment per shell in a long command.** `python3 -m venv .venv &&
  . .venv/bin/activate` does not work as one line in a script, because the
  activation only lasts for that command. Use the full path instead.
- **Assuming the environment isolates the network or the system.** It isolates
  the import path. A package can still write outside it, and an install script
  runs with your rights.

## Related commands

- [pip3](pip3.md) for the installer that runs inside the environment.
- [xcode-select](xcode-select.md) for the command line tools that provide the
  Apple Python.
- [brew](brew.md) for the Python that Homebrew installs.
- [cd](../01-navigation/cd.md) to get to the project folder before you create
  the environment.
- [git](../13-git/README.md) for the ignore file that keeps `.venv` out of the
  repository.
