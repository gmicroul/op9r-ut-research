# dynamic super parse v6 corrected liblp header

v5 still read the same wrong descriptors because the descriptor offsets were still shifted by 4 bytes.

From the v5/v3 values:

- `META+80` is partition descriptor offset, expected `0`
- `META+84` is partition count, `17`
- `META+88` is partition entry size, `52`
- `META+92` is extent descriptor offset, `884`
- `META+96` is extent count, `48`
- `META+100` is extent entry size, `24`
- `META+104` is group descriptor offset, `2036`
- `META+108` is group count, `3`
- `META+112` is group entry size, `48`
- `META+116` is blockdev descriptor offset, `2180`
- `META+120` is blockdev count, `1`
- `META+124` is blockdev entry size, `64`

Corrected image:

- `/home/phablet/op9r-ut-research/test-recovery-dynamic-super-parse-v6.img`
- SHA256: `222b922e48b8df648b87ec9a0dceed13980c35cca1d0bd625b250dd1e1ab3773`

Test:

```bash
fastboot boot test-recovery-dynamic-super-parse-v6.img
adb shell 'cat /tmp/ut-dynamic-super-parse6.log 2>/dev/null; echo ---persisted---; cat /tmp/linux/ut-work/logs/ut-dynamic-super-parse6.log 2>/dev/null' > ut-dynamic-super-parse6.log
adb shell 'find /tmp/linux/ut-work/android-rootfs -maxdepth 2 -type d | sort'
```
