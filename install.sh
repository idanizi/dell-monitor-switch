#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing dependencies..."
brew install m1ddc
brew tap koekeishiya/formulae
brew install skhd

echo "==> Copying scripts to ~/.local/bin/..."
mkdir -p "$HOME/.local/bin"
cp "$SCRIPT_DIR"/dell-*.sh "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin"/dell-*.sh

echo "==> Installing skhd config..."
if [ -f "$HOME/.skhdrc" ]; then
    echo "    WARNING: ~/.skhdrc already exists. Backing up to ~/.skhdrc.bak"
    cp "$HOME/.skhdrc" "$HOME/.skhdrc.bak"
fi
cp "$SCRIPT_DIR/skhdrc" "$HOME/.skhdrc"

echo "==> Starting skhd service..."
skhd --start-service

echo ""
echo "==> Done!"
echo ""
echo "ACTION REQUIRED: Grant skhd Accessibility permission:"
echo "  System Settings → Privacy & Security → Accessibility"
echo "  Add: /opt/homebrew/bin/skhd"
echo ""
echo "  Then restart skhd:"
echo "    skhd --restart-service"
echo ""
echo "Hotkeys:"
echo "  cmd+shift+1 = HDMI-1"
echo "  cmd+shift+2 = HDMI-2"
echo "  cmd+shift+3 = USB-C (Mac)"
