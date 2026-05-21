# OnePlus 9R dynamic super and UT bring-up notes

This note captures the current detailed state after host-side dynamic super reconstruction and mount validation.

## Device identity

- Model: OnePlus 9R / LE2101
- Android device name: OnePlus9R
- Board/platform: kona
- SoC: Qualcomm SM8250
- Vendor base: Android 12, SDK 30
- ODM base: Android 13, SDK 33
- Dynamic partitions: enabled

## Validated dynamic super parser facts

- `super` block device on target: `/dev/block/sda15`
- liblp metadata magic `ALP0`: offset `12288`
- Geometry magic: offsets `4096` and `8192`
- Descriptor table offsets from metadata header:
  - partition descriptor at `META+80`
  - extent descriptor at `META+92`
  - group descriptor at `META+104`
  - blockdev descriptor at `META+116`
- Extent `target_data_sector` must be treated as an absolute sector inside super.
- Do not add block device first sector to `target_data_sector`.

## Host mount report summary

Mountable reconstructed images:

| Image | FS | Meaning |
| --- | --- | --- |
| `vendor_a.img` | EROFS LZ4_0PADDING | QTI vendor payload |
| `odm_a.img` | EROFS LZ4_0PADDING | OPlus ODM payload |
| `system_a.img` | ext4, label `odm` | ODM-like content despite name |

Non-mountable as normal filesystems in current extraction:

```text
my_bigball_a.img
my_carrier_a.img
my_company_a.img
my_engineering_a.img
my_heytap_a.img
my_manifest_a.img
my_preload_a.img
my_product_a.img
my_region_a.img
my_stock_a.img
product_a.img
system_ext_a.img
```

These may be sparse/unrecognized/custom OPlus payloads or extraction artifacts. They should not block the first UT boot attempt unless init logs point to required files from them.

## Key vendor facts

From `vendor_a/build.prop`:

```text
ro.boot.dynamic_partitions=true
ro.product.board=kona
ro.board.platform=kona
ro.vendor.build.version.release=12
ro.vendor.build.version.sdk=30
ro.vendor.build.fingerprint=qti/kona/kona:12/RKQ1.211119.001/1701693960098:user/release-keys
ro.soc.model=SM8250
ro.hardware.vulkan=adreno
ro.hardware.egl=adreno
```

## Key ODM facts

From ODM build properties:

```text
ro.product.odm.device=OnePlus9R
ro.product.odm.model=LE2101
ro.odm.build.version.release=13
ro.odm.build.version.sdk=33
ro.vendor.product.oem=OnePlus9R_IN
ro.vendor.product.device.oem=OnePlus9R
ro.vendor.oplus.market.name=OnePlus 9R
```

## Important HALs and libraries

Important QTI/OPlus HAL areas for UT/Halium:

- graphics: Adreno EGL/Vulkan, QTI mapper/composer
- audio: Android audio 6.0, `audio.primary.kona.so`
- camera: provider 2.4, `camera.qcom.so`, OPlus extensions
- wifi: Android Wi-Fi plus QTI/OPlus hostapd/supplicant vendor HALs
- gnss: QTI GNSS 4.0
- sensors: Android sensors multihal plus OPlus sensor service
- fingerprint: OPlus fingerprint HAL and manifests
- NFC: SN100T/OPlus NFC config
- display extras: Pixelworks/Iris services

## Current porting hypothesis

The first bring-up should treat the phone as:

```text
SM8250/kona device
QTI Android 12 vendor base
OPlus Android 13 ODM overlay/custom layer
Dynamic super with EROFS vendor/odm and ext4 ODM-like system_a
```

Practical route:

1. Keep using non-destructive `fastboot boot` tests.
2. Keep slot B untouched.
3. Start with boot/rootfs/mount/binder validation before trying UI.
4. Mount or stage `vendor_a` and `odm_a` first.
5. Defer non-mountable OPlus `my_*` partitions until logs prove a dependency.
6. Avoid assuming `system_a` is a normal Android `/system`; its contents identify as ODM-like.
