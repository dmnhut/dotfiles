#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS_DIR="$DOTFILES_DIR/system"
ETC_DIR="$SYS_DIR/etc"

echo "==> Backing up sanitized & generalized system configurations to: $SYS_DIR"
rm -rf "$ETC_DIR"
mkdir -p "$ETC_DIR"

# 1. Export official packages (excluding CPU-specific microcode for cross-machine portability) and AUR packages
echo "  -> Saving official (pkglist) and AUR (aurlist) package lists..."
pacman -Qnqe | grep -vE '^(amd-ucode|intel-ucode)$' | sort > "$SYS_DIR/pkglist"
pacman -Qmq  | sort > "$SYS_DIR/aurlist"

# 2. Export enabled systemd services (system & user)
echo "  -> Saving enabled systemd services..."
systemctl list-unit-files --state=enabled --no-legend --no-pager \
  | awk '{print $1}' | sort > "$SYS_DIR/services-system"

systemctl --user list-unit-files --state=enabled --no-legend --no-pager \
  | awk '{print $1}' | sort > "$SYS_DIR/services-user"

# 3. Copy /etc configuration files (free of hardware-specific identifiers)
ETC_FILES=(
  "/etc/environment"
  "/etc/locale.conf"
  "/etc/locale.gen"
  "/etc/vconsole.conf"
  "/etc/makepkg.conf"
  "/etc/mkinitcpio.conf"
  "/etc/mkinitcpio.d/linux-lts.preset"
  "/etc/pacman.conf"
  "/etc/modprobe.d/audio_disable_powersave.conf"
  "/etc/modprobe.d/disable-pcspkr.conf"
  "/etc/systemd/logind.conf"
  "/etc/systemd/zram-generator.conf"
  "/etc/systemd/network/20-wired.network"
  "/etc/iwd/main.conf"
  "/etc/X11/xorg.conf.d/00-keyboard.conf"
)

echo "  -> Copying and generalizing /etc configuration files..."
for src in "${ETC_FILES[@]}"; do
  if [ -f "$src" ]; then
    rel="${src#/etc/}"
    dest="$ETC_DIR/$rel"
    mkdir -p "$(dirname "$dest")"
    cp -f "$src" "$dest"
  fi
done

# Generalize MODULES=() in mkinitcpio.conf (restore.sh auto-detects GPU/NVMe/rootfs per machine)
if [ -f "$ETC_DIR/mkinitcpio.conf" ]; then
  sed -i 's/^MODULES=.*/MODULES=()/g' "$ETC_DIR/mkinitcpio.conf"
fi

# 4. Save kernel cmdline parameters (stripping machine-specific root=PARTUUID=... and rootfstype=...)
if [ -f /etc/kernel/cmdline ]; then
  mkdir -p "$ETC_DIR/kernel"
  sed -E 's/\b(root|rootfstype)=[^ ]+\s*//g; s/\s+/ /g; s/^ //; s/ $//' /etc/kernel/cmdline \
    > "$ETC_DIR/kernel/cmdline.params"
fi

# 5. Save anonymized fstab template (stripping partition UUIDs and device names)
if [ -f /etc/fstab ]; then
  sed -E \
    -e 's|^#\s*/dev/.*|# <device>|g' \
    -e 's|^(PART)?UUID=[^[:space:]]+|<YOUR_PARTITION_UUID>|g' \
    /etc/fstab > "$ETC_DIR/fstab.template"
fi

echo "==> Backup completed (free of UUIDs or sensitive data)!"
echo "    - Official packages : $(wc -l < "$SYS_DIR/pkglist") packages"
echo "    - AUR packages      : $(wc -l < "$SYS_DIR/aurlist") packages"
echo "    - /etc config files : $(find "$ETC_DIR" -type f | wc -l) files"
