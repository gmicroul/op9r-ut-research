# magiskboot no-op repack created

The user copied boot_b.img into `/home/phablet/op9r-ut-research/boot_b.img`. The script `scripts/repack_boot_with_magiskboot.sh` was run locally.

## Initial issue fixed

First run failed because `file` was missing. Script was patched to make `file` optional.

Second run failed with `Exec format error` because the script picked x86_64 magiskboot on an aarch64 host. Script was patched to select magiskboot according to `uname -m`.

## Successful run summary

Input:

- `/home/phablet/op9r-ut-research/boot_b.img`
- SHA256: `97e9fa0367252bddeac599424b6181974bf590c6e5c19c1cb127edf6cfb72dcf`

Magiskboot unpack output:

- HEADER_VER: 2
- KERNEL_SZ: 51998736
- RAMDISK_SZ: 3308502
- SECOND_SZ: 0
- RECOV_DTBO_SZ: 0
- DTB_SZ: 9404950
- OS_VERSION: 13.0.0
- OS_PATCH_LEVEL: 2024-01
- PAGESIZE: 4096
- NAME: empty
- CMDLINE: `androidboot.console=ttyMSM0 androidboot.hardware=qcom androidboot.memcg=1 androidboot.usbcontroller=a600000.dwc3 cgroup.memory=nokmem,nosocket loop.max_part=7 lpm_levels.sleep_disabled=1 msm_rtb.filter=0x237 reboot=panic_warm service_locator.enable=1 swiotlb=2048 buildvariant=userdebug`
- KERNEL_FMT: raw
- RAMDISK_FMT: lz4_legacy
- VBMETA detected with warning: `unexpected ASN.1 DER tag: expected SEQUENCE, got APPLICATION [1] (primitive)`

Extracted files:

- boot.img: 96M
- kernel: 50M
- ramdisk.cpio: 5.8M
- dtb: 9.0M

Output:

- `/home/phablet/op9r-ut-research/test-noop-magiskboot.img`
- SHA256: `fa0bfad0629ae6eec93a6e4070b4dc0231fd33b3b028c4ab9206fecc14cdb939`

## Next test

Boot temporarily:

```bash
fastboot boot /home/phablet/op9r-ut-research/test-noop-magiskboot.img
```

If it boots Android normally, magiskboot repack is valid. If it stays in fastboot, do not flash it; recover with stock boot_b.img.
