#!/usr/bin/env bash
# Aurora'yi kurar: yardimci programi derler, izinleri ve KWin kurallarini ayarlar.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APPS="$HOME/.local/share/applications"
mkdir -p "$APPS"

say() { printf '  %s\n' "$1"; }

echo "Aurora kurulumu"
echo

# --- bagimliliklar -----------------------------------------------------
missing=()
command -v quickshell >/dev/null 2>&1 || missing+=("quickshell (noctalia-qs)")
command -v qdbus6     >/dev/null 2>&1 || missing+=("qt6-tools (qdbus6)")
if [ ${#missing[@]} -gt 0 ]; then
  echo "Eksik bagimliliklar:"
  printf '  - %s\n' "${missing[@]}"
  exit 1
fi
say "bagimliliklar tamam"

# --- yardimci program --------------------------------------------------
# Genie kucultme animasyonunun dock ikonuna gitmesini saglar. Zorunlu degil.
if command -v gcc >/dev/null 2>&1 && command -v wayland-scanner >/dev/null 2>&1 \
   && pkg-config --exists wayland-client 2>/dev/null; then
  XDG_XML=$(find /usr/share -name xdg-shell.xml 2>/dev/null | head -1)
  if [ -n "$XDG_XML" ]; then
    (
      cd "$ROOT/helper"
      wayland-scanner client-header plasma-window-management.xml \
        plasma-window-management-client-protocol.h
      wayland-scanner private-code  plasma-window-management.xml \
        plasma-window-management-protocol.c
      wayland-scanner client-header wlr-layer-shell.xml \
        wlr-layer-shell-client-protocol.h
      wayland-scanner private-code  wlr-layer-shell.xml \
        wlr-layer-shell-protocol.c
      wayland-scanner client-header "$XDG_XML" xdg-shell-client-protocol.h
      wayland-scanner private-code  "$XDG_XML" xdg-shell-protocol.c
      gcc -O2 -o aurora-minimize-target aurora-minimize-target.c \
        plasma-window-management-protocol.c wlr-layer-shell-protocol.c \
        xdg-shell-protocol.c $(pkg-config --cflags --libs wayland-client)
    ) >/dev/null 2>&1 && say "yardimci derlendi" || say "yardimci derlenemedi (atlandi)"
  else
    say "xdg-shell.xml bulunamadi, yardimci atlandi"
  fi
else
  say "gcc/wayland-scanner yok, yardimci atlandi"
fi

# --- Wayland protokol izni ---------------------------------------------
# KWin org_kde_plasma_window_management'i yalnizca bu anahtari tasiyan
# uygulamalara acar.
HELPER="$ROOT/helper/aurora-minimize-target"
if [ -x "$HELPER" ]; then
  cat > "$APPS/aurora-minimize-target.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Aurora Minimize Target
Exec=$HELPER
NoDisplay=true
X-KDE-Wayland-Interfaces=org_kde_plasma_window_management
DESKTOP
  say "protokol izni yazildi"
fi

# --- ayarlar uygulamasi -------------------------------------------------
cat > "$APPS/aurora-settings.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Sistem Ayarları
Comment=Aurora sistem ayarları
Exec=systemsettings
Icon=$ROOT/assets/icons/aurora-settings.png
Terminal=false
Categories=Settings;DesktopSettings;
DESKTOP
say "ayarlar girdisi yazildi"

command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 >/dev/null 2>&1 || true

# --- KWin pencere kurali -------------------------------------------------
"$ROOT/scripts/install-rules.sh" >/dev/null 2>&1 && say "KWin kurali kuruldu" || true

# --- SF Pro yazi tipi ----------------------------------------------------
# Apple'in lisansi Linux'ta dagitima izin vermedigi icin pakete dahil
# degildir; kuruluysa kullanilir, degilse Inter'e dusulur.
if fc-list 2>/dev/null | grep -i 'SF Pro Text' >/dev/null; then
  say "SF Pro bulundu"
else
  say "SF Pro yok, Inter kullanilacak (istege bagli: scripts/install-font.sh)"
fi

# --- otomatik baslatma ---------------------------------------------------
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/aurora-dock.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Aurora Dock
Exec=$ROOT/scripts/dock.sh
Icon=$ROOT/assets/icons/aurora-settings.png
Terminal=false
X-KDE-autostart-phase=2
DESKTOP
say "her acilista baslayacak"

# --- Plasma panelini gizle -----------------------------------------------
# Aurora'nin docku ile cakismamasi icin. Geri almak:
#   scripts/uninstall.sh  ya da Plasma ayarlarindan panel gorunurlugu
if command -v qdbus6 >/dev/null 2>&1 && pgrep -x plasmashell >/dev/null 2>&1; then
  qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
    for (var i = 0; i < panelIds.length; i++) {
      var p = panelById(panelIds[i]);
      if (p) p.hiding = "autohide";
    }' >/dev/null 2>&1 && say "Plasma paneli gizlendi" || true
fi

echo
echo "Kurulum tamam."
echo "  Simdi baslat : $ROOT/scripts/dock.sh"
echo "  Kaldirmak icin: $ROOT/scripts/uninstall.sh"
