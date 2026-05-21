#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${1:-$BASE_DIR/dumps/op9r-ut-dump-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$OUT"
LOG="$OUT/collect.log"
exec > >(tee -a "$LOG") 2>&1

echo "[+] Output: $OUT"
echo "[+] Host: $(uname -a || true)"
echo "[+] Time: $(date -Is || true)"
echo

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "[!] Missing command: $1"
    return 1
  fi
}

run_save() {
  local name="$1"; shift
  echo
  echo "===== $name ====="
  echo "CMD: $*" | tee "$OUT/$name.cmd" >/dev/null
  set +e
  "$@" >"$OUT/$name.txt" 2>&1
  local rc=$?
  set -e
  echo "exit=$rc" | tee -a "$OUT/$name.cmd" >/dev/null
  sed -n '1,160p' "$OUT/$name.txt" || true
  return 0
}

adb_phase() {
  need_cmd adb || return 0
  echo
  echo "[+] ADB phase: connect OnePlus 9R with Android booted and USB debugging enabled."
  run_save adb_devices adb devices -l
  run_save getprop adb shell getprop
  run_save uname adb shell uname -a
  run_save cmdline adb shell cat /proc/cmdline
  run_save mounts adb shell mount
  run_save partitions adb shell cat /proc/partitions
  run_save by_name adb shell 'ls -la /dev/block/by-name 2>/dev/null || ls -la /dev/block/bootdevice/by-name 2>/dev/null || true'
  run_save fstab adb shell 'ls -la /vendor/etc/fstab* /odm/etc/fstab* /system/etc/fstab* 2>/dev/null; cat /vendor/etc/fstab* /odm/etc/fstab* /system/etc/fstab* 2>/dev/null || true'
  run_save slot_suffix adb shell 'getprop ro.boot.slot_suffix; getprop ro.boot.slot; getprop ro.boot.dynamic_partitions; getprop ro.product.device; getprop ro.product.vendor.device; getprop ro.build.version.release; getprop ro.build.version.sdk; getprop ro.vendor.build.fingerprint'
  run_save bootimgs_byname adb shell 'for p in boot_a boot_b vendor_boot_a vendor_boot_b dtbo_a dtbo_b vbmeta_a vbmeta_b recovery_a recovery_b super; do x=/dev/block/by-name/$p; [ -e $x ] || x=/dev/block/bootdevice/by-name/$p; [ -e $x ] && echo "$p $(readlink -f $x) $(blockdev --getsize64 $x 2>/dev/null || true)"; done'
}

fastboot_phase() {
  need_cmd fastboot || return 0
  echo
  echo "[+] Fastboot phase: reboot phone to bootloader, then press Enter."
  echo "    This only reads information. It does not flash or write partitions."
  echo "    Ctrl+C now if you want to reboot to bootloader manually first."
  read -r -p "Press Enter to run adb reboot bootloader, then fastboot getvar all... " _
  if command -v adb >/dev/null 2>&1; then adb reboot bootloader || true; sleep 5; fi
  run_save fastboot_devices fastboot devices
  run_save fastboot_getvar_all fastboot getvar all
  run_save fastboot_oem_device_info fastboot oem device-info
  run_save fastboot_current_slot fastboot getvar current-slot
  echo
  echo "[+] Fastboot vars collected. Reboot manually with: fastboot reboot"
}

adb_phase
fastboot_phase

echo
cat >"$OUT/README.txt" <<EOF
OnePlus 9R Ubuntu Touch information dump.

Send these files to the agent first:
  getprop.txt
  by_name.txt
  fstab.txt
  fastboot_getvar_all.txt
  bootimgs_byname.txt
  cmdline.txt

Full dump path:
  $OUT
EOF

echo "[+] Done: $OUT"
