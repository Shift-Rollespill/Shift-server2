"""Bygger data/mlo_props.json: alle props i MLO-ene på serveren med navn og
posisjon i verden. /fjernprop bruker den til å finne faste MLO-props som spillet
ikke lar deg sikte på.

Kjør på nytt etter at nye MLO-er er lagt inn:
    python resources/[qbx]/shift_fruitos/tools/build_mlo_index.py

Leser bare åpne (RSC7) .ytyp/.ymap; krypterte (escrow) filer hoppes over.
Navn slås opp fra filnavnene på serveren og tools/ObjectList.ini (GTA-props).
"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import math  # noqa: E402
from meta import Meta, mlo_archetypes, mlo_instances, joaat, quat_rotate  # noqa: E402


def quat_mul(a, b):
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return (aw * bx + ax * bw + ay * bz - az * by,
            aw * by - ax * bz + ay * bw + az * bx,
            aw * bz + ax * by - ay * bx + az * bw,
            aw * bw - ax * bx - ay * by - az * bz)


def heading(q):
    # Rotasjon om Z i grader (GTA-heading). Rotasjonene er lagret invertert.
    x, y, z, w = q
    return math.degrees(math.atan2(2 * (w * z + x * y), 1 - 2 * (y * y + z * z))) % 360

RESOURCES = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
OUT = os.path.join(HERE, '..', 'data', 'mlo_props.json')


def main():
    names = {}
    with open(os.path.join(HERE, 'ObjectList.ini'), encoding='utf-8', errors='ignore') as fh:
        for line in fh:
            n = line.strip()
            if n: names[joaat(n)] = n

    archetypes, instances = {}, []
    skipped = 0
    for dp, _, files in os.walk(RESOURCES):
        for f in files:
            base, ext = os.path.splitext(f)
            ext = ext.lower()
            if ext in ('.ydr', '.yft', '.ydd'):
                names.setdefault(joaat(base), base)
            if ext not in ('.ytyp', '.ymap'):
                continue
            path = os.path.join(dp, f)
            with open(path, 'rb') as fh:
                if fh.read(4) != b'RSC7':
                    skipped += 1
                    continue
            try:
                meta = Meta(path)
                if ext == '.ytyp':
                    archetypes.update(mlo_archetypes(meta))
                else:
                    instances += mlo_instances(meta)
            except Exception as e:  # ødelagte/uvanlige filer
                print('hopper over', path, e)

    used = {}
    rows = []
    for inst in instances:
        items = archetypes.get(inst['arch'])
        if not items: continue
        q = inst['rot']
        qi = (-q[0], -q[1], -q[2], q[3])  # instansrotasjonen er lagret invertert
        for h, pos, rot, _set in items:
            w = quat_rotate(qi, pos)
            name = names.get(h)
            if name is None: name = '0x%08x' % h
            idx = used.setdefault(name, len(used))
            world = quat_mul(qi, (-rot[0], -rot[1], -rot[2], rot[3]))
            rows.append([h, round(inst['pos'][0] + w[0], 3), round(inst['pos'][1] + w[1], 3), round(inst['pos'][2] + w[2], 3), idx, round(heading(world), 1)])

    data = {'names': [n for n, _ in sorted(used.items(), key=lambda kv: kv[1])], 'props': rows}
    with open(OUT, 'w', encoding='utf-8') as fh:
        json.dump(data, fh, separators=(',', ':'))
    print('MLO-arketyper %d, plasseringer %d, props %d, krypterte filer hoppet over %d -> %s (%d kB)'
          % (len(archetypes), len(instances), len(rows), skipped, os.path.normpath(OUT), os.path.getsize(OUT) // 1024))


if __name__ == '__main__':
    main()
