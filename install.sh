#!/bin/bash
set -e

REPO="idanizi/dell-monitor-switch"
RAW="https://raw.githubusercontent.com/$REPO/master"

echo "==> Installing dependencies..."
brew install m1ddc
brew tap koekeishiya/formulae
brew install skhd

INSTALL_DIR="/usr/local/bin"
echo "==> Downloading scripts to $INSTALL_DIR/ (requires sudo)..."
for script in dell-usbc.sh dell-hdmi1.sh dell-hdmi2.sh; do
    curl -fsSL "$RAW/$script" | sudo tee "$INSTALL_DIR/$script" > /dev/null
    sudo chmod +x "$INSTALL_DIR/$script"
done

echo "==> Installing skhd config..."
if [ -f "$HOME/.skhdrc" ]; then
    echo "    WARNING: ~/.skhdrc already exists. Backing up to ~/.skhdrc.bak"
    cp "$HOME/.skhdrc" "$HOME/.skhdrc.bak"
fi
curl -fsSL "$RAW/skhdrc" -o "$HOME/.skhdrc"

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
