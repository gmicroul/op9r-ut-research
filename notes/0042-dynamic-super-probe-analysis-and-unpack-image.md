# dynamic super probe analysis and offline unpack image

Input log: `/home/phablet/op9r-ut-research/ut-dynamic-super-probe.log`

## Findings

- Boot slot: `_b`
- Dynamic partitions enabled: `ro.boot.dynamic_partitions=true`
- `super` block: `/dev/block/by-name/super -> /dev/block/sda15`
- Super size: `7516192768` bytes (`14680064` sectors)
- Kernel has device-mapper support:
  - `/proc/devices` includes block major `252 device-mapper`
  - `/sys/module/dm_mod` exists
- But recovery ramdisk lacks Android logical partition userspace tools:
  - no `lpdump`
  - no `lpunpack`
  - no `dmctl`
  - no `dmsetup`
- `/dev/block/mapper` does not exist because logical partitions were not created.
- Recovery fstab confirms logical dynamic partitions:
  - `system /system ext4 ... slotselect,avb=vbmeta_system,logical,first_stage_mount`
  - `system_ext /system_ext ext4 ... logical,first_stage_mount`
  - `product /product ext4 ... logical,first_stage_mount`
  - `vendor /vendor ext4 ... logical,first_stage_mount`
  - `odm /odm ext4 ... logical,first_stage_mount`
- Android product AB partitions list: `boot,dtbo,odm,product,recovery,system,system_ext,vbmeta,vbmeta_system,vendor`

## Interpretation

The phone/kernel can support dynamic logical partitions, but this fastboot-booted recovery environment does not include the userspace tools needed to parse super metadata and create `/dev/block/mapper/*` devices.

So there are two paths:

1. Add/import `lpdump`/`dmctl`/`liblp` userspace into recovery ramdisk and make it create logical partitions.
2. Avoid dm userspace for now and do offline extraction/probing from `super` into files under the Linux partition.

For non-destructive progress, created option 2 first.

## Created image

- `/home/phablet/op9r-ut-research/test-recovery-dynamic-super-unpack.img`
- SHA256: `07b985c3c3767b06c7263d0807765dd7bf7628270694144418af7dbf0b709cda`

## What the image does

Readonly against Android `super`, but writes extracted candidate raw files to Linux partition:

- Mounts linux partition: `/dev/block/by-name/linux` to `/tmp/linux`
- Creates:
  - `/tmp/linux/ut-work/android-rootfs`
  - `/tmp/linux/ut-work/super-scan`
- Scans `super` at 1MiB alignment for filesystem magic:
  - ext4 magic at offset `+1080`: `53 ef`
  - erofs magic at offset `+1024`: `e2 e1 f5 e0`
- For each candidate, copies a candidate region from `super` into `/tmp/linux/ut-work/super-scan/*.raw`
- Attaches it to a loop device
- Tries readonly mount into `/tmp/linux/ut-work/android-rootfs/candN_ext4` or `candN_erofs`
- Persists log:
  - `/tmp/ut-dynamic-super-unpack.log`
  - `/tmp/linux/ut-work/logs/ut-dynamic-super-unpack.log`

## Test command

```bash
fastboot boot test-recovery-dynamic-super-unpack.img
adb shell 'cat /tmp/linux/ut-work/logs/ut-dynamic-super-unpack.log' > ut-dynamic-super-unpack.log
```

Then inspect:

```bash
adb shell 'find /tmp/linux/ut-work/android-rootfs -maxdepth 2 -type d | sort'
```

## Caveat

This is a heuristic extractor, not true liblp parsing. It may produce too-large raw files or miss partitions if layout is not simple/contiguous. If this finds mounted Android roots, we can bind/copy them into UT `/android`. If it does not, next step is to import/build Android `liblp` userspace tools (`lpdump`, `dmctl` or `lpunpack`) for arm64 and inject them into recovery.
