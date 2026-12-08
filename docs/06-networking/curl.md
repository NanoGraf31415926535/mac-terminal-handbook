# curl

Transfer data from or to a URL, most often to fetch a web page or call an API.

**Checked on:** macOS 14 with zsh. The examples need network access, so the tests skip them and the page is listed in [manual checks](../manual-checks.md). Anything that could not be verified is marked unverified.

## Syntax

```sh
curl [options] URL
curl [options] URL1 URL2 ...
```

With no output option, `curl` writes the response body to standard output. The
progress meter goes to standard error, so it does not mix with the body when
you redirect one but not the other.

## Common flags and options

| Flag | What it does |
| --- | --- |
| `-I` | Send a HEAD request and print only the response headers. |
| `-L` | Follow redirects. Without it, a 301 or 302 is printed as it is. |
| `-o file` | Write the body to this file. |
| `-O` | Write the body to a file named after the remote file. |
| `-s` | Silent: no progress meter and no error text. |
| `-S` | With `-s`, still print error messages. |
| `-v` | Verbose: show the request, the response headers and the TLS details. |
| `-X method` | Use this HTTP method, such as `POST`, `PUT` or `DELETE`. |
| `-d data` | Send a request body. Implies `POST` unless `-X` says otherwise. |
| `-H header` | Add a request header, for example `-H 'Accept: application/json'`. |
| `--fail` | Return an error for HTTP 400 and above instead of printing the page. |
| `-w format` | Print information after the transfer, such as the status code. |
| `--max-time seconds` | Give up after this many seconds in total. |
| `-k` | Skip certificate verification. Use only for a test you control. |

The option letters are the same on macOS and on Linux, because `curl` is the
same upstream project. What differs is the build: Apple's `curl` uses the TLS
library that ships with macOS, and a Homebrew build may use OpenSSL and support
a different set of protocols. `curl --version` lists what your binary has.

## Examples

### 1. The headers only

```sh
curl -I https://example.com
```

```text
HTTP/2 200
content-type: text/html; charset=UTF-8
...
```

`-I` sends a HEAD request. Not every server answers HEAD, so a 405 here does
not mean the page is broken. Use `-s -o /dev/null -w '%{http_code}\n'` when you
only need the status and the server does not support HEAD.

### 2. Fetch a page quietly

```sh
curl -s https://example.com | head -n 5
```

`-s` removes the progress meter so the output is only the page. Piping to
`head` stops reading early, which can make `curl` report a broken pipe; that is
normal and harmless for a display command.

### 3. Save the response

```sh
curl -o example.html https://example.com
curl -O https://example.com/files/report.pdf
```

`-o` chooses the local name. `-O` uses the last part of the URL as the name.
`-O` writes into the current directory, so run it where you want the file to
appear, and check the name before you overwrite something.

### 4. Follow redirects and fail on errors

```sh
curl -L --fail -o page.html https://example.com/old-address
```

`-L` follows the redirect chain, and `--fail` makes an HTTP error exit non zero
instead of saving the error page as if it were the document. Without
`--fail`, `curl` exits 0 for a 404 and writes the error page to the file.

### 5. Call an API with a body and a header

```sh
curl -sS -X POST \
  -H 'Content-Type: application/json' \
  -d '{"name":"Ada"}' \
  https://api.example.com/people
```

`-X POST` sets the method, `-H` sets the content type, and `-d` supplies the
body. `-sS` hides the progress meter but keeps error messages, which is the
usual pair for a script. The backslashes continue the command on the next
line.

### 6. A status and timing check

```sh
curl -sS -o /dev/null -w '%{http_code} %{time_total}\n' --max-time 10 https://example.com
```

`-o /dev/null` throws the body away, `-w` prints the status code and the total
time, and `--max-time` stops a hung connection from waiting forever. The
`\n` is interpreted by `curl`, not by the shell, so keep it inside the single
quotes.

## Variations

### macOS versus GNU/Linux

`curl` is not a BSD or GNU tool in the way that `sed` is. It is the same
program on both systems, so the flags in this page work on Linux too. The
differences come from the build and the version:

| Task | macOS | Linux |
| --- | --- | --- |
| Check the build | `curl --version` | `curl --version` |
| TLS library | Apple's own, listed in `--version` | often OpenSSL or GnuTLS |
| Default CA file | the system keychain | distribution specific |
| Newer flags | depends on the shipped version | depends on the distribution |

A flag added in a recent `curl` may be missing from the Apple build. Check
`curl --version` and `man curl` on the machine before you depend on it.

### zsh versus bash

The URL is the part the shell interferes with. `?`, `&`, `[` and `]` are special
in zsh, and an unquoted URL with `&` puts the command in the background at the
wrong place. Quote every URL that contains a query string:

```sh
curl -s 'https://example.com/search?q=terminal&page=2'
```

The `-w` format string also needs quotes in both shells. zsh treats an unmatched
`[` in a glob as an error, while bash passes it through, so single quotes are
the portable choice.

## Common mistakes and safety

- `curl -k` turns off certificate checking and makes an interception
  undetectable. Do not use it against a real service, and never in a script
  that handles credentials.
- Pasting a token into a command puts it in your shell history. Prefer a
  variable read from a file or an environment variable that is not recorded,
  and remember that the token is still visible in the process list.
- `curl -O` can overwrite a file with the same name in the current directory.
  Look at the name first, or use `-o` with a name you choose.
- Without `--fail`, a 404 or a 500 is a successful transfer as far as `curl` is
  concerned. Use `--fail` when the content matters.
- `-d` sets the method to POST and adds the content type
  `application/x-www-form-urlencoded`. Sending JSON without `-H` gives the
  server the wrong content type, which is a common cause of a 400 response.
- `-I` sends HEAD. A server can answer it differently from GET, so a status
  from `-I` is not always the status a browser would see.
- Downloading and running a script from the internet is a decision, not a
  command. Read it first, or check its signature, before you run it.

## Related commands

- [nc](nc.md) to test a TCP port without HTTP.
- [ping](ping.md) and [traceroute](traceroute.md) when the host does not answer.
- [dig](dig.md) and [host](host.md) to check the name before the request.
- [scp](scp.md) and [sftp](sftp.md) to copy files instead of fetching them.
- [tcpdump](tcpdump.md) to see the traffic when `-v` is not enough.
