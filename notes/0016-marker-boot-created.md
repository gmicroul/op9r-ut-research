# marker ramdisk boot image created

Created by script:

```bash
scripts/make_marker_boot.sh
```

Input:

- `/home/phablet/op9r-ut-research/boot_b.img`
- SHA256: `97e9fa0367252bddeac599424b6181974bf590c6e5c19c1cb127edf6cfb72dcf`

Output:

- `/home/phablet/op9r-ut-research/test-marker-magiskboot.img`
- SHA256: `eb4e7434d5d8d88eb1313365e8e6a4003d4d91c769739d38c75255df2a74652f`

Modification:

- Added `/ut_marker.txt` inside ramdisk cpio.
- Added `/debug_ramdisk/ut_marker.txt` if `debug_ramdisk/` exists.

Magiskboot repack metadata:

- HEADER_VER: 2
- KERNEL_SZ: 51998736
- RAMDISK_SZ: 3308581
- SECOND_SZ: 0
- RECOV_DTBO_SZ: 0
- DTB_SZ: 9404950
- OS_VERSION: 13.0.0
- OS_PATCH_LEVEL: 2024-01
- PAGESIZE: 4096
- RAMDISK_FMT: lz4_legacy

## Next test

```bash
fastboot boot test-marker-magiskboot.img
```

Expected: Android boots normally. This verifies that a modified ramdisk, not just a no-op repack, is accepted by the boot chain.
