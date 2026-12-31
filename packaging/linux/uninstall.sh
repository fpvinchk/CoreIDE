#!/usr/bin/env bash
set -euo pipefail

BIN_DST="$HOME/.local/bin"
APPS_DST="$HOME/.local/share/applications"
ICON_DST="$HOME/.local/share/icons/hicolor/scalable/apps"

rm -f "$BIN_DST/coreide"
rm -f "$APPS_DST/coreide.desktop"
rm -f "$ICON_DST/coreide.svg"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$APPS_DST" || true
fi

echo "Removed:"
echo "  $BIN_DST/coreide"
echo "  $APPS_DST/coreide.desktop"
echo "  $ICON_DST/coreide.svg"