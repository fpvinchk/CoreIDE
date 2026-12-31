#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

BIN_SRC="${1:-$REPO_ROOT/target/release/coreide}"
DESKTOP_SRC="$SCRIPT_DIR/coreide.desktop"
ICON_SRC="$REPO_ROOT/assets/icon.svg"

BIN_DST="$HOME/.local/bin"
APPS_DST="$HOME/.local/share/applications"
ICON_DST="$HOME/.local/share/icons/hicolor/scalable/apps"

if [ ! -f "$BIN_SRC" ]; then
  echo "Binary not found: $BIN_SRC" >&2
  echo "Usage: $0 [path-to-coreide-binary]" >&2
  exit 1
fi

install -Dm755 "$BIN_SRC" "$BIN_DST/coreide"
install -Dm644 "$DESKTOP_SRC" "$APPS_DST/coreide.desktop"
install -Dm644 "$ICON_SRC" "$ICON_DST/coreide.svg"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$APPS_DST" || true
fi

echo "Installed:"
echo "  $BIN_DST/coreide"
echo "  $APPS_DST/coreide.desktop"
echo "  $ICON_DST/coreide.svg"
