# boot_b.img unpack with abootimg

User used Ubuntu 24 with abootimg 0.6 and mkbootimg available.

## abootimg info

- image size: 100,663,296 bytes = 96 MiB
- page size: 4096 bytes
- kernel size: 51,998,736 bytes = 49.59 MiB
- ramdisk size: 3,308,502 bytes = 3.16 MiB
- kernel addr: 0x00008000
- ramdisk addr: 0x01000000
- tags addr: 0x00000100
- boot name: empty
- cmdline:

```text
androidboot.console=ttyMSM0 androidboot.hardware=qcom androidboot.memcg=1 androidboot.usbcontroller=a600000.dwc3 cgroup.memory=nokmem,nosocket loop.max_part=7 lpm_levels.sleep_disabled=1 msm_rtb.filter=0x237 reboot=panic_warm service_locator.enable=1 swiotlb=2048 buildvariant=userdebug
```

## Extracted files

- bootimg.cfg: 422 bytes
- initrd.img: 3.2 MiB, LZ4 compressed data
- zImage: 50 MiB, Linux kernel ARM64 boot executable Image, little-endian, 4K pages

## Ramdisk extraction

Command succeeded:

```bash
lz4 -dc ../initrd.img | cpio -idmv
```

Top-level ramdisk contents:

- init
- debug_ramdisk/
- dev/
- metadata/
- mnt/
- proc/
- second_stage_resources/
- sys/
- system/bin/e2fsck
- system/bin/resize2fs
- system/bin/tune2fs
- system/etc/fstab.qcom
- system/etc/ramdisk/build.prop
- system/lib64/ld-android.so
- system/lib64/libc.so
- system/lib64/libdl.so

## Interpretation

This is a legacy-style Android boot image that abootimg can parse and extract. There is no vendor_boot partition on this device. The ramdisk is LZ4-compressed cpio.

The next safe test is a no-op repack based on stock boot_b.img, then `fastboot boot test-noop.img`. If that boots, the unpack/repack chain is validated before modifying ramdisk for Ubuntu Touch experiments.
