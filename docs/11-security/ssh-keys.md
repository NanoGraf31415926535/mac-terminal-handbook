# ssh keys

Make a key pair, protect it, put the public half on a server, and let the agent
remember the passphrase.

**Checked on:** written for macOS 14 with zsh. The commands were not run on a Mac in this environment; flags and output come from the macOS 14 manual pages, and anything that needs `sudo`, a signed in keychain, a restart in Recovery mode, a real server or a real Mac is marked unverified and listed in [manual checks](../manual-checks.md).

A key pair is two files. The private key is the secret. The public key, the file
ending in `.pub`, is the half you give away. The server holds the public key in
`~/.ssh/authorized_keys`, and `ssh` proves that you hold the private key without
sending it. Only the public file ever leaves your Mac.

Read this first: never share the private key. Do not paste it into a chat, an
issue, a repository, a web form or a mail. Do not copy it to a server. Do not
print it with `cat`, `echo`, `less` or a pipe, and do not screenshot the window
that shows it. A private key is a password in a file, and a leaked key lets
anyone log in as you wherever its public half is installed. This page never
shows the contents of a private key, and no command here needs it.

## Syntax

```sh
ssh-keygen -t ed25519 -C "you@example.com"
ssh-keygen -lf ~/.ssh/id_ed25519.pub
ssh-keygen -p -f ~/.ssh/id_ed25519
ssh-copy-id -i ~/.ssh/id_ed25519.pub user@host
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
eval "$(ssh-agent -s)"
```

`ssh-keygen` makes and inspects keys. `ssh-copy-id` puts the public key on a
server. `ssh-add` hands the private key to the agent for the session.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-t ed25519` | Choose the key type. Ed25519 is the current default choice for a new key. |
| `-C "text"` | Add a comment, usually your name and machine, to the public key. |
| `-f path` | Write the key to this path. The public key goes next to it with `.pub`. |
| `-l` | Print the fingerprint of a key file. |
| `-lf file.pub` | Print the fingerprint of a public key. This reads the public half only. |
| `-p -f key` | Change the passphrase of an existing private key. |
| `-F host` | Search `known_hosts` for a host. |
| `ssh-copy-id -i key.pub` | Install this public key in the remote `authorized_keys`. |
| `--apple-use-keychain` | With `ssh-add`, save the passphrase in the login keychain. |
| `ssh-add -l` | List the keys the agent holds, with their fingerprints. |
| `ssh-add -d key` | Remove one key from the agent. |
| `ssh-add -D` | Remove every key from the agent. |

`--apple-use-keychain` is in the `ssh-add` that Apple ships. Releases before
macOS 12 Monterey used `-K` for the same job, and `-A` to load the keychain.
Unverified: whether `-K` still works on macOS 14 with a warning.

## Examples

### 1. Make a key with a passphrase

```sh
ssh-keygen -t ed25519 -C "you@example.com"
```

`ssh-keygen` asks three questions. First, where to save the key; press Return to
accept `~/.ssh/id_ed25519`. Second and third, a passphrase and the same
passphrase again. The passphrase is not echoed, and no asterisks appear. The
result is two files: `~/.ssh/id_ed25519` (private) and `~/.ssh/id_ed25519.pub`
(public).

`ssh-keygen` refuses to overwrite an existing key and asks for another path
instead, which is the behaviour you want. If it offers to overwrite, you have
run it twice; stop and keep the key you have.

Unverified: the exact prompts, because they need a person at a keyboard.

A passphrase is not optional here. An empty passphrase makes the key a password
in a file, and anyone who copies the file can log in as you.

### 2. Read the fingerprint of the public half

```sh
ssh-keygen -lf ~/.ssh/id_ed25519.pub
```

The output is a bit count, a fingerprint and the comment, for example:

```text
256 SHA256:AbCdEf... you@example.com (ED25519)
```

This is the value to compare when a server shows you a key fingerprint, and the
value to check when you are not sure which key is which. The command reads the
public file, so it is safe to run and safe to share the result.

To copy the public key into a chat with a server administrator, use the public
file only:

```sh
pbcopy < ~/.ssh/id_ed25519.pub
```

That reads the `.pub` file. Replace `pbcopy` with `xclip -selection clipboard` on
Linux. Never run the same command on the file without `.pub`.

### 3. The permissions ssh requires

```sh
cd "$(mktemp -d)"
printf 'stand-in file, not a real key\n' > id_test
chmod 644 id_test
ls -l id_test
chmod 600 id_test
ls -l id_test
```

Every line runs inside a directory made with `mktemp -d`, so no real key is
touched. The mode goes from `-rw-r--r--` to `-rw-------`. The stand-in file is
there to show the two modes; it is not a key, and no key is printed.

`ssh` requires these modes:

| Path | Mode | Why |
| --- | --- | --- |
| `~/.ssh` | `700` | Only you can enter or list the folder. |
| `~/.ssh/id_ed25519` | `600` | Only you can read the private key. |
| `~/.ssh/id_ed25519.pub` | `644` | Anyone can read the public key. |
| `~/.ssh/authorized_keys` | `600` | Only you can add or change your authorised keys. |
| `~/.ssh/config` | `600` | The file names your hosts and key paths. |

Apply them with:

```sh
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub
chmod 600 ~/.ssh/authorized_keys
chmod 600 ~/.ssh/config
```

If a key is too open, `ssh` refuses it with a message that names the file and
its mode, for example `Permissions 0644 for '...' are too open`. The fix is
`chmod 600` on that key. Do not answer it with `chmod 777`, and do not answer it
with `sudo`, which only makes a root owned key that you cannot read later.

### 4. Put the public key on a server

```sh
ssh-copy-id -i ~/.ssh/id_ed25519.pub user@host
```

`ssh-copy-id` logs in with your normal method, creates `~/.ssh` if needed,
appends the public key to `authorized_keys`, and sets the modes. It asks for the
remote account password once. It sends only the `.pub` file.

Recent macOS releases ship it at `/usr/bin/ssh-copy-id`. Check with
`command -v ssh-copy-id` before you rely on it. Unverified: whether your release
has the command, and the exact messages it prints.

If the command is missing, the manual form does the same job:

```sh
ssh user@host 'mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys' < ~/.ssh/id_ed25519.pub
```

The `cat` here runs on the remote machine and appends its standard input, which
is the public file your shell redirects into `ssh`. The private key stays on
your Mac. Unverified: needs a real server account and a password or an existing
key.

Then test the key, and watch for the passphrase prompt:

```sh
ssh -i ~/.ssh/id_ed25519 user@host 'printf "key login works\n"'
```

### 5. Let the agent remember the passphrase

```sh
eval "$(ssh-agent -s)"
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
ssh-add -l
```

The first line starts an agent in this shell and sets the two environment
variables `ssh` needs to find it. The second hands the key to the agent and asks
for the passphrase once; with `--apple-use-keychain` the passphrase also goes
into your login keychain, so the next Terminal window can load it without a
prompt. The third line lists what the agent holds, with fingerprints.

```sh
ssh-add -d ~/.ssh/id_ed25519
ssh-add -D
```

The first removes one key from the agent. The second removes every key, which
signs you out of every server that used the agent until you add them again. Use
`-d` unless you mean `-D`. Neither command deletes a key file, and neither
changes the keychain item by itself.

Unverified: the keychain step needs a signed in user with an unlocked login
keychain, so it is listed in [manual checks](../manual-checks.md).

### 6. A host block in the ssh config

```sh
mkdir -p ~/.ssh
chmod 700 ~/.ssh
```

Add this block to `~/.ssh/config`, then `chmod 600 ~/.ssh/config`:

```text
Host example
  HostName example.com
  User yourname
  IdentityFile ~/.ssh/id_ed25519
  AddKeysToAgent yes
  UseKeychain yes
```

After that, `ssh example` uses the key and asks the agent for it. `UseKeychain`
is an Apple addition to `ssh`, and it is unknown to the `ssh` on Linux, which
stops with `Bad configuration option: usekeychain` if the same file is copied
there. Unverified: `UseKeychain` on macOS 14 with a signed in keychain.

## Variations

### macOS (BSD) versus GNU/Linux

The key format and the commands are the same, because both systems use OpenSSH.
The differences are in the keychain and in the agent.

| Task | macOS | GNU/Linux |
| --- | --- | --- |
| Make a key | `ssh-keygen -t ed25519` | `ssh-keygen -t ed25519` |
| Install the public key | `ssh-copy-id -i key.pub host` | `ssh-copy-id -i key.pub host` |
| Save the passphrase | `ssh-add --apple-use-keychain` | no keychain flag, use the agent or a keyring |
| Load keys at login | launchd, or `AddKeysToAgent` | `ssh-agent` from the session or a desktop keyring |
| Config option for the keychain | `UseKeychain yes` | not understood, remove it |

A `~/.ssh/config` that works on both needs the Apple only lines removed, or
wrapped so that the other `ssh` ignores them. A key pair moves between the two
systems without conversion, and permissions matter on both.

### zsh versus bash

`ssh-keygen`, `ssh-copy-id` and `ssh-add` are programs, so the shells pass the
same arguments. Three points matter:

- `eval "$(ssh-agent -s)"` needs the double quotes and the `eval`. Without
  `eval`, the shell prints the variable assignments instead of setting them, and
  `ssh-add` then cannot find the agent.
- The agent lives with the shell that started it. A new Terminal window starts a
  new shell, so either add the two lines to `~/.zshrc` or rely on
  `AddKeysToAgent` and the keychain.
- An unmatched glob differs. `ls -l ~/.ssh/id_*` in a new account, before any
  key exists, stops in zsh with `no matches found` and passes the pattern to
  `ls` in bash. That error is normal on a fresh account.

## Common mistakes and safety

- **Sharing the private key.** It is the one thing on this page that must never
  leave the Mac. Share the `.pub` file, which is public by design. If you are
  not sure which file you have, look at the name: no `.pub` means private.
- **A key with no passphrase.** The file is then the whole secret. Anyone who
  copies it can log in as you. Give an existing key a passphrase with
  `ssh-keygen -p -f ~/.ssh/id_ed25519`.
- **`chmod 777` or `sudo chmod` to fix a permissions error.** 777 lets every
  account read the private key. `sudo` makes it root owned, and `ssh` run as you
  then cannot read it. Use `chmod 600` on the key and `chmod 700` on `~/.ssh`.
- **Copying a private key to a server.** The server needs the public key in
  `authorized_keys`, nothing else. A private key on a shared server is a key you
  no longer control.
- **Pasting a key into a chat to ask for help.** Paste the output of
  `ssh -v user@host` and the fingerprint from `ssh-keygen -lf`, never the key.
  Read the output before you send it, because verbose output can name your
  files.
- **Putting keys in a repository or an unencrypted backup.** A `.gitignore`
  entry for `id_*` helps only if the key was never added. Keep a backup in a
  place that is encrypted and private, and treat that backup as a secret.
- **`ssh-add -D` when you meant `-d`.** It removes every identity, including the
  ones a build or a deploy needs, and the next command fails with a permission
  error that looks like a server problem.
- **Ignoring a changed host key.** The warning about a changed host key is a
  separate check from the key pair, and it is serious. Read
  [ssh](../06-networking/ssh.md) before you remove the old entry.
- **Reusing one key everywhere.** A key per purpose, or at least per important
  server, limits the damage when one is lost. Remove a lost key from every
  `authorized_keys` file, then make a new pair and install it.
- **Unverified steps.** Every command that needs a real server, a keychain
  prompt or a person at the keyboard is marked unverified here and listed in
  [manual checks](../manual-checks.md).

## Related commands

- [ssh](../06-networking/ssh.md) for the connection that uses the key.
- [scp](../06-networking/scp.md) and [sftp](../06-networking/sftp.md) for file
  transfer over the same key.
- [chmod](../02-files/chmod.md) for the mode that `ssh` checks.
- [security](../09-macos-tools/security.md) for the keychain that can hold the
  passphrase.
- [codesign](codesign.md) for the keychain identity that signs code, which is a
  different thing from an SSH key.
- [Security](README.md), the category index, for the other pages in this
  group.
- [manual checks](../manual-checks.md) for the checks that need a real server.
- [Alphabetical index](../index.md) for the rest of the handbook.
