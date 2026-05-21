#!/usr/bin/env bash
set -euo pipefail
adb shell '
setenforce 0 2>/dev/null || true
echo ===== props =====
getprop ro.boot.slot_suffix
getprop ro.boot.dynamic_partitions
getprop ro.virtual_ab.enabled
echo ===== dm block nodes =====
ls -la /dev/block/dm-* 2>/dev/null || true
ls -la /dev/block/mapper 2>/dev/null || true
echo ===== sys dm names =====
for f in /sys/block/dm-*/dm/name; do echo "$f=$(cat $f 2>/dev/null)"; done
echo ===== dm tables if available =====
for f in /sys/block/dm-*/dm/name; do n=$(cat $f 2>/dev/null); echo --- $n ---; cat /sys/block/${f#/sys/block/}; done 2>/dev/null || true
echo ===== proc mounts =====
cat /proc/mounts | grep -E "dm-|system|vendor|odm|product" || true
'
