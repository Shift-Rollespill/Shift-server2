"""Apple-atlas v3: fargelegger Rockstar «print»-fliser til lyst eller mørkt tema.

Bruk: python recolor3.py <print-mappe> <game-mappe> <ut-mappe> <light|dark> [z ...]

Endringer fra v2 (etter QA):
- flere ankre (veikanter, ørken, stier, brygger) og flatt vann, se palette.json
- løse «vegetasjonstreff» som ikke henger sammen med et vegetasjonsområde slås opp
  i en tabell uten vegetasjonsankre (grønne striper langs veikanter, spor, kyst)
- T-bane: bredere maske, glorie, stasjonsskiver, medianfylt
- bekker (blåstikk i print + lyst i game) blir vann, ikke jernbane
- kystovergang blandes med alfa mellom nærmeste rene land og vann
- sand nær vann blir strand (taupe i mørkt), ellers ørken
- jernbane tegnes bare der print har lilla/brun bane OG game har et lyst spor
- fliser behandles i blokker med én flis kant, så hele z7 får plass i minnet
- havet blir gjennomsiktig langt fra land (som shift_kart); helt gjennomsiktige fliser skrives ikke
- --png <mappe> skriver tapsfrie PNG-er (brukes av eksporten til shift_kart-sider)
"""
import os
import sys
import glob
import json
import time
import shutil
import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
H = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32)
BLOKK = 6
SNAP = 14.0


def build_lut(anchors, theme, n=64, power=4.0):
    src = np.stack([H(a['src']) for a in anchors])
    dst = np.stack([H(a[theme]) for a in anchors])
    g = (np.arange(n, dtype=np.float32) + 0.5) * (256 / n)
    grid = np.stack(np.meshgrid(g, g, g, indexing='ij'), -1).reshape(-1, 3)
    d = np.sqrt(((grid[:, None, :] - src[None]) ** 2).sum(-1)) + 1e-3
    w = d ** -power
    out = (w[..., None] * dst[None]).sum(1) / w.sum(1, keepdims=True)
    return out.reshape(n, n, n, 3).astype(np.float32), w.argmax(1).reshape(n, n, n).astype(np.int16)


def disk(r):
    y, x = np.ogrid[-r:r + 1, -r:r + 1]
    return x * x + y * y <= r * r


class Fargelegger:
    def __init__(self, theme):
        pal = json.load(open(os.path.join(HERE, 'palette.json'), encoding='utf-8'))
        self.theme = theme
        A = pal['anchors']
        self.lut, self.cls = build_lut(A, theme)
        ikke_veg = [a for a in A if not a.get('veg')]
        self.lut_uten_veg, _ = build_lut(ikke_veg, theme)
        self.veg_idx = np.array([i for i, a in enumerate(A) if a.get('veg')])
        self.mal = np.stack([H(a[theme]) for a in A])
        self.innsjo = H(next(a[theme] for a in A if a['name'] == 'Innsjø / strandsone'))
        self.hav = H(next(a[theme] for a in A if a['name'] == 'Hav – dypt'))
        # «Nær et anker» per LUT-celle (avstand i RGB fra cellesenteret)
        src = np.stack([H(a['src']) for a in A])
        n = self.lut.shape[0]
        g = (np.arange(n, dtype=np.float32) + 0.5) * (256 / n)
        grid = np.stack(np.meshgrid(g, g, g, indexing='ij'), -1).reshape(-1, 3)
        d = np.sqrt(((grid[:, None, :] - src[None]) ** 2).sum(-1)).min(1)
        self.naer = (d < SNAP).reshape(n, n, n)

    def oppslag(self, p, lut):
        n = lut.shape[0]
        idx = (p.astype(np.int32) * n) // 256
        return lut[idx[..., 0], idx[..., 1], idx[..., 2]], idx

    def __call__(self, P, G, haveG, z):
        a = P.astype(np.int16)
        r, g, b = a[..., 0], a[..., 1], a[..., 2]
        gg = G.astype(np.int16).mean(-1)

        out, idx = self.oppslag(P, self.lut)
        cls = self.cls[idx[..., 0], idx[..., 1], idx[..., 2]]
        # Faste farger: piksler som ligger nær et anker får akkurat ankerfargen,
        # så veier, bygg og spor får én jevn farge i stedet for å flyte mellom ankrene.
        # Kantpikslene (der klassen skifter) beholder den myke overgangen, ellers blir kantene tagget.
        naer = self.naer[idx[..., 0], idx[..., 1], idx[..., 2]]
        kant = ndimage.maximum_filter(cls, 3) != ndimage.minimum_filter(cls, 3)
        fast = naer & ~kant
        out[fast] = self.mal[cls[fast]]

        blue = b - r
        vann = blue > 40
        bekk = (blue >= 15) & haveG & (gg > 195) & ~vann & ~self.spor(r, g, b)
        vann_alt = vann | bekk

        # --- løse vegetasjonstreff (grønne striper langs veikanter og kyst) ---
        if z >= 4:
            veg = np.isin(cls, self.veg_idx) & ~vann_alt
            k = 5 if z >= 6 else 3
            kjerne = ndimage.binary_opening(veg, np.ones((k, k), bool))
            omr = ndimage.binary_dilation(kjerne, disk(2))
            los = veg & ~omr
            if los.any():
                alt, _ = self.oppslag(P, self.lut_uten_veg)
                out[los] = alt[los]

        # --- bekker og kyst ---
        out[bekk] = self.innsjo
        if vann_alt.any():
            kant = ndimage.binary_dilation(vann_alt, iterations=2) & ~vann_alt
            if kant.any():
                land = ~(kant | vann_alt)
                _, (ly, lx) = ndimage.distance_transform_edt(~land, return_indices=True)
                _, (wy, wx) = ndimage.distance_transform_edt(~vann_alt, return_indices=True)
                al = np.clip((blue[kant] + 10) / 50.0, 0, 1)[:, None]
                out[kant] = out[ly[kant], lx[kant]] * (1 - al) + out[wy[kant], wx[kant]] * al
        return np.clip(out, 0, 255).astype(np.uint8)

    @staticmethod
    def spor(r, g, b):
        return (g < 125) & (r - g > 45)


def last(root, z, x, y, fill):
    p = f'{root}/{z}/{x}/{y}.jpg'
    if os.path.exists(p):
        return np.asarray(Image.open(p).convert('RGB')), True
    return np.full((256, 256, 3), fill, np.uint8), False


# Havet blir gjennomsiktig et stykke ut fra land, slik som i shift_kart.
# Avstanden måles på et globalt z4-kart (så den virker på tvers av blokkene), i z6-piksler.
HAV_FRA, HAV_TIL = 280.0, 420.0


def avstandskart(src):
    z = 4
    nx, ny = int(np.ceil(125 * 2 ** z / 256)), int(np.ceil(194 * 2 ** z / 256))
    vann = np.ones((ny * 256, nx * 256), bool)
    for x in range(nx):
        for y in range(ny):
            p = f'{src}/{z}/{x}/{y}.jpg'
            if os.path.exists(p):
                a = np.asarray(Image.open(p).convert('RGB')).astype(np.int16)
                vann[y * 256:(y + 1) * 256, x * 256:(x + 1) * 256] = (a[..., 2] - a[..., 0]) > 40
    return ndimage.distance_transform_edt(vann).astype(np.float32)


def alfa(avst4, z, x0, y0, h, w):
    f = 2.0 ** (4 - z)
    ys = (np.arange(h, dtype=np.float32) + y0 + 0.5) * f - 0.5
    xs = (np.arange(w, dtype=np.float32) + x0 + 0.5) * f - 0.5
    yy, xx = np.meshgrid(ys, xs, indexing='ij')
    d6 = ndimage.map_coordinates(avst4, [yy, xx], order=1, mode='nearest') * 4.0
    t = np.clip((d6 - HAV_FRA) / (HAV_TIL - HAV_FRA), 0, 1)
    return (255 * (1 - t * t * (3 - 2 * t))).astype(np.uint8)


def main():
    args = sys.argv[1:]
    png = None
    if '--png' in args:
        i = args.index('--png')
        png = args[i + 1]
        del args[i:i + 2]
    src, game, dst, theme = args[:4]
    f = Fargelegger(theme)
    avst4 = avstandskart(src)
    zooms = [int(z) for z in args[4:]] or sorted(int(os.path.basename(p)) for p in glob.glob(glob.escape(src) + '/*'))
    hav_src = H('#4EB1D0')
    kant = {}
    for z in zooms:
        keys = set()
        for p in glob.glob(f'{glob.escape(src)}/{z}/*/*.jpg'):
            keys.add((int(os.path.basename(os.path.dirname(p))), int(os.path.splitext(os.path.basename(p))[0])))
        if not keys:
            continue
        xs, ys = [k[0] for k in keys], [k[1] for k in keys]
        skrevet = hoppet = 0
        for bx in range(min(xs), max(xs) + 1, BLOKK):
            for by in range(min(ys), max(ys) + 1, BLOKK):
                inne = [(x, y) for x in range(bx, bx + BLOKK) for y in range(by, by + BLOKK) if (x, y) in keys]
                if not inne:
                    continue
                n = BLOKK + 2
                P = np.zeros((n * 256, n * 256, 3), np.uint8)
                G = np.zeros_like(P)
                hg = np.zeros((n * 256, n * 256), bool)
                for i in range(n):
                    for j in range(n):
                        x, y = bx - 1 + i, by - 1 + j
                        sl = (slice(j * 256, (j + 1) * 256), slice(i * 256, (i + 1) * 256))
                        P[sl], _ = last(src, z, x, y, hav_src)
                        G[sl], ok = last(game, z, x, y, 30)
                        hg[sl] = ok
                rgb = f(P, G, hg, z)
                a = alfa(avst4, z, (bx - 1) * 256, (by - 1) * 256, n * 256, n * 256)
                out = np.dstack([rgb, a])
                for (x, y) in inne:
                    i, j = x - bx + 1, y - by + 1
                    t = out[j * 256:(j + 1) * 256, i * 256:(i + 1) * 256]
                    if t[..., 3].max() == 0:
                        hoppet += 1
                        continue
                    if png:
                        d = f'{png}/{z}/{x}'
                        os.makedirs(d, exist_ok=True)
                        Image.fromarray(t).save(f'{d}/{y}.png', compress_level=1)
                    else:
                        d = f'{dst}/{theme}/{z}/{x}'
                        os.makedirs(d, exist_ok=True)
                        for gml in (f'{d}/{y}.jpg', f'{d}/{y}.webp'):
                            if os.path.exists(gml):
                                os.remove(gml)
                        if t[..., 3].min() == 255:
                            # Helt dekkende: JPEG uten fargeunderprøving (skarpe kanter på veiene).
                            Image.fromarray(t[..., :3]).save(f'{d}/{y}.jpg', quality=92, subsampling=0)
                        else:
                            Image.fromarray(t).save(f'{d}/{y}.webp', quality=92, method=6)
                            kant.setdefault(str(z), []).append(f'{x}/{y}')
                    skrevet += 1
        print(f'{theme} z{z}: {skrevet} fliser, {hoppet} helt gjennomsiktige hoppet over', flush=True)
    if not png:
        # Fliser med gjennomsiktighet (kysten) er .webp, resten .jpg – NUI leser denne lista.
        sti = f'{dst}/{theme}/kant.json'
        gml = json.load(open(sti)) if os.path.exists(sti) else {}
        gml.update(kant)
        gml['versjon'] = str(int(time.time()))
        json.dump(gml, open(sti, 'w'), separators=(',', ':'))


if __name__ == '__main__':
    main()
