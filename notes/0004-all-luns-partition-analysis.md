# All LUN partition analysis

Source: dumps/manual-all-sd-parted-20260521.txt

## Confirmed storage layout

UFS LUNs visible:

- sda: main large LUN, 253 GB
- sdb: xbl_a + xbl_config_a
- sdc: xbl_b + xbl_config_b
- sdd: cdt/ddr/mdmddr engineering calibration LUN
- sde: main boot firmware A/B LUN
- sdf: modem EFS/NV partitions

## Important partitions

### sda

- super: 7516 MB
- recovery_a: 105 MB
- recovery_b: 105 MB
- vbmeta_system_a/b: 65.5 KB each
- metadata: 16.8 MB
- userdata: 32.8 GB currently
- esp: 499 MB, boot+esp flag
- linux: 210 GB ext4

Note: userdata has been reduced and two PC/Linux style partitions exist:

- esp
- linux

This means the device has already been repartitioned or experimented with. Do not assume stock partition layout.

### sde

A slot:

- boot_a: 101 MB
- dtbo_a: 25.2 MB
- vbmeta_a: 65.5 KB
- recovery_a is on sda
- no vendor_boot_a is visible

B slot:

- boot_b: 101 MB
- dtbo_b: 25.2 MB
- vbmeta_b: 65.5 KB
- recovery_b is on sda
- no vendor_boot_b is visible

Also present:

- abl_a/b
- modem_a/b
- dsp_a/b
- bluetooth_a/b
- tz/hyp/aop/keymaster/cmnlib/cmnlib64/devcfg/qupfw/uefisecapp
- vm-linux_a/b and vm-system_a/b

### sdb/sdc

- xbl_a/xbl_b and xbl_config_a/b are isolated on separate LUNs.

### sdf

Contains modem EFS/NV critical data:

- modemst1
- modemst2
- fsg
- fsc
- mdm1m9kefs*

Never touch these unless explicitly backing up/restoring radio calibration.

## Key conclusions for Ubuntu Touch port

1. There is no visible vendor_boot partition.
   - This is good: first boot artifact likely only needs boot.img plus dtbo/vbmeta handling.
   - Need Android version/getprop to confirm boot header version and ramdisk placement.

2. boot_a/boot_b are 101 MB.
   - Enough space for a Halium/UT boot image.

3. dtbo_a/b exist and are 25.2 MB.
   - Keep stock dtbo initially.
   - Do not modify dtbo until display/touch requires it.

4. AVB is present.
   - vbmeta_a/b and vbmeta_system_a/b exist.
   - For custom boot, bootloader unlock may allow boot but AVB may still need disable-verification/disable-verity vbmeta.

5. Dynamic partitions are present through super.
   - system/vendor/product/odm live inside super.
   - For first UT bringup, preserve stock Android vendor/super if possible and boot custom rootfs/initramfs.

6. Device has custom esp/linux partitions.
   - This may be useful for storing Ubuntu rootfs later.
   - Need mount info and exact filesystem labels/UUIDs.

## Safe first strategy

Do not flash yet.

Next needed data:

```bash
getprop
cat /proc/cmdline
ls -la /dev/block/by-name 2>/dev/null || ls -la /dev/block/bootdevice/by-name 2>/dev/null
fastboot getvar all
fastboot getvar current-slot
fastboot oem device-info
```

Also inspect existing esp/linux partitions:

```bash
blkid /dev/block/sda25 /dev/block/sda26 2>/dev/null
mkdir -p /cache/linux_test
mount -o ro /dev/block/sda26 /cache/linux_test && ls -la /cache/linux_test | head && umount /cache/linux_test
```

Only mount read-only for now.

## Partitions to back up before any flashing

Critical unique/calibration partitions:

- persist
- persist_bkp
- modemst1
- modemst2
- fsg
- fsc
- mdm1m9kefs1/2/3/c
- opporeserve1
- modem_a/b
- bluetooth_a/b
- dsp_a/b
- param
- op1/op2
- devinfo

Boot experiment partitions to back up:

- boot_a/b
- dtbo_a/b
- vbmeta_a/b
- vbmeta_system_a/b
- recovery_a/b
- super metadata info, not necessarily full 7.5GB immediately
