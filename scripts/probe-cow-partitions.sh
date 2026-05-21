#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$HOME/Downloads}"
rm -f system_a-cow-head.bin system_ext_a-cow-head.bin
adb exec-out sh -c 'dd if=/dev/block/sda15 bs=512 skip=12971008 count=4096 2>/dev/null' > system_a-cow-head.bin
adb exec-out sh -c 'dd if=/dev/block/sda15 bs=512 skip=14364672 count=4096 2>/dev/null' > system_ext_a-cow-head.bin
stat -c "%n %s" system_a-cow-head.bin system_ext_a-cow-head.bin
python3 - <<'PY'
from pathlib import Path
for name in ['system_a-cow-head.bin','system_ext_a-cow-head.bin']:
    b=Path(name).read_bytes()
    print('===== ', name)
    for magic in [b'cow', b'COW', b'SNAP', b'Android-']:
        print(magic, b.find(magic))
    print('first64', b[:64].hex(' '))
    print('ascii', ''.join(chr(c) if 32<=c<127 else '.' for c in b[:256]))
PY
