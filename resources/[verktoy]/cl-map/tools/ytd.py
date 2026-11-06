"""Les og skriv minimap-sidene i shift_kart (RSC7 .ytd med én 4096×4096 DXT5-tekstur).

Sidene har 2048 byte systemdel og DXT5-dataene rett etter (1 mip-nivå). Vi beholder
originalens header og systemdel og bytter bare pikseldataene, så flagg og navn er uendret.
"""
import struct
import zlib
import numpy as np

SYS = 2048


def les_side(sti):
    raw = open(sti, 'rb').read()
    magic = struct.unpack_from('<I', raw, 0)[0]
    assert magic == 0x37435352, 'ikke RSC7'
    data = zlib.decompress(raw[16:], -15)
    return raw[:16], data[:SYS], data[SYS:]


def skriv_side(sti, header, sysdel, dxt):
    k = zlib.compressobj(9, zlib.DEFLATED, -15)
    with open(sti, 'wb') as f:
        f.write(header)
        f.write(k.compress(sysdel + dxt) + k.flush())


def _565(c):
    r = ((c >> 11) & 31) * 255 // 31
    g = ((c >> 5) & 63) * 255 // 63
    b = (c & 31) * 255 // 31
    return np.stack([r, g, b], -1).astype(np.float32)


def dekod_dxt5(dxt, w, h):
    b = np.frombuffer(dxt[:w * h], np.uint8).reshape(h // 4, w // 4, 16)
    a0 = b[..., 0].astype(np.int32)
    a1 = b[..., 1].astype(np.int32)
    abits = np.zeros(b.shape[:2], np.uint64)
    for i in range(6):
        abits |= b[..., 2 + i].astype(np.uint64) << np.uint64(8 * i)
    c0 = b[..., 8].astype(np.int32) | (b[..., 9].astype(np.int32) << 8)
    c1 = b[..., 10].astype(np.int32) | (b[..., 11].astype(np.int32) << 8)
    cbits = (b[..., 12].astype(np.uint32) | (b[..., 13].astype(np.uint32) << 8)
             | (b[..., 14].astype(np.uint32) << 16) | (b[..., 15].astype(np.uint32) << 24))
    p0, p1 = _565(c0), _565(c1)
    pal = np.stack([p0, p1, (2 * p0 + p1) / 3, (p0 + 2 * p1) / 3], 2)
    ap = np.zeros(b.shape[:2] + (8,), np.float32)
    ap[..., 0], ap[..., 1] = a0, a1
    mer = a0 > a1
    for i in range(1, 7):
        ap[..., 1 + i] = np.where(mer, ((7 - i) * a0 + i * a1) / 7.0, 0)
    for i in range(1, 5):
        ap[..., 1 + i] = np.where(mer, ap[..., 1 + i], ((5 - i) * a0 + i * a1) / 5.0)
    ap[..., 6] = np.where(mer, ap[..., 6], 0)
    ap[..., 7] = np.where(mer, ap[..., 7], 255)
    ut = np.zeros((h // 4, w // 4, 4, 4, 4), np.float32)
    for p in range(16):
        ci = ((cbits >> np.uint32(2 * p)) & 3).astype(np.int64)
        ai = ((abits >> np.uint64(3 * p)) & np.uint64(7)).astype(np.int64)
        y, x = divmod(p, 4)
        ut[:, :, y, x, :3] = np.take_along_axis(pal, ci[..., None, None].repeat(3, -1), 2)[:, :, 0]
        ut[:, :, y, x, 3] = np.take_along_axis(ap, ai[..., None], 2)[..., 0]
    return ut.transpose(0, 2, 1, 3, 4).reshape(h, w, 4).clip(0, 255).astype(np.uint8)


def koder_dxt5(rgba):
    """Enkel, vektorisert DXT5-koder: endepunkter langs hovedaksen per blokk."""
    h, w = rgba.shape[:2]
    blk = rgba.reshape(h // 4, 4, w // 4, 4, 4).transpose(0, 2, 1, 3, 4).reshape(h // 4, w // 4, 16, 4).astype(np.float32)
    rgb, a = blk[..., :3], blk[..., 3]

    # Farge: projiser på aksen mellom de to fjerneste kanthjørnene (rask PCA-erstatning)
    snitt = rgb.mean(2, keepdims=True)
    d = rgb - snitt
    cov = np.einsum('...ki,...kj->...ij', d, d)
    akse = np.ones(rgb.shape[:2] + (3,), np.float32)
    for _ in range(4):
        akse = np.einsum('...ij,...j->...i', cov, akse)
        akse /= np.linalg.norm(akse, axis=-1, keepdims=True) + 1e-6
    proj = np.einsum('...ki,...i->...k', d, akse)
    lo = snitt[..., 0, :] + akse * proj.min(-1, keepdims=True)
    hi = snitt[..., 0, :] + akse * proj.max(-1, keepdims=True)

    def til565(c):
        c = c.clip(0, 255)
        return ((np.round(c[..., 0] * 31 / 255).astype(np.int32) << 11)
                | (np.round(c[..., 1] * 63 / 255).astype(np.int32) << 5)
                | np.round(c[..., 2] * 31 / 255).astype(np.int32))
    c0, c1 = til565(hi), til565(lo)
    bytt = c0 < c1
    c0, c1 = np.where(bytt, c1, c0), np.where(bytt, c0, c1)
    p0, p1 = _565(c0), _565(c1)
    pal = np.stack([p0, p1, (2 * p0 + p1) / 3, (p0 + 2 * p1) / 3], 2)
    dist = ((rgb[:, :, :, None, :] - pal[:, :, None, :, :]) ** 2).sum(-1)
    ci = dist.argmin(-1).astype(np.uint32)
    ci = np.where((c0 == c1)[..., None], 0, ci)
    cbits = np.zeros(ci.shape[:2], np.uint32)
    for p in range(16):
        cbits |= ci[..., p] << np.uint32(2 * p)

    # Alfa: 8-verdi-modus mellom maks og min
    a0 = a.max(-1).round().astype(np.int32)
    a1 = a.min(-1).round().astype(np.int32)
    lik = a0 == a1
    a0 = np.where(lik & (a0 < 255), a0 + 1, a0)
    a1 = np.where(lik & (a0 >= 255) & (a1 == a0), a1 - 1, a1)
    ap = np.stack([a0, a1] + [((7 - i) * a0 + i * a1) / 7.0 for i in range(1, 7)], -1).astype(np.float32)
    ai = np.abs(a[..., :, None] - ap[:, :, None, :]).argmin(-1).astype(np.uint64)
    abits = np.zeros(ai.shape[:2], np.uint64)
    for p in range(16):
        abits |= ai[..., p] << np.uint64(3 * p)

    ut = np.zeros(ci.shape[:2] + (16,), np.uint8)
    ut[..., 0], ut[..., 1] = a0.clip(0, 255), a1.clip(0, 255)
    for i in range(6):
        ut[..., 2 + i] = ((abits >> np.uint64(8 * i)) & np.uint64(255)).astype(np.uint8)
    ut[..., 8], ut[..., 9] = c0 & 255, c0 >> 8
    ut[..., 10], ut[..., 11] = c1 & 255, c1 >> 8
    for i in range(4):
        ut[..., 12 + i] = (cbits >> np.uint32(8 * i)) & 255
    return ut.tobytes()


def joaat(s):
    h = 0
    for ch in s.lower().encode():
        h = (h + ch) & 0xFFFFFFFF
        h = (h + (h << 10)) & 0xFFFFFFFF
        h ^= h >> 6
    h = (h + (h << 3)) & 0xFFFFFFFF
    h ^= h >> 11
    h = (h + (h << 15)) & 0xFFFFFFFF
    return h


def gi_tekstur_nytt_navn(sysdel, nytt):
    """Bytter navnet på den ene teksturen i systemdelen (samme lengde) og hashen i ordboken."""
    sysd = bytearray(sysdel)
    p = lambda off: struct.unpack_from('<Q', sysd, off)[0] & 0x0FFFFFFF
    hash_arr, antall = p(0x20), struct.unpack_from('<H', sysd, 0x28)[0]
    tex_arr = p(0x30)
    assert antall == 1, 'forventet én tekstur'
    t = p(tex_arr)
    navn_off = p(t + 0x28)
    gammelt = bytes(sysd[navn_off:]).split(b'\0')[0].decode()
    assert len(nytt) == len(gammelt), f'nytt navn må ha samme lengde som {gammelt}'
    sysd[navn_off:navn_off + len(nytt)] = nytt.encode()
    struct.pack_into('<I', sysd, hash_arr, joaat(nytt))
    return bytes(sysd), gammelt
