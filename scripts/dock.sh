#!/usr/bin/env bash
# Aurora dock'u mevcut masaüstünün üzerinde çalıştırır.
# Duvar kağıdı ve üst bar yüklenmez; Plasma'nınkiler yerinde kalır.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export QML_IMPORT_PATH="$ROOT/shell${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"

# Zaten çalışıyorsa ikinci kopya açma
pgrep -f "quickshell --path $ROOT/shell/dock-only.qml" >/dev/null && exit 0

exec quickshell --path "$ROOT/shell/dock-only.qml"
