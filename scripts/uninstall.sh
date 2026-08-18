#!/usr/bin/env bash
# Aurora'yi kaldirir ve sistemi eski haline dondurur.
set -uo pipefail

APPS="$HOME/.local/share/applications"
say() { printf '  %s\n' "$1"; }

echo "Aurora kaldiriliyor"
echo

# --- calisan surecler ----------------------------------------------------
for pat in "dock-only.qml" "aurora-minimize-target"; do
  pids=$(pgrep -f "$pat" 2>/dev/null | tr '\n' ' ')
  [ -n "$pids" ] && kill $pids 2>/dev/null && say "durduruldu: $pat"
done

# --- otomatik baslatma ---------------------------------------------------
rm -f "$HOME/.config/autostart/aurora-dock.desktop" && say "otomatik baslatma kaldirildi"

# --- masaustu girdileri --------------------------------------------------
rm -f "$APPS"/aurora-*.desktop
command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 >/dev/null 2>&1
say "masaustu girdileri kaldirildi"

# --- KWin pencere kurali -------------------------------------------------
if command -v kwriteconfig6 >/dev/null 2>&1; then
  rules=$(kreadconfig6 --file kwinrulesrc --group General --key rules 2>/dev/null)
  new=$(echo "$rules" | tr ',' '\n' | grep -v '^aurora-settings-noborder$' \
        | paste -sd, -)
  kwriteconfig6 --file kwinrulesrc --group General --key rules "$new"
  kwriteconfig6 --file kwinrulesrc --group "aurora-settings-noborder" --key Description ""
  qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1
  say "KWin kurali kaldirildi"
fi

# --- Plasma panelini geri getir ------------------------------------------
if command -v qdbus6 >/dev/null 2>&1 && pgrep -x plasmashell >/dev/null 2>&1; then
  qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
    for (var i = 0; i < panelIds.length; i++) {
      var p = panelById(panelIds[i]);
      if (p) p.hiding = "none";
    }' >/dev/null 2>&1 && say "Plasma paneli geri getirildi" || true
fi

echo
echo "Kaldirildi. Ayarlariniz ~/.config/aurora/ altinda duruyor;"
echo "tamamen silmek icin: rm -rf ~/.config/aurora"
