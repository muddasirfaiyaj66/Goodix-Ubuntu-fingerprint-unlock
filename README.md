# Goodix Ubuntu Fingerprint Unlock

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform: Ubuntu 24.04+](https://img.shields.io/badge/Ubuntu-24.04%20LTS-E95420.svg)](https://ubuntu.com/)
[![Sensor: Goodix 27c6:5503](https://img.shields.io/badge/Sensor-Goodix%2027c6%3A5503-2ec27e.svg)](#supported-hardware)

One-command setup and a Touch-ID-style GTK3 GUI to enable **fingerprint unlock, login, and `sudo` authentication** on Ubuntu laptops with the **Goodix `27c6:5503`** fingerprint sensor (common on Lenovo IdeaPad and ThinkPad E14 Gen 3 laptops).

Ubuntu's stock `libfprint` marks `27c6:5503` as unsupported out of the box. This project automates building and installing the community reverse-engineered driver, safely pairing your sensor, configuring PAM, and enrolling multiple fingers through a clean graphical interface.

---

## Features

- **Touch-ID-style GTK3 GUI (`fingerprint-gui`)**:
  - Animated fingerprint ridge progress visualization (`0%` → `100%`).
  - Auto-assigns finger slots (**Finger 1**, **Finger 2**, … up to 10 fingers) — no 10-finger dropdowns.
  - One-click **Test**, **Delete**, and **Ubuntu Unlock (PAM)** toggle switch.
  - Desktop app launcher (**Fingerprint Setup**) in your Ubuntu application menu.
- **Guided CLI installer (`fingerprint-setup`)**:
  - Verifies hardware & firmware before making any system changes.
  - Idempotent and resumable — safe to re-run at any time.
  - Installs the driver as a proper `.deb` package (`libfprint-goodix5503`).
  - One-command `uninstall` restores Ubuntu's stock `libfprint-2-2`.
- **Security-first design**:
  - Pinned driver git commit with local tamper detection.
  - Python pairing dependencies pinned by exact version and SHA-256 hash.
  - Official Lenovo Windows driver blobs verified by SHA-256 (used locally only to compute the PSK encoding).
  - Never flashes or modifies sensor firmware.
  - Host PSK stored root-only (`0600`) at `/var/lib/fprint/goodix5503/psk.bin`.
  - Your password always remains available as a fallback (and is required once after boot to unlock the GNOME keyring).

---

## Supported Hardware

| Component | Supported |
| :--- | :--- |
| **USB Device ID** | `27c6:5503` (Shenzhen Goodix Technology Co., Ltd.) |
| **Application Firmware** | `GF3208_RTSEC_APP_10062`, `GF3258_RTSEC_APP_10062`, `GF3208_RTSEC_APP_10063`, `GF3258_RTSEC_APP_10063` |
| **IAP** | `MILAN_RTSEC_IAP_10027` |
| **OS / Architecture** | Ubuntu 24.04 LTS / Debian-based (`x86_64`) |

Check if your laptop has this sensor:

```bash
lsusb -d 27c6:5503
```

---

## Quick Start

### Option 1: Install `.deb` Package (Recommended)

Download the latest `.deb` from the [Releases page](https://github.com/muddasirfaiyaj66/Goodix-Ubuntu-fingerprint-unlock/releases/latest) (or via `curl`), install it, and run setup:

```bash
curl -fLO https://github.com/muddasirfaiyaj66/Goodix-Ubuntu-fingerprint-unlock/releases/download/v1.1.0/goodix-ubuntu-fingerprint-unlock_1.1.0_all.deb
sudo apt install ./goodix-ubuntu-fingerprint-unlock_1.1.0_all.deb
fingerprint-setup
```

### Option 2: Run from Source

```bash
git clone https://github.com/muddasirfaiyaj66/Goodix-Ubuntu-fingerprint-unlock.git
cd Goodix-Ubuntu-fingerprint-unlock
./fingerprint-setup
```

> **Note:** Run `./fingerprint-setup` as your **normal user** (do **not** prefix with `sudo`). It will ask for `sudo` only at the specific steps that require root access.

During the first-time setup, you will be asked to:
1. Confirm the one-time sensor pairing (`y`), then type `REPLACE WINDOWS PAIRING`.
   - This writes a new random 32-byte key to the sensor. Firmware is **not** modified.
   - If you dual-boot with Windows, Windows Hello fingerprint login will need to be re-enrolled in Windows.
2. Add your first fingerprint in the **Fingerprint Setup** window (~40 training samples + 8 verification checks).

Once finished, lock your screen (`Super + L`) and touch the sensor to unlock!

---

## Usage

After installation, `fingerprint-setup` and `fingerprint-gui` are available from anywhere (`~/.local/bin`):

| Command | Description |
| :--- | :--- |
| `fingerprint-gui` | Open the graphical Fingerprint Setup window (or search **Fingerprint Setup** in your app menu) |
| `fingerprint-setup` | Run or resume the guided setup |
| `fingerprint-setup optimize` | Enable 5-retry PAM profile (`max-tries=5 timeout=20`) + background sensor warm-up |
| `fingerprint-setup status` | Show sensor, driver, pairing, PAM, and enrolled finger status |
| `fingerprint-setup enroll` | Add another fingerprint |
| `fingerprint-setup verify` | Test fingerprint matching in terminal |
| `fingerprint-setup list` | List enrolled fingers |
| `fingerprint-setup delete` | Delete an enrolled finger (or `all`) |
| `fingerprint-setup pam on\|off` | Enable or disable fingerprint authentication in PAM |
| `fingerprint-setup uninstall` | Disable PAM, remove the custom driver, and restore Ubuntu's stock `libfprint-2-2` |

---

## How It Works

1. **System & hardware check** — verifies `x86_64` Ubuntu/Debian and USB ID `27c6:5503`.
2. **Build dependencies** — installs required build tools from official Ubuntu repositories.
3. **Pinned driver fetch** — clones `RubarMo/goodix-5503-10062-linux` at a pinned commit and aborts if modified.
4. **Read-only firmware probe** — checks that your sensor's firmware and IAP match the supported list.
5. **Driver build & install** — builds `libfprint-goodix5503` as your user and installs the `.deb` via `apt`.
6. **One-time PSK pairing** — generates a random 32-byte key, pairs it with the sensor after explicit confirmation, and saves it root-only (`0600`).
7. **PAM integration** — enables Ubuntu's standard `fprintd` PAM profile (`pam-auth-update --enable fprintd`) for lock screen, login, `sudo`, and polkit prompts.
8. **GUI enrollment** — opens `fingerprint-gui` to enroll and test your fingerprints.

Logs and local build state are stored privately in `~/.local/share/fingerprint-setup/` (`0700`).

---

## Building the `.deb` Locally

```bash
git clone https://github.com/muddasirfaiyaj66/Goodix-Ubuntu-fingerprint-unlock.git
cd Goodix-Ubuntu-fingerprint-unlock
bash packaging/build-deb.sh
```

The package is written to `dist/goodix-ubuntu-fingerprint-unlock_<version>_all.deb`.

---

## Troubleshooting

- **First login after boot asks for password:** This is normal on Ubuntu — your login password is needed once per boot to decrypt the GNOME keyring. Fingerprint works for lock screen, `sudo`, and admin prompts afterwards.
- **Frequent "Move your finger slightly" during enrollment:** Lift your finger completely between presses and vary the angle/edges slightly so the 40-sample model captures enough distinct ridge features.
- **Sensor not responding after a failed probe:** Power off the laptop completely (full shutdown, not reboot) and turn it back on to reset the USB sensor state.
- **Check logs:** `~/.local/share/fingerprint-setup/install.log` and `journalctl -u fprintd -b`.

---

## Uninstall / Rollback

To completely revert to Ubuntu's default driver and password-only login:

```bash
fingerprint-setup uninstall
```

If installed via `.deb`, you can also remove the package afterwards:

```bash
sudo apt remove goodix-ubuntu-fingerprint-unlock
```

---

## Credits & Licenses

- **This project (`fingerprint-setup`, `fingerprint-gui`)**: licensed under the [MIT License](LICENSE).
- **Underlying driver**: fetched and built at install time from [RubarMo/goodix-5503-10062-linux](https://github.com/RubarMo/goodix-5503-10062-linux) (fork of [Duro02/goodix-5503-linux](https://github.com/Duro02/goodix-5503-linux)), built on [libfprint](https://gitlab.freedesktop.org/libfprint/libfprint) — licensed under **LGPL-2.1-or-later**.
