#!/usr/bin/env bash
#
# Create a single-root NixOS install in the unallocated space of an existing
# disk. Existing partitions are never resized, formatted, or removed; an
# existing ESP is reused when present.
set -euo pipefail

min_root_mib=20480

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
info() { printf '\n==> %s\n' "$*"; }
need() { command -v "$1" >/dev/null 2>&1 || die "missing required tool: $1"; }

for tool in lsblk blkid parted partprobe mkfs.ext4 mkfs.fat awk grep mount mountpoint; do
  need "$tool"
done

[[ $EUID -eq 0 ]] || die "run as root (partitioning/formatting require it)"
mountpoint -q /mnt && die "/mnt is already mounted"

# 1. Pick the target disk.
info "Disks"
lsblk -dpno NAME,SIZE,MODEL

read -rp 'Target disk (e.g. /dev/nvme0n1): ' disk
[[ -b "$disk" ]] || die "not a block device: $disk"

# 2. Never touch NTFS.
info "Existing partitions on $disk"
lsblk -pno NAME,SIZE,FSTYPE,LABEL "$disk"

if blkid --match-tag TYPE --output value "$disk" 2>/dev/null | grep -qi ntfs; then
  die "$disk contains NTFS; refusing to shrink a Windows filesystem"
fi
while read -r part; do
  [[ -n "$part" ]] || continue
  [[ "$(blkid -o value -s TYPE "$part" 2>/dev/null || true)" != ntfs* ]] ||
    die "$part is NTFS; refusing to shrink a Windows filesystem"
done < <(lsblk -pnro NAME "$disk" | tail -n +2)

# 3. Choose the root size.
info "Free space on $disk"
parted "$disk" unit MiB print free

read -rp "Root size in MiB (minimum $min_root_mib): " root_mib
[[ "$root_mib" =~ ^[0-9]+$ ]] || die "size must be an integer number of MiB"
(( root_mib >= min_root_mib )) || die "root must be at least $min_root_mib MiB"

# 4. Create the root in the first large enough free region.
free_start=$(parted -m "$disk" unit MiB print free |
  awk -F: -v need="$root_mib" '$5 == "free" && $4 + 0 >= need { print $2; exit }')
[[ -n "$free_start" ]] || die "no free region of at least $root_mib MiB on $disk"

free_end=$(awk -v s="$free_start" -v n="$root_mib" 'BEGIN { printf "%.0f", s + n }')
info "Creating ${root_mib} MiB root at ${free_start}-${free_end} MiB in free space"

parted -s "$disk" unit MiB mkpart primary ext4 "${free_start}MiB" "${free_end}MiB"
partprobe "$disk"
udevadm settle 2>/dev/null || sleep 1

root_part=$(lsblk -pnro NAME "$disk" | tail -n1)
[[ -b "$root_part" ]] || die "could not determine the new root partition"

# 5. Reuse an existing ESP, or create one in free space.
esp_part=$(lsblk -pnro NAME,FSTYPE "$disk" | awk '$2 == "vfat" { print $1; exit }')
if [[ -n "$esp_part" ]]; then
  info "Reusing existing ESP: $esp_part (not formatted)"
else
  info "No ESP found on $disk"
  read -rp "ESP device path to reuse, or leave blank to create one: " esp_part
  if [[ -z "$esp_part" ]]; then
    esp_start=$(parted -m "$disk" unit MiB print free |
      awk -F: '$5 == "free" && $4 + 0 >= 512 { print $2; exit }')
    [[ -n "$esp_start" ]] || die "no free space for an ESP"
    esp_end=$(awk -v s="$esp_start" 'BEGIN { printf "%.0f", s + 512 }')

    parted -s "$disk" unit MiB mkpart ESP fat32 "${esp_start}MiB" "${esp_end}MiB"
    esp_num=$(parted -m "$disk" unit MiB print |
      awk -F: '$1 ~ /^[0-9]+$/ { n = $1 } END { print n }')
    [[ -n "$esp_num" ]] || die "could not determine the new ESP partition number"
    parted -s "$disk" set "$esp_num" esp on

    partprobe "$disk"
    udevadm settle 2>/dev/null || sleep 1
    esp_part=$(lsblk -pnro NAME "$disk" | tail -n1)
    mkfs.fat -F 32 "$esp_part"
  fi
fi
[[ -b "$esp_part" ]] || die "invalid ESP device: $esp_part"

# 6. Format the new root and mount.
info "Formatting new root $root_part (ext4)"
mkfs.ext4 -F "$root_part"

info "Mounting"
mount "$root_part" /mnt
mkdir -p /mnt/boot
mount "$esp_part" /mnt/boot

# 7. Print the handoff; never execute an installer automatically.
cat <<EOF

==> Partitions are mounted under /mnt.

Next steps (review, then run):

  # Generate the hardware configuration for the target:
  nixos-generate-config --root /mnt

  # Install NixOS:
  nixos-install --root /mnt

Only free space was used; no existing partition was changed.
EOF
