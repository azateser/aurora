#!/usr/bin/env bash
# Builds a distribution package: dist/aurora-dock-<version>.tar.gz
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VER="${1:-0.1.0}"
NAME="aurora-dock-$VER"
OUT="$ROOT/dist"
STAGE="$OUT/$NAME"

rm -rf "$STAGE"
mkdir -p "$STAGE"

# --- runtime files ------------------------------------------------------
cp -r "$ROOT/shell"    "$STAGE/"
cp -r "$ROOT/assets"   "$STAGE/"
cp -r "$ROOT/helper"   "$STAGE/"
mkdir -p "$STAGE/scripts"
cp "$ROOT/scripts/dock.sh"          "$STAGE/scripts/"
cp "$ROOT/scripts/install.sh"       "$STAGE/scripts/"
cp "$ROOT/scripts/install-rules.sh" "$STAGE/scripts/"
cp "$ROOT/LICENSE" "$ROOT/README.md" "$STAGE/"

# --- drop what isn't needed ---------------------------------------------
rm -rf "$STAGE/assets/icons-1024"
# Duvar kagitlari 13MB ve bu surumde Wallpaper kapali (bkz. shell.qml).
rm -rf "$STAGE/assets/wallpapers"
rm -f  "$STAGE/helper/aurora-minimize-target"          # built on the user's machine
rm -f  "$STAGE/helper"/*-client-protocol.h "$STAGE/helper"/*-protocol.c
rm -f  "$STAGE/shell/shell.qml"                        # full shell not ready yet
rm -rf "$STAGE/shell/modules/Wallpaper.qml" "$STAGE/shell/modules/TopBar.qml"
find "$STAGE" -name '.*' -maxdepth 2 -delete 2>/dev/null || true

# --- version stamp ------------------------------------------------------
cat > "$STAGE/VERSION" <<VER_EOF
Aurora Dock $VER
$(date +%Y-%m-%d)
VER_EOF

# --- archive ------------------------------------------------------------
tar -czf "$OUT/$NAME.tar.gz" -C "$OUT" "$NAME"
rm -rf "$STAGE"

echo "Package ready: dist/$NAME.tar.gz"
du -h "$OUT/$NAME.tar.gz" | cut -f1
