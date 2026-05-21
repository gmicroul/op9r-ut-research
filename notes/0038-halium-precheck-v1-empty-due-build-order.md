# Halium precheck v1 produced no log

User tested `test-recovery-halium-precheck.img` and logs were empty:

```text
--- persisted ---
```

## Diagnosis

The build command order was wrong: it patched `ramdisk.cpio` and then ran `magiskboot unpack recovery_b.img`, which overwrote the patched `ramdisk.cpio` with the original ramdisk before repack. The resulting image was effectively unmodified, so the service did not exist and no marker/log appeared.

## Fix

Rebuild v2 with correct order:

1. `magiskboot unpack recovery_b.img`
2. replace/patch `ramdisk.cpio`
3. `magiskboot repack recovery_b.img ...`

Do not run `unpack` after patching.
