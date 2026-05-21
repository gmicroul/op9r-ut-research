# Fastboot analysis

Source: dumps/manual-fastboot-getvar-20260521.txt

## Confirmed bootloader state

- Device unlocked: true
- Device critical unlocked: false
- Verity mode: true
- secure: yes
- current-slot: b
- slot-count: 2
- current slot b is successful and bootable
- slot a is bootable but not successful
- product: kona
- kernel: uefi
- max-download-size: 805306368 bytes

## Partition sizes from fastboot

- boot_a/b: 0x6000000 = 96 MiB
- recovery_a/b: 0x6400000 = 100 MiB
- dtbo_a/b: 0x1800000 = 24 MiB
- vbmeta_a/b: 0x10000 = 64 KiB
- vbmeta_system_a/b: 0x10000 = 64 KiB
- super: 0x1C0000000 = 7 GiB
- esp: 0x1DC00000 = 476 MiB
- linux: 0x30FF400000 ≈ 195.99 GiB
- userdata: f2fs, 0x7A5A33000 ≈ 30.59 GiB

## Critical interpretation

The bootloader is unlocked, but critical is not unlocked. This is enough for boot partition experiments, but not for xbl/abl/firmware-critical flashing. We should not need critical unlock.

Current active slot is b. For destructive tests, inactive target is slot a. However, prefer `fastboot boot` first if it works.

Because `kernel: uefi` and ESP/linux partitions exist, this device may already have an EDK2/UEFI/Armbian experiment installed. That explains the esp/linux partitions and the user's current shell path from an Armbian download directory. This may be useful for rootfs storage, but keep it separate from Ubuntu Touch boot work.

## First safe experiment order

1. Back up boot_a/b, dtbo_a/b, vbmeta_a/b, vbmeta_system_a/b, recovery_a/b.
2. Pull stock boot_b.img and inspect.
3. Try to boot stock boot_b.img temporarily with:

```bash
fastboot boot boot_b.img
```

This is a low-risk compatibility check for whether this bootloader accepts `fastboot boot`.

If stock boot_b boots normally/recovery as expected, then later test images can use `fastboot boot test.img`.

4. If `fastboot boot` fails or is unsupported, use inactive slot A only:

```bash
fastboot flash boot_a test-boot.img
fastboot --set-active=a
fastboot reboot
```

Recovery path:

```bash
fastboot --set-active=b
fastboot reboot
```

Do not flash B until test boot is known good.

## Next immediate task

Get boot images to the working machine and inspect them with unpack_bootimg/magiskboot/abootimg equivalent.

Required files:

- boot_a.img
- boot_b.img
- dtbo_a.img
- dtbo_b.img
- vbmeta_a.img
- vbmeta_b.img
- vbmeta_system_a.img
- vbmeta_system_b.img
- recovery_a.img
- recovery_b.img
