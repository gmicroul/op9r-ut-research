# recovery UT mount probe v3

v2 ran but hit a critical issue: `awk` is not available in Lineage recovery shell.
All `le16`/`le32`/`le64` helper functions using `awk strtonum()` returned empty,
causing all numeric fields (hdr_size, tables_size, partition offsets, etc.) to be empty.
The script started correctly but could not parse the liblp table without these helpers.

v3 fix:

- Removed ALL awk usage
- Replaced with raw hex dumps to files for host-side analysis
- Instead of parsing ALP0 table live, the script now:
  - Dumps super first 2MB to `/tmp/super-first2M`
  - Dumps header hex text to `/tmp/super-header-hex.txt`
  - Dumps raw header bytes at META=12288 to `/tmp/super-header-at-12288.hex`
  - Dumps ALP0 area to `/tmp/super-alp0-area.hex`
- Still captures: cmdline, by-name symlinks, binder devices, /proc/filesystems, mount table
- Direct mount attempts for vendor_a, odm_a, system_a (no loop/offset needed — by-name works)
- Records partition block sizes via /sys/block
- Persists all hex dumps to `/tmp/linux/ut-work/mount-probe/` on the linux partition

Image:

- `/home/phablet/op9r-ut-research/test-recovery-op9r-ut-mount-probe-v3.img`
- SHA256: `25893b7272d405473e57427634378bf6a8986596a53f6d6dc6086b8f77ef5619`

Test:

```bash
fastboot boot test-recovery-op9r-ut-mount-probe-v3.img
adb wait-for-device
adb shell sh /system/bin/op9r-ut-mount-probe.sh
adb shell cat /tmp/op9r-ut-mount-probe.log
```
