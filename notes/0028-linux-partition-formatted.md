# linux partition formatted as UTROOT

User ran the recovery adb formatting script successfully.

Log excerpt:

```text
=== format linux partition for UT ===
dev=/dev/block/by-name/linux
/dev/block/by-name/linux -> /dev/block/sda26
target=/dev/block/sda26
mke2fs 1.46.2 (28-Feb-2021)
Creating filesystem with 51377152 4k blocks and 12845056 inodes
Filesystem UUID: 4a6b9c08-8494-4dac-bea3-28095f5ffb70
...
UTROOT.README
lost+found
ut-rootfs
ut-work
DONE
```

Verification mount succeeded:

```text
/dev/block/by-name/linux mounted as ext4 at /tmp/linux
contains UTROOT.README, lost+found, ut-rootfs, ut-work
```

## Current state

`/dev/block/by-name/linux` is now a clean ext4 filesystem for Ubuntu Touch experiments.

- label: UTROOT
- UUID: 4a6b9c08-8494-4dac-bea3-28095f5ffb70
- rootfs target directory: `/ut-rootfs`
- work directory: `/ut-work`

## Next

Populate `/ut-rootfs` with a real Ubuntu Touch rootfs. Existing local UT rootfs tarballs are available in prior OP6T/enchilada/dumpling/lancelot cache directories, but device-specific pieces must not be blindly reused. The generic rootfs tarball can be used as a starting point; device tarballs/boot images are not suitable for OP9R.
