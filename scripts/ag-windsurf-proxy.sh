#!/usr/bin/env bash
set -euo pipefail

url="${1:-}"
if [[ -z "$url" ]]; then
  echo "Usage: $0 'windsurf://file/absolute/path[:line[:column]]'" >&2
  exit 64
fi

python3 - "$url" <<'PY'
import os
import re
import subprocess
import sys
import urllib.parse

url = sys.argv[1]
parsed = urllib.parse.urlparse(url)

if parsed.scheme != "windsurf":
    raise SystemExit(f"Unsupported URL scheme '{parsed.scheme}'. Expected 'windsurf'.")

# Codex typically emits windsurf://file/<absolute path>[:line[:column]]
if parsed.netloc == "file":
    raw = parsed.path
else:
    raw = ("/" + parsed.netloc + parsed.path) if parsed.netloc else parsed.path

raw = urllib.parse.unquote(raw)
raw = re.sub(r"^/+", "/", raw)

path = raw
line = None
column = None

match = re.match(r"^(.*?):([0-9]+)(?::([0-9]+))?$", raw)
if match and os.path.isabs(match.group(1)):
    path = match.group(1)
    line = match.group(2)
    column = match.group(3)

if not os.path.isabs(path):
    raise SystemExit(f"Expected absolute file path, got: {path}")

goto_arg = path
if line:
    goto_arg = f"{path}:{line}:{column}" if column else f"{path}:{line}"

app_bin = "/Applications/Antigravity.app/Contents/MacOS/Antigravity"
if not os.path.exists(app_bin):
    # Fallback for non-default installs with PATH configured.
    app_bin = "Antigravity"

commands = [
    [app_bin, "--goto", goto_arg],
    [app_bin, "-g", goto_arg],
    [app_bin, path],
]

last_error = None
for cmd in commands:
    try:
        subprocess.run(cmd, check=True)
        sys.exit(0)
    except (FileNotFoundError, subprocess.CalledProcessError) as exc:
        last_error = exc

raise SystemExit(
    "Failed to launch Antigravity. Tried:\n"
    + "\n".join("  " + " ".join(cmd) for cmd in commands)
    + f"\nLast error: {last_error}"
)
PY
