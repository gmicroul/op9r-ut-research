# dynamic super parse v9

v8 validated that absolute `target_data_sector` is correct:

- `system_a.abs` has ext4 magic `53ef` at offset 1080.
- `vendor_a.abs` has EROFS magic `e2e1f5e0` at offset 1024.
- `plusfirst` is wrong.

Recovery mount still fails with I/O error / invalid argument. v9 therefore keeps reconstructed images under `/tmp/linux/ut-work/logical-images-v9/` with chmod 0644 so they can be pulled to the Ubuntu host and inspected/mounted there with normal tools.

Image:

- `/home/phablet/op9r-ut-research/test-recovery-dynamic-super-parse-v9.img`
- SHA256: `6b9e255c90795892d125e3f107e452ec70d19182463cbf3e2614fa62524fe7e3`
