# 🐧 Arch Linux + Sway Dotfiles

> Minimal, fast, and reproducible Wayland desktop configuration for **Arch Linux** powered by **Sway**, styled in **Catppuccin Mocha**, managed with **GNU Stow**, and equipped with hardware-agnostic system backup & restore scripts.

<p align="center">
  <img src="./assets/desktop.png" alt="Clean Desktop & Minimal Flat Swaybar" width="100%" />
</p>

---

## ✨ Minimal Flat Swaybar (`status.sh`)

<p align="center">
  <img src="./assets/swaybar.png" alt="Swaybar Close-up — Catppuccin Mocha Minimal Flat Theme" />
</p>

- Native `swaybar` (`26px` height, translucent `#11111bb3` background) paired with a pure-Bash status script (`~/.config/sway/status.sh`) — zero external bar daemon overhead.
- Displays live `wf-recorder` indicator (`󰑋 REC`), network state (Ethernet / USB tether / Wi-Fi), PipeWire volume, screen brightness, dynamic RAM usage, battery state, date/time, and Arch Linux badge separated by subtle Catppuccin Mocha accents.
- Reads backlight, battery, network, and memory directly from `/sys` & `/proc`, and refreshes instantaneously via `SIGUSR1` when adjusting volume or brightness.

---

## 🛠️ Stack Overview

| Category | Component |
| :--- | :--- |
| **OS & Boot** | Arch Linux (`linux-lts` UKI, `systemd` initramfs hook, `zram-generator` with `zstd`) |
| **Window Manager** | [Sway](https://github.com/swaywm/sway) (borderless tiling, `smart_gaps`, touchpad tap & natural scroll) |
| **Status Bar** | `swaybar` + custom Catppuccin Mocha minimal flat `status.sh` |
| **Terminal** | [foot](https://codeberg.org/dnkl/foot) |
| **Shell & Prompt** | [Fish](https://fishshell.com/) + [Fisher](https://github.com/jorgebucaran/fisher) (`pure-fish/pure`) |
| **Launcher** | [fuzzel](https://codeberg.org/dnkl/fuzzel) (Catppuccin Mocha) |
| **Editors** | [Helix](https://helix-editor.com/) (TUI) & [Zed](https://zed.dev/) (GUI) |
| **File Managers** | [Yazi](https://github.com/sxyazi/yazi) (TUI) & PCManFM (GUI) |
| **Browser** | [Helium Browser](https://imput.net/) (`helium-browser-bin`) |
| **Input Method** | `fcitx5` + `fcitx5-unikey` (Wayland environment via `environment.d`) |
| **Clipboard** | `wl-clipboard` + `cliphist` |
| **Screenshots & Video** | `grim` + `slurp` + `swappy` / `wf-recorder` (`record.sh`) |
| **Audio** | PipeWire + WirePlumber (with ALSA power-save pop fix) |
| **Power & Memory** | `auto-cpufreq` + `earlyoom` + `swayidle` / `swaylock` |
| **Theme & Fonts** | Catppuccin Mocha Green Standard, Papirus-Dark icons, JetBrainsMono Nerd Font |
| **Dotfiles Manager** | [GNU Stow](https://www.gnu.org/software/stow/) |

---

## 📂 Repository Structure

```text
dotfiles/
├── assets/          # Desktop and Swaybar screenshots
├── bash/            # Bash login profile & interactive shell settings (~/.bash_profile, ~/.bashrc)
├── bg/              # Wallpaper assets (~/bg)
├── environment.d/   # Wayland user session variables (~/.config/environment.d)
├── fcitx5/          # Fcitx5 & Unikey input method settings (~/.config/fcitx5)
├── fish/            # Fish shell configuration & Fisher plugin list (~/.config/fish)
├── foot/            # Foot terminal configuration (~/.config/foot)
├── fuzzel/          # Fuzzel launcher configuration (~/.config/fuzzel)
├── gtk-3.0/         # GTK 3 theme & font settings (~/.config/gtk-3.0)
├── gtk-4.0/         # GTK 4 theme settings (~/.config/gtk-4.0)
├── gtkrc-2.0/       # Legacy GTK 2 settings (~/.gtkrc-2.0)
├── helix/           # Helix editor configuration (~/.config/helix)
├── mimeapps/        # XDG default application associations (~/.config/mimeapps.list)
├── pacseek/         # Pacseek TUI package browser settings (~/.config/pacseek)
├── pcmanfm/         # PCManFM & LibFM configuration (~/.config/pcmanfm, ~/.config/libfm)
├── sway/            # Sway config, minimal flat status.sh, & wf-recorder helper (~/.config/sway)
├── system/          # Sanitized /etc configs, package lists (pacman/AUR), & enabled systemd units
├── xsettingsd/      # XSettings daemon config for XWayland apps (~/.config/xsettingsd)
├── yazi/            # Yazi terminal file manager settings (~/.config/yazi)
├── zed/             # Zed editor configuration (~/.config/zed)
├── backup.sh        # Automated exporter & sanitizer for packages, services, and /etc configs
└── restore.sh       # Automated full-system & dotfiles installer for Arch Linux
```

---

## ⌨️ Keybindings

The `Super` (`Mod4` / Windows) key is set as `$mod`.

### 🚀 Applications & Session

| Keybinding | Action |
| :--- | :--- |
| `$mod + Return` | Open terminal (`foot`) |
| `$mod + Space` | Application launcher (`fuzzel`) |
| `$mod + B` | Open Helium browser (`helium-browser`) |
| `$mod + Z` | Open Zed editor (`zeditor`) |
| `$mod + P` | Open PCManFM file manager (`pcmanfm`) |
| `$mod + V` | Clipboard history picker (`cliphist` + `fuzzel`) |
| `$mod + C` | Wipe clipboard history (`cliphist wipe`) |
| `$mod + M` | Trigger left mouse click at cursor |
| `$mod + X` | Lock screen immediately (`swaylock`) |
| `$mod + Shift + Q` | Close focused window |
| `$mod + Shift + C` | Reload Sway configuration |
| `$mod + Shift + E` | Exit Sway session (with confirmation prompt) |
| `$mod + Escape` | Power off system |

### 📸 Screenshots & Screen Recording

| Keybinding | Action |
| :--- | :--- |
| `Print` | Interactive area screenshot (`grim` + `slurp` + `swappy`) |
| `Shift + Print` | Toggle area screen recording (`wf-recorder`) |
| `$mod + Print` | Toggle full-screen recording (`wf-recorder`) |
| `$mod + Shift + Print` | Toggle area screen recording with desktop audio |

> Pressing any recording shortcut a second time cleanly stops `wf-recorder`, clears the `󰑋 REC` badge on Swaybar, and saves the video to `~/Videos/recording_<timestamp>.mp4`.

### 🪟 Window & Workspace Navigation

| Keybinding | Action |
| :--- | :--- |
| `$mod + [h/j/k/l]` or `Arrows` | Move focus left / down / up / right |
| `$mod + Shift + [h/j/k/l]` or `Arrows` | Move window left / down / up / right |
| `$mod + 1..0` | Switch to workspace 1–10 |
| `$mod + Shift + 1..0` | Move container to workspace 1–10 |
| `$mod + Shift + B` / `$mod + Shift + V` | Split horizontally / vertically |
| `$mod + S` / `$mod + W` / `$mod + E` | Layout: stacking / tabbed / toggle split |
| `$mod + F` | Toggle fullscreen |
| `$mod + Shift + Space` | Toggle floating mode |
| `$mod + D` | Toggle focus between tiling and floating layers |
| `$mod + A` | Focus parent container |
| `$mod + Shift + Minus` / `$mod + Minus` | Send window to / cycle scratchpad |
| `$mod + R` | Enter resize mode (`Enter` or `Escape` to exit) |

### 🔊 Hardware Media & Brightness

- **Audio:** `XF86AudioRaiseVolume` / `XF86AudioLowerVolume` (`±1%`), `XF86AudioMute`, `XF86AudioMicMute`
- **Backlight:** `XF86MonBrightnessUp` / `XF86MonBrightnessDown` (`±1%`)
- Volume and brightness bindings signal `status.sh` via `SIGUSR1` for zero-latency Swaybar updates.

---

## 🚀 Installation & Usage

### 1. Clone the Repository

```bash
git clone https://github.com/dmnhut/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### 2. Option A — Full System & Dotfiles Restore (Arch Linux)

Run [`restore.sh`](./restore.sh) on a fresh or existing Arch Linux machine to reproduce the complete setup:

```bash
chmod +x restore.sh
./restore.sh
```

**What `restore.sh` automates:**
1. Installs official repository packages from `system/pkglist` and auto-detects CPU microcode (`amd-ucode` or `intel-ucode`).
2. Bootstraps `paru` (if not installed) and installs AUR packages from `system/aurlist`.
3. Symlinks all user configurations into `$HOME` with **GNU Stow**.
4. Restores `/etc` configurations (`pacman.conf`, `mkinitcpio.conf` with `MODULES_DECOMPRESS="yes"`, `zram-generator.conf`, `iwd`, `logind.conf`, audio pop & PC speaker modprobe rules), dynamically populates `MODULES=()` for the host's GPU (`amdgpu` / `i915`), NVMe, and root filesystem (`ext4` / `btrfs` / `xfs` / `f2fs`), generates `/etc/kernel/cmdline` using the host's root `PARTUUID`, and rebuilds locales & UKI/initramfs.
5. Enables system and user `systemd` units (`iwd`, `systemd-networkd`, `systemd-resolved`, `auto-cpufreq`, `earlyoom`, `paccache.timer`, `fstrim.timer`, `pipewire`, `wireplumber`, etc.).
6. Installs [Fisher](https://github.com/jorgebucaran/fisher) and syncs Fish shell plugins.

### 3. Option B — Stow User Dotfiles Only

To link user-level configs without touching system packages or `/etc`:

```bash
stow --target="$HOME" \
  bash bg environment.d fcitx5 fish foot fuzzel \
  gtk-3.0 gtk-4.0 gtkrc-2.0 helix mimeapps \
  pacseek pcmanfm sway xsettingsd yazi zed
```

Or link individual modules selectively:

```bash
stow sway foot fish fuzzel helix yazi zed
```

Reload Sway anytime with `$mod + Shift + C`.

---

## 🔄 Syncing System Changes

Whenever packages, enabled services, or `/etc` tunings change, run [`backup.sh`](./backup.sh):

```bash
./backup.sh
```

- Exports explicitly installed native packages (`system/pkglist`, excluding CPU-specific microcode) and AUR packages (`system/aurlist`).
- Snapshots enabled system and user `systemd` units (`system/services-system`, `system/services-user`).
- Copies and sanitizes `/etc` configuration files into `system/etc/` — stripping machine-specific `UUID` / `PARTUUID` identifiers and hardware module arrays so the repository remains portable and safe to publish publicly.
