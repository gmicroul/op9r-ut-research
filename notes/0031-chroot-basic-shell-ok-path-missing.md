# chroot basic shell works but PATH is missing `/usr/bin`

User ran:

```bash
adb shell 'chroot /tmp/linux/ut-rootfs/system /bin/sh -c "echo CHROOT_OK; uname -a; cat /usr/lib/os-release; ls -la /"'
```

Output:

```text
CHROOT_OK
/bin/sh: 1: uname: not found
/bin/sh: 1: cat: not found
/bin/sh: 1: ls: not found
```

## Interpretation

`chroot` itself works and `/bin/sh` inside the UT rootfs starts. The missing commands are likely just PATH/environment issue, because the rootfs tarball contains:

- `system/./usr/bin/busybox`
- `system/./usr/bin/cat`
- `system/./usr/bin/ls`
- `system/./usr/bin/uname`

Next test should run with explicit PATH or absolute `/usr/bin/...` paths.

Suggested:

```bash
adb shell 'chroot /tmp/linux/ut-rootfs/system /bin/sh -c "export PATH=/usr/sbin:/usr/bin:/sbin:/bin; echo CHROOT_OK; /usr/bin/uname -a; /usr/bin/cat /usr/lib/os-release; /usr/bin/ls -la / | head"'
```
