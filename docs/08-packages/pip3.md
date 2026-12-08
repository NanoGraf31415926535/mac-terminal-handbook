# pip3

Install and manage Python packages.

**Checked on:** macOS 14 with zsh, against the pip documentation. Installing
from an index needs a network and writes files, so the install examples are
unverified and listed in [manual checks](../manual-checks.md).

## Syntax

```sh
pip3 install package
python3 -m pip install package
pip3 install -r requirements.txt
```

`pip3` is a small script that calls pip for one particular Python. On a Mac
with several Pythons, the safer form is `python3 -m pip`, because it always
uses the interpreter you named.

## Common commands and options

| Command or option | What it does |
| --- | --- |
| `pip3 --version` | The pip version and the Python it belongs to. |
| `python3 -m pip --version` | The same, for the interpreter you name. |
| `pip3 install name` | Install a package and its dependencies. |
| `pip3 install --user name` | Install for your account only, not for every user. |
| `pip3 install -r requirements.txt` | Install the list in a file. |
| `pip3 install --upgrade name` | Upgrade a package that is already installed. |
| `pip3 list` | What is installed, with versions. |
| `pip3 show name` | Version, location, dependencies and the page for the package. |
| `pip3 freeze` | The installed packages as `name==version` lines. |
| `pip3 uninstall name` | Remove a package. |

## Examples

### 1. Which Python is this pip for

```sh
pip3 --version
python3 -m pip --version
which -a python3
```

The first two lines must name the same Python if `pip3` is the script for that
interpreter. `which -a` prints every `python3` on `PATH`, which is how you find
out that a Homebrew Python and the Apple one are both installed. That mix is the
source of most confusing pip problems.

### 2. Install into a virtual environment

```sh
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install requests
python3 -c 'import requests; print(requests.__version__)'
```

This is the form to use for a project. The package goes into `.venv`, the
import in the last line proves it is reachable, and the system Python is
unchanged. Read [python3 -m venv](python3-venv.md) for the full sequence.

### 3. Install for your account only

```sh
python3 -m pip install --user requests
```

`--user` writes to `~/Library/Python/<version>/lib/python/site-packages`, which
your account owns. That avoids root owned files and leaves the system copy
alone. Many Python builds now refuse this too, and a virtual environment is
still the better choice.

### 4. Record what a project needs

```sh
python3 -m pip freeze > requirements.txt
python3 -m pip install -r requirements.txt
```

`freeze` prints exact versions, so a second machine gets the same ones. It
records everything in the environment, including packages you did not choose,
which is why the freeze belongs to a virtual environment and not to a system
Python.

### 5. Read a package before you trust it

```sh
python3 -m pip show requests
python3 -m pip list --outdated
```

`show` prints the home page, the licence and where the files live. `list
--outdated` prints the packages with a newer release and the current version.
Upgrading everything blindly is how a working project stops starting.

### 6. Remove a package

```sh
python3 -m pip uninstall requests
```

`uninstall` removes the package and asks for confirmation. It does not remove
dependencies that another package still needs, which is correct and can leave
files behind. Deleting the virtual environment and making it again is the clean
way to start over.

## Variations

### macOS (BSD) versus GNU/Linux

pip itself is the same tool on both. What differs is the Python it belongs to:

| Task | macOS | GNU/Linux |
| --- | --- | --- |
| System Python | `/usr/bin/python3` from the command line tools | `/usr/bin/python3` from the distribution |
| Where `--user` installs | `~/Library/Python/<version>/lib/python/site-packages` | `~/.local/lib/python<version>/site-packages` |
| System package manager | Homebrew, no Python packages | `apt` or `dnf`, often with Python packages |
| Refusal to install system wide | Homebrew Python uses the externally managed marker | Most distributions do the same after PEP 668 |

PEP 668 is the rule that a distribution can mark its Python as managed by the
system, and pip then refuses to install outside a virtual environment with an
`externally-managed-environment` error. The error is not a bug: make a virtual
environment instead.

### zsh versus bash

`pip3` is an external program, so the command is the same in both shells. The
shell matters for three things:

- `python3 -m pip install 'requests<3'` needs quotes in both shells, because
  `<` is a redirection otherwise.
- `pip3 freeze > requirements.txt` truncates the file before pip runs. In both
  shells, a failure in pip leaves an empty file. Write to a temporary name and
  move it if that matters.
- An activated virtual environment changes `PATH` through the `activate` script,
  which works in zsh and bash. The prompt marker is set in both.

## Common mistakes and safety

- **`sudo pip3 install`.** This writes root owned files into a system location,
  and the next update from Apple can remove or break them. It also hides which
  Python you installed into. Never run pip with `sudo`.
- **Installing into the system Python.** The Apple Python is used by macOS
  tools. A package that changes a library they need can break them, and a macOS
  update replaces the files anyway. Use a virtual environment.
- **A `pip3` that belongs to another Python.** `pip3 --version` names its
  interpreter. If that is not the `python3` you run, the package is installed
  somewhere you cannot import it from.
- **`python` instead of `python3`.** A fresh Mac has no `python`, only
  `python3`. Guides that use `python` assume an older system or a symlink you
  made yourself.
- **`ImportError` after a successful install.** The import found a different
  copy, a local file with the same name shadows the package, or the install went
  to another interpreter. Check `pip3 show` and `python3 -c 'import sys;
  print(sys.path)'`.
- **`--break-system-packages`.** This flag exists to override the managed
  environment refusal. It does what it says. Use a virtual environment instead.
- **A `requirements.txt` with no versions.** A later install then picks newer
  packages, and the build that worked last month fails. Record versions with
  `freeze`.
- **Packages from an unknown index.** `--index-url` and a copied
  `requirements.txt` can point at any server. Install from the default index, or
  from a mirror you trust.
- **Trusting a name.** A package name that is one letter off can be an unrelated
  project. Read `pip3 show` and the project page before you install.

## Related commands

- [python3 -m venv](python3-venv.md) for the isolated environment that makes
  `pip3 install` safe.
- [brew](brew.md) for the Python that Homebrew installs, and its own refusal to
  install packages system wide.
- [which](../04-search/which.md) to see which `python3` and `pip3` run.
- [xcode-select](xcode-select.md) for the command line tools that provide the
  Apple Python.
- [npm](npm.md) for the same problem in the JavaScript ecosystem.
