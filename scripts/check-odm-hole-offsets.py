#!/usr/bin/env python3
from pathlib import Path
img=Path('odm_meta0_order.img').read_bytes()
for off in [0, 35127296-1024, 35127296, 35127296+1024, 207986688-4096, 207986688, len(img)-4096]:
    chunk=img[off:off+64]
    printable=''.join(chr(c) if 32<=c<127 else '.' for c in chunk)
    print(off, chunk.hex(' '), printable)
