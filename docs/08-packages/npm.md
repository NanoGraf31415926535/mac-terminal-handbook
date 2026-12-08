# npm

Install and manage JavaScript packages.

**Checked on:** macOS 14 with zsh, against the npm documentation. Node.js is not
part of macOS, so every command here is unverified and listed in
[manual checks](../manual-checks.md). Run `npm --version` first.

## Syntax

```sh
npm install
npm install package
npm install --save-dev package
npm install -g package
```

With no package name, `npm install` reads `package.json` in the current
directory and installs what it lists. That is the form a project expects.

## Common commands and options

| Command or option | What it does |
| --- | --- |
| `npm --version` | The npm version. `node --version` prints the runtime. |
| `npm install` | Install the dependencies from `package.json`. |
| `npm install name` | Add a package to the project and to `package.json`. |
| `npm install --save-dev name` | Add a package that is only needed for development. |
| `npm install -g name` | Install a command line tool for the whole machine. |
| `npm uninstall name` | Remove a package from the project. |
| `npm list --depth=0` | The packages this project has, without the tree. |
| `npm list -g --depth=0` | The global packages. |
| `npm outdated` | Packages with a newer version than the one in use. |
| `npm update` | Update the packages within what `package.json` allows. |
| `npm ci` | A clean install from `package-lock.json`, for CI. |
| `npm run script` | Run a script from the `scripts` block. |
| `npm config get prefix` | Where global packages are installed. |

## Examples

### 1. Check the toolchain

```sh
node --version
npm --version
npm config get prefix
```

Node and npm ship together. The prefix is where `npm install -g` writes: the
Homebrew prefix on a Homebrew Node, `/usr/local` on a Node from the official
installer. That path must be on `PATH` before a global command runs by name.
Unverified: needs Node.

### 2. Install a project

```sh
cd ~/Projects/site
npm install
npm run build
```

The first line reads `package.json` and writes `node_modules` next to it. The
second runs the build script that the project defines. Run these from the folder
that holds `package.json`, not from your home folder. Unverified: needs Node and
a network.

### 3. Add a dependency

```sh
npm install express
npm install --save-dev jest
```

Both write an entry in `package.json` and install the package. The first form
goes into `dependencies`, which a program needs at run time; the second goes
into `devDependencies`, which is for tests, linters and build tools that a
deployment does not need. Unverified: needs Node and a network.

### 4. Install a command line tool

```sh
npm install -g typescript
tsc --version
```

`-g` installs to the prefix and puts the command on `PATH` for the whole
machine. Use it for a tool you run in any folder, not for a project
dependency. If `tsc` is not found, the prefix is not on `PATH`; `npm config get
prefix` tells you which directory to add. Unverified: needs Node and a network.

### 5. Reproduce a build exactly

```sh
npm ci
```

`npm ci` deletes `node_modules`, then installs exactly the versions in
`package-lock.json`, and fails if the lock file and `package.json` disagree.
That is what a build server should run. It is faster and stricter than
`npm install`. Unverified: needs Node, a lock file and a network.

### 6. See what is out of date

```sh
npm outdated
npm update
```

`outdated` prints the current version, the wanted version that
`package.json` allows, and the latest released version. `update` only moves
within what `package.json` allows, so a major version stays put. Read the table
before you change version ranges. Unverified: needs Node and a network.

### 7. Look at the global list

```sh
npm list -g --depth=0
```

Global packages are easy to forget and they survive a project being deleted.
This lists them without the dependency tree, which is the readable form. Remove
one with `npm uninstall -g name` when you no longer need it.

## Variations

### macOS (BSD) versus GNU/Linux

npm behaves the same on both. The differences are packaging and paths:

| Task | macOS | GNU/Linux |
| --- | --- | --- |
| How Node is installed | Homebrew, the official installer, or `nvm` | distribution package or `nvm` |
| Global prefix | `/opt/homebrew` on Apple silicon, `/usr/local` from the installer | `/usr/local` or `/usr/lib/node_modules` |
| System package manager | Homebrew | `apt`, `dnf`, and so on |
| Permission to install globally | your account owns the Homebrew prefix | often needs `sudo`, which is the problem |

Node is not part of macOS. Do not assume `npm` exists on a fresh Mac.

### zsh versus bash

`npm` is an external program, so the command is the same in both shells. Points
that matter:

- Global commands are found through `PATH`. In zsh the Homebrew prefix is added
  in `~/.zprofile`; bash reads `~/.bash_profile`. If you switch shell, the
  installed command can disappear from the prompt while the files stay.
- `npm install` in a folder with a space in its name works, but quote the path
  when you `cd` there first.
- An `npm` script runs with `sh`, not with your interactive shell, so an alias
  or a zsh function you rely on is not there. Put the command itself in the
  script.

## Common mistakes and safety

- **`sudo npm install -g`.** This is the classic mistake. It writes root owned
  files into the prefix, and later a plain `npm install -g` fails with a
  permission error. Fix the prefix ownership rather than adding `sudo`, or use
  a version manager that installs under your home folder.
- **Running `npm install` in the wrong folder.** Without a `package.json` it
  creates one, or installs nothing and writes a lock file in a directory you did
  not mean. Check `pwd` and `ls package.json` first.
- **Committing `node_modules`.** It is large, it is machine specific, and the
  lock file is what belongs in version control. Add `node_modules` to
  `.gitignore`. See [git](../13-git/README.md) for ignore files.
- **`npm install` on a build server.** Without a lock file it can resolve newer
  versions than the machine that worked. Use `npm ci` and commit the lock file.
- **Upgrading a major version by hand.** `npm install name@latest` jumps to the
  newest major release, which can change its API. Read the release notes, or
  stay within the range that `npm update` allows.
- **`npm update` and `npm outdated` confused.** `outdated` only reports;
  `update` changes files. Run the report first.
- **Global and local copies of the same tool.** `tsc`, `eslint` or `jest` can be
  installed in both places, and the one that runs depends on `PATH` and on the
  script that calls it. Project scripts should use the local copy.
- **An install script from an untrusted package.** npm runs package install
  scripts with your account's rights. Read what a package does, and prefer the
  default registry.
- **Deleting the prefix.** `rm -rf` on the Node install directory removes every
  global package. Use `npm uninstall -g` for one package, and the package
  manager for the runtime.

## Related commands

- [pip3](pip3.md) for the same pattern in Python, and the same reason to avoid
  `sudo`.
- [brew](brew.md) to install Node, and to see where the global prefix is.
- [python3 -m venv](python3-venv.md) for the Python equivalent of a project
  local install.
- [which](../04-search/which.md) to see which copy of a global command runs.
- [df](../07-disk/df.md) because `node_modules` folders add up quickly.
