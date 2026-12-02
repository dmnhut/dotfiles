#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS_DIR="$DOTFILES_DIR/system"
ETC_DIR="$SYS_DIR/etc"

STOW_PKGS=(
  bash
  bg
  environment.d
  fcitx5
  fish
  foot
  fuzzel
  gtk-3.0
  gtk-4.0
  gtkrc-2.0
  helix
  mimeapps
  pacseek
  pcmanfm
  sway
  xsettingsd
  yazi
  zed
)

echo "=========================================================="
echo "  ARCH LINUX SYSTEM & DOTFILES RESTORE"
echo "=========================================================="

# 1. Install official packages + auto-detect CPU microcode (AMD / Intel)
if [ -f "$SYS_DIR/pkglist" ]; then
  echo "==> [1/6] Installing official packages from pkglist..."
  sudo pacman -Syu --needed --noconfirm - < "$SYS_DIR/pkglist"
fi

if grep -q "AuthenticAMD" /proc/cpuinfo 2>/dev/null; then
  echo "  -> Detected AMD CPU: installing amd-ucode..."
  sudo pacman -S --needed --noconfirm amd-ucode
elif grep -q "GenuineIntel" /proc/cpuinfo 2>/dev/null; then
  echo "  -> Detected Intel CPU: installing intel-ucode..."
  sudo pacman -S --needed --noconfirm intel-ucode
fi

# 2. Install paru (AUR helper) and AUR packages from aurlist
if ! command -v paru >/dev/null 2>&1; then
  echo "==> [2/6] Bootstrapping paru (AUR helper)..."
  sudo pacman -S --needed --noconfirm base-devel git
  tmp_paru="$(mktemp -d)"
  git clone https://aur.archlinux.org/paru.git "$tmp_paru/paru"
  (cd "$tmp_paru/paru" && makepkg -si --noconfirm)
  rm -rf "$tmp_paru"
fi

if [ -f "$SYS_DIR/aurlist" ] && [ -s "$SYS_DIR/aurlist" ]; then
  echo "==> [2/6] Installing AUR packages from aurlist..."
  paru -S --needed --noconfirm - < "$SYS_DIR/aurlist"
fi

# 3. Deploy user dotfiles via GNU Stow
echo "==> [3/6] Symlinking dotfiles into $HOME via GNU Stow..."
mkdir -p "$HOME/.config"
for pkg in "${STOW_PKGS[@]}"; do
  if [ -d "$DOTFILES_DIR/$pkg" ]; then
    echo "  -> stow $pkg"
    stow --restow --adopt -d "$DOTFILES_DIR" -t "$HOME" "$pkg"
  fi
done
git -C "$DOTFILES_DIR" checkout -- . 2>/dev/null || true

# 4. Restore /etc system configurations (hardware-adaptive)
if [ -d "$ETC_DIR" ]; then
  echo "==> [4/6] Restoring system configurations in /etc..."
  while IFS= read -r -d '' file; do
    rel="${file#"$ETC_DIR"/}"
    # Skip template and parameter files
    if [[ "$rel" == "fstab.template" || "$rel" == "kernel/cmdline.params" ]]; then
      continue
    fi
    target="/etc/$rel"
    echo "  -> Copy $target"
    sudo install -Dm644 "$file" "$target"
  done < <(find "$ETC_DIR" -type f -print0)

  # Auto-detect GPU (amdgpu / i915), NVMe, and root filesystem for MODULES=() in /etc/mkinitcpio.conf
  if [ -f /etc/mkinitcpio.conf ]; then
    mods=()
    if lspci 2>/dev/null | grep -qiE "VGA.*AMD|Display.*AMD|3D.*AMD" || lsmod | grep -q "^amdgpu"; then
      mods+=("amdgpu")
    elif lspci 2>/dev/null | grep -qiE "VGA.*Intel|Display.*Intel" || lsmod | grep -q "^i915"; then
      mods+=("i915")
    fi
    if lsblk -dno NAME 2>/dev/null | grep -q "^nvme"; then
      mods+=("nvme")
    fi
    root_fs_mod="$(findmnt -no FSTYPE / || true)"
    if [[ "$root_fs_mod" =~ ^(ext4|btrfs|xfs|f2fs)$ ]]; then
      mods+=("$root_fs_mod")
    fi
    mod_str="${mods[*]}"
    echo "  -> Setting MODULES=($mod_str) in /etc/mkinitcpio.conf"
    sudo sed -i "s/^MODULES=.*/MODULES=($mod_str)/" /etc/mkinitcpio.conf
  fi

  # Auto-detect current machine's root (/) PARTUUID and FSTYPE to generate /etc/kernel/cmdline
  if [ -f "$ETC_DIR/kernel/cmdline.params" ]; then
    root_partuuid="$(findmnt -no PARTUUID / || true)"
    root_fstype="$(findmnt -no FSTYPE / || echo ext4)"
    custom_params="$(cat "$ETC_DIR/kernel/cmdline.params")"
    if [ -n "$root_partuuid" ]; then
      echo "  -> Generating /etc/kernel/cmdline with current root PARTUUID..."
      echo "root=PARTUUID=$root_partuuid rootfstype=$root_fstype $custom_params" \
        | sudo tee /etc/kernel/cmdline >/dev/null
    fi
  fi

  echo "  -> Regenerating locales and initramfs (mkinitcpio -P)..."
  sudo locale-gen
  sudo mkinitcpio -P
fi

# 5. Apply auxiliary tweaks & enable systemd services
echo "==> [5/6] Enabling system and user systemd services..."
sudo rm -f /usr/share/applications/pcmanfm-desktop-pref.desktop

if getent group seat >/dev/null 2>&1; then
  sudo usermod -aG seat "$USER" || true
fi

SYS_SERVICES=(
  auto-cpufreq.service
  earlyoom.service
  fstrim.timer
  getty@tty1.service
  iwd.service
  paccache.timer
  rtkit-daemon.service
  systemd-networkd.service
  systemd-resolved.service
  systemd-timesyncd.service
  upower.service
)
for svc in "${SYS_SERVICES[@]}"; do
  sudo systemctl enable "$svc" 2>/dev/null || true
done

USER_SERVICES=(
  p11-kit-server.socket
  pipewire-pulse.socket
  pipewire.socket
  wireplumber.service
)
for usvc in "${USER_SERVICES[@]}"; do
  systemctl --user enable "$usvc" 2>/dev/null || true
done

# 6. Install Fisher & Fish shell plugins
if command -v fish >/dev/null 2>&1; then
  echo "==> [6/6] Installing Fisher & Fish shell plugins..."
  fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update' || true
fi

echo "=========================================================="
echo "  DONE! Reboot the system (sudo reboot) to apply all changes."
echo "=========================================================="
