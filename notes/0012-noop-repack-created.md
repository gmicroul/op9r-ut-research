# no-op abootimg repack created

User rebuilt boot_b ramdisk and updated a copy of boot_b.img.

Commands used:

```bash
cd ~/op9r-ut-backup/boot_b_abootimg/ramdisk-root
find . | cpio -o -H newc | lz4 -l -9 > ../initrd-repack.img
cd ..
cp ../boot_b.img test-noop-abootimg.img
abootimg -u test-noop-abootimg.img -r initrd-repack.img
```

Result:

- initrd.img: 3.2 MiB
- initrd-repack.img: 3.2 MiB
- test-noop-abootimg.img: 96 MiB

`abootimg -i test-noop-abootimg.img`:

- image size: 100,663,296 bytes = 96 MiB
- page size: 4096
- kernel size: 51,998,736 bytes
- ramdisk size: 3,316,333 bytes
- kernel addr: 0x00008000
- ramdisk addr: 0x01000000
- tags addr: 0x00000100
- cmdline unchanged

## Status

No-op repack image was created successfully. It still needs `fastboot boot test-noop-abootimg.img` verification.

## Next command

```bash
fastboot boot test-noop-abootimg.img
```

Expected result: device boots Android normally. If so, abootimg+lz4 repack path is validated.
