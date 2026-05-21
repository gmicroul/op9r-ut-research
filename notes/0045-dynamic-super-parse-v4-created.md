# dynamic super parse v4 image

User ran v3; `/tmp/linux/ut-work/android-rootfs` still empty. No local copy of `ut-dynamic-super-parse.log` is available in this Hermes session, so v4 focuses on robust autostart and rich metadata dump.

Created:

- `/home/phablet/op9r-ut-research/test-recovery-dynamic-super-parse-v4.img`
- SHA256: `f69fbfefe38f1e3cd59b4b42432fa317864216746d2cacfffa2d801cc04abe3c`

Changes vs v3:

- Adds multiple init triggers:
  - `post-fs`
  - `sys.usb.config=adb`
  - `init.svc.adbd=running`
- Creates `/tmp/linux` in `early-init` and before mounting.
- Writes trigger marker files to `/tmp/utdynparse4`.
- Logs to:
  - `/tmp/ut-dynamic-super-parse4.log`
  - `/tmp/linux/ut-work/logs/ut-dynamic-super-parse4.log`
- Dumps first super signatures and strings.
- Runs a Python parser inside recovery, if `python3` exists, to search for:
  - `0PLA`
  - `ALP0`
  - `gDla`
  - partition-name strings
  - candidate header u32 fields

Test:

```bash
fastboot boot test-recovery-dynamic-super-parse-v4.img
adb shell 'ls -la /tmp/utdynparse4 2>/dev/null; echo ---tmp---; cat /tmp/ut-dynamic-super-parse4.log 2>/dev/null; echo ---persisted---; cat /tmp/linux/ut-work/logs/ut-dynamic-super-parse4.log 2>/dev/null' > ut-dynamic-super-parse4.log
adb shell 'find /tmp/linux/ut-work/android-rootfs -maxdepth 2 -type d | sort'
```

Important: If log still empty, run this while still booted in that recovery:

```bash
adb shell 'sh /system/bin/ut-dynamic-super-parse4.sh; cat /tmp/ut-dynamic-super-parse4.log 2>/dev/null' > ut-dynamic-super-parse4-manual.log
```
