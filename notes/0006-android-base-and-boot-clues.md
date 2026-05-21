# Android base and boot clues

Source: dumps/manual-getprop-cmdline-20260521.txt

## Confirmed device identity

- ro.product.device = OnePlus9R
- ro.product.vendor.device = OnePlus9R
- androidboot.project_codename = instantnoodle
- androidboot.platform_name = SM8250
- androidboot.platform_id = 356
- androidboot.prjname = 20828
- androidboot.hw_version = 13
- androidboot.rf_version = 11

The real code name we care about for ports is likely `instantnoodle`.

## Android base

- Android release: 13
- SDK: 33
- vendor fingerprint: OnePlus/OnePlus9R_IND/OnePlus9R:13/RKQ1.211119.001/R.13ebe75-46-14c2fc:user/release-keys
- kernel: 4.19.304-perf-g5dea892fe7e4

## Boot clues

- booted environment currently reports `androidboot.mode=recovery`
- `androidboot.slot_suffix=_b`
- `androidboot.verifiedbootstate=orange`
- `androidboot.enable_dm_verity=1`
- `ro.bootimage.build.fingerprint` was empty in this context

## Interpretation

1. Device is OnePlus 9R / instantnoodle on Qualcomm SM8250.
2. This is Android 13 on a 4.19 kernel.
3. The current shell was captured from recovery, not normal Android, so some properties may be missing or behave differently.
4. The active slot at boot-time appears to have been `_b`.
5. The device is unlocked or at least boots with verified boot orange state.

## Porting implications

- A 4.19 kernel on Android 13 is a better match for a recent Halium / UT base than very old Android 10 devices, but still needs real device-tree / kernel work.
- Because the shell came from recovery, we still need a normal Android boot capture if possible.
- We should identify whether the stock boot image can be unpacked and reused as the kernel+ramdisk base.

## Next required data

Need a stock boot image dump from the active slot and ideally the inactive slot too:

- /dev/block/by-name/boot_a
- /dev/block/by-name/boot_b
- dtbo_a/b
- vbmeta_a/b
- vbmeta_system_a/b

Then inspect boot header version, kernel cmdline, and ramdisk structure.

## Immediate next action

If adb root or recovery shell has dd access:

```bash
mkdir -p /sdcard/op9r-ut-backup
for p in boot_a boot_b dtbo_a dtbo_b vbmeta_a vbmeta_b vbmeta_system_a vbmeta_system_b recovery_a recovery_b; do
  dd if=/dev/block/by-name/$p of=/sdcard/op9r-ut-backup/$p.img bs=4M
done
```

Then pull to host and inspect with boot image tools.
