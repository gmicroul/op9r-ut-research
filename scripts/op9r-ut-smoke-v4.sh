#!/system/bin/sh
# OnePlus 9R Ubuntu Touch smoke probe v4
# Non-destructive: mounts read-only where possible, writes only /tmp and optional linux /ut-work.

LOG=/tmp/op9r-ut-smoke-v4.log
OUT=/tmp/op9r-ut-smoke-v4
DM=/tmp/op9r-dmlinear
SUPER=/dev/block/sda15
LINUX=/dev/block/by-name/linux
VENDOR_DM=/dev/block/dm-vendor-current
VENDOR_MNT=/tmp/mnt-vendor-current
LINUX_MNT=/tmp/linux

rm -rf "$OUT"
mkdir -p "$OUT" "$VENDOR_MNT" "$LINUX_MNT"
: > "$LOG"

log() { echo "$@" | tee -a "$LOG"; }
run() { log "# $*"; "$@" >>"$LOG" 2>&1; log "rc=$?"; }

log "===== OP9R UT SMOKE V4 START ====="
log "date=$(date 2>/dev/null)"
log "kernel=$(uname -a 2>/dev/null)"
log "slot=$(getprop ro.boot.slot_suffix 2>/dev/null)"
log "selinux_before=$(getenforce 2>/dev/null)"
setenforce 0 >>"$LOG" 2>&1
log "selinux_after=$(getenforce 2>/dev/null)"

log "===== BLOCK DEVICES ====="
ls -la /dev/block/by-name >>"$LOG" 2>&1

log "===== BINDERFS ====="
mkdir -p /dev/binderfs
mount -t binder binder /dev/binderfs >>"$LOG" 2>&1 || true
ls -la /dev/binderfs >>"$LOG" 2>&1
chmod 666 /dev/binderfs/binder /dev/binderfs/hwbinder /dev/binderfs/vndbinder >>"$LOG" 2>&1 || true
ls -la /dev/binderfs >>"$LOG" 2>&1

log "===== MOUNT LINUX ====="
mount | grep " $LINUX_MNT " >>"$LOG" 2>&1 || mount -o rw "$LINUX" "$LINUX_MNT" >>"$LOG" 2>&1 || mount -o ro "$LINUX" "$LINUX_MNT" >>"$LOG" 2>&1 || true
mount | grep " $LINUX_MNT " >>"$LOG" 2>&1 || true
mkdir -p "$LINUX_MNT/ut-work/logs" >>"$LOG" 2>&1 || true

log "===== VENDOR DM-LINEAR CURRENT ====="
if [ -x "$DM" ]; then
  umount "$VENDOR_MNT" >>"$LOG" 2>&1 || true
  "$DM" vendor_current "$SUPER" "$VENDOR_DM" 3051240 8415232 >>"$LOG" 2>&1
  mount -t erofs -o ro "$VENDOR_DM" "$VENDOR_MNT" >>"$LOG" 2>&1
else
  log "missing $DM"
fi
mount | grep "$VENDOR_MNT" >>"$LOG" 2>&1 || true
ls -la "$VENDOR_MNT" >>"$LOG" 2>&1 || true
cat "$VENDOR_MNT/build.prop" >"$OUT/vendor-build.prop" 2>>"$LOG" || true
cat "$VENDOR_MNT/etc/fstab.qcom" >"$OUT/vendor-fstab.qcom" 2>>"$LOG" || true

log "===== FIRMWARE PARTITIONS ====="
for p in modem dsp bluetooth persist; do
  if [ -e "/dev/block/by-name/$p" ]; then
    log "--- $p ---"
    mkdir -p "/tmp/mnt-$p"
    mount -o ro "/dev/block/by-name/$p" "/tmp/mnt-$p" >>"$LOG" 2>&1 || true
    mount | grep "/tmp/mnt-$p" >>"$LOG" 2>&1 || true
    ls -la "/tmp/mnt-$p" >>"$LOG" 2>&1 || true
  fi
done

log "===== SUMMARY ====="
{
  echo "selinux=$(getenforce 2>/dev/null)"
  echo "vendor_mounted=$(mount | grep -c "$VENDOR_MNT")"
  echo "linux_mounted=$(mount | grep -c " $LINUX_MNT ")"
  echo "binderfs="
  ls -la /dev/binderfs 2>/dev/null
  echo "mounts="
  mount | grep -E "vendor-current|/tmp/linux|binderfs|mnt-modem|mnt-dsp|mnt-bluetooth|mnt-persist" || true
} > "$OUT/summary.txt"

cp "$LOG" "$OUT/log.txt" 2>/dev/null || true
if [ -d "$LINUX_MNT/ut-work/logs" ]; then
  cp "$LOG" "$LINUX_MNT/ut-work/logs/op9r-ut-smoke-v4.log" 2>/dev/null || true
  cp -r "$OUT" "$LINUX_MNT/ut-work/op9r-ut-smoke-v4" 2>/dev/null || true
fi

log "===== OP9R UT SMOKE V4 DONE ====="
cat "$OUT/summary.txt" 2>/dev/null
