"""Laster ned alle game-fliser for zoom 0..maks innenfor kartets grenser."""
import sys, math
sys.path.insert(0, __import__('os').path.dirname(__file__))
from fetch_tiles import fetch
from concurrent.futures import ThreadPoolExecutor
out, zmax = sys.argv[1], int(sys.argv[2])
for z in range(0, zmax + 1):
    nx, ny = math.ceil(125 * 2**z / 256), math.ceil(194 * 2**z / 256)
    jobs = [(x, y) for x in range(nx) for y in range(ny)]
    with ThreadPoolExecutor(12) as ex:
        res = list(ex.map(lambda j: fetch(out, z, *j), jobs))
    print(f'z{z}: {nx}x{ny}', {k: res.count(k) for k in set(r[:4] for r in res)})
