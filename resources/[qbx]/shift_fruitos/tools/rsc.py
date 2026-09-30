import struct, zlib, sys, os

def page_size(flags):
    s = (((flags >> 27) & 1) << 0) + (((flags >> 26) & 1) << 1) + (((flags >> 25) & 1) << 2) + \
        (((flags >> 24) & 1) << 3) + (((flags >> 17) & 0x7F) << 4) + (((flags >> 11) & 0x3F) << 5) + \
        (((flags >> 7) & 0xF) << 6) + (((flags >> 5) & 0x3) << 7) + (((flags >> 4) & 1) << 8)
    return (0x200 << (flags & 0xF)) * s

class Res:
    def __init__(self, path):
        data = open(path, 'rb').read()
        assert data[:4] == b'RSC7', data[:4]
        self.version, self.sysf, self.gfxf = struct.unpack_from('<III', data, 4)
        self.raw = zlib.decompress(data[16:], -15)
        self.sys_size = page_size(self.sysf)
        self.gfx_size = page_size(self.gfxf)

    def off(self, ptr):
        if ptr == 0: return None
        if (ptr >> 28) == 5: return ptr & 0x0FFFFFFF
        if (ptr >> 28) == 6: return self.sys_size + (ptr & 0x0FFFFFFF)
        return None

    def u8(self, o): return self.raw[o]
    def u16(self, o): return struct.unpack_from('<H', self.raw, o)[0]
    def u32(self, o): return struct.unpack_from('<I', self.raw, o)[0]
    def u64(self, o): return struct.unpack_from('<Q', self.raw, o)[0]
    def f3(self, o): return struct.unpack_from('<3f', self.raw, o)
    def cstr(self, ptr):
        o = self.off(ptr)
        if o is None: return None
        e = self.raw.index(b'\0', o)
        return self.raw[o:e].decode('latin1')

def texture_info(r, ptr):
    o = r.off(ptr)
    if o is None: return None
    name = r.cstr(r.u64(o + 0x28))
    w = h = None
    try:
        w, h = r.u16(o + 0x50), r.u16(o + 0x52)
    except Exception:
        pass
    return name, w, h

def txd_list(r, o):
    # pgDictionary<grcTexture>: hashes at 0x20, textures at 0x30
    tptr, tcount = r.u64(o + 0x30), r.u16(o + 0x38)
    to = r.off(tptr)
    out = []
    for i in range(tcount):
        out.append(texture_info(r, r.u64(to + i * 8)))
    return out

def drawable(path):
    r = Res(path)
    sg = r.off(r.u64(0x10))
    info = {'bbmin': r.f3(0x30), 'bbmax': r.f3(0x40), 'embedded': [], 'shaders': []}
    if sg is None: return info
    etxd = r.off(r.u64(sg + 0x08))
    if etxd is not None:
        info['embedded'] = txd_list(r, etxd)
    shp, shc = r.u64(sg + 0x10), r.u16(sg + 0x18)
    so = r.off(shp)
    for i in range(shc):
        s = r.off(r.u64(so + i * 8))
        pptr = r.u64(s + 0x00)
        namehash = r.u32(s + 0x08)
        pcount = r.u8(s + 0x10)
        po = r.off(pptr)
        texs = []
        for k in range(pcount):
            dtype = r.u8(po + k * 16)
            dptr = r.u64(po + k * 16 + 8)
            if dtype == 0 and dptr:
                texs.append(texture_info(r, dptr))
        info['shaders'].append((hex(namehash), texs))
    return info

def ytd(path):
    r = Res(path)
    return txd_list(r, 0)

if __name__ == '__main__':
    for p in sys.argv[1:]:
        print('==', os.path.basename(p))
        try:
            if p.lower().endswith('.ytd'):
                for t in ytd(p): print('  ', t)
            else:
                d = drawable(p)
                print('  bb', [round(x, 3) for x in d['bbmin']], [round(x, 3) for x in d['bbmax']])
                print('  embedded:', d['embedded'])
                for sh in d['shaders']: print('  shader', sh[0], sh[1])
        except Exception as e:
            print('  ERR', repr(e))


def fragment_drawable_offset(r):
    """FragType: drawable-pekeren ligger på 0x30."""
    return r.off(r.u64(0x30))


def drawable_at(r, d):
    """Som drawable(), men for en drawable på offset d (f.eks. i en .yft)."""
    info = {'bbmin': r.f3(d + 0x30), 'bbmax': r.f3(d + 0x40), 'center': r.f3(d + 0x20),
            'radius': struct.unpack_from('<f', r.raw, d + 0x2C)[0], 'embedded': [], 'shaders': []}
    sg = r.off(r.u64(d + 0x10))
    if sg is None: return info
    etxd = r.off(r.u64(sg + 0x08))
    if etxd is not None:
        info['embedded'] = txd_list(r, etxd)
    shp, shc = r.u64(sg + 0x10), r.u16(sg + 0x18)
    so = r.off(shp)
    for i in range(shc):
        s = r.off(r.u64(so + i * 8))
        pcount = r.u8(s + 0x10)
        po = r.off(r.u64(s + 0x00))
        texs = []
        for k in range(pcount):
            if r.u8(po + k * 16) == 0 and r.u64(po + k * 16 + 8):
                texs.append(texture_info(r, r.u64(po + k * 16 + 8))[0])
        info['shaders'].append((hex(r.u32(s + 0x08)), texs))
    return info


def geometry_bounds(r, d, shader_index):
    """Min/maks for posisjonene i geometriene (høy LOD) som bruker en shader."""
    lst = r.off(r.u64(d + 0x50))
    if lst is None: return None
    mptr, mcount = r.u64(lst), r.u16(lst + 8)
    mo = r.off(mptr)
    mn, mx = [1e9] * 3, [-1e9] * 3
    found = False
    for i in range(mcount):
        m = r.off(r.u64(mo + i * 8))
        gptr, gcount = r.u64(m + 0x08), r.u16(m + 0x10)
        mapping = r.off(r.u64(m + 0x20))
        go = r.off(gptr)
        for g in range(gcount):
            if mapping is None or r.u16(mapping + g * 2) != shader_index: continue
            geo = r.off(r.u64(go + g * 8))
            vb = r.off(r.u64(geo + 0x18))
            stride, count = r.u16(vb + 0x08), r.u32(vb + 0x18)
            data = r.off(r.u64(vb + 0x10))
            for v in range(count):
                p = struct.unpack_from('<3f', r.raw, data + v * stride)
                for a in range(3):
                    mn[a] = min(mn[a], p[a]); mx[a] = max(mx[a], p[a])
            found = True
    return (mn, mx) if found else None
