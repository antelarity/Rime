#!/usr/bin/env python3
import json
import pathlib
import select
import subprocess
import sys
import time

TIMEOUT = 30
SEVERITIES = {1: "error", 2: "warning", 3: "info", 4: "hint"}


def repo_root():
    here = pathlib.Path(__file__).resolve().parent.parent
    try:
        out = subprocess.check_output(
            ["git", "-C", str(here), "rev-parse", "--show-toplevel"], text=True
        )
        return pathlib.Path(out.strip())
    except subprocess.CalledProcessError:
        return here


def collect_paths(root, args):
    if not args:
        out = subprocess.check_output(
            ["git", "-C", str(root), "ls-files", "-z", "*.nix"]
        )
        return [root / p for p in out.decode().split("\0") if p]
    files = []
    for arg in args:
        path = pathlib.Path(arg).resolve()
        if path.is_dir():
            files.extend(sorted(path.rglob("*.nix")))
        else:
            files.append(path)
    return files


def send(proc, message):
    body = json.dumps(message).encode()
    proc.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
    proc.stdin.flush()


def recv(proc, timeout):
    if timeout <= 0 or not select.select([proc.stdout], [], [], timeout)[0]:
        return None
    headers = {}
    while True:
        line = proc.stdout.readline()
        if line in (b"\r\n", b"\n"):
            break
        if not line:
            return None
        key, value = line.decode().split(":", 1)
        headers[key.strip().lower()] = value.strip()
    return json.loads(proc.stdout.read(int(headers["content-length"])))


def main():
    root = repo_root()
    files = collect_paths(root, sys.argv[1:])
    if not files:
        print("no nix files", file=sys.stderr)
        return 0

    proc = subprocess.Popen(
        ["nixd"],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
    )
    try:
        send(
            proc,
            {
                "jsonrpc": "2.0",
                "id": 1,
                "method": "initialize",
                "params": {
                    "processId": None,
                    "rootUri": root.as_uri(),
                    "capabilities": {"textDocument": {"publishDiagnostics": {}}},
                },
            },
        )
        deadline = time.time() + TIMEOUT
        while True:
            message = recv(proc, deadline - time.time())
            if message is None:
                return 1
            if message.get("id") == 1:
                break

        send(proc, {"jsonrpc": "2.0", "method": "initialized", "params": {}})
        uris = {}
        for path in files:
            uri = path.as_uri()
            uris[uri] = path
            send(
                proc,
                {
                    "jsonrpc": "2.0",
                    "method": "textDocument/didOpen",
                    "params": {
                        "textDocument": {
                            "uri": uri,
                            "languageId": "nix",
                            "version": 1,
                            "text": path.read_text(),
                        }
                    },
                },
            )

        diagnostics = {}
        deadline = time.time() + TIMEOUT
        while len(diagnostics) < len(uris):
            message = recv(proc, deadline - time.time())
            if message is None:
                break
            if message.get("method") == "textDocument/publishDiagnostics":
                diagnostics[message["params"]["uri"]] = message["params"][
                    "diagnostics"
                ]

        rows = []
        for uri, items in diagnostics.items():
            path = uris[uri]
            try:
                display = str(path.relative_to(root))
            except ValueError:
                display = str(path)
            for diag in items:
                start = diag["range"]["start"]
                severity = SEVERITIES.get(diag.get("severity", 2), "warning")
                code = diag.get("code")
                text = (
                    f"{display}:{start['line'] + 1}:{start['character'] + 1}: "
                    f"{severity}"
                    + (f" {code}" if code else "")
                    + f": {diag['message']}"
                )
                rows.append((display, start["line"] + 1, start["character"] + 1, text))
        rows.sort()
        for row in rows:
            print(row[3])
        return 1 if rows else 0
    finally:
        proc.kill()
        proc.wait()


if __name__ == "__main__":
    sys.exit(main())
