"""Bygger GTA-soner for kartskaperen fra DurtyFree sin zones.json (popzone).

Bruk: python bygg_soner.py <zones.json> <ut/gtasoner.json>
Ut: {"KODE": {"navn": DisplayName, "cx": x, "cy": y, "b": [[x1,y1,x2,y2], ...]}}
Senteret er arealvektet over boksene, flyttet inn i største boks hvis det havner utenfor.
"""
import json
import sys


def main():
    soner = json.load(open(sys.argv[1], encoding='utf-8'))
    ut = {}
    for z in soner:
        kode = z['Name'].upper()
        e = ut.setdefault(kode, {'navn': z['DisplayName'], 'b': []})
        for b in z['Bounds']:
            x1, y1 = b['Minimum']['X'], b['Minimum']['Y']
            x2, y2 = b['Maximum']['X'], b['Maximum']['Y']
            if (x2 - x1) * (y2 - y1) < 1:
                continue
            e['b'].append([round(x1, 1), round(y1, 1), round(x2, 1), round(y2, 1)])
    for kode, e in ut.items():
        A = sum((b[2] - b[0]) * (b[3] - b[1]) for b in e['b']) or 1
        cx = sum((b[0] + b[2]) / 2 * (b[2] - b[0]) * (b[3] - b[1]) for b in e['b']) / A
        cy = sum((b[1] + b[3]) / 2 * (b[2] - b[0]) * (b[3] - b[1]) for b in e['b']) / A
        if e['b'] and not any(b[0] <= cx <= b[2] and b[1] <= cy <= b[3] for b in e['b']):
            st = max(e['b'], key=lambda b: (b[2] - b[0]) * (b[3] - b[1]))
            cx, cy = (st[0] + st[2]) / 2, (st[1] + st[3]) / 2
        e['cx'], e['cy'] = round(cx, 1), round(cy, 1)
    json.dump(ut, open(sys.argv[2], 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    print(f'{len(ut)} soner, {sum(len(e["b"]) for e in ut.values())} bokser')


if __name__ == '__main__':
    main()
