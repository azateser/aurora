#!/usr/bin/env bash
# Aurora pencereleri icin KWin kurallarini kurar.
# Baslik ile eslesir; boylece diger Quickshell pencereleri etkilenmez.

set -euo pipefail
RC="$HOME/.config/kwinrulesrc"
UUID="aurora-settings-noborder"

if grep -q "$UUID" "$RC" 2>/dev/null; then
  echo "Kural zaten kurulu."
  exit 0
fi

EXISTING=$(kreadconfig6 --file kwinrulesrc --group General --key rules 2>/dev/null || echo "")
if [ -n "$EXISTING" ]; then NEW="$EXISTING,$UUID"; else NEW="$UUID"; fi

kwriteconfig6 --file kwinrulesrc --group General --key rules "$NEW"
kwriteconfig6 --file kwinrulesrc --group "$UUID" --key Description "Aurora Ayarlar - kenarliksiz"
kwriteconfig6 --file kwinrulesrc --group "$UUID" --key title "Sistem Ayarları"
kwriteconfig6 --file kwinrulesrc --group "$UUID" --key titlematch 1
kwriteconfig6 --file kwinrulesrc --group "$UUID" --key wmclass "dev.noctalia.noctalia-qs"
kwriteconfig6 --file kwinrulesrc --group "$UUID" --key wmclasscomplete false
kwriteconfig6 --file kwinrulesrc --group "$UUID" --key wmclassmatch 1
kwriteconfig6 --file kwinrulesrc --group "$UUID" --key noborder true
kwriteconfig6 --file kwinrulesrc --group "$UUID" --key noborderrule 2

qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure 2>/dev/null || true
echo "Kural kuruldu."
