# recovery utprobe2 marker only; v3 created

User tested v2. Recovery booted and adb worked. Output:

```text
/tmp:
-rw-rw-rw- recovery.log
/tmp/utprobe:
-rw------- marker
```

No `/tmp/utprobe/log.txt` was created.

## Interpretation

The appended `on boot` trigger ran far enough to create directory and marker. However, `exec root root -- /system/bin/sh /system/bin/utprobe.sh boot` did not produce output. Possible causes:

- Android init `exec` blocked by SELinux context in recovery.
- `/system/bin/sh` execution from init action failed silently.
- Shell script ran but redirection/path behavior failed.

## v3 decision

Avoid shell `exec`. Use only Android init builtins (`write`, `copy`) to prove data capture.

Created:

- `/home/phablet/op9r-ut-research/test-recovery-utprobe3.img`
- SHA256: `189ab0a661d658dd5d880391e73942581825d35622ad825b3ef18e650dcc43e0`

v3 appends to `/system/etc/init/hw/init.rc`:

- on boot:
  - create `/tmp/utprobe`
  - write marker/status files
  - copy `/proc/cmdline` to `/tmp/utprobe/proc_cmdline`
  - copy `/proc/partitions` to `/tmp/utprobe/proc_partitions`
  - copy `/proc/mounts` to `/tmp/utprobe/proc_mounts`
- on property:sys.usb.config=adb:
  - write adb marker/status
  - copy the same proc files with `adb_` prefix

## Next test

```bash
fastboot boot test-recovery-utprobe3.img
adb shell 'ls -la /tmp/utprobe; for f in /tmp/utprobe/*; do echo ==== $f ====; cat $f 2>/dev/null; done'
```
