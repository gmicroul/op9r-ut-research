# recovery dynamic super probe image created

Created:

- `/home/phablet/op9r-ut-research/test-recovery-dynamic-super-probe.img`
- SHA256: `e09ff876a93820c1ef99649609638226ebe102a43d068daa6d65e77914ae7c6d`

Purpose: investigate why Android dynamic logical partitions from `super` are not visible in fastboot-booted recovery, without starting systemd or graphics.

## What it does

Readonly/probe oriented:

- discovers tools: `lpdump`, `lpunpack`, `dmctl`, `dmsetup`, `losetup`, `blockdev`, etc.
- lists `/dev/block`, `/dev/block/by-name`, `/dev/block/bootdevice/by-name`, `/dev/block/mapper`
- probes `/dev/block/by-name/super` size
- checks kernel device-mapper support via `/proc/devices`, `/sys/block`, `/sys/class/block`, `/sys/module/dm_mod`
- dumps fstab candidates
- tries multiple `lpdump` invocation forms against `super`
- reads small signature strings from selected super offsets
- checks current logical mapper names if any
- chroots UT only to inspect expected Android/Halium config paths

Logs:

- `/tmp/ut-dynamic-super-probe.log`
- `/tmp/linux/ut-work/logs/ut-dynamic-super-probe.log`

## Test

```bash
fastboot boot test-recovery-dynamic-super-probe.img
adb shell 'cat /tmp/ut-dynamic-super-probe.log 2>/dev/null; echo --- persisted ---; cat /tmp/linux/ut-work/logs/ut-dynamic-super-probe.log 2>/dev/null'
```

If too long:

```bash
adb shell 'cat /tmp/linux/ut-work/logs/ut-dynamic-super-probe.log' > ut-dynamic-super-probe.log
```
