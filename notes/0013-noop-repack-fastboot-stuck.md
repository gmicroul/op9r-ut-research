# no-op abootimg repack failed to boot

User tested:

```powershell
fastboot boot .\test-noop-abootimg.img
```

Fastboot output:

```text
downloading 'boot.img'...
OKAY [  2.271s]
booting...
OKAY [  0.065s]
finished. total time: 2.336s
```

Result: device stayed/stuck in fastboot mode.

## Interpretation

The bootloader accepted and attempted the image, but the repacked image did not actually boot. Since stock `boot_b.img` had already succeeded with `fastboot boot`, this points to the repack chain, not the device/bootloader.

Likely causes:

- `abootimg -u` does not preserve some modern/OnePlus-specific boot image details.
- ramdisk recompression or cpio generation differs in a way the boot/init path rejects.
- boot image header metadata/checksum/signature/id handling by abootimg is insufficient.

## Decision

Do not use abootimg for final repacking on this device. Use it only for inspection/extraction.

Next repack tool should be one of:

1. `magiskboot` unpack/repack, preferred for preserving original boot image structure.
2. AOSP `unpack_bootimg.py` + `mkbootimg.py` with exact header metadata, if magiskboot is unavailable.

## Recovery

Temporary boot failure should not have flashed anything. Recover by either:

```bash
fastboot boot boot_b.img
```

or:

```bash
fastboot reboot
```

If necessary:

```bash
fastboot --set-active=b
fastboot boot boot_b.img
```
