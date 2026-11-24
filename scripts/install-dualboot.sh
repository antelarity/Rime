#!/usr/bin/env bash
#
# Semi-automated dual-boot installer.
#
# Contract:
#   * Detect disks and show their layout.
#   * Refuse to shrink NTFS (never touch a Windows filesystem here).
#   * Prompt for the target disk and the allocation size.
#   * Enforce a minimum NixOS root size.
#   * Create partitions ONLY in unallocated space; never destroy existing ones.
#   * Reuse an existing ESP if present; format only the new root partition.
#   * Mount root -> /mnt and ESP -> /mnt/boot, then print (do not run) the
#     handoff command for nixos-install / nixos-anywhere.
#
# This script must NEVER run disko in destroy mode on a disk with existing
# partitions. It may only create partitions in free space.
set -euo pipefail

MIN_ROOT_MIB=20480 # 20 GiB minimum NixOS root.

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
info() { printf '\n==> %s\n' "$*"; }

need() { command -v "$1" >/dev/null 2>&1 || die "missing required tool: $1"; }

for tool in lsblk parted blkid mkfs.ext4 mount umount; do
  need "$tool"
done

[[ $EUID -eq 0 ]] || die "run as root (partitioning/formatting require it)"

# ---------------------------------------------------------------------------
# 1. Detect disks.
# ---------------------------------------------------------------------------
info "Disks"
lsblk -dpno NAME,SIZE,MODEL

read -rp 'Target disk (e.g. /dev/nvme0n1): ' DISK
[[ -b "$DISK" ]] || die "not a block device: $DISK"

# ---------------------------------------------------------------------------
# 2. Refuse to shrink NTFS, and show what is already on the disk.
# ---------------------------------------------------------------------------
info "Existing partitions on $DISK"
lsblk -pno NAME,SIZE,FSTYPE,LABEL "$DISK"

if blkid --match-tag TYPE --output value "$DISK" 2>/dev/null | grep -qi ntfs; then
  die "$DISK contains NTFS; refusing to shrink a Windows filesystem"
fi
while read -r part; do
  [[ -z "$part" ]] && continue
  if [[ "$(blkid -o value -s TYPE "$part" 2>/dev/null || true)" == ntfs* ]]; then
    die "$part is NTFS; refusing to shrink a Windows filesystem"
  fi
done < <(lsblk -pnro NAME "$DISK" | tail -n +2)

# ---------------------------------------------------------------------------
# 3. Prompt for allocation size; enforce the minimum.
# ---------------------------------------------------------------------------
info "Free space on $DISK"
parted "$DISK" unit MiB print free

read -rp "Root size in MiB (minimum ${MIN_ROOT_MIB}): " ROOT_MIB
[[ "$ROOT_MIB" =~ ^[0-9]+$ ]] || die "size must be an integer number of MiB"
(( ROOT_MIB >= MIN_ROOT_MIB )) || die "root must be at least ${MIN_ROOT_MIB} MiB"

# ---------------------------------------------------------------------------
# 4. Find a free region large enough. Only unallocated space is ever used.
# ---------------------------------------------------------------------------
free_start="$(parted -m "$DISK" unit MiB print free |
  awk -F: -v need="$ROOT_MIB" '$5 == "free" && $4 + 0 >= need { print $2; exit }')"
[[ -n "$free_start" ]] || die "no free region of at least ${ROOT_MIB} MiB on $DISK"

free_end="$(awk -v s="$free_start" -v n="$ROOT_MIB" 'BEGIN { printf "%.0f", s + n }')"
info "Creating ${ROOT_MIB} MiB root at ${free_start}-${free_end} MiB in free space"

# Create the root partition strictly inside the free region. No existing
# partition is modified or removed.
parted -s "$DISK" unit MiB mkpart primary ext4 "${free_start}MiB" "${free_end}MiB"
partprobe "$DISK"
sleep 1

ROOT_PART="$(lsblk -pnro NAME "$DISK" | tail -n1)"
[[ -b "$ROOT_PART" ]] || die "could not determine the new root partition"

# ---------------------------------------------------------------------------
# 5. Reuse an existing ESP if present; otherwise create one in free space.
# ---------------------------------------------------------------------------
ESP_PART="$(lsblk -pnro NAME,FSTYPE "$DISK" | awk '$2 == "vfat" { print $1; exit }')"
if [[ -n "$ESP_PART" ]]; then
  info "Reusing existing ESP: $ESP_PART (not formatted)"
else
  info "No ESP found on $DISK"
  read -rp "ESP device path to reuse, or leave blank to create one: " ESP_PART
  if [[ -z "$ESP_PART" ]]; then
    esp_start="$(parted -m "$DISK" unit MiB print free |
      awk -F: '$5 == "free" && $4 + 0 >= 512 { print $2; exit }')"
    [[ -n "$esp_start" ]] || die "no free space for an ESP"
    esp_end="$(awk -v s="$esp_start" 'BEGIN { printf "%.0f", s + 512 }')"
    parted -s "$DISK" unit MiB mkpart ESP fat32 "${esp_start}MiB" "${esp_end}MiB"
    parted -s "$DISK" set "$(lsblk -pnro NAME "$DISK" | tail -n1 | tr -dc '0-9')" esp on || true
    partprobe "$DISK"
    sleep 1
    ESP_PART="$(lsblk -pnro NAME "$DISK" | tail -n1)"
    mkfs.fat -F 32 "$ESP_PART"
  fi
fi
[[ -b "$ESP_PART" ]] || die "invalid ESP device: $ESP_PART"

# ---------------------------------------------------------------------------
# 6. Format the new root, mount everything.
# ---------------------------------------------------------------------------
info "Formatting new root $ROOT_PART (ext4)"
mkfs.ext4 -F "$ROOT_PART"

info "Mounting"
mount "$ROOT_PART" /mnt
mkdir -p /mnt/boot
mount "$ESP_PART" /mnt/boot

# ---------------------------------------------------------------------------
# 7. Hand off. Printed, never executed automatically.
# ---------------------------------------------------------------------------
cat <<EOF

==> Partitions are mounted under /mnt. Next steps (review, then run):

  # Generate the hardware config for the target, if you need one:
  nixos-generate-config --root /mnt

  # Local install:
  nixos-install --root /mnt

  # Or deploy over the network with nixos-anywhere in mount mode:
  nixos-anywhere --disko-mode mount --target-host <user>@<host> .

This script never destroys existing partitions; only free space was used.
EOF
