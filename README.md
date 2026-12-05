# Zebronics Zeb-NBC 2S — Linux Mint Cinnamon Setup & FTE3600 Fingerprint Kit

Complete driver, shortcut, sleep-recovery, and hardware Passkey kit for running **Linux Mint 22.x Cinnamon** (Ubuntu 24.04 LTS base) on the **Zebronics Zeb-NBC 2S** laptop (11th Gen Intel Core i5-1155G7, 8 GB RAM, FocalTech `ACPI\FTE3600` SPI Fingerprint Sensor).

---

## Folder Contents

- **`Linux_Driver_Files/`** — Everything needed on Linux Mint:
  - `test_and_install_all.sh` — **Master 1-click installer** (compiles the `focal_spi.ko` DKMS kernel module, installs patched `libfprint`, adds the ACPI S3 sleep/wake recovery hook, and configures Windows 10/11 keyboard shortcuts).
  - `setup_passkeys_linux_id.sh` — Sets up **100% local hardware Website Passkeys** using your motherboard's **TPM 2.0 + `fprintd` fingerprint sensor** (`linux-id` via `/dev/uhid`, zero cloud or password manager apps).
  - `enable_hibernate.sh` — Resizes `/swapfile` to **10 GB** and configures GRUB, `initramfs`, and Polkit so **S4 Hibernate** works natively (keeps every open app frozen on SSD even with 0% battery/power off).
  - `setup_mint_windows_shortcuts.sh` — Maps Cinnamon shortcuts to match Windows (`Win+E`, `Win+D`, `Win+L`, `Win+I`, `Win+Tab`, `Win+Shift+S` snipping to clipboard, `Win+V` clipboard history via CopyQ, `Ctrl+Shift+Esc` Task Manager).
  - `focal_spi.c`, `alt/focal_spi.c`, `Makefile`, `installspi.sh`, `installlib.sh` — FocalTech SPI DKMS module source & installer scripts (`FTEXX00-Ubuntu`).
  - `libfprint-2-2_1.94.4+tod1-0ubuntu1~22.04.2_spi_20250112_amd64.deb` — FocalTech SPI `libfprint` binary (`FTE3600` / `FW9368` / `FW9369`).
- **Root Windows Backup Files (`ftWbioUmdfDriverV2.dll`, `ftWbioEngineAdapter.dll`, `ftwbioumdfdriverv2.inf`, `ftWbioUmdfDriverV2.cat`)** — Original factory Windows 11 UMDF driver backup (`v2.0.3.81`).
- **`GEMINI_PHONE_PROMPT.txt`** — Full hardware & ACPI DSDT technical context prompt for troubleshooting from a phone.
- **`TODO.md`** — Checklist for keeping your Private backup repo, publishing a DMCA-safe Public open-source repo, and submitting your upstream hardware confirmation.

---

## Step-by-Step Guide When Reinstalling Linux Mint Cinnamon

### Step 1: Create Bootable USB (If Needed)
1. Flash the **Linux Mint 22.x Cinnamon 64-bit ISO** using **Rufus**:
   - **Partition scheme:** `GPT`
   - **Target system:** `UEFI (non CSM)`
   - **File system:** `FAT32`
   - **Write mode:** `ISO Image mode (Recommended)`

### Step 2: Aptio BIOS Settings (`ZEB-NBC 2S`)
1. Enter BIOS (press `Del` / `Esc` / `F2` at power-on, or from Windows: `Shift + Restart` -> **Troubleshoot -> Advanced options -> UEFI Firmware Settings**).
2. **`Security` tab:** Set **`Secure Boot`** to **`Disabled`** *(required so your custom `focal_spi.ko` DKMS kernel module can load)*.
3. **`Boot` tab:**
   - Set **`Fast Boot`** to **`Disabled`**.
   - Set **`Boot Option #1`** to **`UEFI: [Your USB Drive]`**.
4. **`Save & Exit` tab:** Select **`Save Changes and Reset`** -> **`Yes`**.

### Step 3: Install Linux Mint
1. Pick **`Start Linux Mint`** from the boot menu and connect to **Wi-Fi**.
2. Double-click **Install Linux Mint** on the desktop.
3. Check **Install multimedia codecs**.
4. Choose your install mode:
   - **Full Linux Only:** Choose *"Erase disk and install Linux Mint"*.
   - **Dual-Boot with Windows:** Shrink `C:` in Windows Disk Management first (leave Unallocated) and choose *"Install Linux Mint alongside Windows Boot Manager"*.
5. Finish installation, click **Restart Now**, and unplug the USB drive when prompted.

---

### Step 4: Install Fingerprint Driver, Sleep Fix & Windows Shortcuts
1. Boot into your fresh Linux Mint desktop and log in.
2. Clone this repo (or copy this folder into your **`Home`** directory—do not run directly from a FAT32 USB stick):
   ```bash
   git clone <YOUR_GITHUB_REPO_URL> ~/FTE3600_Windows_Driver_Backup
   cd ~/FTE3600_Windows_Driver_Backup/Linux_Driver_Files
   ```
3. Run the master installer:
   ```bash
   chmod +x *.sh
   ./test_and_install_all.sh
   ```
4. **Reboot once** so `focal_spi.ko` binds cleanly at boot:
   ```bash
   sudo reboot
   ```

---

### Step 5: Enroll Your Fingerprint & Configure Login/Sudo Auth
1. Open Terminal and enroll your finger:
   ```bash
   fprintd-enroll
   ```
   *(Touch the sensor repeatedly until it reaches 100% and prints `enroll-completed`. Verify anytime with `fprintd-verify`.)*
2. Configure PAM authentication:
   ```bash
   sudo pam-auth-update
   ```
   - Use **Arrow keys** + **Spacebar** to ensure **`[*] Unix authentication`** (password fallback — **never uncheck!**) and **`[*] Fingerprint authentication`** are enabled.
   - **Optional — `[*] Fingwit`:**
     - Leave `Fingwit` **unchecked** if you want fingerprint login even on the very first boot screen.
     - Check `[*] Fingwit` if you want smartphone-style behavior (asks for password once after a reboot so your browser Login Keyring unlocks automatically without popups, then uses fingerprint everywhere else: lock screen, sleep wake, `sudo`, and admin prompts).
   - Press **`Tab`** -> **`Enter`** to save.

---

### Step 6: Enable Local Hardware Passkeys for Websites (TPM 2.0 + Fingerprint)
To use your fingerprint for **Website Passkeys / WebAuthn** in Chrome, Brave, and Firefox **without storing secrets in any cloud or password manager app** (keys stay locked inside your motherboard's hardware TPM 2.0 chip via `linux-id`):

```bash
cd ~/FTE3600_Windows_Driver_Backup/Linux_Driver_Files
./setup_passkeys_linux_id.sh
```
Test it at **[https://webauthn.io](https://webauthn.io)** — your browser will trigger `fprintd`, scan your finger, and sign in locally via TPM 2.0.

---

### Step 7: Optional — Enable True S4 Hibernate (Keep All Apps Open at 0% Power)
If you want **Hibernate** (saves your entire 8 GB RAM state to your SSD and powers completely off with 0% battery drain, restoring every open window on next boot—requires >= 13 GB free disk space):
```bash
cd ~/FTE3600_Windows_Driver_Backup/Linux_Driver_Files
./enable_hibernate.sh
sudo reboot
```

---

### Step 8: Dual-Boot Clock Fix *(Only if Dual-Booting with Windows)*
If you keep Windows alongside Linux Mint, run this once in Linux Mint so switching OSes doesn't shift the Windows clock by 5h 30m:
```bash
timedatectl set-local-rtc 1 --adjust-system-clock
```

---

## Troubleshooting Quick Reference
- **Verify kernel module is loaded:**
  ```bash
  lsmod | grep focal
  ```
- **If `fprintd-enroll` ever gives `init sensor error!`:**
  ```bash
  cd ~/FTE3600_Windows_Driver_Backup/Linux_Driver_Files
  cp ./alt/focal_spi.c ./focal_spi.c
  sudo ./installspi.sh
  ```
- **Manage enrolled fingers graphically in Linux Mint 22.2+:**
  Open the Start Menu and search **"Fingerprints"** (`Fingwit`).
