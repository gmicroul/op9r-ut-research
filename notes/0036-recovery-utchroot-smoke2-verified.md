# recovery UT chroot smoke2 verified

User tested:

```bash
fastboot boot test-recovery-utchroot-smoke2.img
adb shell 'cat /tmp/ut-chroot-smoke.log 2>/dev/null; echo --- persisted ---; cat /tmp/linux/ut-work/logs/ut-chroot-smoke.log 2>/dev/null'
```

Result: success.

## Confirmed

- recovery boots
- adb recovery works
- init service `utchroot_smoke` starts successfully under `u:r:recovery:s0`
- `/dev/block/by-name/linux` mounted read-write at `/tmp/linux`
- bind mounts succeeded enough for smoke:
  - `/dev`
  - `/proc`
  - `/sys`
  - `/dev/pts`
- chroot into `/tmp/linux/ut-rootfs/system` works
- persistent log written to `/tmp/linux/ut-work/logs/ut-chroot-smoke.log`

## Log highlights

- `CHROOT_OK`
- kernel: `Linux localhost 4.19.304-perf-g5dea892fe7e4 ... aarch64 GNU/Linux`
- rootfs: `Ubuntu 26.04 LTS (Resolute Raccoon)`, `VARIANT=Touch`
- init:
  - `/sbin/init -> ../lib/systemd/systemd`
  - `/lib/systemd/systemd` exists
- UI:
  - `/usr/bin/lomiri` exists
  - `/usr/bin/ubuntu-touch-session` exists
- packages include:
  - `lightdm`
  - `lomiri`
  - `gst-hybris`
  - `haliumqsgcontext`
  - `hybris-usb`
  - `libhybris`, `libhybris-utils`, `libhybris-test`
  - many lomiri packages

## Important technical lesson

In this recovery, direct Android init action `exec` does not reliably execute shell scripts, but defining an init `service` with `seclabel u:r:recovery:s0` and starting it works.

## Next safe phase

Do not start full systemd yet. First inspect how to mount Android/vendor partitions and prepare device adaptation:

- dynamic super partitions (`system`, `vendor`, `odm`, `product`, etc.)
- Android 13 vendor blobs from stock super
- libhybris/Halium config expected paths
- minimal systemd boot experiment should be separate and reversible
