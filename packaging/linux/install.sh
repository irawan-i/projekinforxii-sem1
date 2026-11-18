#!/usr/bin/env bash
# Install the extracted KEBAB bundle for the current Linux user.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
APPDIR="${XDG_DATA_HOME:-$HOME/.local/share}/kebab"
APPS="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
ICONS="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/512x512/apps"

mkdir -p "$APPDIR" "$APPS" "$ICONS"
cp -a "$HERE/." "$APPDIR/"
cp "$APPDIR/kebab.png" "$ICONS/kebab.png"

cat > "$APPS/kebab.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=KEBAB
Comment=Debate club forum
Exec=$APPDIR/common_ground
Icon=kebab
Categories=Education;Network;
Terminal=false
DESKTOP
chmod +x "$APPS/kebab.desktop"
command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" || true

echo "KEBAB installed. Launch it from the application menu, or run:"
echo "  $APPDIR/common_ground"
