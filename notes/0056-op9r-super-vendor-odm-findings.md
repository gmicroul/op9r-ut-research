# OP9R super/vendor/odm findings

## Confirmed

- Device: OnePlus 9R / SM8250 / kona vendor base.
- Current recovery shell has no `lpdump`, `dmsetup`, or `dmctl`.
- Kernel has device-mapper support: major 252.
- SELinux enforcing blocks kernel loop thread from reading `/dev/block/sda15`; `setenforce 0` fixes loop/dm mount I/O errors.
- `op9r-dmlinear` static ARM64 tool works after pinning dm ioctl version to 4.39.0.
- `vendor_a` is fully readable from super using metadata extents and mounts cleanly as EROFS.
- Recovery does not expose logical by-name entries for `system_a/vendor_a/odm_a`; only raw super access is available.

## Metadata copies

`super-4m.bin` contains six liblp metadata headers:

- 12288
- 77824
- 143360
- 208896
- 274432
- 339968

Metadata 0/3 have full snapshot-like 17-partition layout. Metadata 2/5 have shorter 10-partition layout.

## Vendor

Working current full vendor from metadata 2/5:

- `vendor_a`: sector `8415232`, length `3051240` sectors
- bytes: `1562234880`
- mounts cleanly on host and recovery after SELinux permissive.

Metadata 0/3 vendor also partly works:

- sector `8415232`, len `1875968`
- sector `10597376`, len `7432`

But metadata 2/5 appears more current.

## ODM problem

Observed ODM candidates all fail `fsck.erofs` / directory traversal:

- metadata 2/5 single extent: sector `11466752`, len `67920`
- metadata 0/3 four extents:
  - `11466752:68608`
  - `1256448:314368`
  - `8341504:16384`
  - `12013568:14776`
- alternate orders / nearby tail candidates also fail.

`dump.erofs` sees a valid ODM EROFS superblock:

- filesystem blocks: `50778`
- created: `Mon Dec 4 13:31:23 2023`
- UUID: `a6d5206e-3e79-4b10-92c1-d282eadcdbbb`

But `fsck.erofs` reports inode corruption, e.g. `bogus i_mode @ nid 1140096`, and host/recovery mounts show `Structure needs cleaning` for `lib64/priv-app`.

Because the failing inode is inside the early metadata area, this is not simply “missing tail extent”. It is likely metadata slot / snapshot / OTA state mismatch, or the physical ODM payload in current super is not the final Android view without first-stage snapshot merge logic.

## Bring-up decision

Do not block UT smoke test on full ODM. Proceed with:

1. `setenforce 0`
2. create dm-linear for full vendor from current metadata 2/5
3. mount vendor read-only
4. mount linux partition as UT root/storage
5. mount firmware partitions from physical by-name: modem, dsp, bluetooth, persist where available
6. fix binderfs permissions
7. chroot/pivot into UT rootfs and run initless smoke tests

ODM can be treated as optional initially; copy/use only readable files (`build.prop`, `etc`, `firmware`, `bin`) if needed.
