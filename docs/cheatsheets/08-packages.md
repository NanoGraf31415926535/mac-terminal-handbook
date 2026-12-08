# Packages cheatsheet

Installing software on a Mac, grouped by what you are trying to do. Each
command links to the page with the full explanation.

## Homebrew

| Task | Command |
| --- | --- |
| Version and prefix | [`brew`](../08-packages/brew.md) `--version`, `brew --prefix` |
| Install a tool | `brew install jq` |
| Install an application | `brew install --cask firefox` |
| Installed formulas | `brew list` |
| Details and caveats | `brew info jq` |
| Update the catalogue | `brew update` |
| What would upgrade | `brew outdated` |
| Upgrade everything | `brew upgrade` |
| Remove a tool | `brew uninstall jq` |
| Remove old versions | `brew cleanup` |
| Check the setup | `brew doctor` |

## Developer tools

| Task | Command |
| --- | --- |
| Active developer directory | [`xcode-select`](../08-packages/xcode-select.md) `-p` |
| Install the command line tools | `xcode-select --install` |
| Select full Xcode | `sudo xcode-select -s /Applications/Xcode.app` |
| Back to the default | `sudo xcode-select --reset` |
| Accept the licence | `sudo xcodebuild -license accept` |

## Python

| Task | Command |
| --- | --- |
| Which Python and pip | [`pip3`](../08-packages/pip3.md) `--version`, `python3 -m pip --version` |
| New environment | [`python3 -m venv`](../08-packages/python3-venv.md) `.venv` |
| Activate it | `. .venv/bin/activate` |
| Leave it | `deactivate` |
| Install a package | `python3 -m pip install requests` |
| Install from a list | `python3 -m pip install -r requirements.txt` |
| Record versions | `python3 -m pip freeze > requirements.txt` |
| What is installed | `python3 -m pip list` |
| Run without activating | `.venv/bin/python3 script.py` |

## Node and npm

| Task | Command |
| --- | --- |
| Versions | [`npm`](../08-packages/npm.md) `--version`, `node --version` |
| Install a project | `npm install` |
| Add a dependency | `npm install express` |
| Add a dev dependency | `npm install --save-dev jest` |
| Install a global tool | `npm install -g typescript` |
| Exact install for CI | `npm ci` |
| What is out of date | `npm outdated` |
| Global packages | `npm list -g --depth=0` |
| Run a script | `npm run build` |

## Remember

- Never run `sudo` with `brew`, `pip3` or `npm`. Fix the ownership or use a
  virtual environment instead.
- Homebrew is not part of macOS. Nothing installs until it is installed.
- `pip3` and `npm` install into whichever Python or Node they belong to. Check
  with `--version` and `which -a` before you install.
- A virtual environment is a folder. Deleting it removes the packages, and
  `.venv/bin/python3` works without activation.
- `brew install coreutils` adds `gls`, `gsed` and friends. The BSD tools Apple
  ships stay where they are.
- `npm ci` needs a lock file. Commit `package-lock.json` and ignore
  `node_modules`.
- `xcode-select --install` opens a dialog. It needs a desktop and a network.
- `xcode-select -p` is the quick check when a build says it cannot find
  `clang`.

Full details, including the BSD and GNU differences, are on the
[packages category index](../08-packages/README.md).
