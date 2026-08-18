#!/usr/bin/env bash
# Runs the Aurora top bar and dock over your existing desktop.
# The wallpaper is not loaded; Plasma's stays in place.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export QML_IMPORT_PATH="$ROOT/shell${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"

pgrep -f "quickshell --path $ROOT/shell/desktop.qml" >/dev/null && exit 0

exec quickshell --path "$ROOT/shell/desktop.qml"
