#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"

mkdir -p "$BIN_DIR"
ln -sf "$REPO_DIR/openmw-discord" "$BIN_DIR/openmw-discord"
chmod +x "$REPO_DIR/openmw-discord"

echo "Installed: openmw-discord -> $BIN_DIR/openmw-discord"
echo ""
echo "Next steps:"
echo "  1. Add to your openmw.cfg:"
echo "       data=$REPO_DIR"
echo "       content=OpenMWLinuxRichPresence.omwscripts"
echo ""
echo "  2. Set your Steam launch command to:"
echo "       openmw-discord %command%"
echo ""
echo "     This launches the 'openmw' binary on PATH (e.g. the pacman package)."
echo "     If you need to fall back to an AppImage, Flatpak, or other build,"
echo "     override OPENMW_BIN in the launch command instead:"
echo "       OPENMW_BIN=/path/to/OpenMW.AppImage openmw-discord %command%"
echo "       OPENMW_BIN=\"flatpak run org.openmw.OpenMW\" openmw-discord %command%"
