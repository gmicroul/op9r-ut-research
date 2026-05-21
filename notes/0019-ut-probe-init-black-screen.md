# UT probe init black screen

User tested:

```powershell
fastboot boot .\test-ut-probe-magiskboot.img
```

Fastboot output:

```text
downloading 'boot.img'...
OKAY [  2.297s]
booting...
OKAY [  0.071s]
finished. total time: 2.368s
```

Result:

- Black screen
- Did not enter Android
- Did not remain in fastboot
- No adb

## Interpretation

The `/init` wrapper approach is not safe on this device. Android first-stage init likely must remain the original binary at `/init`, or the shell/busybox environment is insufficient too early. The device did boot the kernel far enough to leave fastboot, but userspace did not reach Android/adb.

## Recovery expectation

This was `fastboot boot` only, so no partition was flashed. A forced reboot should return to the normal slot B Android boot.

## Recovery steps

1. Force power off/reboot: hold Power + Volume Up for ~15-20 seconds.
2. If it reboots normally, let it enter Android.
3. If it cycles or stays black, force reboot to bootloader: hold Power + Volume Up until vibration/restart, then immediately hold Volume Up/Down combination used by OnePlus bootloader, or use cable + Volume Up/Down depending on current state.
4. Once in fastboot, boot known-good stock image:

```bash
fastboot boot boot_b.img
```

or set known-good slot and reboot:

```bash
fastboot --set-active=b
fastboot reboot
```

## Decision

Do not replace `/init` with shell wrapper again.

Next safer approaches:

1. Keep original `/init` unchanged and modify fstab/ramdisk config only.
2. Use kernel cmdline `androidboot.first_stage_console=1` or similar if possible to get early console behavior.
3. Use recovery boot image as an experimental shell environment instead of hijacking Android boot `/init`.
4. Build a separate initramfs that intentionally stops before Android only after confirming a reliable display/adb/serial/log path.
