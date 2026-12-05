# TODO — Publishing & Open-Source Contribution Checklist

Follow this checklist so you have both a **complete 1-click personal backup** and a **DMCA-safe public open-source repo** that helps other Zebronics Zeb-NBC 2S Linux users!

---

## 1. Keep 1 Private GitHub Repo (Your Full Personal Backup)
- [ ] Create a **Private** repository on GitHub (e.g., `zebronics-fte3600-private-backup`).
- [ ] Push this **entire** `FTE3600_Windows_Driver_Backup` folder (including the `.dll`, `.cat`, `.inf`, and `libfprint-2-2_..._spi_20250112_amd64.deb` binaries) to that Private repo so you always have a 1-click full restore whenever you reinstall Linux Mint.

---

## 2. Publish 1 Public Open-Source Repo (For the Community — DMCA Safe!)
- [ ] Create a **Public** repository on GitHub (e.g., `Zebronics-Zeb-NBC-2S-Linux-Mint`).
- [ ] Include **only** the open-source scripts, C module code, and documentation:
  - `README.md`
  - `.gitattributes`
  - `Linux_Driver_Files/focal_spi.c` and `Linux_Driver_Files/alt/focal_spi.c`
  - `Linux_Driver_Files/Makefile`
  - `Linux_Driver_Files/installspi.sh` and `Linux_Driver_Files/installlib.sh`
  - `Linux_Driver_Files/test_and_install_all.sh`
  - `Linux_Driver_Files/setup_mint_windows_shortcuts.sh`
  - `Linux_Driver_Files/setup_passkeys_linux_id.sh`
  - `Linux_Driver_Files/enable_hibernate.sh`
- [ ] **Exclude proprietary binaries** from the Public repo (add `.gitignore` for `*.dll`, `*.cat`, `*.inf`, `*.deb` — FocalTech previously sent a DMCA notice to a public repo that hosted their `.deb` binary directly):
  - Instead, link users in your public `README.md` to download `libfprint-2-2_1.94.4+tod1-0ubuntu1~22.04.2_spi_20250112_amd64.deb` from [`oneXfive/ubuntu_spi`](https://github.com/oneXfive/ubuntu_spi) and place it inside `Linux_Driver_Files/`.
- [ ] Credit upstream open-source projects in your public `README.md`:
  - [`vobademi/FTEXX00-Ubuntu`](https://github.com/vobademi/FTEXX00-Ubuntu)
  - [`matejsmycka/linux-id`](https://github.com/matejsmycka/linux-id)

---

## 3. Drop a Hardware Confirmation Upstream (Helps All Zebronics Linux Users!)
- [ ] Open an Issue / Discussion on **[`vobademi/FTEXX00-Ubuntu`](https://github.com/vobademi/FTEXX00-Ubuntu)**
- [ ] Open an Issue / Discussion on **[`SamSeven777/libfprint-fte3600`](https://github.com/SamSeven777/libfprint-fte3600)**

### Ready-to-Paste GitHub Issue Template:
```markdown
**Title:** Hardware Confirmation: Zebronics Zeb-NBC 2S (ACPI\FTE3600 / FT9368-FW9369) working on Linux Mint 22

Hi! Sharing a verified hardware report in case it helps other users with this laptop:

- **Laptop Model:** Zebronics Zeb-NBC 2S (11th Gen Intel Core i5-1155G7, AMI Aptio V BIOS `TGLNVF_V01_001E`)
- **OS & Kernel:** Linux Mint 22.x Cinnamon (Ubuntu 24.04 LTS base, Kernel 6.8+, Secure Boot disabled)
- **ACPI Hardware ID:** `ACPI\FTE3600` (`spi-FTE3600:00`)
- **SPI & GPIO Controllers:** Intel Tiger Lake-LP SPI (`PCI\VEN_8086&DEV_A0AB`) + Intel GPIO (`ACPI\INT34C5`)
- **ACPI DSDT (`FPNT`) Config:** 1 MHz SPI Mode 0, GPIO Index 0 (`GFPS`) Reset/Power, `GFPI` Interrupt
- **Chip Family (from factory Windows UMDF driver v2.0.3.81):** FocalTech `FT9368` / `FW9369`
- **Status:** 100% working enrollment and PAM verification (`fprintd-enroll` / `fprintd-verify`) using standard `focal_spi.c` (`focal_spi.ko` DKMS) + `libfprint-2-2_1.94.4+tod1-0ubuntu1~22.04.2_spi_20250112_amd64.deb`.
```

---

## 4. Final Laptop Post-Reinstall Tasks
- [ ] Wipe Windows / finalize Linux Mint Cinnamon installation when ready
- [ ] Run `./test_and_install_all.sh` + `sudo reboot`
- [ ] Run `fprintd-enroll` + `sudo pam-auth-update`
- [ ] Run `./setup_passkeys_linux_id.sh` and register permanent TPM + Fingerprint Passkeys
- [ ] (Optional) Run `./enable_hibernate.sh` + `sudo reboot` for 0%-battery S4 Hibernate
- [ ] (Optional) Install `plank` + `WhiteSur-gtk-theme` for the macOS dock & look
