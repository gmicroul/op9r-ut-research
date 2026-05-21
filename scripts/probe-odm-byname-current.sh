#!/usr/bin/env bash
set -euo pipefail
adb shell '
setenforce 0 2>/dev/null || true
echo ===== by-name odm/vendor/system =====
ls -la /dev/block/by-name/odm* /dev/block/by-name/vendor* /dev/block/by-name/system* 2>/dev/null || true
echo ===== direct by-name magic +1024 =====
for p in odm_a odm_b vendor_a vendor_b system_a system_b; do
  if [ -e /dev/block/by-name/$p ]; then
    echo --- $p ---
    dd if=/dev/block/by-name/$p bs=512 skip=2 count=1 2>/dev/null | od -A x -t x1 -N 64
  fi
done
echo ===== super candidate odm offsets =====
for s in 11466752 11535360 12013568 1256448 8341504 8415232; do
  echo --- sector $s +1024 ---
  dd if=/dev/block/sda15 bs=512 skip=$((s+2)) count=1 2>/dev/null | od -A x -t x1 -N 64
done
'
