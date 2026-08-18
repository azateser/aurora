#!/usr/bin/env bash
# SF Pro'yu Apple'dan indirip kullanici dizinine kurar.
# Apple'in lisansi dagitima izin vermez; bu yuzden pakete dahil degildir,
# kullanicinin kendi makinesine kurmasi gerekir.
set -euo pipefail

DEST="$HOME/.local/share/fonts/SFPro"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

if fc-list 2>/dev/null | grep -qi 'SF Pro Text'; then
  echo "SF Pro zaten kurulu."
  exit 0
fi

for cmd in curl 7z cpio; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Eksik: $cmd"; exit 1; }
done

echo "SF Pro indiriliyor (~207 MB)..."
curl -L --progress-bar -o "$TMP/sf.dmg" \
  "https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg"

echo "Aciliyor..."
7z x "$TMP/sf.dmg" -o"$TMP/dmg" -y >/dev/null 2>&1
PKG=$(find "$TMP/dmg" -name '*.pkg' | head -1)
7z x "$PKG" -o"$TMP/pkg" -y >/dev/null 2>&1
PAYLOAD=$(find "$TMP/pkg" -name Payload | head -1)
mkdir -p "$TMP/out" && (cd "$TMP/out" && gzip -dc "$PAYLOAD" | cpio -idm 2>/dev/null)

mkdir -p "$DEST"
find "$TMP/out" \( -name '*.otf' -o -name '*.ttf' \) -exec cp {} "$DEST/" \;
fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1

echo "Kuruldu: $(ls "$DEST" | wc -l) dosya"
echo "Aurora'yi yeniden baslatin."
