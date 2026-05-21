#!/usr/bin/env bash
set -euo pipefail

BOOT_IMG="${1:-}"
OUT_IMG="${2:-test-noop-magiskboot.img}"
WORKDIR="${3:-boot_magisk_work}"
MAGISK_VER="v28.1"

if [ -z "$BOOT_IMG" ] || [ ! -f "$BOOT_IMG" ]; then
  echo "Usage: $0 /path/to/boot_b.img [output.img] [workdir]" >&2
  exit 2
fi

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing command: $1" >&2
    echo "Install on Ubuntu: sudo apt install -y curl unzip file" >&2
    exit 1
  }
}

need curl
need unzip

BOOT_IMG="$(readlink -f "$BOOT_IMG")"
OUT_IMG="$(readlink -m "$OUT_IMG")"
WORKDIR="$(readlink -m "$WORKDIR")"
mkdir -p "$WORKDIR/tools" "$WORKDIR/unpack"

cd "$WORKDIR"
echo "[+] boot img: $BOOT_IMG"
echo "[+] output  : $OUT_IMG"
echo "[+] workdir : $WORKDIR"
sha256sum "$BOOT_IMG" | tee boot-input.sha256

if [ ! -x tools/magiskboot ]; then
  echo "[+] downloading Magisk $MAGISK_VER"
  curl -L -o tools/Magisk.apk "https://github.com/topjohnwu/Magisk/releases/download/$MAGISK_VER/Magisk-$MAGISK_VER.apk"
  rm -rf tools/Magisk
  unzip -q -o tools/Magisk.apk -d tools/Magisk
  MB=""
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64|amd64)
      CANDIDATES="tools/Magisk/lib/x86_64/libmagiskboot.so tools/Magisk/lib/arm64-v8a/libmagiskboot.so tools/Magisk/lib/armeabi-v7a/libmagiskboot.so"
      ;;
    aarch64|arm64)
      CANDIDATES="tools/Magisk/lib/arm64-v8a/libmagiskboot.so tools/Magisk/lib/x86_64/libmagiskboot.so tools/Magisk/lib/armeabi-v7a/libmagiskboot.so"
      ;;
    armv7l|armhf|arm)
      CANDIDATES="tools/Magisk/lib/armeabi-v7a/libmagiskboot.so tools/Magisk/lib/arm64-v8a/libmagiskboot.so tools/Magisk/lib/x86_64/libmagiskboot.so"
      ;;
    *)
      CANDIDATES="tools/Magisk/lib/arm64-v8a/libmagiskboot.so tools/Magisk/lib/x86_64/libmagiskboot.so tools/Magisk/lib/armeabi-v7a/libmagiskboot.so"
      ;;
  esac
  for p in $CANDIDATES; do
    if [ -f "$p" ]; then MB="$p"; break; fi
  done
  if [ -z "$MB" ]; then
    echo "Cannot find magiskboot in APK. Found candidates:" >&2
    find tools/Magisk -iname '*magiskboot*' -o -iname 'libmagiskboot.so' >&2 || true
    exit 1
  fi
  cp "$MB" tools/magiskboot
  chmod +x tools/magiskboot
fi

echo "[+] magiskboot: tools/magiskboot"
if command -v file >/dev/null 2>&1; then file tools/magiskboot; fi

rm -rf unpack
mkdir unpack
cd unpack
cp "$BOOT_IMG" boot.img

echo "[+] unpack stock boot"
../tools/magiskboot unpack boot.img | tee unpack.log
ls -lh | tee files-after-unpack.txt
if command -v file >/dev/null 2>&1; then file * | tee file-types.txt; else echo "file command not available" | tee file-types.txt; fi

echo "[+] repack without modification"
../tools/magiskboot repack boot.img noop.img | tee repack.log
cp noop.img "$OUT_IMG"
cd ..

echo "[+] output created"
ls -lh "$OUT_IMG"
sha256sum "$OUT_IMG" | tee output.sha256

echo
cat <<EOF
Next test in fastboot:
  fastboot boot "$OUT_IMG"

If it boots Android normally, magiskboot no-op repack is valid.
If it stays in fastboot, do NOT flash it; recover with:
  fastboot boot boot_b.img
EOF
