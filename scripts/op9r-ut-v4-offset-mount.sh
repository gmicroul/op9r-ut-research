#!/system/bin/sh
LOG=/tmp/op9r-ut-v4.log
PLOG=/tmp/linux/ut-work/logs/op9r-ut-v4.log
exec >>$LOG 2>&1
set -x

stamp() { echo "===== $1 ====="; date 2>/dev/null || true; }

stamp START
SUPER=/dev/block/by-name/super
[ -e "$SUPER" ] || SUPER=/dev/block/sda15

# Create loop devices for the linear extents of key partitions
# From host-side ALP0 parsing of the 2MB dump:
#
# vendor_a: ext[13] @0x100d6000 + 0x1ca0000 sectors (916MB contiguous)
#                      @8415232*512 = 4308598784 bytes, size 1875968*512 = 960M
#
# odm_a: ext[15] @11466752*512 + 68608 sectors (34MB)
#                     @5870977024 bytes, size 68608*512 = 34MB
#        ext[16] @1256448*512 + 314368 sectors (154MB)
#                     @643301376 bytes, size 314368*512 = 154MB  (this is EARLIER in super)
#
# system_a: ext[0] @2048*512 + 1254400 sectors (612MB contiguous)
#                    @1048576 bytes, size 1254400*512 = 640MB
#
# We'll use losetup with -o offset -s size

mkdir -p /tmp/mnt-vendor /tmp/mnt-odm /tmp/mnt-system /tmp/mnt-odm-ext16

echo "=== Losetup vendor_a (ext[13]: +4308598784, 960MB) ==="
losetup -d /dev/block/loop0 2>/dev/null || true
losetup -o 4308598784 -r /dev/block/loop0 "$SUPER" 2>&1
echo "rc=$?"
echo "device info:"
ls -la /dev/block/loop0

echo "=== mount vendor_a ==="
mount -o ro /dev/block/loop0 /tmp/mnt-vendor 2>&1
echo "rc=$?"
mount | grep mnt-vendor

echo "=== vendor_a top ==="
ls /tmp/mnt-vendor 2>/dev/null | head -40

echo "=== vendor_a build.prop ==="
cat /tmp/mnt-vendor/build.prop 2>/dev/null | head -30

echo "=== vendor_a etc/init ==="
ls /tmp/mnt-vendor/etc/init/ 2>/dev/null | head -20

echo "=== vendor_a etc/vintf ==="
ls /tmp/mnt-vendor/etc/vintf/ 2>/dev/null | head -20

echo "=== vendor_a etc/fstab ==="
cat /tmp/mnt-vendor/etc/fstab.qcom 2>/dev/null | head -40
cat /tmp/mnt-vendor/etc/fstab-wlan.qcom 2>/dev/null | head -10

# Now odm_a - first extent
echo "=== Losetup odm_a extent[15] (+5870977024, 34MB) ==="
losetup -d /dev/block/loop1 2>/dev/null || true
losetup -o 5870977024 -r /dev/block/loop1 "$SUPER" 2>&1
echo "rc=$?"

echo "=== mount odm_a ext[15] ==="
mount -o ro /dev/block/loop1 /tmp/mnt-odm 2>&1
echo "rc=$?"
mount | grep mnt-odm
ls /tmp/mnt-odm 2>/dev/null | head -40

# odm_a second extent
echo "=== Losetup odm_a extent[16] (+643301376, 154MB) ==="
losetup -d /dev/block/loop2 2>/dev/null || true
losetup -o 643301376 -r /dev/block/loop2 "$SUPER" 2>&1
echo "rc=$?"

echo "=== mount odm_a ext[16] ==="
mount -o ro /dev/block/loop2 /tmp/mnt-odm-ext16 2>&1
echo "rc=$?"
mount | grep mnt-odm
ls /tmp/mnt-odm-ext16 2>/dev/null | head -40

# system_a first extent
echo "=== Losetup system_a (ext[0]: +1048576, 640MB) ==="
losetup -d /dev/block/loop3 2>/dev/null || true
losetup -o 1048576 -r /dev/block/loop3 "$SUPER" 2>&1
echo "rc=$?"

echo "=== mount system_a ==="
mount -o ro /dev/block/loop3 /tmp/mnt-system 2>&1
echo "rc=$?"
mount | grep mnt-system
ls /tmp/mnt-system 2>/dev/null | head -40
cat /tmp/mnt-system/build.prop 2>/dev/null | head -10

stamp END

cp "$LOG" /tmp/linux/ut-work/logs/ 2>/dev/null || true
sync