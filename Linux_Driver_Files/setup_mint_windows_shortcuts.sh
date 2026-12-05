#!/usr/bin/env bash
# Configures Linux Mint Cinnamon to match exact Windows 10/11 keyboard shortcuts
set -e

echo "Installing clipboard manager (CopyQ) for Win+V support..."
sudo apt update
sudo apt install -y copyq

echo "Applying standard Windows 10/11 shortcuts to Cinnamon..."

# Win+E -> Open File Explorer (Nemo)
gsettings set org.cinnamon.desktop.keybindings.media-keys home "['<Super>e', 'XF86Explorer']"

# Win+L -> Lock Screen
gsettings set org.cinnamon.desktop.keybindings.media-keys screensaver "['<Super>l', 'XF86ScreenSaver']"

# Win+D -> Show Desktop
gsettings set org.cinnamon.desktop.keybindings.wm show-desktop "['<Super>d']"

# Win+Tab -> Task View (Expo / Workspace Overview)
gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-up "['<Super>Tab']"

# Win+Shift+S -> Area Screenshot directly to Clipboard (like Windows Snipping Tool)
gsettings set org.cinnamon.desktop.keybindings.media-keys area-screenshot-clip "['<Super><Shift>s']"

# PrintScreen -> Area Screenshot UI
gsettings set org.cinnamon.desktop.keybindings.media-keys area-screenshot "['Print']"

# Custom Keybindings: Ctrl+Shift+Esc (Task Manager), Win+I (Settings), Win+V (Clipboard History), Win+X (Quick Settings)
gsettings set org.cinnamon.desktop.keybindings custom-list "['custom0', 'custom1', 'custom2', 'custom3']"

# custom0: Ctrl+Shift+Esc -> System Monitor (Task Manager)
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom0/ name "'Task Manager (System Monitor)'"
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom0/ command "'gnome-system-monitor'"
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom0/ binding "['<Primary><Shift>Escape']"

# custom1: Win+I -> System Settings
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom1/ name "'Windows Settings (System Settings)'"
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom1/ command "'cinnamon-settings'"
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom1/ binding "['<Super>i']"

# custom2: Win+V -> Clipboard History (CopyQ)
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom2/ name "'Clipboard History (Win+V)'"
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom2/ command "'copyq toggle'"
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom2/ binding "['<Super>v']"

# custom3: Win+X -> System Settings / Quick Admin Menu
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom3/ name "'Quick Settings'"
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom3/ command "'cinnamon-settings'"
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom3/ binding "['<Super>x']"

# Ensure CopyQ starts automatically on login
mkdir -p ~/.config/autostart
cat << 'EOF' > ~/.config/autostart/copyq.desktop
[Desktop Entry]
Type=Application
Name=CopyQ
Exec=copyq
Icon=copyq
Comment=Clipboard Manager (Win+V)
X-GNOME-Autostart-enabled=true
EOF

echo "Done! All Windows 10/11 keyboard shortcuts (Win+E, Win+D, Win+L, Win+I, Win+Shift+S, Win+V, Ctrl+Shift+Esc) are now active."
