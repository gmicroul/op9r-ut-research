# Boot partition backup file sizes

Source: user-provided Windows `ls -l .\op9r-ut-backup\` output.

Backup directory on user's Windows machine:

`F:\Downloads\Armbian_24.11.1_Oneplus-kebab_noble_current_6.11.9_gnome_desktop\op9r-ut-backup`

Files:

- boot_a.img: 100,663,296 bytes = 96 MiB
- boot_b.img: 100,663,296 bytes = 96 MiB
- dtbo_a.img: 25,165,824 bytes = 24 MiB
- dtbo_b.img: 25,165,824 bytes = 24 MiB
- recovery_a.img: 104,857,600 bytes = 100 MiB
- recovery_b.img: 104,857,600 bytes = 100 MiB
- vbmeta_a.img: 65,536 bytes = 64 KiB
- vbmeta_b.img: 65,536 bytes = 64 KiB
- vbmeta_system_a.img: 65,536 bytes = 64 KiB
- vbmeta_system_b.img: 65,536 bytes = 64 KiB

## Status

Backup sizes match fastboot-reported partition sizes exactly. This is a good backup set for boot/dtbo/vbmeta/recovery experiments.

## Next safe step

1. Generate hashes for backup files.
2. Test whether bootloader supports temporary boot using stock `boot_b.img`:

```powershell
cd F:\Downloads\Armbian_24.11.1_Oneplus-kebab_noble_current_6.11.9_gnome_desktop\op9r-ut-backup
Get-FileHash *.img -Algorithm SHA256 | Format-Table -AutoSize
fastboot boot .\boot_b.img
```

If `fastboot boot boot_b.img` works, use temporary boot for all future test boot images. If not supported, only flash inactive slot A and keep slot B unchanged.
