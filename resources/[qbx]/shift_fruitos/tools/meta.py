"""Leser RSC7 Meta-ressurser (ytyp/ymap) godt nok til å hente ut CEntityDef,
CMloInstanceDef og arketypenavn."""
import struct, zlib, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from rsc import page_size


def joaat(s):
    h = 0
    for c in s.lower().encode():
        h = (h + c) & 0xffffffff; h = (h + (h << 10)) & 0xffffffff; h ^= h >> 6
    h = (h + (h << 3)) & 0xffffffff; h ^= h >> 11; h = (h + (h << 15)) & 0xffffffff
    return h


def jcase(s):
    """Meta-strukturnavn hashes uten små bokstaver."""
    h = 0
    for c in s.encode():
        h = (h + c) & 0xffffffff; h = (h + (h << 10)) & 0xffffffff; h ^= h >> 6
    h = (h + (h << 3)) & 0xffffffff; h ^= h >> 11; h = (h + (h << 15)) & 0xffffffff
    return h


class Meta:
    def __init__(self, path):
        data = open(path, 'rb').read()
        assert data[:4] == b'RSC7', data[:4]
        self.sysf = struct.unpack_from('<I', data, 8)[0]
        self.raw = zlib.decompress(data[16:], -15)
        self.sys_size = page_size(self.sysf)
        r = self.raw
        self.root = struct.unpack_from('<i', r, 0x1C)[0]
        blocks_ptr = struct.unpack_from('<Q', r, 0x30)[0]
        count = struct.unpack_from('<H', r, 0x4C)[0]
        bo = self.off(blocks_ptr)
        self.blocks = []
        for i in range(count):
            name, length, ptr = struct.unpack_from('<IiQ', r, bo + i * 16)
            self.blocks.append((name, length, self.off(ptr)))

    def off(self, ptr):
        if (ptr >> 28) == 5: return ptr & 0x0FFFFFFF
        if (ptr >> 28) == 6: return self.sys_size + (ptr & 0x0FFFFFFF)
        return None

    def blocks_of(self, name):
        h = jcase(name)
        return [b for b in self.blocks if b[0] == h]

    def meta_ptr(self, value):
        """MetaPOINTER (32 bit): blokkindeks + 1 i de nederste 12 bitene, offset i resten."""
        block = (value & 0xFFF) - 1
        offset = (value >> 12) & 0xFFFFF
        if block < 0 or block >= len(self.blocks): return None
        return self.blocks[block][2] + offset


def entity_defs(meta):
    """Alle CEntityDef i ressursen: (arketypehash, pos, rot, flags)."""
    out = []
    for name, length, o in meta.blocks_of('CEntityDef'):
        for i in range(length // 128):
            b = o + i * 128
            arch, flags = struct.unpack_from('<II', meta.raw, b + 0x08)
            pos = struct.unpack_from('<3f', meta.raw, b + 0x20)
            rot = struct.unpack_from('<4f', meta.raw, b + 0x30)
            out.append({'arch': arch, 'flags': flags, 'pos': pos, 'rot': rot})
    return out


def mlo_instances(meta):
    """CMloInstanceDef (størrelse 160): CEntityDef-delen først (arketype + posisjon + rotasjon)."""
    out = []
    for name, length, o in meta.blocks_of('CMloInstanceDef'):
        size = 160
        for i in range(length // size):
            b = o + i * size
            arch = struct.unpack_from('<I', meta.raw, b + 0x08)[0]
            pos = struct.unpack_from('<3f', meta.raw, b + 0x20)
            rot = struct.unpack_from('<4f', meta.raw, b + 0x30)
            out.append({'arch': arch, 'pos': pos, 'rot': rot})
    return out


def quat_rotate(q, v):
    x, y, z, w = q
    # v' = q * v * q^-1
    ix = w * v[0] + y * v[2] - z * v[1]
    iy = w * v[1] + z * v[0] - x * v[2]
    iz = w * v[2] + x * v[1] - y * v[0]
    iw = -x * v[0] - y * v[1] - z * v[2]
    return (ix * w + iw * -x + iy * -z - iz * -y,
            iy * w + iw * -y + iz * -x - ix * -z,
            iz * w + iw * -z + ix * -y - iy * -x)


def mlo_archetypes(meta):
    """{mloHash: [(entHash, localPos, localRot, setName|None), ...]} fra CMloArchetypeDef."""
    r = meta.raw
    out = {}

    def ptr_array(base):
        p, _, count = struct.unpack_from('<IIH', r, base)
        o = meta.meta_ptr(p)
        items = []
        if o is None: return items
        for i in range(count):
            ep = struct.unpack_from('<I', r, o + i * 8)[0]
            eo = meta.meta_ptr(ep)
            if eo is not None: items.append(eo)
        return items

    def struct_array(base, size):
        p, _, count = struct.unpack_from('<IIH', r, base)
        o = meta.meta_ptr(p)
        return [] if o is None else [o + i * size for i in range(count)]

    def ent(eo, set_name):
        arch = struct.unpack_from('<I', r, eo + 0x08)[0]
        pos = struct.unpack_from('<3f', r, eo + 0x20)
        rot = struct.unpack_from('<4f', r, eo + 0x30)
        return (arch, pos, rot, set_name)

    for name, length, o in meta.blocks_of('CMloArchetypeDef'):
        for i in range(length // 240):
            b = o + i * 240
            mlo = struct.unpack_from('<I', r, b + 0x58)[0]
            items = [ent(eo, None) for eo in ptr_array(b + 152)]
            for so in struct_array(b + 200, 48):
                set_name = struct.unpack_from('<I', r, so + 0x08)[0]
                items += [ent(eo, set_name) for eo in ptr_array(so + 0x20)]
            out[mlo] = items
    return out
