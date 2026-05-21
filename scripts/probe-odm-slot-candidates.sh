#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$HOME/Downloads}"
sudo umount mnt-odm-img 2>/dev/null || true
mkdir -p mnt-odm-img
rm -f odm_candidate_*.img

probe() {
  name="$1"; shift
  rm -f "$name.img"
  while [ "$#" -gt 0 ]; do
    skip="$1"; count="$2"; shift 2
    adb exec-out sh -c "dd if=/dev/block/sda15 bs=512 skip=$skip count=$count 2>/dev/null" >> "$name.img"
  done
  echo "===== $name ====="
  stat -c "%n %s" "$name.img"
  dump.erofs -s "$name.img" 2>&1 | grep -E "Filesystem blocks|inode count|created|UUID" || true
  fsck.erofs "$name.img" 2>&1 | head -3 || true
  sudo umount mnt-odm-img 2>/dev/null || true
  sudo mount -o loop,ro -t erofs "$name.img" mnt-odm-img 2>/dev/null || true
  ls -ld mnt-odm-img/lib64 mnt-odm-img/priv-app 2>&1 | head -5 || true
}

# Known candidates from all metadata copies.
probe odm_meta2_single 11466752 67920
probe odm_meta0_four 11466752 68608 1256448 314368 8341504 16384 12013568 14776
probe odm_first_plus_vendor_tail 11466752 68608 11535360 291840 12844032 45776
probe odm_first_plus_bigball_tail 11466752 68608 11076608 390144
probe odm_physical_after_first 11466752 406224
