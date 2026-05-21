# UT probe init boot image created

Created output:

- `/home/phablet/op9r-ut-research/test-ut-probe-magiskboot.img`
- SHA256: `76a6a2fcc584b8e6faf20d72cbe51ae668d9b4b2eb55e3473aa76b0d20d57a9f`

Input:

- `/home/phablet/op9r-ut-research/boot_b.img`
- SHA256: `97e9fa0367252bddeac599424b6181974bf590c6e5c19c1cb127edf6cfb72dcf`

## Modification

This image is the first real UT boot-chain probe. It does not try to boot Ubuntu Touch yet.

Ramdisk changes:

- Original Android `/init` moved to `/init.android`.
- Added a shell wrapper `/init`.
- Copied host `/usr/bin/busybox` into ramdisk as `/busybox`.
- Wrapper mounts devtmpfs/proc/sysfs best-effort.
- Wrapper writes early boot probe info to `/dev/ut_probe.log` and tries to copy it to `/debug_ramdisk/ut_probe.log`.
- Wrapper then `exec /init.android "$@"` to continue stock Android boot.

Probe log includes:

- marker start/end
- date
- `/proc/cmdline`
- `/proc/partitions`
- `/dev/block` listing
- by-name candidates
- existence of `/dev/block/by-name/linux`, `/dev/block/by-name/esp`, `/dev/block/sda26`, `/dev/block/sda25`

## Repack metadata

- HEADER_VER: 2
- KERNEL_SZ: 51998736
- RAMDISK_SZ: 3887538
- DTB_SZ: 9404950
- OS_VERSION: 13.0.0
- OS_PATCH_LEVEL: 2024-01
- PAGESIZE: 4096
- RAMDISK_FMT: lz4_legacy

## Next test

```bash
fastboot boot test-ut-probe-magiskboot.img
```

Expected if wrapper works:

- Android should still boot.
- If it fails, likely shell/busybox cannot run as `/init` at first stage or Android init requires original binary at `/init`.

After boot, try to find the log:

```bash
adb shell 'su -c "ls -l /debug_ramdisk /dev/ut_probe.log 2>/dev/null; cat /debug_ramdisk/ut_probe.log 2>/dev/null; cat /dev/ut_probe.log 2>/dev/null"'
```

If normal Android boot hides those paths, use recovery/adb shell after temporary boot if available.
