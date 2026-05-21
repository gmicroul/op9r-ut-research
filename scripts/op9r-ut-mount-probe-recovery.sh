#!/system/bin/sh
LOG=/tmp/op9r-ut-mount-probe.log
PLOG=/tmp/linux/ut-work/logs/op9r-ut-mount-probe.log
exec >>$LOG 2>&1

set -x

stamp() { echo "===== $1 ====="; date 2>/dev/null || true; }
read_hex_le() { dd if="$1" bs=1 skip="$2" count="$3" 2>/dev/null | od -An -tx1 | tr -d ' \n'; }
read_str() { dd if="$1" bs=1 skip="$2" count="$3" 2>/dev/null | tr '\000' ' ' | sed 's/ *$//'; }

stamp START
cat /proc/cmdline
getprop ro.boot.slot_suffix
getprop ro.boot.slot
getprop ro.hardware
getprop sys.usb.config

stamp DEVICES
ls -l /dev/block/by-name 2>/dev/null
ls -l /dev/binder /dev/hwbinder /dev/vndbinder 2>/dev/null
cat /proc/filesystems
mount

stamp LINUX_PARTITION
mkdir -p /tmp/linux
mount -o ro /dev/block/by-name/linux /tmp/linux 2>/dev/null || mount -o ro /dev/block/sda26 /tmp/linux 2>/dev/null || true
mount | grep /tmp/linux || true
ls -la /tmp/linux 2>/dev/null || true
mkdir -p /tmp/linux/ut-work/logs /tmp/linux/ut-work/mount-probe 2>/dev/null || true

SUPER=/dev/block/by-name/super
[ -e "$SUPER" ] || SUPER=/dev/block/sda15

stamp SUPER_RAW_HEX
# Dump first 2MB of super to a file for host-side parsing
dd if="$SUPER" bs=512 count=4096 of=/tmp/super-first2M 2>/dev/null
# Also dump just the header areas (0-128K) in hex
dd if="$SUPER" bs=1 count=131072 2>/dev/null | od -An -tx1 -v > /tmp/super-header-hex.txt
echo "super_header_hex_saved: $(wc -l /tmp/super-header-hex.txt) lines"
ls -l /tmp/super-first2M /tmp/super-header-hex.txt

stamp SUPER_MAGIC_SCAN
for off in 0 4096 8192 12288 16384 1048576 1052672 1056768 1060864; do
    magic=$(read_hex_le "$SUPER" "$off" 4)
    echo "probe_magic off=$off magic=$magic"
done

stamp SUPER_GEOMETRY
# Dump raw header bytes at META=12288 for decode on host
dd if="$SUPER" bs=1 skip=12288 count=256 2>/dev/null | od -An -tx1 -v > /tmp/super-header-at-12288.hex
echo "header_hex_dump:"
cat /tmp/super-header-at-12288.hex

stamp BYNAME_BOOTABLE
ls -l /dev/block/by-name/system_a /dev/block/by-name/vendor_a /dev/block/by-name/odm_a /dev/block/by-name/product_a /dev/block/by-name/system_ext_a /dev/block/by-name/recovery_a /dev/block/by-name/recovery_b /dev/block/by-name/boot_a /dev/block/by-name/boot_b /dev/block/by-name/vbmeta_a /dev/block/by-name/vbmeta_b /dev/block/by-name/vbmeta_system_a /dev/block/by-name/vbmeta_system_b 2>/dev/null

# List all my_* partitions
echo "=== my_* partitions ==="
ls -l /dev/block/by-name/my_* 2>/dev/null

stamp SUPER_SECTOR_SIZE
# Read first 4 bytes of super (magic) and also check size
dd if="$SUPER" bs=1 count=4 2>/dev/null | od -An -tx1
# Dump the entire ALP0 header area (META=12288, first 8KB)
dd if="$SUPER" bs=512 count=16 skip=24 2>/dev/null | od -An -tx1 -v > /tmp/super-alp0-area.hex
echo "alp0_area_saved"

stamp BYNAME_SIZES
for p in system_a vendor_a odm_a product_a system_ext_a my_bigball_a my_heytap_a my_product_a my_stock_a my_preload_a my_carrier_a my_company_a my_engineering_a my_manifest_a my_region_a; do
    dev="/dev/block/by-name/$p"
    if [ -L "$dev" ]; then
        real=$(readlink "$dev")
        size=$(cat "/sys/block/$(basename "$real")/size" 2>/dev/null || echo "unknown")
        echo "partition $p -> $real size=$size"
    fi
done

stamp SUPER_BLOCKDEV_SIZES
for devpath in /dev/block/by-name/super /dev/block/sda; do
    [ -e "$devpath" ] && echo "super_dev $(readlink -f "$devpath") size=$(cat /sys/block/$(basename $(readlink -f "$devpath"))/size 2>/dev/null || echo unknown)"
done

stamp KERNEL_VERSION
cat /proc/version 2>/dev/null || true
uname -a 2>/dev/null || true

stamp VENDOR_FSTAB
# Read fstabs from vendor partition directly if possible
mkdir -p /tmp/vendor-mnt
mount -o ro /dev/block/by-name/vendor_a /tmp/vendor-mnt 2>/dev/null && echo "vendor_a_mounted" && ls -la /tmp/vendor-mnt/etc/fstab* 2>/dev/null && cat /tmp/vendor-mnt/etc/fstab.qcom 2>/dev/null | head -30 && umount /tmp/vendor-mnt 2>/dev/null || echo "vendor_a_mount_fail"
mount -o ro /dev/block/by-name/odm_a /tmp/vendor-mnt 2>/dev/null && echo "odm_a_mounted" && ls -la /tmp/vendor-mnt/etc/fstab* 2>/dev/null && umount /tmp/vendor-mnt 2>/dev/null || echo "odm_a_mount_fail"
mount -o ro /dev/block/by-name/system_a /tmp/vendor-mnt 2>/dev/null && echo "system_a_mounted" && ls -la /tmp/vendor-mnt/etc/fstab* 2>/dev/null && umount /tmp/vendor-mnt 2>/dev/null || echo "system_a_mount_fail"

stamp END
cp "$LOG" "$PLOG" 2>/dev/null || true
sync

# Copy hex dumps to persistent storage
cp /tmp/super-*.hex /tmp/linux/ut-work/mount-probe/ 2>/dev/null || true
cp /tmp/super-first2M /tmp/linux/ut-work/mount-probe/ 2>/dev/null || true
sync