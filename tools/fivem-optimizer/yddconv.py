"""yddconv – komprimer/nedskaler de innebygde teksturene i GTA V .ydd (RSC7 drawable dictionary).

  py yddconv.py --texconv C:/Shift/verktoy/texconv-may2026/texconv.exe --out UTMAPPE fil1.ydd ...
  py yddconv.py ... --check fil.ydd          (bare valider: struktur, pekere, sider, overlapp)
  py yddconv.py ... --preview MAPPE fil.ydd  (PNG av mip 0 for hver innebygd tekstur)

Søsken av ytdconv.py og bruker samme regler for teksturene (BC7 for ukomprimerte, maks 2048 px,
full mip-kjede, se docstringen der). Originalen overskrives aldri: resultatet skrives til --out.

Formatkunnskap (sjekket mot de 52 ydd-ene FXServer advarte om, 2026-10-21):
  DrawableDictionary: hasher @0x20/0x28, drawable-pekere @0x30, antall u16 @0x38.
  Drawable: ShaderGroup @0x10, modell-lister (ResourcePointerList64 {peker, antall u16})
    @0x50/0x58/0x60/0x68 (high..vlow) og alle modeller @0xA0, navn @0xA8.
  ShaderGroup: TextureDictionary @0x08 (samme layout som roten i en ytd, 0 = ingen).
  DrawableModel: geometri-pekere @0x08, antall u16 @0x10.
  DrawableGeometry: VertexBuffer @0x18, IndexBuffer @0x38, VertexData @0x78.
  VertexBuffer: stride u16 @0x08, data @0x10 og @0x20, antall u32 @0x18.
  IndexBuffer: antall u32 @0x08, data (u16) @0x10.
  PagesInfo (rot+0x08): byte 8 = antall systemsider, byte 9 = grafikksider, deretter en
    sidetabell motoren fyller ved lasting – derfor får utfila aldri flere grafikksider enn originalen.
I disse filene (CodeWalker-eksport) ligger vertex-/indeksdata i systemsegmentet (0x5-pekere), så
grafikksegmentet har bare teksturer. Ligger de i grafikksegmentet (0x6), flyttes de urørt.
Hele systemsegmentet skannes for 0x6-pekere: en peker vi ikke har tolket og som treffer data,
stopper filen. Ikke-refererte bytes i grafikksidene (rester etter tidligere verktøy, fyller opp
overdimensjonerte sider) forkastes og rapporteres. Systemsegmentet endres bare i teksturfeltene,
grafikkpekerne og PagesInfo-byte 9 – det sjekkes byte for byte etter skriving.
"""
import argparse
import json
import os
import struct
import sys
import tempfile
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ytdconv import (CODE, GFX, flags_from_pages, lower_priority, mip_size, pack,  # noqa: E402
                     pages_from_flags, read_rsc7, recompress, stride, texconv, textures_in, write_dds)

MASK = 0x0FFFFFFF


def u64(b, o):
    return struct.unpack_from("<Q", b, o)[0]


class Ydd:
    def __init__(self, path):
        self.path = path
        self.ver, self.sflags, self.gflags, self.sys, self.gfx = read_rsc7(path)
        self.gsize = len(self.gfx)
        self.orig_sys = bytes(self.sys)
        s = self.sys

        def sptr(o):
            v = u64(s, o)
            if v == 0:
                return None
            if v >> 28 != 5 or (v & MASK) >= len(s):
                raise ValueError("forventet systempeker @%x, fant %x" % (o, v))
            return v & MASK

        self.tex = []      # fra textures_in, + "ref" = systemoffset til datapekeren
        self.other = {}    # gfx-offset -> dict(size, kind, refs=[systemoffsets])
        self.notes = []
        seen_tex, seen_geo = set(), set()
        drawables = sptr(0x30)
        for i in range(struct.unpack_from("<H", s, 0x38)[0]):
            dp = sptr(drawables + 8 * i)
            sg = sptr(dp + 0x10)
            td = sptr(sg + 0x08) if sg is not None else None
            if td is not None:
                for t in textures_in(s, self.gfx, td):
                    if t["at"] in seen_tex:
                        continue
                    seen_tex.add(t["at"])
                    t["ref"] = t["at"] + 0x70
                    self.tex.append(t)
            models = set()
            for lo in (0x50, 0x58, 0x60, 0x68, 0xA0):
                lst = sptr(dp + lo)
                if lst is None:
                    continue
                arr, cnt = sptr(lst), struct.unpack_from("<H", s, lst + 8)[0]
                for m in range(cnt if arr is not None else 0):
                    models.add(sptr(arr + 8 * m))
            for mp in models:
                garr, gc = sptr(mp + 0x08), struct.unpack_from("<H", s, mp + 0x10)[0]
                for g in range(gc if garr is not None else 0):
                    gm = sptr(garr + 8 * g)
                    if gm in seen_geo:
                        continue
                    seen_geo.add(gm)
                    vb, ib = sptr(gm + 0x18), sptr(gm + 0x38)
                    vsize = 0
                    if vb is not None:
                        vsize = struct.unpack_from("<H", s, vb + 0x08)[0] * struct.unpack_from("<I", s, vb + 0x18)[0]
                        self._gfx_ref(vb + 0x10, vsize, "vertexdata")
                        self._gfx_ref(vb + 0x20, vsize, "vertexdata")
                        self._gfx_ref(gm + 0x78, vsize, "vertexdata")
                    if ib is not None:
                        self._gfx_ref(ib + 0x10, 2 * struct.unpack_from("<I", s, ib + 0x08)[0], "indeksdata")
        offs = {}
        for t in self.tex:
            if t["off"] in offs:
                raise ValueError("teksturdata delt mellom %s og %s" % (offs[t["off"]], t["name"]))
            offs[t["off"]] = t["name"]
            if t["off"] in self.other:
                raise ValueError("tekstur %s deler data med geometri" % t["name"])
        self._scan()

    def _gfx_ref(self, loc, size, kind):
        v = u64(self.sys, loc)
        if v >> 28 != 6:
            return
        off = v & MASK
        b = self.other.setdefault(off, dict(size=size, kind=kind, refs=[]))
        if b["size"] != size:
            raise ValueError("%s @%x har to ulike størrelser" % (kind, off))
        b["refs"].append(loc)

    def spans(self):
        """[(start, slutt, navn)] for alle refererte grafikkblokker."""
        out = [(t["off"], t["off"] + len(t["pixels"]), t["name"]) for t in self.tex]
        out += [(o, o + b["size"], b["kind"]) for o, b in self.other.items()]
        return sorted(out)

    def _scan(self):
        """Alle 0x6-pekere i systemsegmentet må være en som er tolket, ellers stopp."""
        known = {t["ref"] for t in self.tex} | {r for b in self.other.values() for r in b["refs"]}
        spans = self.spans()
        for a, b in zip(spans, spans[1:]):
            if b[0] < a[1]:
                raise ValueError("overlapp %s/%s" % (a[2], b[2]))
        for a, b, n in spans:
            if b > self.gsize:
                raise ValueError("%s går utenfor grafikksegmentet" % n)
        vals = struct.unpack("<%dQ" % (len(self.sys) // 8), self.sys)
        for i, v in enumerate(vals):
            if not GFX <= v < GFX + self.gsize or 8 * i in known:
                continue
            loc, off = 8 * i, v & MASK
            if off & 0xF:  # grafikkblokker er minst 16-justert: dette er flyttall/annet, ikke en peker
                continue
            if any(a <= off < b for a, b, _ in spans):
                raise ValueError("ukjent grafikkpeker @%x -> %x inne i en kjent blokk" % (loc, off))
            if any(self.gfx[off:off + 256]):
                raise ValueError("ukjent grafikkpeker @%x -> %x peker på data" % (loc, off))
            self.notes.append("ignorert pekerlignende verdi @%x (%x) – peker på nuller" % (loc, v))
        stray, pos = 0, 0
        for a, b, _ in spans + [(self.gsize, self.gsize, "")]:
            gap = self.gfx[pos:a]
            stray += len(gap) - gap.count(0)
            pos = max(pos, b)
        self.stray = stray
        if stray:
            self.notes.append("%.2f MiB ikke-refererte bytes i grafikksidene forkastes" % (stray / 1048576))

    def gfx_page_cap(self):
        pi = u64(self.sys, 0x08) & MASK
        n = self.sys[pi + 9]
        if n != len(pages_from_flags(self.gflags)) or self.sys[pi + 8] != len(pages_from_flags(self.sflags)):
            raise ValueError("PagesInfo stemmer ikke med sideflaggene")
        return pi, n

    def check(self):
        errs = []
        pages, pos = [], 0
        for sz in pages_from_flags(self.gflags):
            pages.append((pos, pos + sz))
            pos += sz
        for a, b, n in self.spans():
            if not any(p <= a and b <= q for p, q in pages):
                errs.append("%s krysser/utenfor side" % n)
        for t in self.tex:
            if t["stride"] != stride(t["fmt"], t["w"]):
                errs.append("%s stride %d != %d" % (t["name"], t["stride"], stride(t["fmt"], t["w"])))
        try:
            self.gfx_page_cap()
        except ValueError as e:
            errs.append(str(e))
        return errs

    def save(self, path):
        pi, cap = self.gfx_page_cap()
        items = [(("t", i), len(t["pixels"])) for i, t in enumerate(self.tex)]
        items += [(("b", o), b["size"]) for o, b in self.other.items()]
        ss, counts, offs, total = pack(items, max_pages=cap)
        gfx = bytearray(total)
        s = self.sys
        for i, t in enumerate(self.tex):
            o = offs[("t", i)]
            gfx[o:o + len(t["pixels"])] = t["pixels"]
            a = t["at"]
            struct.pack_into("<HH", s, a + 0x50, t["w"], t["h"])
            struct.pack_into("<H", s, a + 0x56, stride(t["fmt"], t["w"]))
            struct.pack_into("<I", s, a + 0x58, CODE[t["fmt"]])
            s[a + 0x5D] = t["levels"]
            struct.pack_into("<Q", s, t["ref"], GFX + o)
        for old, b in self.other.items():
            o = offs[("b", old)]
            gfx[o:o + b["size"]] = self.gfx[old:old + b["size"]]
            for r in b["refs"]:
                struct.pack_into("<Q", s, r, GFX + o)
        s[pi + 9] = sum(counts)
        gflags = flags_from_pages(ss, counts, self.gflags >> 28)
        c = zlib.compressobj(9, zlib.DEFLATED, -15)
        body = c.compress(bytes(s) + bytes(gfx)) + c.flush()
        tmp = path + ".tmp"
        with open(tmp, "wb") as f:
            f.write(struct.pack("<4sIII", b"RSC7", self.ver, self.sflags, gflags) + body)
        os.replace(tmp, path)
        return total


def verify(src, dst):
    """Les utfila på nytt og sammenlign med originalen. -> feilliste."""
    a, b = Ydd(src), Ydd(dst)
    errs = b.check()
    if len(a.sys) != len(b.sys) or a.sflags != b.sflags:
        return errs + ["systemsegmentet endret størrelse"]
    allowed = set()
    for t in b.tex:
        allowed |= set(range(t["at"] + 0x50, t["at"] + 0x5C)) | {t["at"] + 0x5D}
        allowed |= set(range(t["ref"], t["ref"] + 8))
    for o, blk in b.other.items():
        for r in blk["refs"]:
            allowed |= set(range(r, r + 8))
    allowed.add(b.gfx_page_cap()[0] + 9)
    diff = [i for c in range(0, len(a.sys), 4096) if a.orig_sys[c:c + 4096] != b.orig_sys[c:c + 4096]
            for i in range(c, min(c + 4096, len(a.sys))) if a.orig_sys[i] != b.orig_sys[i] and i not in allowed]
    if diff:
        errs.append("systemsegmentet endret utenfor tillatte felt: %s" % [hex(i) for i in diff[:8]])
    if [t["name"] for t in a.tex] != [t["name"] for t in b.tex]:
        errs.append("teksturlisten endret")
    for ta, tb in zip(a.tex, b.tex):
        if (ta["fmt"], ta["w"], ta["h"], ta["levels"]) == (tb["fmt"], tb["w"], tb["h"], tb["levels"]) \
                and ta["pixels"] != tb["pixels"]:
            errs.append("urørt tekstur %s endret" % ta["name"])
    ga = sorted((blk["kind"], a.gfx[o:o + blk["size"]]) for o, blk in a.other.items())
    gb = sorted((blk["kind"], b.gfx[o:o + blk["size"]]) for o, blk in b.other.items())
    if ga != gb:
        errs.append("geometriblokker i grafikksegmentet endret")
    if len(b.gfx) > len(a.gfx):
        errs.append("grafikksegmentet ble større")
    return errs


def convert(path, dst, exe, max_px, legacy_bc):
    y = Ydd(path)
    with tempfile.TemporaryDirectory() as tmp:
        log = recompress(y.tex, exe, max_px, legacy_bc, tmp)
    if not log:
        return None, log, y.notes
    os.makedirs(os.path.dirname(dst) or ".", exist_ok=True)
    new = y.save(dst)
    errs = verify(path, dst)
    if errs:
        os.remove(dst)
        raise RuntimeError("validering feilet: %s" % errs)
    return (y.gsize, new), log, y.notes


def preview(path, out_dir, exe):
    y = Ydd(path)
    base = os.path.splitext(os.path.basename(path))[0]
    with tempfile.TemporaryDirectory() as tmp:
        for t in y.tex:
            t0 = dict(t, levels=1, pixels=t["pixels"][:mip_size(t["fmt"], t["w"], t["h"])])
            src = os.path.join(tmp, "%s_%s.dds" % (base, t["name"].replace(" ", "_")))
            write_dds(src, t0)
            texconv(exe, ["-ft", "png", "-f", "R8G8B8A8_UNORM", "-o", out_dir, "--", src])


def run_one(job):
    src, dst, exe, max_px, legacy_bc = job
    try:
        sizes, log, notes = convert(src, dst, exe, max_px, legacy_bc)
    except Exception as e:  # én dårlig fil skal ikke stoppe resten
        return dict(file=src, out=dst, status="feil", error="%s: %s" % (type(e).__name__, e))
    if sizes is None:
        return dict(file=src, out=dst, status="uendret", notes=notes)
    return dict(file=src, out=dst, status="ok", before=sizes[0], after=sizes[1], log=log, notes=notes)


def show(r, n, total):
    name = os.path.basename(r["file"])
    if r["status"] == "ok":
        print("[%d/%d] %7.1f -> %6.1f MiB  %s" % (n, total, r["before"] / 1048576, r["after"] / 1048576, name))
        print("\n".join(r["log"] + ["  ! " + x for x in r["notes"]]))
    else:
        print("[%d/%d] %s  %s %s" % (n, total, r["status"], name, r.get("error", "")))
    sys.stdout.flush()


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--texconv", required=True)
    ap.add_argument("--out")
    ap.add_argument("--max-px", type=int, default=2048)
    ap.add_argument("--legacy-bc", action="store_true", help="som i ytdconv: BC1/BC3 i stedet for BC7")
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--preview")
    ap.add_argument("--list", help="fil med én ydd-sti per linje (i tillegg til files)")
    ap.add_argument("--root", help="bevar mappestrukturen under --out relativt til denne mappen")
    ap.add_argument("--jobs", type=int, default=1)
    ap.add_argument("--report", help="skriv resultat per fil som JSON")
    ap.add_argument("files", nargs="*")
    a = ap.parse_args()
    if a.list:
        with open(a.list, encoding="utf-8-sig") as f:
            a.files += [l.strip() for l in f if l.strip()]
    lower_priority()
    if a.check:
        bad = 0
        for f in a.files:
            try:
                y = Ydd(f)
                e = y.check()
                info = "gfx %.1f MiB, %d tekst., %d geo-blokker" % (y.gsize / 1048576, len(y.tex), len(y.other))
            except Exception as ex:
                e, info = ["%s: %s" % (type(ex).__name__, ex)], ""
            bad += bool(e)
            print(("OK  " if not e else "FEIL") + " " + f + " " + info + ("" if not e else " " + "; ".join(e)))
        sys.exit(1 if bad else 0)
    if a.preview:
        os.makedirs(a.preview, exist_ok=True)
        for f in a.files:
            preview(f, a.preview, a.texconv)
        return
    os.makedirs(a.out, exist_ok=True)
    jobs = [(f, os.path.join(a.out, os.path.relpath(f, a.root) if a.root else os.path.basename(f)),
             a.texconv, a.max_px, a.legacy_bc) for f in a.files]
    results = []
    if a.jobs > 1:
        from concurrent.futures import ProcessPoolExecutor
        with ProcessPoolExecutor(a.jobs, initializer=lower_priority) as ex:
            for n, r in enumerate(ex.map(run_one, jobs, chunksize=1), 1):
                results.append(r)
                show(r, n, len(jobs))
    else:
        for n, j in enumerate(jobs, 1):
            r = run_one(j)
            results.append(r)
            show(r, n, len(jobs))
    if a.report:
        with open(a.report, "w", encoding="utf-8") as f:
            json.dump(results, f, ensure_ascii=False, indent=1)
    ok = [r for r in results if r["status"] == "ok"]
    cnt = {s: sum(r["status"] == s for r in results) for s in ("ok", "uendret", "feil")}
    print("TOTALT %.1f -> %.1f MiB grafikkminne  (ok %d, uendret %d, feil %d)" % (
        sum(r["before"] for r in ok) / 1048576, sum(r["after"] for r in ok) / 1048576,
        cnt["ok"], cnt["uendret"], cnt["feil"]))
    sys.exit(1 if cnt["feil"] else 0)


if __name__ == "__main__":
    main()
