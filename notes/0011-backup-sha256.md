# Backup SHA256 checksums

Source: user-provided Ubuntu `sha256sum` output.

```text
7f3ac475782b74321c96a3b44da5574e3c15d88bf0255c6a033bd75fea91e094  boot_a.img
97e9fa0367252bddeac599424b6181974bf590c6e5c19c1cb127edf6cfb72dcf  boot_b.img
95aeaae03b56c171cf88753c821630a3c24f1fcf406cec3e17d56781aa3f8369  dtbo_a.img
188ff6a761bb296c384f8390d104e799b0cb76de64a614b1f8ed5f84ff81c536  dtbo_b.img
7fc0301e971e7905b440a91481b9e16d2d10f8fd7f08bd6cb66b660985fbc0a0  recovery_a.img
e5e459e043fde7e108f9a8403373714afd93a7268ac37a2acdf7af1b14fac47f  recovery_b.img
7b3a8bd687986443582d56fd559e15f8d2a4b808361078bb32ec65d7a41dc23f  vbmeta_a.img
96fff49b94ba20ccfbffbd88d0fca0d0c8c9b85c0997b689e502fe83f8612c9c  vbmeta_b.img
4015a44e8576bb42a3de65aad7abfb5422edb019865feb4d8a37f3d1bb2918ac  vbmeta_system_a.img
9f2d78ee03a17f934f19abad23ff8419a4a3e40058a4fd9b14ad5a7b59294483  vbmeta_system_b.img
```

## Notes

- boot_a and boot_b differ.
- dtbo_a and dtbo_b differ.
- recovery_a and recovery_b differ.
- vbmeta_a/b and vbmeta_system_a/b differ.

Do not assume A and B slots are interchangeable. Current active slot is B, so boot_b/dtbo_b/vbmeta_b are the known-good baseline.
