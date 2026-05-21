# recovery Halium precheck2 image created

Previous `test-recovery-halium-precheck.img` produced no log because the build order was wrong: patched ramdisk was overwritten by a later `magiskboot unpack`.

Created fixed v2:

- `/home/phablet/op9r-ut-research/test-recovery-halium-precheck2.img`
- SHA256: `1652ac92c2c47572eaafeaceb8139da3a54102b8b3e3b2dba04e0f8b98807bd2`

Input:

- `/home/phablet/op9r-ut-research/recovery_b.img`
- SHA256: `e5e459e043fde7e108f9a8403373714afd93a7268ac37a2acdf7af1b14fac47f`

## Correct build order

1. `magiskboot unpack recovery_b.img`
2. patch unpacked `ramdisk.cpio` using `magiskboot cpio`
3. `magiskboot repack recovery_b.img recovery-halium-precheck2.img`

## Test

```bash
fastboot boot test-recovery-halium-precheck2.img
adb shell 'cat /tmp/ut-halium-precheck.log 2>/dev/null; echo --- persisted ---; cat /tmp/linux/ut-work/logs/ut-halium-precheck.log 2>/dev/null'
```
