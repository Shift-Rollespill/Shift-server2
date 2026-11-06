import os, sys, struct, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ymap import load, blocks, entities, joaat
def ytyp_archs(path):
    d = load(path); out = {}
    for n, ln, p, h in blocks(d):
        if h == joaat("CBaseArchetypeDef") and p is not None:
            for i in range(ln // 144):
                o = p + 144*i
                lod = struct.unpack_from("<f", d, o+8)[0]; rad = struct.unpack_from("<f", d, o+0x50)[0]
                name = struct.unpack_from("<I", d, o+0x58)[0]
                out[name] = (lod, rad)
    return out
if __name__ == "__main__":
    res = sys.argv[1]; arch = {}
    for dp, dn, fn in os.walk(res):
        for n in fn:
            if n.lower().endswith(".ytyp"):
                try: arch.update(ytyp_archs(os.path.join(dp, n)))
                except Exception as ex: print("ytyp feil", n, ex)
    print("arketyper i ytyp:", len(arch))
    for f in sys.argv[2:]:
        e = entities(*(lambda d:(d, blocks(d)))(load(f)))
        c = collections.Counter((x["arch"], round(x["lod"])) for x in e)
        print("==", os.path.basename(f))
        for (a, l), k in c.most_common(12):
            print("  %4d x arch %08x lod %4d  ytyp:%s" % (k, a, l, arch.get(a)))
