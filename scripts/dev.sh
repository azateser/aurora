#!/usr/bin/env bash
# Aurora geliştirme oturumu.
#
# Mevcut KDE oturumunu HİÇ etkilemez. Ayrı bir KWin örneği,
# pencere içinde, kendi Wayland soketiyle çalışır.
# Kapatmak için: pencereyi kapat veya bu terminalde Ctrl+C.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SHELL_DIR="$ROOT/shell"

if ! command -v quickshell >/dev/null 2>&1; then
    echo "HATA: quickshell bulunamadı."
    echo "Kur:  paru -S quickshell-git"
    exit 1
fi

# Aurora.Design modülünün bulunabilmesi için
export QML_IMPORT_PATH="$SHELL_DIR${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"

# Nested KWin için ayrı soket — ana oturumla çakışmasın
export WAYLAND_DISPLAY_NESTED="wayland-aurora"

# Eski oturum ve izleyicileri kapat; birikirse birden fazla
# dock aynı anda açılır.
# Kendi süreçlerini öldürmemek için PID'ler tek tek elenir.
for pid in $(pgrep -f "aurora/scripts/_session.sh" 2>/dev/null); do
    [ "$pid" != "$$" ] && kill "$pid" 2>/dev/null
done
for pid in $(pgrep -f "kwin_wayland.*wayland-aurora" 2>/dev/null); do
    kill "$pid" 2>/dev/null
done
sleep 0.8

echo "Aurora geliştirme oturumu başlıyor..."
echo "Shell dizini: $SHELL_DIR"
echo "Dosyaları kaydettikçe otomatik yeniden yüklenir."
echo

# Nested KWin'i başlat, içinde _session.sh'ı çalıştır.
# --width/--height: test penceresinin boyutu
export AURORA_SHELL_DIR="$SHELL_DIR"

exec kwin_wayland \
    --width 1600 --height 900 \
    --socket "$WAYLAND_DISPLAY_NESTED" \
    --no-lockscreen \
    -- "$ROOT/scripts/_session.sh"
