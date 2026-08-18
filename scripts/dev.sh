#!/usr/bin/env bash
# Aurora development session.
#
# Does NOT touch your current KDE session. A separate KWin instance
# runs windowed, on its own Wayland socket.
# To stop: close the window or press Ctrl+C here.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SHELL_DIR="$ROOT/shell"

if ! command -v quickshell >/dev/null 2>&1; then
    echo "ERROR: quickshell not found."
    echo "Kur:  paru -S quickshell-git"
    exit 1
fi

# So the Aurora.Design module can be resolved
export QML_IMPORT_PATH="$SHELL_DIR${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"

# Separate socket for the nested KWin so it can't clash with the main session
export WAYLAND_DISPLAY_NESTED="wayland-aurora"

# Eski oturum ve izleyicileri kapat; birikirse birden fazla
# the dock opens at the same time.
# PIDs are filtered one by one so we never kill our own processes.
for pid in $(pgrep -f "aurora/scripts/_session.sh" 2>/dev/null); do
    [ "$pid" != "$$" ] && kill "$pid" 2>/dev/null
done
for pid in $(pgrep -f "kwin_wayland.*wayland-aurora" 2>/dev/null); do
    kill "$pid" 2>/dev/null
done
sleep 0.8

echo "Starting Aurora development session..."
echo "Shell dizini: $SHELL_DIR"
echo "Saving a file reloads the shell automatically."
echo

# Start the nested KWin and run _session.sh inside it.
# --width/--height: test penceresinin boyutu
export AURORA_SHELL_DIR="$SHELL_DIR"

exec kwin_wayland \
    --width 1600 --height 900 \
    --socket "$WAYLAND_DISPLAY_NESTED" \
    --no-lockscreen \
    -- "$ROOT/scripts/_session.sh"
