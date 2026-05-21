# First look: /dev/block/sda partition table

Source: dumps/manual-sda-parted-20260521.txt

## Observations

This is only /dev/block/sda, not the whole device. Qualcomm/UFS phones usually expose multiple LUNs, so bootloader-critical partitions are likely on other block devices such as sdb/sdc/sde/etc.

Visible on sda:

- super: 7516 MB
- recovery_a: 105 MB
- recovery_b: 105 MB
- vbmeta_system_a: 65.5 KB
- vbmeta_system_b: 65.5 KB
- metadata: 16.8 MB
- userdata: 244 GB
- persist / persist_bkp
- modem/carrier/op2 related partitions

## Important conclusions

1. Dynamic partitions are present.
   - `super` exists and is about 7.5 GB.
   - system/vendor/product/odm are probably logical partitions inside super.

2. A/B recovery exists.
   - recovery_a and recovery_b are separate 105 MB partitions.

3. This dump does not show boot_a/boot_b, vendor_boot_a/b, dtbo_a/b, vbmeta_a/b.
   - They are probably on another UFS LUN.
   - Need by-name listing or parted print for all /dev/block/sd*.

4. Do not infer boot strategy from sda alone.
   - We still need full by-name and fastboot getvar all.

## Next data needed

Run one of these on the phone:

```bash
adb shell 'for d in /dev/block/sd?; do echo ==== $d ====; su -c "parted -s $d print" 2>/dev/null || parted -s $d print 2>/dev/null; done'
```

Or at minimum:

```bash
adb shell 'ls -la /dev/block/by-name 2>/dev/null || ls -la /dev/block/bootdevice/by-name 2>/dev/null'
adb shell 'for p in boot_a boot_b vendor_boot_a vendor_boot_b dtbo_a dtbo_b vbmeta_a vbmeta_b abl_a abl_b xbl_a xbl_b; do x=/dev/block/by-name/$p; [ -e $x ] || x=/dev/block/bootdevice/by-name/$p; [ -e $x ] && echo "$p -> $(readlink -f $x)"; done'
```

Need fastboot too:

```bash
fastboot getvar all
fastboot getvar current-slot
fastboot oem device-info
```
