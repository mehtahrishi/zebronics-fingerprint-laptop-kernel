#!/usr/bin/env bash
# Sets up 100% local hardware-backed Website Passkeys (TPM 2.0 + FTE3600 Fingerprint)
# Uses linux-id (/dev/uhid + TPM 2.0 + fprintd) — NO cloud apps, NO Bitwarden/1Password!
# IMPORTANT: Run this AFTER rebooting and enrolling at least one finger via `fprintd-enroll`.
set -e

echo "============================================================"
echo " Setting up Hardware TPM 2.0 + Fingerprint Passkeys (linux-id)"
echo "============================================================"

if ! command -v fprintd-verify >/dev/null 2>&1; then
    echo "[ERROR] fprintd is not installed yet. Run ./test_and_install_all.sh first!"
    exit 1
fi

sudo apt update
sudo apt install -y curl

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
cd "$TMP_DIR"

echo "Downloading linux-id installer..."
curl -fsSLO https://raw.githubusercontent.com/matejsmycka/linux-id/refs/heads/main/install.sh
chmod +x install.sh

echo "Installing linux-id with fprintd (fingerprint) authentication..."
./install.sh --auth fprintd

echo ""
echo "============================================================"
echo " DONE! Your laptop's TPM 2.0 + Fingerprint is now active as"
echo " a local FIDO2 / Passkey authenticator in Chrome, Brave & Firefox!"
echo ""
echo " Test it now at: https://webauthn.io"
echo " (Secrets stay 100% inside your motherboard TPM 2.0 chip.)"
echo "============================================================"
