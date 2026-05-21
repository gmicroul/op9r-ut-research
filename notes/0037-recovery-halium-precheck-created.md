# recovery Halium precheck image created

Created:

- `/home/phablet/op9r-ut-research/test-recovery-halium-precheck.img`
- SHA256: `c391ed490fd85db7d102a085ad947e4fd72f4f9681ac7f5a661c42f99254b17a`

Input:

- `/home/phablet/op9r-ut-research/recovery_b.img`
- SHA256: `e5e459e043fde7e108f9a8403373714afd93a7268ac37a2acdf7af1b14fac47f`

## Implementation method

Used `magiskboot cpio` to patch only changed files into the original ramdisk:

- replaced `/system/etc/init/hw/init.rc`
- added `/system/bin/ut-halium-precheck.sh`

No full ramdisk directory copy.

## Purpose

Non-booting Halium/libhybris precheck. It does not start systemd or graphics.

It keeps recovery/adbd and starts `ut_halium_precheck` as Android init service with:

```rc
seclabel u:r:recovery:s0
```

## Checks performed

Recovery side:

- cmdline
- `/dev/block/by-name` interesting mappings
- binder/hwbinder/vndbinder nodes
- `/dev/dri`, `/dev/graphics`, `/dev/input`
- current mounts
- `/dev/block/mapper`, `dmctl list devices`, `lpdump` if available
- `/system/etc/recovery.fstab`

UT chroot side:

- Ubuntu Touch os-release
- `/android` path status
- `lightdm`, `lomiri`, `ubuntu-touch-session`, hybris test binaries, ofono paths
- hybris/android/halium config candidates
- package snapshot for Halium/libhybris/Lomiri/display-related packages
- `ldd` on `test_egl` and `test_hwcomposer` if present

Logs:

- `/tmp/ut-halium-precheck.log`
- `/tmp/linux/ut-work/logs/ut-halium-precheck.log`

## Test

```bash
fastboot boot test-recovery-halium-precheck.img
adb shell 'cat /tmp/ut-halium-precheck.log 2>/dev/null; echo --- persisted ---; cat /tmp/linux/ut-work/logs/ut-halium-precheck.log 2>/dev/null'
```
