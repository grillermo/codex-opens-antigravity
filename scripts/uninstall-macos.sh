#!/usr/bin/env bash
set -euo pipefail

TARGET_PROXY="$HOME/bin/ag-windsurf-proxy.sh"
APP_DIR="${APP_DIR:-$HOME/Applications}"
APP_PATH="$APP_DIR/WindsurfProxy.app"

rm -f "$TARGET_PROXY"
rm -rf "$APP_PATH"

cat <<EOF
Removed:
  $TARGET_PROXY
  $APP_PATH

If needed, manually update:
  ~/.codex/config.toml
EOF
