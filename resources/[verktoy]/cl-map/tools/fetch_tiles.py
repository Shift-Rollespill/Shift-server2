"""Laster ned Rockstar "game"-fliser for et område rundt et GTA-koordinat.

Bruk: python fetch_tiles.py <utmappe> <z> <gta_x> <gta_y> <radius_fliser>
"""
import os
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor

URL = 'https://s.rsg.sc/sc/images/games/GTAV/map/' + __import__('os').environ.get('STYLE', 'game') + '/{z}/{x}/{y}.jpg'
T = (0.01423702, 58.85859, -0.01424839, 119.4973)


def tile_of(z, gx, gy):
    s = 2 ** z
    px = s * (T[0] * gx + T[1])
    py = s * (T[2] * gy + T[3])
    return int(px // 256), int(py // 256)


def fetch(out, z, x, y):
    path = os.path.join(out, str(z), str(x), f'{y}.jpg')
    if os.path.exists(path):
        return 'cached'
    os.makedirs(os.path.dirname(path), exist_ok=True)
    try:
        req = urllib.request.Request(URL.format(z=z, x=x, y=y), headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=20) as r:
            data = r.read()
    except Exception as e:
        return f'fail {e}'
    with open(path, 'wb') as f:
        f.write(data)
    return 'ok'


def main():
    out, z, gx, gy, rad = sys.argv[1], int(sys.argv[2]), float(sys.argv[3]), float(sys.argv[4]), int(sys.argv[5])
    cx, cy = tile_of(z, gx, gy)
    jobs = [(x, y) for x in range(cx - rad, cx + rad + 1) for y in range(cy - rad, cy + rad + 1)]
    with ThreadPoolExecutor(8) as ex:
        res = list(ex.map(lambda j: fetch(out, z, *j), jobs))
    print(f'z{z} senter {cx},{cy}:', {k: res.count(k) for k in set(res)})


if __name__ == '__main__':
    main()
