# dynamic super parse v3 image

Loopmount v2 booted but `android-rootfs` stayed empty, implying no ext4/erofs filesystem magic at simple 1MiB-aligned starts. That is expected for Android dynamic super: partition data offsets are in liblp metadata extents, not necessarily discoverable by naive filesystem magic scan.

Created metadata-parser image:

- `/home/phablet/op9r-ut-research/test-recovery-dynamic-super-parse-v3.img`
- SHA256: `cf74aba08817a3cd09313fba6c6965e46b24d1f9959c490ade3004e7c633916d`

What it does:

- mounts linux partition after creating `/tmp/linux`
- logs to:
  - `/tmp/ut-dynamic-super-parse.log`
  - `/tmp/linux/ut-work/logs/ut-dynamic-super-parse.log`
- scans known offsets and first 8MiB for liblp metadata magic `ALP0` (`30504c41`)
- parses liblp table descriptors from the metadata header
- lists partitions and extents
- for `system`, `system_ext`, `product`, `vendor`, `odm` and `_b` variants:
  - reads first extent target sector
  - attaches `/dev/block/by-name/super` via loop with byte offset = sector * 512
  - tries readonly mount into `/tmp/linux/ut-work/android-rootfs/<partition>`

Test:

```bash
fastboot boot test-recovery-dynamic-super-parse-v3.img
adb shell 'cat /tmp/ut-dynamic-super-parse.log 2>/dev/null; echo ---persisted---; cat /tmp/linux/ut-work/logs/ut-dynamic-super-parse.log 2>/dev/null' > ut-dynamic-super-parse.log
adb shell 'find /tmp/linux/ut-work/android-rootfs -maxdepth 2 -type d | sort'
```

If parser field offsets are wrong, the log will still show magic/header/table descriptor values so the parser can be corrected without guessing.
