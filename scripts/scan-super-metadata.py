#!/usr/bin/env python3
from pathlib import Path
import sys

path = Path(sys.argv[1] if len(sys.argv) > 1 else "super-4m.bin")
b = path.read_bytes()
print("file", path, "size", len(b))
for m in (b"0PLA", b"gDla"):
    pos = []
    start = 0
    while True:
        i = b.find(m, start)
        if i < 0:
            break
        pos.append(i)
        start = i + 1
    print(m.decode("ascii"), pos[:50], "count", len(pos))
