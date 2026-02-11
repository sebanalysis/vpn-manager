#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
USER=$(whoami)

echo "Installing VPN Manager..."

# 1. Install main script
mkdir -p ~/.local/bin
cp "$SCRIPT_DIR/bin/vpn-manager" ~/.local/bin/vpn-manager
chmod +x ~/.local/bin/vpn-manager
echo "  Installed ~/.local/bin/vpn-manager"

# 2. Install waybar status script
mkdir -p ~/.config/waybar/scripts
cp "$SCRIPT_DIR/waybar/vpn-status.sh" ~/.config/waybar/scripts/vpn-status.sh
chmod +x ~/.config/waybar/scripts/vpn-status.sh
echo "  Installed ~/.config/waybar/scripts/vpn-status.sh"

# 3. Install desktop entry
mkdir -p ~/.local/share/applications
sed "s|Exec=vpn-manager|Exec=$HOME/.local/bin/vpn-manager|" \
  "$SCRIPT_DIR/vpn-manager.desktop" > ~/.local/share/applications/vpn-manager.desktop
echo "  Installed ~/.local/share/applications/vpn-manager.desktop"

# 4. Sudoers rules for passwordless wireguard commands
echo ""
echo "Passwordless sudo is required for wg, wg-quick, and ls /etc/wireguard/."
echo "The following rules will be added to /etc/sudoers.d/vpn-manager:"
echo ""
echo "  $USER ALL=(ALL) NOPASSWD: /usr/bin/wg *"
echo "  $USER ALL=(ALL) NOPASSWD: /usr/bin/wg-quick *"
echo "  $USER ALL=(ALL) NOPASSWD: /usr/bin/ls /etc/wireguard/"
echo ""
read -p "Install sudoers rules? (requires sudo password) [y/N] " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
  printf '%s\n' \
    "$USER ALL=(ALL) NOPASSWD: /usr/bin/wg *" \
    "$USER ALL=(ALL) NOPASSWD: /usr/bin/wg-quick *" \
    "$USER ALL=(ALL) NOPASSWD: /usr/bin/ls /etc/wireguard/" \
    | sudo tee /etc/sudoers.d/vpn-manager > /dev/null
  sudo chmod 440 /etc/sudoers.d/vpn-manager
  echo "  Installed /etc/sudoers.d/vpn-manager"
else
  echo "  Skipped. You will need to configure sudoers manually."
fi

# 5. Waybar integration
echo ""
echo "Waybar integration (manual step):"
echo ""
echo "  Add to your waybar config.jsonc modules-right array:"
echo '    "custom/vpn"'
echo ""
echo "  Add this module definition:"
echo '    "custom/vpn": {'
echo '      "exec": "~/.config/waybar/scripts/vpn-status.sh",'
echo '      "return-type": "json",'
echo '      "interval": 5,'
echo '      "signal": 9,'
echo '      "format": "{}",'
echo '      "tooltip": true,'
echo '      "on-click": "vpn-manager"'
echo '    }'
echo ""
echo "  Add to your waybar style.css:"
echo '    #custom-vpn {'
echo '      min-width: 12px;'
echo '      margin: 0 7.5px;'
echo '    }'
echo '    #custom-vpn.connected {'
echo '      color: #55a555;'
echo '    }'
echo '    #custom-vpn.disconnected {'
echo '      opacity: 0.5;'
echo '    }'
echo ""
echo "Done. Restart waybar to apply changes."
