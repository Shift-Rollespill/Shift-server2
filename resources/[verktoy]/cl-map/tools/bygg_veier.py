"""Bygger gatelinjer for kartskaperen fra DurtyFree sin nodes.json (GTA V path nodes).

Bruk: python bygg_veier.py <nodes.json> <ut/veier.json>
Ut: {"gater": [{"navn": str, "m": 0/1 motorvei, "g": 0/1 grus, "l": [[x,y,x,y,...], ...]}]}
Ubenevnte veier får navn "" og grupperes i sammenhengende nett, så de også kan velges og døpes.
"""
import json
import math
import sys
from collections import defaultdict


def key(p):
    return (round(p['X'] * 2), round(p['Y'] * 2))


def dp(pts, eps):
    if len(pts) < 3:
        return pts
    (x1, y1), (x2, y2) = pts[0], pts[-1]
    dx, dy = x2 - x1, y2 - y1
    L = math.hypot(dx, dy) or 1e-9
    best, idx = 0.0, 0
    for i in range(1, len(pts) - 1):
        x, y = pts[i]
        d = abs(dy * x - dx * y + x2 * y1 - y2 * x1) / L
        if d > best:
            best, idx = d, i
    if best <= eps:
        return [pts[0], pts[-1]]
    return dp(pts[:idx + 1], eps)[:-1] + dp(pts[idx:], eps)


def main():
    cells = json.load(open(sys.argv[1], encoding='utf-8'))
    pos, navn, fw, gr = {}, {}, {}, {}
    nab = defaultdict(set)
    for c in cells:
        for n in c['Nodes']:
            if n.get('IsOnWater') or not (-4000 < n['Position']['X'] < 4500 and -4100 < n['Position']['Y'] < 8400):
                continue  # utenfor selve kartet (hangarskipet, Cayo Perico, North Yankton)
            k = key(n['Position'])
            pos[k] = (n['Position']['X'], n['Position']['Y'])
            s = n.get('StreetName') or '0'
            navn[k] = '' if s == '0' else s
            fw[k] = fw.get(k, False) or n.get('IsFreeway', False)
            gr[k] = gr.get(k, False) or n.get('IsGravelRoad', False)
    for c in cells:
        for n in c['Nodes']:
            if n.get('IsOnWater'):
                continue
            a = key(n['Position'])
            for cn in n.get('ConnectedNodes') or []:
                b = key(cn['Node']['Position'])
                if b in pos and b != a:
                    nab[a].add(b)
                    nab[b].add(a)

    # Datasettet mangler navn på mange noder (særlig i kryss). En navnløs node
    # der alle navngitte naboer har samme navn, får det navnet. Gjentas så
    # navnet sprer seg gjennom korte hull.
    for _ in range(6):
        nye = {}
        for k in pos:
            if navn[k]:
                continue
            # Bare hull midt i en gate: minst to naboer med samme navn og ingen andre navn.
            # (Én nabo var nok før, og da krøp navnet inn i sideveier og kryss.)
            nv = [navn[b] for b in nab[k] if navn[b]]
            if len(nv) >= 2 and len(set(nv)) == 1:
                nye[k] = nv[0]
        if not nye:
            break
        navn.update(nye)

    # Bare kanter innen samme gate
    kant = defaultdict(set)
    for a, ns in nab.items():
        for b in ns:
            if navn[a] == navn[b]:
                kant[a].add(b)

    # Lapp hull: endepunkt -> nærmeste node med samme navn innen 40 m
    grid = defaultdict(list)
    for k, (x, y) in pos.items():
        grid[(int(x // 40), int(y // 40))].append(k)
    for k in list(pos):
        if len(kant[k]) != 1:
            continue
        x, y = pos[k]
        best, bk = 40.0, None
        gx, gy = int(x // 40), int(y // 40)
        for i in (-1, 0, 1):
            for j in (-1, 0, 1):
                for o in grid[(gx + i, gy + j)]:
                    if o == k or o in kant[k] or navn[o] != navn[k]:
                        continue
                    d = math.hypot(pos[o][0] - x, pos[o][1] - y)
                    if d < best:
                        best, bk = d, o
        if bk:
            kant[k].add(bk)
            kant[bk].add(k)

    # Kjeder mellom noder med grad != 2, deretter rester (sykluser)
    brukt = set()
    seg = defaultdict(list)

    def gå(start, nxt):
        linje = [start, nxt]
        brukt.add(frozenset((start, nxt)))
        prev, cur = start, nxt
        while len(kant[cur]) == 2:
            a, b = tuple(kant[cur])
            n2 = b if a == prev else a
            e = frozenset((cur, n2))
            if e in brukt:
                break
            brukt.add(e)
            linje.append(n2)
            prev, cur = cur, n2
        return linje

    for k in pos:
        if len(kant[k]) != 2:
            for n2 in kant[k]:
                if frozenset((k, n2)) not in brukt:
                    seg[navn[k]].append(gå(k, n2))
    for k in pos:
        for n2 in kant[k]:
            if frozenset((k, n2)) not in brukt:
                seg[navn[k]].append(gå(k, n2))

    ut = []
    totalt = 0
    for nv, linjer in seg.items():
        flat = []
        m = g = 0
        for l in linjer:
            p = dp([pos[k] for k in l], 4.0)
            lengde = sum(math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]) for i in range(1, len(p)))
            if len(p) < 2 or (nv and lengde < 25):
                continue
            m = m or int(any(fw[k] for k in l))
            g = g or int(any(gr[k] for k in l))
            flat.append([round(v * 2) / 2 for xy in p for v in xy])
            totalt += len(p)
        if flat:
            ut.append({'navn': nv, 'm': m, 'g': g, 'l': flat})
    ut.sort(key=lambda s: s['navn'])
    json.dump({'gater': ut}, open(sys.argv[2], 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    print(f'{len(ut)} gater, {sum(len(s["l"]) for s in ut)} segmenter, {totalt} punkter')


if __name__ == '__main__':
    main()
