# Recovery tar lacks xz support

User tested recovery toybox tar with a small `.tar.xz` archive:

```text
tar: exec xz: No such file or directory
cat: test.txt: No such file or directory
```

## Conclusion

Recovery has `/system/bin/tar` but no `xz`, so it cannot extract `.tar.xz` directly.

## Updated rootfs install method

Do not `adb push` an extracted directory because that can lose Unix ownership, modes, symlinks, and device-node metadata.

Use the Ubuntu host to decompress xz and stream an uncompressed tar over adb stdin:

```bash
xz -dc ROOTFS.tar.xz | adb shell 'cd /tmp/linux/ut-rootfs && tar -xf -'
```

Before streaming, mount the `linux` partition read-write and clean only `/tmp/linux/ut-rootfs` after verifying `/tmp/linux/UTROOT.README` exists.

This preserves metadata better than `adb push` directory and avoids needing xz inside recovery.
