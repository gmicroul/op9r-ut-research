# dynamic super parse v8

v7 copied all extents, but every reconstructed image still had empty ext4/erofs magic and loop mount returned I/O error.

v8 is diagnostic and tests two interpretations of liblp extent target sectors:

- `abs`: physical sector = `target_data_sector`
- `plusfirst`: physical sector = `blockdev.first_sector + target_data_sector`

For each selected logical partition it logs raw head/ext4/erofs magic from super before copying, reconstructs both images, logs image magic and loop head bytes, and tries erofs/ext4/auto mounts read-only.

Image:

- `/home/phablet/op9r-ut-research/test-recovery-dynamic-super-parse-v8.img`
- SHA256: `6787de997faccbe41628f9f477a691832669eeeb617ca8bf7b10588503892b6f`
