import os, sys, struct, zlib, collections
def joaat(s):
    h = 0
    for c in s.encode():
        h = (h + c) & 0xFFFFFFFF; h = (h + (h << 10)) & 0xFFFFFFFF; h ^= h >> 6
    h = (h + (h << 3)) & 0xFFFFFFFF; h ^= h >> 11; h = (h + (h << 15)) & 0xFFFFFFFF
    return h
NAMES = ["CEntityDef","CMloInstanceDef","BoxOccluder","OccludeModel","CMapData","CCarGen","CLODLight","CDistantLODLight","CTimeCycleModifier","CGrassInstanceList","CInstancePlacement"]
H = {joaat(n): n for n in NAMES}
def load(path):
    raw = open(path,"rb").read()
    if raw[:4] != b"RSC7": return None
    return zlib.decompress(raw[16:], -15)
def blocks(d):
    def ptr(o):
        p = struct.unpack_from("<Q", d, o)[0]
        return p & 0x0FFFFFFF if (p >> 28) == 5 else None
    db, cnt = ptr(0x30), struct.unpack_from("<H", d, 0x4C)[0]
    out = []
    for i in range(cnt):
        h, ln, p = struct.unpack_from("<IiQ", d, db + 16*i)
        out.append((H.get(h, hex(h)), ln, (p & 0x0FFFFFFF) if (p>>28)==5 else None, h))
    return out
def entities(d, bl):
    ents = []
    for n, ln, p, h in bl:
        if n == "CEntityDef" and p is not None:
            for i in range(ln // 128):
                o = p + 128*i
                arch, flags = struct.unpack_from("<II", d, o+8)
                x,y,z = struct.unpack_from("<fff", d, o+0x20)
                parent, lod, clod, lvl, nch = struct.unpack_from("<iffii", d, o+0x48)
                ents.append(dict(arch=arch, x=x,y=y,z=z, parent=parent, lod=lod, lvl=lvl, nch=nch))
    return ents
if __name__ == "__main__":
    d = load(sys.argv[1]); bl = blocks(d)
    for b in bl: print(b[0], b[1])
    e = entities(d, bl); print(len(e), e[:3])
