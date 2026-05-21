# Ubuntu Touch rootfs installed on linux partition

User streamed a UBports rootfs tarball from the Ubuntu host through adb into the recovery-mounted linux partition.

Target:

- partition: `/dev/block/by-name/linux` -> `/dev/block/sda26`
- mount point in recovery: `/tmp/linux`
- rootfs path: `/tmp/linux/ut-rootfs/system`

Verification output:

```text
/tmp/linux/ut-rootfs:
  system/

/tmp/linux/ut-rootfs/system/usr/lib/os-release:
PRETTY_NAME="Ubuntu 26.04 LTS"
NAME="Ubuntu"
VERSION_ID="26.04"
VERSION="26.04 LTS (Resolute Raccoon)"
VERSION_CODENAME=resolute
ID=ubuntu
ID_LIKE=debian
VARIANT=Touch
VARIANT_ID=touch
```

`adb shell sync` completed.

## Conclusion

A generic Ubuntu Touch 26.04 rootfs is now present on the dedicated UTROOT ext4 partition. Device-specific 9R adaptation is still missing.

## Next safe step

From recovery adb, do a non-booting chroot/proot-style smoke test:

- bind-mount `/dev`, `/proc`, `/sys`, and maybe `/dev/pts`
- run `/bin/sh` or `/usr/bin/env` inside `/tmp/linux/ut-rootfs/system`
- inspect architecture, os-release, available init/systemd/upstart files

Do not attempt full switch_root yet.
