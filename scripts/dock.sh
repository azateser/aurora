#!/usr/bin/env bash
# Runs the Aurora dock over your existing desktop.
# Wallpaper and top bar are not loaded; Plasma's stay in place.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export QML_IMPORT_PATH="$ROOT/shell${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"

# Don't start a second copy if already running
pgrep -f "quickshell --path $ROOT/shell/dock-only.qml" >/dev/null && exit 0

exec quickshell --path "$ROOT/shell/dock-only.qml"
