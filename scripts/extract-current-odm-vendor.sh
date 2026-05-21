#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$HOME/Downloads}"
sudo umount mnt-odm-img 2>/dev/null || true
sudo umount mnt-vendor-img 2>/dev/null || true
mkdir -p mnt-odm-img mnt-vendor-img
rm -f odm_a.img vendor_a.img
adb exec-out sh -c 'dd if=/dev/block/sda15 bs=512 skip=11466752 count=67920 2>/dev/null' > odm_a.img
adb exec-out sh -c 'dd if=/dev/block/sda15 bs=512 skip=8415232 count=3051240 2>/dev/null' > vendor_a.img
stat -c "%n %s" odm_a.img vendor_a.img
sudo mount -o loop,ro -t erofs odm_a.img mnt-odm-img
sudo mount -o loop,ro -t erofs vendor_a.img mnt-vendor-img
ls -la mnt-odm-img/lib64 | head -20
ls -la mnt-odm-img/priv-app | head -20
ls -la mnt-vendor-img/lib64 | head -20
