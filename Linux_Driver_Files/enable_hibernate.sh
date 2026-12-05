#!/usr/bin/env bash
# Enables True S4 Hibernate (0% Battery Power-Off while keeping ALL open apps frozen on SSD)
# Target: Zebronics Zeb-NBC 2S (8 GB RAM) on Linux Mint 22.x Cinnamon (ext4)
# Note: Requires Secure Boot = Disabled (already set in your Aptio BIOS) and >= 13 GB free space on '/'.
set -e

SWAP_SIZE_MB=10240  # 10 GB swapfile (safely exceeds 8 GB physical RAM)

echo "============================================================"
echo " Setting up 10 GB Swapfile & S4 Hibernate for Linux Mint 22"
echo "============================================================"

FSTYPE="$(findmnt -no FSTYPE /)"
if [ "$FSTYPE" != "ext4" ]; then
    echo "[ERROR] Root filesystem is '$FSTYPE' (this script expects standard Linux Mint ext4)."
    exit 1
fi

AVAIL_MB="$(df -BM --output=avail / | tail -n1 | tr -dc '0-9')"
if [ "$AVAIL_MB" -lt 13000 ]; then
    echo "[ERROR] Only ${AVAIL_MB} MB free on '/'. Need at least 13000 MB (13 GB) free to create a 10 GB swapfile safely."
    echo "        Run this on your full Linux Mint installation (or expand your partition first)."
    exit 1
fi

echo "1. Creating contiguous 10 GB /swapfile (takes ~15-30 seconds)..."
sudo swapoff /swapfile 2>/dev/null || true
sudo rm -f /swapfile
sudo dd if=/dev/zero of=/swapfile bs=1M count="$SWAP_SIZE_MB" status=progress
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

if ! grep -qE '^/swapfile[[:space:]]' /etc/fstab; then
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi

echo ""
echo "2. Detecting Root UUID and /swapfile physical block offset..."
ROOT_UUID="$(findmnt -no UUID -T /swapfile)"
SWAP_OFFSET="$(sudo filefrag -v /swapfile | awk '$1=="0:" {print $4}' | tr -d '.')"

if [ -z "$ROOT_UUID" ] || [ -z "$SWAP_OFFSET" ]; then
    echo "[ERROR] Could not determine ROOT_UUID ($ROOT_UUID) or SWAP_OFFSET ($SWAP_OFFSET)."
    exit 1
fi
echo "   ROOT_UUID   = $ROOT_UUID"
echo "   SWAP_OFFSET = $SWAP_OFFSET"

echo ""
echo "3. Updating GRUB and initramfs resume parameters..."
sudo cp /etc/default/grub /etc/default/grub.bak
# Remove any existing resume= or resume_offset= tokens, then append fresh ones cleanly
sudo sed -i -E 's/ ?resume=[^" ]+//g; s/ ?resume_offset=[^" ]+//g' /etc/default/grub
sudo sed -i -E "s|^(GRUB_CMDLINE_LINUX_DEFAULT=\"[^\"]*)\"|\1 resume=UUID=${ROOT_UUID} resume_offset=${SWAP_OFFSET}\"|" /etc/default/grub

echo "RESUME=UUID=${ROOT_UUID} resume_offset=${SWAP_OFFSET}" | sudo tee /etc/initramfs-tools/conf.d/resume >/dev/null
sudo update-initramfs -u
sudo update-grub

echo ""
echo "4. Enabling Hibernate in Cinnamon Power Menu & Lid Settings (Polkit)..."
sudo mkdir -p /etc/polkit-1/rules.d
cat << 'EOF' | sudo tee /etc/polkit-1/rules.d/10-enable-hibernate.rules >/dev/null
polkit.addRule(function(action, subject) {
    if (action.id == "org.freedesktop.login1.hibernate" ||
        action.id == "org.freedesktop.login1.hibernate-multiple-sessions" ||
        action.id == "org.freedesktop.upower.hibernate" ||
        action.id == "org.freedesktop.login1.handle-hibernate-key" ||
        action.id == "org.freedesktop.login1.hibernate-ignore-inhibit" ||
        action.id == "org.freedesktop.login1.suspend-then-hibernate" ||
        action.id == "org.freedesktop.login1.suspend-then-hibernate-multiple-sessions") {
        return polkit.Result.YES;
    }
});
EOF

echo ""
echo "============================================================"
echo " HIBERNATE ENABLED SUCCESSFULLY!"
echo " 1. Reboot once now:  sudo reboot"
echo " 2. Test Hibernate:   Click Start -> Quit -> Hibernate"
echo "    (Or go to Power Management settings to set Lid Close / Critical Battery to Hibernate!)"
echo "============================================================"
