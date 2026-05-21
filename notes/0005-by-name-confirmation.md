# by-name confirmation

Source: dumps/manual-by-name-20260521.txt

## Confirmed mapping

- boot_a -> /dev/block/sde11
- boot_b -> /dev/block/sde35
- dtbo_a -> /dev/block/sde17
- dtbo_b -> /dev/block/sde41
- vbmeta_a -> /dev/block/sde16
- vbmeta_b -> /dev/block/sde40
- recovery_a -> /dev/block/sda16
- recovery_b -> /dev/block/sda17
- super -> /dev/block/sda15
- userdata -> /dev/block/sda24
- esp -> /dev/block/sda25
- linux -> /dev/block/sda26
- xbl_a -> /dev/block/sdb1
- xbl_b -> /dev/block/sdc1
- abl_a -> /dev/block/sde8
- abl_b -> /dev/block/sde32

## Critical negative finding

No vendor_boot_a or vendor_boot_b exists.

This confirms first UT/Halium boot experiments should focus on boot_a/boot_b and keep stock dtbo initially.

## Likely first boot strategy

1. Preserve stock slot and all critical partitions.
2. Check current active slot.
3. Back up boot_a/b, dtbo_a/b, vbmeta_a/b, recovery_a/b, vbmeta_system_a/b.
4. Build a test boot.img using the stock boot image parameters and UT/Halium initramfs.
5. Try `fastboot boot test-boot.img` first if supported.
6. If `fastboot boot` is unsupported, flash only inactive slot boot partition, not current slot:
   - current slot a => flash boot_b
   - current slot b => flash boot_a
7. Keep dtbo stock for the first boot.
8. Do not touch xbl/abl/modem/dsp/persist/modemst/fsg.

## Data still needed before building boot image

- current slot
- full getprop
- /proc/cmdline
- stock boot image dump from boot_a and boot_b
- fastboot getvar all
- bootloader unlock status

## Useful commands

```bash
getprop ro.boot.slot_suffix
getprop ro.boot.slot
cat /proc/cmdline
uname -a
fastboot getvar current-slot
fastboot getvar all
fastboot oem device-info
```

Dump boot images from Android/recovery shell if root is available:

```bash
mkdir -p /sdcard/op9r-ut-backup
for p in boot_a boot_b dtbo_a dtbo_b vbmeta_a vbmeta_b vbmeta_system_a vbmeta_system_b recovery_a recovery_b; do
  dd if=/dev/block/by-name/$p of=/sdcard/op9r-ut-backup/$p.img bs=4M
done
```

Then pull from host:

```bash
adb pull /sdcard/op9r-ut-backup ./op9r-ut-backup
```
