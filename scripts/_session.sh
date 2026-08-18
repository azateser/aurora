#!/usr/bin/env bash
# Launcher + hot-reload watcher that runs INSIDE the nested KWin session.
# Don't call directly - dev.sh uses this.
#
# Why a separate file: kwin_wayland is unreliable when passing arguments
# to the command after `--`. Handing it a single argument-less script
# sidesteps the problem entirely.
#
# Neden kendi izleyicimiz: bu quickshell paketinde otomatik dosya
# watching doesn't work and there is no --watch style flag.

DIR="$AURORA_SHELL_DIR"
PID=""

fingerprint() {
    find "$DIR" -name '*.qml' -o -name 'qmldir' 2>/dev/null \
        | sort | xargs stat -c '%n %Y' 2>/dev/null | cksum
}

# Kills every quickshell process from this session. If old copies pile up
# you end up with more than one dock on screen.
kill_all() {
    for p in $(pgrep -f "quickshell --path $DIR" 2>/dev/null); do
        kill "$p" 2>/dev/null
    done
    # Wait for them to exit
    for _ in 1 2 3 4 5 6 7 8 9 10; do
        pgrep -f "quickshell --path $DIR" >/dev/null 2>&1 || break
        sleep 0.1
    done
    for p in $(pgrep -f "quickshell --path $DIR" 2>/dev/null); do
        kill -9 "$p" 2>/dev/null
    done
    PID=""
}

start() {
    kill_all
    quickshell --path "$DIR" --allow-duplicate &
    PID=$!
}

trap 'kill_all; exit 0' TERM INT EXIT

start
LAST=$(fingerprint)

while true; do
    sleep 0.4

    NOW=$(fingerprint)
    if [[ "$NOW" != "$LAST" ]]; then
        LAST="$NOW"
        echo ">>> change detected, reloading..."
        start
        continue
    fi

    # Restart if it crashed (only when it really died)
    if [[ -n "$PID" ]] && ! kill -0 "$PID" 2>/dev/null; then
        sleep 0.5
        start
    fi
done
