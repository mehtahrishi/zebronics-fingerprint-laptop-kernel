#!/usr/bin/env bash
# Master Installer for Zebronics Zeb-NBC 2S on Linux Mint 22.x Cinnamon
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [ "$(id -u)" -eq 0 ]; then
    echo "[NOTE] Please run ./test_and_install_all.sh WITHOUT sudo (it will prompt for sudo when needed"
    echo "       so Cinnamon keyboard shortcuts apply to your desktop user account, not root)."
    exit 1
fi

echo "============================================================"
echo " Step 1: Checking Hardware & S3 Sleep Support on Linux"
echo "============================================================"
echo -n "Supported kernel sleep states: "
cat /sys/power/state
echo -n "Current mem_sleep mode (should show [deep] for S3 breathing LED): "
cat /sys/power/mem_sleep

echo ""
echo "Checking ACPI FTE3600 Fingerprint device in sysfs..."
if ls /sys/bus/spi/devices/*FTE3600* >/dev/null 2>&1 || ls /sys/bus/acpi/devices/*FTE3600* >/dev/null 2>&1; then
    echo "[OK] ACPI FTE3600 device detected by Linux kernel!"
    ls -d /sys/bus/acpi/devices/*FTE3600* /sys/bus/spi/devices/*FTE3600* 2>/dev/null || true
else
    echo "[WARNING] FTE3600 not seen in /sys/bus yet."
fi

echo ""
echo "============================================================"
echo " Step 2: Installing Build & Fingerprint Dependencies"
echo "============================================================"
sudo apt update
sudo apt install -y dkms build-essential linux-headers-$(uname -r) fprintd libpam-fprintd curl

echo ""
echo "============================================================"
echo " Step 3: Building & Loading focal_spi Kernel Module (DKMS)"
echo "============================================================"
chmod +x installspi.sh installlib.sh setup_mint_windows_shortcuts.sh setup_passkeys_linux_id.sh enable_hibernate.sh
sudo ./installspi.sh

echo ""
echo "============================================================"
echo " Step 4: Installing FocalTech Patched libfprint"
echo "============================================================"
sudo ./installlib.sh

echo ""
echo "============================================================"
echo " Step 5: Adding S3 Sleep/Wake Auto-Recovery for Fingerprint"
echo "============================================================"
cat << 'EOF' | sudo tee /lib/systemd/system-sleep/focal-fingerprint-resume >/dev/null
#!/bin/sh
case "$1" in
    pre)
        systemctl stop fprintd.service 2>/dev/null || true
        ;;
    post)
        modprobe -r focal_spi 2>/dev/null || true
        sleep 0.5
        modprobe focal_spi 2>/dev/null || true
        ;;
esac
EOF
sudo chmod +x /lib/systemd/system-sleep/focal-fingerprint-resume
echo "[OK] Installed S3 sleep/wake hook so fingerprint recovers cleanly after sleep!"

echo ""
echo "============================================================"
echo " Step 6: Applying Exact Windows 10/11 Keyboard Shortcuts"
echo "============================================================"
./setup_mint_windows_shortcuts.sh

echo ""
echo "============================================================"
echo " ALL CORE DRIVERS & SHORTCUTS INSTALLED!"
echo ""
echo " NEXT STEPS:"
echo " 1. Reboot your laptop once:  sudo reboot"
echo " 2. Enroll your fingerprint:  fprintd-enroll"
echo " 3. Enable login/sudo auth:   sudo pam-auth-update"
echo "    (Ensure [*] Fingerprint authentication and [*] Unix authentication are checked;"
echo "     also check [*] Fingwit if you want password-once-after-reboot to unlock Keyring.)"
echo " 4. Enable Hardware TPM + Fingerprint Website Passkeys (zero cloud/apps):"
echo "    ./setup_passkeys_linux_id.sh"
echo " 5. (Optional) Enable True 0%-Battery S4 Hibernate (keeps all apps open when off):"
echo "    ./enable_hibernate.sh"
echo ""
echo " Troubleshooting: If fprintd-enroll ever says 'init sensor error!', run:"
echo "    cp ./alt/focal_spi.c ./focal_spi.c && sudo ./installspi.sh"
echo "============================================================"
