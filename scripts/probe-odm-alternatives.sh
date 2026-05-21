#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$HOME/Downloads}"
sudo umount mnt-odm-img 2>/dev/null || true
rm -rf mnt-odm-img odm_*.img
mkdir -p mnt-odm-img

mkimg() {
  name="$1"; shift
  rm -f "$name.img"
  while [ "$#" -gt 0 ]; do
    skip="$1"; count="$2"; shift 2
    adb exec-out sh -c "dd if=/dev/block/sda15 bs=512 skip=$skip count=$count 2>/dev/null" >> "$name.img"
  done
  stat -c "%n %s" "$name.img"
  fsck.erofs "$name.img" 2>&1 | head -5 || true
  sudo umount mnt-odm-img 2>/dev/null || true
  if sudo mount -o loop,ro -t erofs "$name.img" mnt-odm-img 2>/dev/null; then
    echo "MOUNT $name ok"
    ls -ld mnt-odm-img mnt-odm-img/lib64 mnt-odm-img/priv-app 2>&1 | head -10 || true
  else
    echo "MOUNT $name fail"
  fi
}

# current metadata single extent; known too small, kept as baseline
mkimg odm_meta2 11466752 67920

# full metadata 0 order
mkimg odm_meta0_order 11466752 68608 1256448 314368 8341504 16384 12013568 14776

# try moving the big second extent to the end / alternate sequence
mkimg odm_alt1 11466752 68608 8341504 16384 12013568 14776 1256448 314368

# try contiguous physical range from first odm sector, sized to erofs blocks rounded up
mkimg odm_contig 11466752 406224
