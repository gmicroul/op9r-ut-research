#!/system/bin/sh
set -eu
DEV=/dev/block/by-name/linux
MNT=/tmp/linux
LOG=/tmp/format-linux-for-ut.log
exec > "$LOG" 2>&1

echo "=== format linux partition for UT ==="
date 2>/dev/null || true
echo "dev=$DEV"
ls -l "$DEV"

# Make sure it is not mounted.
umount "$MNT" 2>/dev/null || true
umount "$DEV" 2>/dev/null || true
mkdir -p "$MNT"

# Extra guard: verify by-name target is sda26.
TARGET="$(readlink -f "$DEV" 2>/dev/null || echo unknown)"
echo "target=$TARGET"
if [ "$TARGET" != "/dev/block/sda26" ]; then
  echo "ABORT: expected /dev/block/sda26, got $TARGET"
  exit 10
fi

# Format as ext4. Recovery has /system/bin/mke2fs.
/system/bin/mke2fs -t ext4 -L UTROOT "$DEV"

# Mount and create marker directories.
mount -t ext4 "$DEV" "$MNT"
mkdir -p "$MNT/ut-rootfs" "$MNT/ut-work" "$MNT/lost+found"
cat > "$MNT/UTROOT.README" <<README
This partition is reserved for OnePlus 9R Ubuntu Touch bringup.
Device: /dev/block/by-name/linux -> /dev/block/sda26
Formatted by recovery script.
README
sync
ls -la "$MNT"
umount "$MNT"
echo "DONE"
