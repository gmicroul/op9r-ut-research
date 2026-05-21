# dynamic super parse v7

Reason from v6 log:

- liblp descriptors now parse correctly.
- `system_a` has 8 extents, so loop-mounting only the first physical extent is invalid for an ext4/erofs logical partition whose block address space spans all extents.
- recovery `/system/bin/sh` arithmetic overflows when multiplying large sectors by 512 (`product_a` byte offset became negative), so use `expr` or sector-based `dd` instead of shell byte math.

v7 reconstructs each logical partition image by copying all linear extents from `super` into a sparse image under `/tmp/linux/ut-work/logical-images/`, then loop-mounts the reconstructed image read-only under `/tmp/linux/ut-work/android-rootfs/`.

Image:

- `/home/phablet/op9r-ut-research/test-recovery-dynamic-super-parse-v7.img`
- SHA256: `1ea7f9ad4bbb7f829ac44bc97f82d861321917b2a7d375ada9b86e053a700d51`

Test:

```bash
fastboot boot test-recovery-dynamic-super-parse-v7.img
adb shell 'cat /tmp/ut-dynamic-super-parse7.log 2>/dev/null; echo ---persisted---; cat /tmp/linux/ut-work/logs/ut-dynamic-super-parse7.log 2>/dev/null' > ut-dynamic-super-parse7.log
adb shell 'find /tmp/linux/ut-work/android-rootfs -maxdepth 2 -type d | sort'
```
