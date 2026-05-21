# recovery UT chroot smoke2 image created

Created after avoiding unsafe full directory copy. The previous attempts were blocked by shell safety or failed due permission/symlink issues in extracted ramdisk. Final method used `magiskboot cpio` to patch only changed files into the original `ramdisk.cpio`.

Output:

- `/home/phablet/op9r-ut-research/test-recovery-utchroot-smoke2.img`
- SHA256: `bb96dd66f4072ac5e4fd67a0c084b8e8b51c27488406b9537f84a9dadf96520f`

Input:

- `/home/phablet/op9r-ut-research/recovery_b.img`
- SHA256: `e5e459e043fde7e108f9a8403373714afd93a7268ac37a2acdf7af1b14fac47f`

## Implementation

Patched `ramdisk.cpio` only:

- replaced `/system/etc/init/hw/init.rc` with original content plus smoke2 service stanza
- added `/system/bin/utchroot-smoke.sh`

Service stanza:

```rc
on property:sys.usb.config=adb
    mkdir /tmp/utchroot 0777 root root
    write /tmp/utchroot/marker "utchroot service trigger started\n"
    start utchroot_smoke

service utchroot_smoke /system/bin/sh /system/bin/utchroot-smoke.sh
    disabled
    oneshot
    user root
    group root shell system
    seclabel u:r:recovery:s0
```

Expected test:

```bash
fastboot boot test-recovery-utchroot-smoke2.img
adb shell 'cat /tmp/ut-chroot-smoke.log 2>/dev/null; echo --- persisted ---; cat /tmp/linux/ut-work/logs/ut-chroot-smoke.log 2>/dev/null'
```
