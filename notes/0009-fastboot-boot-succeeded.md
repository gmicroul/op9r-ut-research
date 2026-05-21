# fastboot boot verification succeeded

User report:

- `fastboot boot .\boot_b.img` returned OKAY for download and booting.
- Device rebooted normally into Android.
- SHA256 hashes were generated for all backup images.

## Meaning

This confirms the bootloader accepts temporary boot images via `fastboot boot`.

That is the safest path for Ubuntu Touch experiments on this device: future test kernels/ramdisks should be tried with `fastboot boot` first, without flashing boot_a or boot_b.

## Practical consequences

- We do not need to flash a test image yet.
- Slot B can remain the known-good recovery path.
- First experimental image should be a temporary boot image built from the stock boot image base.

## Next work item

Need the following analysis on the stock `boot_b.img` file itself:

1. Boot header version
2. Kernel size and offset info
3. Ramdisk presence and compression
4. Cmdline contents
5. Possibly vendor ramdisk sections, if any
6. dtb inclusion 여부

## Recommended next command set on the Windows machine

Use a boot image unpacking tool such as `magiskboot`, `unpack_bootimg`, or `abootimg` on `boot_b.img` and save the output next to the backups.

Record:

- unpack tool name and version
- any error messages
- extracted ramdisk files
- kernel file size
- header metadata

## Suggested target files to bring back later

- boot_b.img unpack metadata
- ramdisk cpio contents listing
- kernel command line from the unpacked image
- any `dtb` / `dtb.img` extracted from boot

## Status

Temporary boot confirmed working.
Boot analysis of the stock image still needed before building the first UT test image.
