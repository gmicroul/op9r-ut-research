# Ubuntu Touch rootfs chroot smoke test succeeded

User ran chroot from recovery adb with PATH set:

```bash
chroot /tmp/linux/ut-rootfs/system /bin/sh -c "export PATH=/usr/sbin:/usr/bin:/sbin:/bin; echo CHROOT_OK; /usr/bin/uname -a; /usr/bin/cat /usr/lib/os-release; /usr/bin/ls -la / | /usr/bin/head"
```

Output confirms:

- chroot works
- kernel visible inside rootfs: `Linux localhost 4.19.304-perf-g5dea892fe7e4 ... aarch64 GNU/Linux`
- rootfs is Ubuntu Touch 26.04 LTS Resolute
- merged `/usr` layout: `/bin -> usr/bin`

Init layout:

- `/sbin/init -> ../lib/systemd/systemd`
- `/lib/systemd/systemd` exists
- `/etc/init/` contains some Upstart jobs (`lightdm.conf`, etc.)
- `/etc/systemd/system/` has many enabled units and display-manager links

UT UI binaries:

- `/usr/bin/lomiri` exists
- `/usr/bin/ubuntu-touch-session` exists
- `/usr/bin/lightdm` was not found in the tested paths or not printed
- `/usr/sbin/ofono` was not found in the tested paths or not printed

## Next

Create an automated recovery boot image that keeps recovery/adbd but mounts UTROOT and runs a chroot smoke script, writing logs to:

- `/tmp/ut-chroot-smoke.log`
- `/tmp/linux/ut-work/logs/ut-chroot-smoke.log`

Do not start full systemd yet. First automate mount/chroot checks and inspect missing device-specific packages/hybris pieces.
