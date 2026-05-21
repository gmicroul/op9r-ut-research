# marker boot verified

User tested:

```powershell
fastboot boot .\test-marker-magiskboot.img
```

Fastboot output:

```text
downloading 'boot.img'...
OKAY [  2.297s]
booting...
OKAY [  0.049s]
finished. total time: 2.351s
```

Result: device entered Android successfully.

## Conclusion

The device accepts modified boot images built from stock boot_b.img using magiskboot.

Validated workflow on OnePlus 9R / instantnoodle / Android 13 / header v2:

1. unpack stock boot_b.img with magiskboot
2. modify ramdisk contents
3. repack with magiskboot
4. boot temporarily with `fastboot boot`
5. device boots Android normally

## Current boot facts

- Product/device: OnePlus9R / instantnoodle
- Android: 13 / SDK 33
- Kernel: 4.19.304-perf-g5dea892fe7e4
- Boot header version: 2
- Ramdisk format: lz4_legacy
- DTB is embedded in boot.img
- `fastboot boot` works
- Bootloader unlocked: yes
- Critical unlocked: no
- Current slot: b

## Next phase

Now that boot image modification is proven, the next safe step is to start converting the ramdisk into an Ubuntu Touch/Halium-style early boot environment while keeping the kernel and dtb from stock boot_b.img.
