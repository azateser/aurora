#!/usr/bin/env bash
# Nested Aurora oturumundan ekran goruntusu alir.
#
# grim calismaz: KWin wlr-screencopy desteklemez.
# ScreenShot2 DBus'i dogrudan cagirmak "NoAuthorized" verir.
# Spectacle nested oturum icinde calisinca ikisini de asiyor.
set -euo pipefail
OUT="${1:-/home/azat/aurora-shot.png}"
# dbus-run-session'in adresi child surecte; KWin'in kendi /proc/environ'i
# exec oncesi degeri gosterdigi icin quickshell'den okuyoruz.
QP=$(ps -eo pid,args | grep "[q]uickshell --path" | awk '{print $1}' | head -1)
[ -z "$QP" ] && { echo "nested oturum calismiyor"; exit 1; }
export DBUS_SESSION_BUS_ADDRESS=$(tr '\0' '\n' < /proc/$QP/environ \
    | grep ^DBUS_SESSION_BUS_ADDRESS= | cut -d= -f2-)
export WAYLAND_DISPLAY=wayland-aurora
export XDG_RUNTIME_DIR=/run/user/1000
rm -f "$OUT"
timeout 20 spectacle -b -n -f -o "$OUT" >/dev/null 2>&1 || true
[ -f "$OUT" ] && identify "$OUT" || { echo "yakalanamadi"; exit 1; }
