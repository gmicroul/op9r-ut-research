# recovery UT probe v2 created

Previous `test-recovery-utprobe.img` booted recovery with adb, but `/tmp/utprobe/log.txt` was missing. Reason: recovery init likely imports only `/system/etc/init/hw/init.rc` and `/init.recovery.${ro.hardware}.rc`; it may not auto-import arbitrary `/system/etc/init/*.rc` files.

Created v2:

- `/home/phablet/op9r-ut-research/test-recovery-utprobe2.img`
- SHA256: `798a3cf9a05eaebb0e0b0cecf47118412bd7493e208b8a6f9144bf48c972d157`

Input:

- `recovery_b.img`
- SHA256: `e5e459e043fde7e108f9a8403373714afd93a7268ac37a2acdf7af1b14fac47f`

## Modification

Instead of adding a standalone rc file, v2 appends probe triggers directly to:

- `/system/etc/init/hw/init.rc`

Added triggers:

- `on boot` -> create `/tmp/utprobe`, write marker, execute `/system/bin/utprobe.sh boot`
- `on property:sys.usb.config=adb` -> execute `/system/bin/utprobe.sh adb`

Added script:

- `/system/bin/utprobe.sh`

Probe writes `/tmp/utprobe/log.txt` and attempts to log to `/dev/kmsg`.

## Next test

```bash
fastboot boot test-recovery-utprobe2.img
adb devices
adb shell 'ls -la /tmp /tmp/utprobe 2>/dev/null; cat /tmp/utprobe/log.txt 2>/dev/null'
```
