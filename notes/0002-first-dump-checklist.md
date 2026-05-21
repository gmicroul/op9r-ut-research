# First dump checklist

Run from a machine that has adb and fastboot:

```bash
cd /home/phablet/op9r-ut-research
chmod +x scripts/op9r_ut_collect.sh
scripts/op9r_ut_collect.sh
```

If running from another computer, copy the whole op9r-ut-research directory there first.

Before running:

- Phone booted into Android
- Developer options enabled
- USB debugging enabled
- Computer authorized on phone RSA prompt
- Battery above 50%
- Bootloader can enter fastboot mode

Expected output directory:

```text
/home/phablet/op9r-ut-research/dumps/op9r-ut-dump-YYYYMMDD-HHMMSS/
```

Files to inspect first:

- getprop.txt
- by_name.txt
- fstab.txt
- fastboot_getvar_all.txt
- bootimgs_byname.txt
- cmdline.txt

Immediate decisions after inspection:

1. Confirm codename.
2. Confirm Android base and vendor version.
3. Confirm A/B slots.
4. Confirm vendor_boot existence.
5. Confirm dynamic partitions / super layout.
6. Decide whether first boot test can use fastboot boot or needs inactive-slot flash.
