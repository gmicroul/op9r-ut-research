# Armbian partition not useful for UT bringup

User clarified that the existing Armbian files/partition came from a OnePlus 8T (`kebab`) package and does not boot on this OnePlus 9R. Therefore it should not be treated as a usable Linux rootfs base.

## Decision

Do not borrow or depend on the existing Armbian rootfs contents.

The existing partitions are still useful as storage targets:

- `linux` -> `/dev/block/sda26`, about 196 GiB
- `esp` -> `/dev/block/sda25`, about 476 MiB

Use them only as storage after explicit user approval. Prefer non-destructive first:

1. Mount `linux` read-only and inspect only enough to confirm it is disposable.
2. If user approves reuse, either:
   - create a `/ut-rootfs/` directory inside the existing ext4 filesystem, or
   - format `linux` cleanly as ext4 and dedicate it to Ubuntu Touch experiments.

## Updated route

Build a real Ubuntu Touch/Halium rootfs from scratch rather than adapting Armbian. Keep using stock OnePlus 9R kernel/dtb/recovery boot infrastructure for early bringup.
