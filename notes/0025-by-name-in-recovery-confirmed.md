# by-name confirmed in recovery

User ran:

```bash
adb shell 'ls -la /dev/block/by-name /dev/block/bootdevice/by-name 2>/dev/null | head -200'
```

Confirmed in recovery:

- `/dev/block/by-name/linux -> /dev/block/sda26`
- `/dev/block/by-name/esp -> /dev/block/sda25`
- `/dev/block/by-name/boot_a -> /dev/block/sde11`
- `/dev/block/by-name/boot_b -> /dev/block/sde35`
- `/dev/block/by-name/recovery_b -> /dev/block/sda17`
- `/dev/block/bootdevice/by-name` also exists and has equivalent mappings.

## Note

The user's next adb shell command had quoting/syntax issues. Use simple separate commands instead of one complex inline shell.
