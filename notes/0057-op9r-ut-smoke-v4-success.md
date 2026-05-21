# OP9R UT smoke v4 success

## Result

`op9r-ut-smoke-v4.sh` succeeded in temporary recovery on OnePlus 9R.

Observed summary from device:

- `selinux=Permissive`
- `vendor_mounted=1`
- `linux_mounted=1`
- binderfs mounted at `/dev/binderfs`
- binder nodes permissions fixed:
  - `/dev/binderfs/binder` -> `crw-rw-rw-`
  - `/dev/binderfs/hwbinder` -> `crw-rw-rw-`
  - `/dev/binderfs/vndbinder` -> `crw-rw-rw-`
- linux partition mounted rw:
  - `/dev/block/sda26 on /tmp/linux type ext4 (rw,seclabel,relatime)`
- vendor mounted via custom dm-linear:
  - `/dev/block/dm-vendor-current on /tmp/mnt-vendor-current type erofs (ro,seclabel,relatime,user_xattr,acl,cache_strategy=readaround)`
- persist mounted ro:
  - `/dev/block/sda2 on /tmp/mnt-persist type ext4 (ro,seclabel,relatime)`

## Fixes needed during v4

`op9r-dmlinear` initially failed for single-extent maps because argument validation required at least 7 argv entries. Single extent needs 6 argv entries:

```text
op9r-dmlinear <name> <backing_dev> <out_node> <seg_len> <target_start>
```

Fixed by changing validation from `argc < 7` to `argc < 6`.

Current working binary:

```text
/home/phablet/op9r-ut-research/bin/op9r-dmlinear-439-v2
sha256: 046b734aebbab888ac8de0991e92d1aff1e48df74e6771a502f2233a246154df
```

It also pins device-mapper ioctl version to `4.39.0`, matching OP9R recovery kernel. Newer host headers generated `4.50.0`, which the kernel rejected with `ioctl interface mismatch`.

## Current vendor map

Use metadata 2/5 current layout:

```text
vendor_a: sector=8415232 len=3051240 sectors
```

Command form:

```text
/tmp/op9r-dmlinear vendor_current /dev/block/sda15 /dev/block/dm-vendor-current 3051240 8415232
```

## ODM status

Do not block on ODM. All tested ODM candidates mount root but fail fsck/traversal for `lib64`/`priv-app`. Vendor is enough for next smoke stage.

## Next step

Build v5 flow:

1. Put `op9r-dmlinear-439-v2` and smoke script into ramdisk or linux `/ut-work`.
2. Auto-run recovery smoke at boot.
3. Prepare UT rootfs under `/tmp/linux/ut-rootfs` or `/tmp/linux/ut-work/rootfs`.
4. Bind mount `/proc`, `/sys`, `/dev`, binderfs, vendor, persist.
5. Run initless chroot smoke: shell, uname, ldconfig/library visibility, binder node visibility.
