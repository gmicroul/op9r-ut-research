# Recovered after UT probe black screen

User held Power + Volume Up for 15-20 seconds and the device booted back into Android.

## Confirmation

The failed `fastboot boot test-ut-probe-magiskboot.img` did not persistently modify partitions.

## Decision

Do not replace Android boot `/init` again. Recovery is possible, but the wrapper approach is a dead end for safe bringup.

## Next needed artifact

To continue safely, use `recovery_b.img` as the next experiment base instead of normal boot. The local workspace currently only has `boot_b.img`; `recovery_b.img` needs to be copied into:

`/home/phablet/op9r-ut-research/recovery_b.img`

Then unpack/repack recovery with magiskboot and build a recovery-based UT shell/probe. Recovery is safer because it is expected to run a ramdisk environment and not chain into Android first-stage boot.
