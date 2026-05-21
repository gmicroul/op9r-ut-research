# recovery UT chroot smoke image created

Created after user approval.

Input:

- `/home/phablet/op9r-ut-research/recovery_b.img`
- SHA256: `e5e459e043fde7e108f9a8403373714afd93a7268ac37a2acdf7af1b14fac47f`

Output:

- `/home/phablet/op9r-ut-research/test-recovery-utchroot-smoke.img`
- SHA256: `67a0fc24f38ca88801a3753e8e4430f49670cb1edb6b3624c92ec267844b4b37`

## Modification

Based on stock `recovery_b.img`. Kept recovery init/recovery/adbd behavior. Appended to `/system/etc/init/hw/init.rc`:

```rc
on property:sys.usb.config=adb
    mkdir /tmp/utchroot 0777 root root
    write /tmp/utchroot/marker "utchroot trigger started\n"
    exec root root -- /system/bin/sh /system/bin/utchroot-smoke.sh
```

Added `/system/bin/utchroot-smoke.sh`.

The script:

1. Mounts `/dev/block/by-name/linux` at `/tmp/linux`.
2. Uses `/tmp/linux/ut-rootfs/system` as root.
3. Bind-mounts `/dev`, mounts `proc`, `sysfs`, and `devpts`.
4. Runs a chroot smoke command with PATH.
5. Logs to:
   - `/tmp/ut-chroot-smoke.log`
   - `/tmp/linux/ut-work/logs/ut-chroot-smoke.log`
   - attempts `/dev/kmsg`

It checks:

- `uname -a`
- `/usr/lib/os-release`
- `/sbin/init`, `/lib/systemd/systemd`
- `/usr/bin/lomiri`, `/usr/bin/ubuntu-touch-session`, `/usr/bin/lightdm`, `/usr/sbin/ofono`
- dpkg packages matching `lomiri|lightdm|ofono|hybris|halium|android`
- first 40 lines of `/proc/mounts`

## Test command

```bash
fastboot boot test-recovery-utchroot-smoke.img
adb devices
adb shell 'cat /tmp/ut-chroot-smoke.log 2>/dev/null; echo --- persisted ---; cat /tmp/linux/ut-work/logs/ut-chroot-smoke.log 2>/dev/null'
```
