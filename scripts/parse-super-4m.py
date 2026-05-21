#!/usr/bin/env python3
from pathlib import Path
import struct
import sys

path = Path(sys.argv[1] if len(sys.argv) > 1 else "super-4m.bin")
b = path.read_bytes()

meta = b.find(b"0PLA")
print("file", path, "size", len(b), "0PLA", meta)
if meta < 0:
    print("ERROR: liblp metadata magic 0PLA not found")
    sys.exit(1)

magic, major, minor, hsize = struct.unpack_from("<IHHI", b, meta)
print("version", major, minor, "header_size", hsize)

# LpMetadataHeader descriptor table starts at offset 80 for this v1/v2 header layout.
desc_off = meta + 80
descs = []
for n in ["partitions", "extents", "groups", "blockdevs"]:
    off, num, sz = struct.unpack_from("<III", b, desc_off)
    descs.append((n, off, num, sz))
    print(n, "off", off, "num", num, "entry_size", sz)
    desc_off += 12

base = meta + hsize
poff, pnum, psz = descs[0][1:]
eoff, enum, esz = descs[1][1:]

parts = []
for i in range(pnum):
    o = base + poff + i * psz
    name = b[o:o+36].split(b"\0", 1)[0].decode("ascii", "ignore")
    attrs, first, num, grp = struct.unpack_from("<IIII", b, o+36)
    parts.append((i, name, attrs, first, num, grp))

exts = []
for i in range(enum):
    o = base + eoff + i * esz
    ns, typ, data, src = struct.unpack_from("<QIQI", b, o)
    exts.append((i, ns, typ, data, src))

print("\nPARTITIONS")
for i, name, attrs, first, num, grp in parts:
    print(f"{i:02d} {name:32s} first={first} num={num} attrs={attrs} group={grp}")

print("\nKEY EXTENTS")
keys = {"odm_a", "vendor_a", "system_a", "system_ext_a", "product_a"}
for i, name, attrs, first, num, grp in parts:
    if name in keys or name.startswith("odm") or name.startswith("vendor"):
        print(f"PART {name} first={first} num={num}")
        total = 0
        for j in range(first, first + num):
            ei, ns, typ, data, src = exts[j]
            print(f"  EXT {ei}: len={ns} type={typ} sector={data} src={src} bytes={ns*512}")
            total += ns
        print(f"  TOTAL sectors={total} bytes={total*512}")

print("\nALL EXTENTS")
for ei, ns, typ, data, src in exts:
    print(f"{ei:02d} len={ns} type={typ} sector={data} src={src}")
