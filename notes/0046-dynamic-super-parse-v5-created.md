# dynamic super parse v5 corrected descriptor offsets

Input v3 log showed parser found real metadata at offset `12288`, but descriptor fields were read from the wrong header offsets:

- v3 incorrectly read table descriptors from `META+84` after using `tables_size=META+80`, producing impossible values:
  - partitions `off=17 num=52 size=884`
  - extents `off=48 num=24 size=2036`
  - blockdev `off=1 num=64 size=1`
- The shifted `BLOCKDEV` strings (`m_ext_a`, `_ext_a`, `product_a` sliding one byte at a time) prove table base/descriptor offsets were wrong, not that metadata is bad.

Correct liblp v1.0 header layout after `header_size=256`:

- `tables_size` at `META+48`
- partition descriptor at `META+84`
- extent descriptor at `META+96`
- group descriptor at `META+108`
- block_device descriptor at `META+120`

Created corrected image:

- `/home/phablet/op9r-ut-research/test-recovery-dynamic-super-parse-v5.img`
- SHA256: `334e506f338ae0059bc21d74518eb7cf51f18a13fc60ef502bec1bff439be77e`

Test:

```bash
fastboot boot test-recovery-dynamic-super-parse-v5.img
adb shell 'cat /tmp/ut-dynamic-super-parse5.log 2>/dev/null; echo ---persisted---; cat /tmp/linux/ut-work/logs/ut-dynamic-super-parse5.log 2>/dev/null' > ut-dynamic-super-parse5.log
adb shell 'find /tmp/linux/ut-work/android-rootfs -maxdepth 2 -type d | sort'
```

Expected:

- sane descriptors, likely partition entry size around 52, extent entry size around 24/32, group entry size around 48, blockdev entry size around 64
- named partitions: `system_a`, `vendor_a`, `product_a`, `odm_a`, `system_ext_a` and/or `_b`
- mount attempts from real extent sector offsets

If mount fails but partition/extent data is sane, next correction is extent field layout or loop offset/mount limitation.
