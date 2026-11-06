"""Finner koblingen mellom GTA-verden og shift_kart sine minimap-sider.

Bruk: python registrer.py <print-fliser> <shift_kart/stream/ytd> <ut.json>
Landmasken i Rockstar print z5 sammenlignes med landmasken i minimap-sidene (2×3 sider à 4096²).
Først grovt (1/8 oppløsning, FFT-korrelasjon over et skalaspenn), så fint (1/2 oppløsning).
Resultat: side_px = sx * wx + ox, side_py = sy * wy + oy (helt bilde 8192×12288).
"""
import json
import os
import sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ytd import les_side, dekod_dxt5

T = (0.01423702, 58.85859, -0.01424839, 119.4973)
Z = 5
S = 2 ** Z
# GTA legger minimap-sidene forskjøvet: side-kolonne c, piksel x dekker «utrullet» x = c*4096 + x - RULL
# (venstre 1536 px av første kolonne hører egentlig til helt øst).
RULL = 1536


def side_land(ytd_dir, ned):
    full = np.zeros((12288 // ned, 8192 // ned), np.float32)
    for r in range(3):
        for c in range(2):
            _, _, d = les_side(os.path.join(ytd_dir, f'minimap_{r}_{c}.ytd'))
            img = dekod_dxt5(d, 4096, 4096).astype(np.int16)
            land = ((img[..., 3] > 200) & ((img[..., 2] - img[..., 0]) < 40)).astype(np.float32)
            full[r * 4096 // ned:(r + 1) * 4096 // ned, c * 4096 // ned:(c + 1) * 4096 // ned] = \
                land.reshape(4096 // ned, ned, 4096 // ned, ned).mean((1, 3))
    return np.roll(full, -RULL // ned, axis=1)


def print_land(tiles):
    nx, ny = int(np.ceil(125 * S / 256)), int(np.ceil(194 * S / 256))
    img = np.zeros((ny * 256, nx * 256, 3), np.uint8)
    for x in range(nx):
        for y in range(ny):
            p = f'{tiles}/{Z}/{x}/{y}.jpg'
            if os.path.exists(p):
                img[y * 256:(y + 1) * 256, x * 256:(x + 1) * 256] = np.asarray(Image.open(p).convert('RGB'))
    a = img.astype(np.int16)
    tom = img.max(-1) == 0          # fliser som mangler = hav
    return (((a[..., 2] - a[..., 0]) < 40) & ~tom).astype(np.float32)


def til_verden_px(skala, ned, B):
    """Print-masken samplet i et rutenett med sidens pikselstørrelse (ned side-px per celle)."""
    steg_m = ned / skala
    fx, fy = S * T[0] * steg_m, S * -T[2] * steg_m
    bx = (np.arange(int(B.shape[1] / fx)) * fx).astype(int)
    by = (np.arange(int(B.shape[0] / fy)) * fy).astype(int)
    return B[by][:, bx]


def main():
    tiles, ytd_dir, ut = sys.argv[1:4]
    B = print_land(tiles)
    wx0, wy0 = -T[1] / T[0], -T[3] / T[2]   # verden for print-piksel (0,0)

    # Grovt
    ned = 8
    A = side_land(ytd_dir, ned)
    best = None
    for skala in np.arange(0.890, 0.925, 0.0005):
        Bs = til_verden_px(skala, ned, B)
        Hh, Ww = max(A.shape[0], Bs.shape[0]) * 2, max(A.shape[1], Bs.shape[1]) * 2
        P = np.zeros((Hh, Ww), np.float32); Q = np.zeros_like(P)
        P[:A.shape[0], :A.shape[1]] = A - A.mean()
        Q[:Bs.shape[0], :Bs.shape[1]] = Bs - Bs.mean()
        cc = np.fft.irfft2(np.fft.rfft2(P) * np.conj(np.fft.rfft2(Q)), P.shape)
        dv, du = np.unravel_index(cc.argmax(), cc.shape)
        if dv > Hh // 2: dv -= Hh
        if du > Ww // 2: du -= Ww
        if best is None or cc.max() > best[0]:
            best = (cc.max(), skala, du * ned, dv * ned)
    _, skala, ux, vy = best
    print('grovt: skala', round(skala, 5), 'forskyvning', ux, vy)

    # Fint: 1/2 oppløsning, sum av kvadrert avvik rundt grovløsningen
    ned = 2
    A = side_land(ytd_dir, ned)
    beste = None
    for s2 in np.arange(skala - 0.0006, skala + 0.0006, 0.0001):
        Bs = til_verden_px(s2, ned, B)
        for ddx in range(-6, 7):
            for ddy in range(-6, 7):
                u0, v0 = (ux // ned) + ddx, (vy // ned) + ddy
                # overlapp
                x1, y1 = max(0, u0), max(0, v0)
                x2, y2 = min(A.shape[1], u0 + Bs.shape[1]), min(A.shape[0], v0 + Bs.shape[0])
                if x2 - x1 < 500 or y2 - y1 < 500:
                    continue
                a = A[y1:y2:2, x1:x2:2]
                b = Bs[y1 - v0:y2 - v0:2, x1 - u0:x2 - u0:2]
                e = float(((a - b) ** 2).mean())
                if beste is None or e < beste[0]:
                    beste = (e, s2, u0 * ned, v0 * ned)
    e, skala, ux, vy = beste
    sx, sy = skala, -skala
    res = {'sx': sx, 'ox': ux - sx * wx0, 'sy': sy, 'oy': vy - sy * wy0, 'rull': RULL, 'bredde': 8192, 'hoyde': 12288, 'avvik': e}
    json.dump(res, open(ut, 'w'), indent=2)
    print('fint:', res)


if __name__ == '__main__':
    main()
