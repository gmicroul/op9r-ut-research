#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$BASE_DIR/boot_magisk_marker_work"
TOOLS="$BASE_DIR/boot_magisk_work/tools"
BOOT="$BASE_DIR/boot_b.img"
OUT="$BASE_DIR/test-marker-magiskboot.img"
MAGISKBOOT="$TOOLS/magiskboot"

if [ ! -x "$MAGISKBOOT" ]; then
  echo "Missing magiskboot: $MAGISKBOOT" >&2
  echo "Run scripts/repack_boot_with_magiskboot.sh first." >&2
  exit 1
fi
if [ ! -f "$BOOT" ]; then
  echo "Missing boot image: $BOOT" >&2
  exit 1
fi

rm -rf "$WORK"
mkdir -p "$WORK"
cd "$WORK"
cp "$BOOT" boot.img

echo "[+] unpacking stock boot"
"$MAGISKBOOT" unpack boot.img | tee unpack.log

if [ ! -f ramdisk.cpio ]; then
  echo "Missing ramdisk.cpio after unpack" >&2
  exit 1
fi

mkdir ramdisk-root
cd ramdisk-root
cpio -idmv < ../ramdisk.cpio > ../ramdisk-extract.log 2>&1

cat > ut_marker.txt <<EOF
OnePlus 9R Ubuntu Touch marker test
created_by=Hermes
purpose=verify modified ramdisk repack boots
EOF

# Add a harmless marker under debug_ramdisk too if the directory exists.
if [ -d debug_ramdisk ]; then
  cat > debug_ramdisk/ut_marker.txt <<EOF
OnePlus 9R Ubuntu Touch marker test inside debug_ramdisk
EOF
fi

# Preserve ownership as root:root in archive by running cpio as current user with numeric owner 0:0.
find . | cpio -o -H newc --owner 0:0 > ../ramdisk.cpio.new
cd ..

mv ramdisk.cpio ramdisk.cpio.stock
mv ramdisk.cpio.new ramdisk.cpio

echo "[+] repacking marker boot image"
"$MAGISKBOOT" repack boot.img marker.img | tee repack.log
cp marker.img "$OUT"

cd "$BASE_DIR"
sha256sum boot_b.img "$OUT" | tee "$WORK/sha256.txt"
ls -lh boot_b.img "$OUT"

echo
cat <<EOF
Created:
  $OUT

Test from fastboot:
  fastboot boot test-marker-magiskboot.img

Expected: Android still boots normally. This only verifies a modified ramdisk can boot.
EOF
