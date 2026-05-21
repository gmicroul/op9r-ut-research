# linux partition approved for UT use

User confirmed the existing Armbian content on the `linux` partition does not need to be preserved because it is a OnePlus 8T/kebab package and does not boot on the OnePlus 9R.

## Approved destructive scope

The `linux` partition may be reused for Ubuntu Touch experiments:

- `/dev/block/by-name/linux`
- known target: `/dev/block/sda26`
- size: ~196 GiB

Do not touch:

- userdata
- super
- boot_a/b
- recovery_a/b
- dtbo_a/b
- vbmeta_a/b
- xbl/abl/modem/dsp/persist/modemst/fsg

## Prepared formatting script

Created:

- `/home/phablet/op9r-ut-research/scripts/format_linux_for_ut_recovery.sh`

This script is designed to be pushed and run from recovery adb. It:

1. Verifies `/dev/block/by-name/linux` resolves to `/dev/block/sda26`.
2. Formats it as ext4 with label `UTROOT` using recovery `/system/bin/mke2fs`.
3. Mounts it at `/tmp/linux`.
4. Creates `/ut-rootfs`, `/ut-work`, and `UTROOT.README`.
5. Unmounts and prints `DONE`.

## Commands to run from host while in recovery adb

```bash
adb push /home/phablet/op9r-ut-research/scripts/format_linux_for_ut_recovery.sh /tmp/format_linux_for_ut.sh
adb shell chmod 755 /tmp/format_linux_for_ut.sh
adb shell /tmp/format_linux_for_ut.sh
adb shell cat /tmp/format-linux-for-ut.log
```

After formatting, verify:

```bash
adb shell 'mkdir -p /tmp/linux; mount -t ext4 /dev/block/by-name/linux /tmp/linux; ls -la /tmp/linux; umount /tmp/linux'
```
