#!/usr/bin/env python3
from pathlib import Path
import struct, sys

path = Path(sys.argv[1] if len(sys.argv) > 1 else "super-4m.bin")
b = path.read_bytes()
positions=[]
start=0
while True:
    i=b.find(b"0PLA", start)
    if i<0: break
    positions.append(i)
    start=i+1
print("file", path, "size", len(b), "metadata", positions)

def parse(meta):
    try:
        magic, major, minor, hsize = struct.unpack_from("<IHHI", b, meta)
        # descriptors at meta+80 in this header
        desc=[]
        p=meta+80
        for name in ("partitions","extents","groups","blockdevs"):
            off,num,sz=struct.unpack_from("<III", b, p)
            desc.append((name,off,num,sz)); p+=12
        base=meta+hsize
        poff,pnum,psz=desc[0][1:]
        eoff,enum,esz=desc[1][1:]
        parts=[]
        for i in range(pnum):
            o=base+poff+i*psz
            name=b[o:o+36].split(b"\0",1)[0].decode("ascii","ignore")
            attrs,first,num,grp=struct.unpack_from("<IIII", b, o+36)
            parts.append((name,first,num))
        exts=[]
        for i in range(enum):
            o=base+eoff+i*esz
            ns,typ,data,src=struct.unpack_from("<QIQI", b, o)
            exts.append((ns,typ,data,src))
        return major,minor,hsize,desc,parts,exts
    except Exception as e:
        print("PARSE_ERROR", meta, e)
        return None

for idx,meta in enumerate(positions):
    r=parse(meta)
    if not r: continue
    major,minor,hsize,desc,parts,exts=r
    print(f"\n===== METADATA {idx} at {meta} ver={major}.{minor} hsize={hsize} =====")
    print("desc", desc)
    for target in ("odm_a","vendor_a","system_a","system_ext_a","product_a"):
        hit=[p for p in parts if p[0]==target]
        if not hit:
            print("NO", target); continue
        name,first,num=hit[0]
        print(f"PART {name} first={first} num={num}")
        total=0
        for j in range(first, first+num):
            ns,typ,data,src=exts[j]
            print(f"  EXT {j}: len={ns} sector={data} type={typ} src={src}")
            total += ns
        print(f"  TOTAL {total} sectors {total*512} bytes")
