# OnePlus 9R Ubuntu Touch research

This repository tracks non-destructive Ubuntu Touch / Halium bring-up research for the OnePlus 9R.

Device target:
- Device: OnePlus 9R / LE2101 / OnePlus9R
- SoC: Qualcomm SM8250
- Board/platform: kona
- Android base observed: vendor Android 12 SDK 30, ODM Android 13 SDK 33
- Boot layout: A/B slots, no vendor_boot observed, recovery_b available for fastboot-boot tests
- Current safety policy: keep slot B untouched and prefer `fastboot boot` experiments before flashing

## Current status

Confirmed:
- `fastboot boot` works on this device.
- Boot/recovery images can be unpacked and repacked with `magiskboot` using header v2 embedded DTB handling.
- A dedicated `linux` partition was identified and used for Ubuntu Touch rootfs experiments.
- Ubuntu rootfs can be mounted at `/ut-rootfs/system` from recovery-side testing.
- Dynamic super metadata was parsed manually from `/dev/block/sda15`.
- Host-side reconstruction of selected logical partitions produced mountable images:
  - `vendor_a.img`: EROFS, mounts successfully
  - `odm_a.img`: EROFS, mounts successfully
  - `system_a.img`: ext4, mounts successfully, but content/label indicate ODM-like data

Not yet solved:
- Full UT boot to UI.
- Android container / Halium service bring-up.
- Graphics, audio, Wi-Fi, camera, sensors, fingerprint validation.
- Correct interpretation of OPlus `my_*`, `product_a`, and `system_ext_a` logical images.

## Important findings

### Partition / boot notes

- Android kernel family observed: 4.19 on SM8250/kona.
- Device uses dynamic partitions in `super`.
- `super` block device observed as `/dev/block/sda15`.
- Ubuntu Touch rootfs target used during experiments:
  - `linux=/dev/block/sda26`
  - `UTROOT=/ut-rootfs/system`
- Recovery-side testing should use `recovery_b` via `fastboot boot` when possible.

### Dynamic super metadata

Validated liblp metadata facts:
- liblp metadata magic `ALP0` found at offset `12288`.
- Geometry magic found at offsets `4096` and `8192`.
- Descriptor offsets used successfully:
  - partitions: `META + 80`
  - extents: `META + 92`
  - groups: `META + 104`
  - block devices: `META + 116`
- `target_data_sector` is absolute inside `super`; do not add the block device first sector.

Wrong shifted descriptor parsing produced nonsense such as `off=17 num=52 size=884`. Correct parsing gave `partitions off=0 num=17 size=52`, `extents off=884 num=48 size=24`.

### Host-side logical image mount report

From `logical-images-v9` host report:

Mountable:
- `vendor_a.img`
  - Filesystem: EROFS, LZ4_0PADDING
  - Size: about 920 MiB
  - Contains QTI vendor userspace, HALs, VINTF, fstab
- `odm_a.img`
  - Filesystem: EROFS, LZ4_0PADDING
  - Size: about 203 MiB
  - Contains OPlus ODM userspace, VINTF, NFC/fingerprint/sensor/display custom files
- `system_a.img`
  - Filesystem: ext4
  - Size: about 678 MiB
  - Label: `odm`
  - Contains ODM-style build properties and OPlus service manifests

Not mountable as ordinary filesystems in this extraction:
- `product_a.img`
- `system_ext_a.img`
- `my_bigball_a.img`
- `my_carrier_a.img`
- `my_company_a.img`
- `my_engineering_a.img`
- `my_heytap_a.img`
- `my_manifest_a.img`
- `my_preload_a.img`
- `my_product_a.img`
- `my_region_a.img`
- `my_stock_a.img`

These should not block first bring-up unless an init script or HAL explicitly depends on them.

## Android vendor / ODM properties

Vendor build properties observed:

```text
ro.boot.dynamic_partitions=true
ro.product.board=kona
ro.board.platform=kona
ro.soc.manufacturer=QTI
ro.soc.model=SM8250
ro.vendor.build.version.release=12
ro.vendor.build.version.sdk=30
ro.vendor.build.fingerprint=qti/kona/kona:12/RKQ1.211119.001/1701693960098:user/release-keys
ro.product.vendor.device=kona
ro.product.vendor.name=kona
ro.hardware.vulkan=adreno
ro.hardware.egl=adreno
```

ODM properties observed:

```text
ro.product.odm.brand=OnePlus
ro.product.odm.device=OnePlus9R
ro.product.odm.manufacturer=OnePlus
ro.product.odm.model=LE2101
ro.product.odm.name=OnePlus9R
ro.odm.build.version.release=13
ro.odm.build.version.sdk=33
ro.odm.build.fingerprint=OnePlus/OnePlus9R_IND/OnePlus9R:13/RKQ1.211119.001/R.13ebe75-46-14c2fc:user/release-keys
```

`odm_a/build.prop` also reports:

```text
ro.vendor.product.oem=OnePlus9R_IN
ro.vendor.product.device.oem=OnePlus9R
ro.build.version.oplusrom=V12
ro.vendor.oplus.market.name=OnePlus 9R
```

## VINTF / HAL highlights

Important HAL families observed in vendor/ODM:
- Audio: `android.hardware.audio@6.0`, audio effects, `audio.primary.kona.so`
- Graphics: Adreno EGL/Vulkan, `android.hardware.graphics.mapper@4.0-impl-qti-display.so`, QTI display composer service
- Camera: `android.hardware.camera.provider@2.4`, `camera.qcom.so`, OPlus camera extensions
- GNSS: `vendor.qti.gnss@4.0-service`, Android GNSS 2.1 QTI service
- Wi-Fi: Android Wi-Fi HAL plus QTI/OPlus hostapd and supplicant vendor HALs
- Bluetooth: QTI Bluetooth audio and SAR HALs
- Sensors: Android sensors 2.0 multihal plus OPlus sensor service
- Fingerprint: OPlus fingerprint manifests and services
- NFC: SN100T / OPlus NFC manifests and config
- Display customization: Pixelworks/Iris manifests and services

Representative libraries observed:

```text
libEGL_adreno.so
libGLESv2_adreno.so
vulkan.adreno.so
gralloc.kona.so
lights.kona.so
memtrack.kona.so
audio.primary.kona.so
camera.qcom.so
vendor.qti.hardware.display.composer@3.0.so
vendor.qti.gnss@4.0-service.so
vendor.qti.hardware.fingerprint@1.0.so
```

## fstab highlights

`vendor_a/etc/fstab.qcom` includes logical first-stage mounts for:
- `system` -> `/system`
- `system_ext` -> `/system_ext`
- `product` -> `/product`
- `vendor` -> `/vendor`
- `odm` -> `/odm`

It also includes OPlus logical partitions and bind mounts:
- `my_product`
- `my_engineering`
- `my_company`
- `my_carrier`
- `my_region`
- `my_heytap`
- `my_stock`
- `my_preload`
- `my_bigball`
- `my_manifest`

Other relevant mounts:
- `/metadata` ext4
- `/data` f2fs with inline crypto and metadata encryption
- `/mnt/vendor/persist`
- modem, dsp, bluetooth firmware partitions
- `/mnt/vendor/spunvm`
- `/mnt/oplus/op2`
- `/mnt/vendor/modemdump`

## Bring-up direction

Initial practical direction:
1. Treat this as a SM8250/kona Halium/UT port with QTI vendor Android 12 base and OPlus ODM custom layer.
2. Focus first on boot, mounts, binder/hwbinder/vndbinder, and vendor services.
3. Use `vendor_a` and `odm_a` as the primary Android vendor payloads.
4. Keep `system_a` under suspicion because its label/properties are ODM-like despite the file name.
5. Ignore non-mountable `my_*`, `product_a`, and `system_ext_a` for first boot unless logs show hard dependencies.
6. Preserve non-destructive workflow: `fastboot boot` before flashing; keep slot B untouched.

## Repository layout

- `notes/`: chronological research notes and decisions
- `dumps/`: raw manual dumps from adb/fastboot/device inspection
- `scripts/`: helper scripts for host/device inspection
- `refs/`: external references if needed
- `builds/`: generated experimental images if kept locally

Large raw images are intentionally not suitable for GitHub unless explicitly added via Git LFS or external release storage.
