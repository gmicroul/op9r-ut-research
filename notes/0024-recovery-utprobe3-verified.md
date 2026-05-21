# recovery utprobe3 verified

User tested `test-recovery-utprobe3.img`.

ADB recovery came up and `/tmp/utprobe` contains:

- `adb_marker`
- `adb_proc_cmdline`
- `adb_proc_partitions`
- `adb_status`
- `cmdline`
- `marker`
- `proc_cmdline`
- `proc_partitions`
- `status`

Important cmdline:

- `androidboot.slot_suffix=_b`
- `androidboot.mode=fastboot`
- `androidboot.project_codename=instantnoodle`
- `androidboot.platform_name=SM8250`
- `androidboot.verifiedbootstate=orange`
- `androidboot.bootdevice=1d84000.ufshc`
- `rootwait ro init=/init`

Important partitions visible in recovery:

- `sda26` = 205,508,608 KiB (~196 GiB), the `linux` partition
- `sda25` = 487,424 KiB (~476 MiB), the `esp` partition
- `sda24` = 32,073,932 KiB (~30.6 GiB), userdata
- `sda15` = 7,340,032 KiB (~7 GiB), super
- `sde11` = boot_a
- `sde35` = boot_b
- `sde17` = dtbo_a
- `sde41` = dtbo_b

## Conclusion

Recovery-based test environment is viable. The v3 direct init builtins worked; shell exec from init did not.

Next step should be done from recovery adb shell manually:

1. Inspect `/dev/block/by-name` and `/dev/block/bootdevice/by-name`.
2. Read-only mount `/dev/block/sda26` or by-name `linux` to inspect contents.
3. Decide whether to reuse the existing Linux/Armbian rootfs partition or create a UT rootfs directory inside it.

Suggested commands:

```bash
adb shell 'ls -la /dev/block/by-name /dev/block/bootdevice/by-name 2>/dev/null | head -200'
adb shell 'mkdir -p /tmp/linux; mount -o ro -t ext4 /dev/block/sda26 /tmp/linux && { ls -la /tmp/linux | head -100; find /tmp/linux -maxdepth 2 -type f \( -name os-release -o -name fstab -o -name extlinux.conf -o -name grub.cfg \) 2>/dev/null; umount /tmp/linux; }'
adb shell 'mkdir -p /tmp/esp; mount -o ro -t vfat /dev/block/sda25 /tmp/esp && { find /tmp/esp -maxdepth 3 -type f | head -100; umount /tmp/esp; }'
```
