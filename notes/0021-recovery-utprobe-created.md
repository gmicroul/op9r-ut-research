# recovery-based UT probe image created

Input:

- `/home/phablet/op9r-ut-research/recovery_b.img`
- SHA256: `e5e459e043fde7e108f9a8403373714afd93a7268ac37a2acdf7af1b14fac47f`

Output:

- `/home/phablet/op9r-ut-research/test-recovery-utprobe.img`
- SHA256: `62757f5f756669abc6e4f6cd509126095b2f37d3e926f1f9396a3c0deef66455`

## Recovery unpack facts

- HEADER_VER: 2
- KERNEL_SZ: 51998736
- RAMDISK_SZ: 15703422
- RECOV_DTBO_SZ: 2293829
- DTB_SZ: 9404950
- OS_VERSION: 13.0.0
- OS_PATCH_LEVEL: 2024-01
- PAGESIZE: 4096
- RAMDISK_FMT: lz4_legacy

Recovery ramdisk root:

- `/init` is symlink to `/system/bin/init`
- `/system/bin/recovery` exists
- `/system/bin/adbd` exists
- rc files under `/system/etc/init/`
- recovery fstab at `/system/etc/recovery.fstab`

## Modification

Kept `/init` unchanged. Added:

- `/system/etc/init/utprobe.rc`
- `/system/bin/utprobe.sh`

`utprobe.rc` runs on `post-fs` and on `sys.boot_completed=1` if reached.

Probe writes:

- `/tmp/utprobe/marker`
- `/tmp/utprobe/log.txt`
- also attempts to write log to `/dev/kmsg`

Probe records cmdline, partitions, block/by-name, linux/esp existence, and attempts a read-only ext4 mount of linux partition to `/tmp/ut-linux-ro`.

## Next test

Temporary boot:

```bash
fastboot boot test-recovery-utprobe.img
```

Expected:

- Device should boot recovery, or recovery UI/adb.
- If adb is available:

```bash
adb devices
adb shell 'cat /tmp/utprobe/log.txt 2>/dev/null; ls -la /tmp/utprobe 2>/dev/null'
```

If no adb but screen shows recovery, report what screen shows.

If black screen, force reboot; no partitions were flashed.
