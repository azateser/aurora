#!/usr/bin/env bash
# Nested KWin oturumu İÇİNDE çalışan başlatıcı + hot reload izleyicisi.
# Doğrudan çağırma — dev.sh bunu kullanır.
#
# Neden ayrı dosya: kwin_wayland, `--` sonrası komuta argüman
# aktarırken güvenilir değil. Argümansız tek bir script vererek
# bu sorunu tamamen atlıyoruz.
#
# Neden kendi izleyicimiz: bu quickshell paketinde otomatik dosya
# izleme çalışmıyor ve --watch gibi bir bayrak yok. inotify-tools
# bağımlılığı eklemek yerine 0.4sn'lik yoklama yeterli — QML
# dosyaları az sayıda ve küçük.

DIR="$AURORA_SHELL_DIR"
PID=""

# Tüm QML dosyalarının toplam değişiklik imzası
fingerprint() {
    find "$DIR" -name '*.qml' -o -name 'qmldir' 2>/dev/null \
        | sort | xargs stat -c '%n %Y' 2>/dev/null | cksum
}

start() {
    quickshell --path "$DIR" --allow-duplicate &
    PID=$!
}

stop() {
    [[ -n "$PID" ]] && kill "$PID" 2>/dev/null && wait "$PID" 2>/dev/null
}

trap 'stop; exit 0' TERM INT

start
LAST=$(fingerprint)

while true; do
    sleep 0.4
    NOW=$(fingerprint)
    if [[ "$NOW" != "$LAST" ]]; then
        LAST="$NOW"
        echo ">>> değişiklik algılandı, yeniden yükleniyor..."
        stop
        start
    fi
    # quickshell kendi kendine öldüyse (QML hatası vb.) izlemeye devam et
    if ! kill -0 "$PID" 2>/dev/null; then
        sleep 0.6
        start
    fi
done
