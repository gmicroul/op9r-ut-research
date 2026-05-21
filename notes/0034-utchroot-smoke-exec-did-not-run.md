# recovery utchroot smoke v1 marker only

User tested:

```bash
fastboot boot test-recovery-utchroot-smoke.img
adb devices
adb shell 'cat /tmp/ut-chroot-smoke.log 2>/dev/null; echo --- persisted ---; cat /tmp/linux/ut-work/logs/ut-chroot-smoke.log 2>/dev/null'
adb shell 'ls -la /tmp/utchroot /tmp/linux/ut-work/logs 2>/dev/null; mount | grep -E "linux|ut-rootfs|proc|sysfs|devpts"'
```

Result:

- device boots recovery and adb works
- `/tmp/utchroot/marker` exists
- `/tmp/ut-chroot-smoke.log` does not exist
- persisted log does not exist
- linux partition was not mounted

## Interpretation

The init trigger `on property:sys.usb.config=adb` ran far enough to create marker, but the inline `exec root root -- /system/bin/sh /system/bin/utchroot-smoke.sh` did not execute successfully.

This matches the earlier `utprobe2` behavior: direct init builtins work, but `exec` from an action is not reliable in this recovery SELinux/init context.

## Next fix

Create v2 using an Android init `service` with explicit `seclabel u:r:recovery:s0`, then start that service from the adb property trigger instead of using action-level `exec`.
