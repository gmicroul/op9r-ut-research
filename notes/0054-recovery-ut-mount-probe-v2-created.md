# recovery UT mount probe v2

v1 failed — phone could not boot the recovery image.

Root cause: ramdisk was rebuilt with `cpio -o -H newc` instead of using `magiskboot cpio` in-place modification.

v2 fix:

- Fresh unpack of `recovery_b.img`
- Modified `system/etc/init/hw/init.rc` with `magiskboot cpio "rm" + "add"` in-place
- Added `system/bin/op9r-ut-mount-probe.sh` with `magiskboot cpio "add"` in-place
- Repacked with `magiskboot repack`
- Header v2, DTB, recovery_dtbo all preserved via magiskboot

Image:

- `/home/phablet/op9r-ut-research/test-recovery-op9r-ut-mount-probe-v2.img`
- SHA256: `93b269ae84ac145ab05fc7b5bc540c810b14afa9b6a85411af59ca1a11333316`

Trigger change from v1: service uses `class main` instead of `disabled` + `seclabel u:r:su:s0`, then triggers on `post-fs`, `sys.usb.config=adb`, and `init.svc.adbd=running`.

Same probe scope as v1:

- /proc/cmdline
- props
- by-name symlinks
- binder devices + binderfs
- /proc/filesystems
- super ALP0 scan at offsets 0, 4096, 8192, 12288, 16384, 1048576, 1052672, 1056768, 1060864
- liblp descriptor offsets (partitions @ META+80, extents @ META+92)
- vendor_a, odm_a, system_a, product_a, system_ext_a, my_*_a extent parse + fs magic + loop mount attempt
- Log: /tmp/op9r-ut-mount-probe.log + copy to /tmp/linux/ut-work/logs/ if linux partition mounts

Test command:

```bash
fastboot boot test-recovery-op9r-ut-mount-probe-v2.img
adb wait-for-device
adb shell cat /tmp/op9r-ut-mount-probe.log
```