#!/usr/bin/env bash
# Nested KWin oturumu İÇİNDE çalışan başlatıcı + hot reload izleyicisi.
# Doğrudan çağırma — dev.sh bunu kullanır.
#
# Neden ayrı dosya: kwin_wayland, `--` sonrası komuta argüman
# aktarırken güvenilir değil. Argümansız tek bir script vererek
# bu sorunu tamamen atlıyoruz.
#
# Neden kendi izleyicimiz: bu quickshell paketinde otomatik dosya
# izleme çalışmıyor ve --watch gibi bir bayrak yok.

DIR="$AURORA_SHELL_DIR"
PID=""

fingerprint() {
    find "$DIR" -name '*.qml' -o -name 'qmldir' 2>/dev/null \
        | sort | xargs stat -c '%n %Y' 2>/dev/null | cksum
}

# Bu oturuma ait tüm quickshell süreçlerini kapatır. Eski kopyalar
# birikirse ekranda birden fazla dock görünür.
kill_all() {
    for p in $(pgrep -f "quickshell --path $DIR" 2>/dev/null); do
        kill "$p" 2>/dev/null
    done
    # Ölmelerini bekle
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
        echo ">>> değişiklik algılandı, yeniden yükleniyor..."
        start
        continue
    fi

    # Çöktüyse yeniden başlat (yalnızca gerçekten ölmüşse)
    if [[ -n "$PID" ]] && ! kill -0 "$PID" 2>/dev/null; then
        sleep 0.5
        start
    fi
done
