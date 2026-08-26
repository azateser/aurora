#!/usr/bin/env bash
# dev.sh gibi ama nested KWin'i AYRI bir DBus oturumunda calistirir,
# boylece org.kde.KWin.ScreenShot2 ana oturumla cakismadan erisilebilir.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export QML_IMPORT_PATH="$ROOT/shell${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
export WAYLAND_DISPLAY_NESTED="wayland-aurora"
export AURORA_SHELL_DIR="$ROOT/shell"
exec dbus-run-session -- kwin_wayland \
    --width 1600 --height 900 \
    --socket "$WAYLAND_DISPLAY_NESTED" \
    --no-lockscreen \
    -- "$ROOT/scripts/_session_once.sh"
