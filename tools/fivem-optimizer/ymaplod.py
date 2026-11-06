"""Senker lodDist på små props (bsRadius < RAD m) som er satt lenger enn arketypen sin egen lodDist.
Bruk: ymaplod.py <ressursmappe> <backupmappe> [--apply]"""
import os, sys, struct, zlib, shutil
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ymap import load, blocks
from archs import ytyp_archs
RAD, MINLOD = 1.0, 100
res, backup, apply = sys.argv[1], sys.argv[2], "--apply" in sys.argv
arch = {}
for dp, dn, fn in os.walk(res):
    for n in fn:
        if n.lower().endswith(".ytyp"): arch.update(ytyp_archs(os.path.join(dp, n)))
total = 0
for dp, dn, fn in os.walk(res):
    for n in fn:
        if not n.lower().endswith(".ymap"): continue
        path = os.path.join(dp, n)
        raw = open(path, "rb").read(); d = bytearray(load(path)); orig = bytes(d)
        changed = []
        for name, ln, p, h in blocks(bytes(d)):
            if name != "CEntityDef" or p is None: continue
            for i in range(ln // 128):
                o = p + 128 * i
                a = struct.unpack_from("<I", d, o + 8)[0]
                parent, lod = struct.unpack_from("<if", d, o + 0x48)
                lvl = struct.unpack_from("<i", d, o + 0x54)[0]
                if lvl in (0, 5) and parent < 0 and lod > MINLOD and a in arch and arch[a][1] < RAD and lod > arch[a][0]:
                    struct.pack_into("<f", d, o + 0x4C, arch[a][0]); changed.append((o + 0x4C, lod, arch[a][0]))
        if not changed: continue
        total += len(changed)
        # Sjekk: bare de patchede 4-byte-feltene er endret.
        diff = [i for i in range(len(d)) if d[i] != orig[i]]
        assert all(any(o <= i < o + 4 for o, _, _ in changed) for i in diff)
        c = zlib.compressobj(9, zlib.DEFLATED, -15); comp = c.compress(bytes(d)) + c.flush()
        new = raw[:16] + comp
        assert zlib.decompress(new[16:], -15) == bytes(d)
        print("%4d entiteter  %s" % (len(changed), os.path.relpath(path, res)))
        if apply:
            dst = os.path.join(backup, os.path.relpath(path, r"C:\Shift"))
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            if not os.path.exists(dst): shutil.copy2(path, dst)
            tmp = path + ".tmp"; open(tmp, "wb").write(new); os.replace(tmp, path)
print("TOTALT", total, "(skrevet)" if apply else "(tørrkjøring)")
