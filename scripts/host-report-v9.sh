#!/usr/bin/env bash
set -u

# OnePlus 9R logical-images-v9 host inspection script
# Run this on your Ubuntu PC from ~/Downloads, where logical-images-v9/ exists.

cd "${1:-$PWD}"

if [ ! -d logical-images-v9 ]; then
    echo "ERROR: logical-images-v9 directory not found in: $PWD" >&2
    echo "Usage: bash host-report-v9.sh /path/to/Downloads" >&2
    exit 1
fi

sudo umount mnt-system mnt-vendor 2>/dev/null || true
if [ -d mounts-v9 ]; then
    while read -r m; do
        [ -n "$m" ] && sudo umount "$m" 2>/dev/null || true
    done < <(mount | awk -v p="$PWD/mounts-v9" 'index($3,p)==1 {print $3}' | sort -r)
fi

rm -rf mounts-v9 report-v9.txt
mkdir -p mounts-v9

{
    echo "== pwd =="
    pwd
    echo

    echo "== file =="
    file logical-images-v9/*.img
    echo

    echo "== sizes =="
    ls -lh logical-images-v9/*.img
    echo

    echo "== blkid =="
    sudo blkid logical-images-v9/*.img 2>&1 || true
    echo

    echo "== mount all =="
} | tee -a report-v9.txt

for img in logical-images-v9/*.img; do
    name=$(basename "$img" .img)
    mnt="mounts-v9/$name"
    mkdir -p "$mnt"

    echo "--- $name ---" | tee -a report-v9.txt
    sudo mount -o loop,ro "$img" "$mnt" 2>&1 | tee -a report-v9.txt

    if mountpoint -q "$mnt"; then
        echo "MOUNT_OK $name" | tee -a report-v9.txt

        echo "top:" | tee -a report-v9.txt
        sudo find "$mnt" -maxdepth 2 -mindepth 1 -printf "%p\n" 2>/dev/null | sort | head -120 | tee -a report-v9.txt

        echo "build.prop:" | tee -a report-v9.txt
        sudo find "$mnt" -maxdepth 6 -type f -name "build.prop" -print -exec sh -c '
            echo "### $1"
            grep -E "ro.product|ro.vendor|ro.odm|ro.system|ro.build.version|ro.board|ro.soc|ro.hardware|ro.boot" "$1" 2>/dev/null | head -160
        ' sh {} \; | tee -a report-v9.txt

        echo "vintf:" | tee -a report-v9.txt
        sudo find "$mnt" -maxdepth 8 -type f \( -path "*/vintf/*.xml" -o -path "*/vintf/manifest/*.xml" \) -print 2>/dev/null | sort | tee -a report-v9.txt

        echo "fstab:" | tee -a report-v9.txt
        sudo find "$mnt" -maxdepth 8 -type f -name "fstab*" -print 2>/dev/null | sort | tee -a report-v9.txt
    else
        echo "MOUNT_FAIL $name" | tee -a report-v9.txt
    fi

    echo | tee -a report-v9.txt
done

{
    echo "== mounted =="
    mount | grep "$PWD/mounts-v9" || true
    echo
    echo "== report path =="
    echo "$PWD/report-v9.txt"
} | tee -a report-v9.txt

echo "DONE. Send me: cat report-v9.txt"
