# OnePlus 9R Ubuntu Touch / Halium Bring-up Plan

Goal: turn the current OnePlus 9R research state into a repeatable, non-destructive Ubuntu Touch bring-up path.

Architecture: keep Android partitions untouched, use `fastboot boot` recovery/boot probes, stage Ubuntu rootfs on the dedicated `linux` partition, and bring up Android vendor services incrementally. Treat `vendor_a` and `odm_a` as the primary Android payloads. Treat `system_a` as suspicious ODM-like content, not a normal `/system`, until runtime logs prove otherwise.

Tech stack: Android boot/recovery images, magiskboot, adb/fastboot, dynamic super/liblp parsing, Ubuntu Touch rootfs, Halium-style Android container, QTI SM8250/kona vendor blobs.

---

## Current facts that constrain the plan

- Device: OnePlus 9R / LE2101 / OnePlus9R
- SoC: Qualcomm SM8250
- Board/platform: kona
- Kernel family: Android BSP 4.19
- Boot layout: A/B, no vendor_boot observed
- Safe test path: `fastboot boot` works
- Keep slot B untouched
- Recovery-side rootfs path used so far: `/ut-rootfs/system`
- Dedicated Linux partition used so far: `/dev/block/sda26`
- Dynamic super: `/dev/block/sda15`
- liblp metadata `ALP0`: offset `12288`
- Dynamic super parser: use absolute `target_data_sector`
- Host-mountable payloads:
  - `vendor_a.img` -> EROFS -> vendor Android 12 SDK 30
  - `odm_a.img` -> EROFS -> OPlus ODM layer
  - `system_a.img` -> ext4 label `odm`, ODM-like Android 13 SDK 33 props
- Non-mountable in current host extraction: `product_a`, `system_ext_a`, OPlus `my_*`

## Phase 1: freeze the evidence

Objective: keep a clean baseline so later failures can be compared against known-good data.

Steps:
1. Keep raw text dumps under `dumps/`.
2. Keep generated logical image report summary under `notes/0051-host-logical-image-report.md`.
3. Do not commit raw `.img`, Magisk APK, extracted vendor payloads, or large binary artifacts.
4. If new logs are collected, add them as text notes or compressed external artifacts, not normal Git blobs.

Verification:

```bash
git status --short
git ls-files | grep -E '\.(img|apk|bin|zip|xz|br)$' && echo BAD || echo OK
```

Expected: no raw images or APKs tracked.

## Phase 2: build a runtime mount probe image

Objective: create a recovery-booted probe that proves the final mount layout from the phone itself, not only from host images.

Tasks:
1. Start from stock `recovery_b.img`.
2. Repack with `magiskboot`, preserving header v2 embedded DTB/recovery_dtbo details.
3. Do not wrap `/init`.
4. Append or import an init `.rc` service from recovery ramdisk.
5. Service should run once after adb/recovery environment is stable.
6. Service should log to both:
   - `/tmp/op9r-ut-mount-probe.log`
   - `/tmp/linux/ut-work/logs/op9r-ut-mount-probe.log` if linux partition is mounted

Probe actions:
- record kernel cmdline
- record active slot props if available
- record `/dev/block/by-name` symlinks
- record binder device nodes
- record `/proc/filesystems`
- mount `linux` partition read-only first, then remount rw only if needed for logs
- attempt read-only loop-offset mount of `vendor_a`, `odm_a`, and `system_a` from super using the already-validated absolute sectors
- record mount return codes and top-level directory listings

Verification:

```bash
fastboot boot test-recovery-op9r-ut-mount-probe.img
adb wait-for-device
adb shell cat /tmp/op9r-ut-mount-probe.log
```

Expected:
- log exists
- super parser finds `ALP0` at 12288
- `vendor_a` and `odm_a` show EROFS magic
- `system_a` shows ext4 magic
- if recovery cannot mount valid images, log still records magic and mount errno

## Phase 3: define the Android payload staging model

Objective: decide what the future UT rootfs should expose to the Android container.

Initial staging model:

```text
/vendor  <- vendor_a EROFS payload
/odm     <- odm_a EROFS payload
/system? <- do not assume stock system; inspect runtime requirement first
```

Do not depend on these for first UI attempt unless logs demand them:

```text
/product
/system_ext
/my_product
/my_engineering
/my_company
/my_carrier
/my_region
/my_heytap
/my_stock
/my_preload
/my_bigball
/my_manifest
```

Reason: current host extraction reports those as `data` and ordinary loop mount fails.

Verification:
- Parse vendor init `.rc` files for hard-coded paths under `/product`, `/system_ext`, and `/my_*`.
- If a service explicitly needs a file from one of those partitions, inspect that partition separately before adding it to the boot-critical path.

Useful host command on the extracted mounts:

```bash
sudo grep -R " /product\|/product/\| /system_ext\|/system_ext/\|/my_" -n   mounts-v9/vendor_a/etc/init mounts-v9/odm_a/etc/init mounts-v9/system_a/etc/init 2>/dev/null | head -300
```

## Phase 4: binder and Android service precheck

Objective: know whether the running kernel/recovery environment exposes the required binder devices and namespaces for Halium.

Probe these on device:

```bash
ls -l /dev/binder /dev/hwbinder /dev/vndbinder 2>/dev/null
ls -l /dev/binderfs 2>/dev/null
cat /proc/filesystems | grep -E 'binder|overlay|erofs|f2fs|ext4'
cat /proc/cmdline
```

Expected requirements:
- binder or binderfs support
- hwbinder and vndbinder availability or a way to create them
- EROFS support if mounting vendor/odm on-device directly
- ext4 support for linux rootfs and system_a-like image

If binder devices are missing in recovery but present in Android boot, switch probe base from recovery to boot image rather than trying to make recovery behave like normal Android userspace.

## Phase 5: first Android-container smoke boot

Objective: start the smallest possible Android vendor service environment without aiming for Lomiri UI yet.

Minimum smoke test:
1. boot Linux/UT rootfs using current recovery/boot path
2. mount/stage `/vendor` and `/odm`
3. expose binder/hwbinder/vndbinder
4. start servicemanager/hwservicemanager/vndservicemanager or the Halium equivalent
5. query registered services
6. collect logs immediately

Log locations to preserve:

```text
/tmp/linux/ut-work/logs/
/ut-rootfs/system/var/log/
```

Verification commands depend on exact Halium rootfs tools, but expected evidence is:
- servicemanager process exists
- hwservicemanager process exists
- lshal or service list returns something meaningful
- failures are concrete missing library/path/permission errors, not silent exits

## Phase 6: graphics-first UI path

Objective: bring up display with the least surface area.

Likely stack from vendor:
- Adreno EGL/Vulkan libraries
- QTI mapper 4.0
- QTI display composer service
- Pixelworks/Iris display feature fragments in ODM

First graphics checks:
1. confirm `/dev/kgsl-3d0` and DRM/render nodes if present
2. confirm vendor EGL libraries are visible from the Android container
3. start composer/mapper services only after binder/hwbinder is sane
4. collect logs for `composer`, `mapper`, `gralloc`, `kgsl`, `adreno`

Do not debug camera/fingerprint before display and input basics.

## Phase 7: subsystem order after display

Bring up in this order:

1. input/touch
2. graphics/compositor
3. Wi-Fi
4. audio
5. sensors
6. modem/GNSS
7. camera
8. fingerprint/NFC/extra OPlus services

Reason: display/input make the phone usable; Wi-Fi/log collection accelerates everything else; camera/fingerprint/OPlus extras can consume days and should not block initial UT experience.

## Phase 8: rules for every test iteration

1. Prefer `fastboot boot`; do not flash until a booted image proves value.
2. Preserve slot B.
3. Every generated test image gets a matching note under `notes/`.
4. Every device-side failure must be followed by log collection before changing approach.
5. Do not claim success from command exit code alone; require a device log or mounted directory listing.
6. If a probe black-screens, immediately return to the last known-good stock fastboot/recovery boot path.
7. Do not commit raw images to GitHub.

## Immediate next action

Build `test-recovery-op9r-ut-mount-probe.img` that records:
- `/proc/cmdline`
- by-name symlinks
- binder device nodes
- filesystem support
- super metadata parse summary
- filesystem magic for vendor/odm/system extents
- mount attempt results

Then fastboot-boot it and inspect logs before touching any UT UI/container work.
