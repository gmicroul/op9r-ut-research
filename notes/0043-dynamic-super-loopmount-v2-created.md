# dynamic super loopmount v2 image

Previous unpack image failed to persist `/tmp/linux/ut-work/logs/ut-dynamic-super-unpack.log` because the script tried to mount `/tmp/linux` before creating the mountpoint. Android then created `/tmp/linux/ut-work/android-rootfs` in tmpfs, which explains why only the directory existed and no persisted log existed.

Created fixed direct-loop probe image:

- `/home/phablet/op9r-ut-research/test-recovery-dynamic-super-loopmount-v2.img`
- SHA256: `cba0c21a4ec56c7f5036159f0ce30f0c2897ffd45365d617ef45dfe5f4298fd6`

This version:

- creates `/tmp/linux` before mounting linux partition
- persists log early and after each candidate
- does not copy huge raw files
- scans super for ext4/erofs magic
- uses `losetup -o OFFSET /dev/block/loopN /dev/block/by-name/super`
- mounts candidates readonly into `/tmp/linux/ut-work/android-rootfs/cand*_off*`

Test:

```bash
fastboot boot test-recovery-dynamic-super-loopmount-v2.img
adb shell 'cat /tmp/ut-dynamic-super-loopmount.log 2>/dev/null; echo ---persisted---; cat /tmp/linux/ut-work/logs/ut-dynamic-super-loopmount.log 2>/dev/null' > ut-dynamic-super-loopmount.log
adb shell 'find /tmp/linux/ut-work/android-rootfs -maxdepth 2 -type d | sort'
```
