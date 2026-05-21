# recovery UT mount probe created

Created first non-destructive OnePlus 9R UT mount/super runtime probe image.

Image:

- `/home/phablet/op9r-ut-research/test-recovery-op9r-ut-mount-probe.img`
- SHA256: `4e36e9850c32d033c2739c65307f0f8341a8748343844aa9d4bf223517b7f53d`

Base:

- stock `recovery_b.img`
- repacked with `boot_magisk_work/tools/magiskboot`
- header v2 preserved
- embedded DTB/recovery_dtbo preserved by magiskboot repack

Ramdisk changes:

- Added `/system/bin/op9r-ut-mount-probe.sh`
- Appended `op9r_ut_mount_probe` oneshot service to `/system/etc/init/hw/init.rc`
- Triggered on:
  - `post-fs`
  - `property:sys.usb.config=adb`
  - `property:init.svc.adbd=running`

Probe output:

- Primary log: `/tmp/op9r-ut-mount-probe.log`
- Persistent copy if linux partition mounts: `/tmp/linux/ut-work/logs/op9r-ut-mount-probe.log`

Probe records:

- `/proc/cmdline`
- selected Android props
- `/dev/block/by-name` symlinks
- binder/hwbinder/vndbinder/binderfs state
- `/proc/filesystems`
- current mounts
- linux partition mount attempt
- super metadata magic scan
- liblp table descriptor summary
- selected partition/extents summary
- filesystem magic for `vendor_a`, `odm_a`, `system_a`, `product_a`, `system_ext_a`, and `my_*_a`
- read-only loop offset mount attempts for first linear extent of selected partitions
- top-level directory and build.prop snippets for successful mounts

Test command for host:

```bash
fastboot boot /home/phablet/op9r-ut-research/test-recovery-op9r-ut-mount-probe.img
adb wait-for-device
adb shell 'cat /tmp/op9r-ut-mount-probe.log; cat /tmp/linux/ut-work/logs/op9r-ut-mount-probe.log 2>/dev/null'
```

Important implementation note:

The script still uses recovery userspace `awk strtonum()` for little-endian helpers, matching the earlier parser pattern. If the next runtime log shows `awk` incompatibility or empty numeric fields, replace helpers with a toolbox/toybox-compatible hex parser or a tiny shell-only parser.
