# Halium precheck2 result

User tested `/home/phablet/op9r-ut-research/test-recovery-halium-precheck2.img`.

## Result

Service ran successfully and logs persisted.

Confirmed:

- recovery context: `u:r:recovery:s0`
- linux partition mounted RW at `/tmp/linux`
- UT rootfs chroot works
- `/dev/binder` exists as symlink to binderfs
- binderfs contains binder/hwbinder/vndbinder
- DRM nodes exist:
  - `/dev/dri/card0`
  - `/dev/dri/renderD128`
- input events exist
- UT rootfs has:
  - `lightdm`
  - `lomiri`
  - `ubuntu-touch-session`
  - `test_hwcomposer`
  - `test_egl`
  - `test_glesv2`
  - `test_glesv3`
  - `test_sf`
  - `ofonod`
- UT packages include Android/libhybris/Halium/Lomiri stack.

## Problem found

Dynamic Android logical partitions are not visible/mounted in this recovery boot:

- no `/dev/block/mapper` output
- no current `/system`, `/vendor`, `/odm`, `/product` mounts
- `/android` inside UT rootfs is empty

Recovery fstab says logical partitions exist in `super`:

- `system`
- `system_ext`
- `product`
- `vendor`
- `odm`

They are `logical,slotselect,first_stage_mount`, but in this fastboot-booted recovery mode they were not automatically created/mounted.

## Next step

Build a dynamic-super probe image that explicitly investigates tools and kernel support needed to activate logical partitions:

- list `/system/bin` candidates: `lpdump`, `lpunpack`, `dmctl`, `toybox`, `blockdev`, `losetup`, `mount`, `fsck`, etc.
- list `/sys/block/dm-*`, `/sys/class/block`, `/sys/kernel/debug/device-mapper` if present
- inspect `/proc/devices`, `/proc/filesystems`, `/proc/config.gz` if present
- try safe read-only super metadata dump using available tools
- if possible, create/mount logical partitions read-only only

Do not start systemd yet.
