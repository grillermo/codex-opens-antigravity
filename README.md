# codex-opens-antigravity

Open file links from Codex in Antigravity on macOS.

Codex does not currently support `antigravity` as a direct `file_opener` value.  
This repo implements the workaround from the shared conversation: configure Codex to emit `windsurf://` links, then register a local macOS proxy app that forwards those links to Antigravity.

## What this repository includes

- `scripts/ag-windsurf-proxy.sh`: URL parser and Antigravity launcher.
- `scripts/WindsurfProxy.applescript`: macOS URL handler app source.
- `scripts/install-macos.sh`: installs everything and updates Codex config.
- `scripts/uninstall-macos.sh`: removes the proxy app and script.

## Requirements

- macOS
- `python3`
- Antigravity installed at `/Applications/Antigravity.app` (or available in `PATH`)
- Codex config file at `~/.codex/config.toml` (created automatically if missing)

## Quick Start

```bash
git clone https://github.com/<YOUR_GH_USERNAME>/codex-opens-antigravity.git
cd codex-opens-antigravity
chmod +x scripts/install-macos.sh scripts/ag-windsurf-proxy.sh
./scripts/install-macos.sh
```

What the installer does:

1. Copies proxy script to `~/bin/ag-windsurf-proxy.sh`.
2. Sets `file_opener = "windsurf"` in `~/.codex/config.toml`.
3. Builds `~/Applications/WindsurfProxy.app` from AppleScript.
4. Registers `windsurf://` URL scheme to that app.
5. Refreshes Launch Services and opens the app once.

## Verify It Works

```bash
open "windsurf://file$HOME/Desktop/test.py:10"
```

Expected behavior:

- Antigravity opens `~/Desktop/test.py`
- Cursor jumps to line 10 (or closest supported behavior for your build)

## How It Works

`scripts/ag-windsurf-proxy.sh` accepts URLs like:

- `windsurf://file/Users/you/project/app.py:42`
- `windsurf://file//Users/you/project/app.py:42:7`

Then it:

1. Normalizes the URL to an absolute path.
2. Extracts optional line/column.
3. Calls Antigravity binary directly (`.../Contents/MacOS/Antigravity`) using `--goto`.
4. Falls back to `-g` then plain file open if needed.

Direct binary invocation avoids the macOS `open -a` behavior that can fail when the app is already running.

## Troubleshooting

- Confirm Codex setting:
  - `grep -n 'file_opener' ~/.codex/config.toml`
- Re-register URL handler:
  - `./scripts/install-macos.sh`
- Test scheme manually:
  - `open "windsurf://file$HOME/Desktop/test.py:10"`
- If your Antigravity binary lives elsewhere:
  - edit `scripts/ag-windsurf-proxy.sh` and set `app_bin` to the correct path.

## Uninstall

```bash
chmod +x scripts/uninstall-macos.sh
./scripts/uninstall-macos.sh
```

Note: uninstall does not remove `file_opener = "windsurf"` from Codex config.  
You can change it manually in `~/.codex/config.toml`.

## License

MIT. See [LICENSE](LICENSE).
