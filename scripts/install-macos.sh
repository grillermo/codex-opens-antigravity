#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROXY_SOURCE="$ROOT_DIR/scripts/ag-windsurf-proxy.sh"
APPLESCRIPT_SOURCE="$ROOT_DIR/scripts/WindsurfProxy.applescript"

TARGET_PROXY="$HOME/bin/ag-windsurf-proxy.sh"
APP_DIR="${APP_DIR:-$HOME/Applications}"
APP_PATH="$APP_DIR/WindsurfProxy.app"
PLIST_PATH="$APP_PATH/Contents/Info.plist"
CODEX_CONFIG="$HOME/.codex/config.toml"

if [[ ! -f "$PROXY_SOURCE" ]]; then
  echo "Missing proxy script source: $PROXY_SOURCE" >&2
  exit 1
fi

if [[ ! -f "$APPLESCRIPT_SOURCE" ]]; then
  echo "Missing AppleScript source: $APPLESCRIPT_SOURCE" >&2
  exit 1
fi

mkdir -p "$HOME/bin" "$APP_DIR" "$(dirname "$CODEX_CONFIG")"

cp "$PROXY_SOURCE" "$TARGET_PROXY"
chmod +x "$TARGET_PROXY"

touch "$CODEX_CONFIG"
if grep -Eq '^[[:space:]]*file_opener[[:space:]]*=' "$CODEX_CONFIG"; then
  sed -E -i '' 's|^[[:space:]]*file_opener[[:space:]]*=.*$|file_opener = "windsurf"|' "$CODEX_CONFIG"
else
  printf '\nfile_opener = "windsurf"\n' >> "$CODEX_CONFIG"
fi

rm -rf "$APP_PATH"
osacompile -o "$APP_PATH" "$APPLESCRIPT_SOURCE"

/usr/libexec/PlistBuddy -c "Delete :CFBundleURLTypes" "$PLIST_PATH" >/dev/null 2>&1 || true
/usr/libexec/PlistBuddy -c "Add :CFBundleURLTypes array" "$PLIST_PATH"
/usr/libexec/PlistBuddy -c "Add :CFBundleURLTypes:0 dict" "$PLIST_PATH"
/usr/libexec/PlistBuddy -c "Add :CFBundleURLTypes:0:CFBundleURLName string local.windsurf.proxy" "$PLIST_PATH"
/usr/libexec/PlistBuddy -c "Add :CFBundleURLTypes:0:CFBundleURLSchemes array" "$PLIST_PATH"
/usr/libexec/PlistBuddy -c "Add :CFBundleURLTypes:0:CFBundleURLSchemes:0 string windsurf" "$PLIST_PATH"

LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
if [[ -x "$LSREGISTER" ]]; then
  "$LSREGISTER" -f "$APP_PATH" >/dev/null
fi

open "$APP_PATH" >/dev/null

cat <<EOF
Installed Codex -> Antigravity proxy.

Proxy script:
  $TARGET_PROXY

Proxy app:
  $APP_PATH

Codex config updated:
  $CODEX_CONFIG
  file_opener = "windsurf"

Test it with:
  open "windsurf://file$HOME/Desktop/test.py:10"
EOF
