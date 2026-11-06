"""ytdconv – komprimer/nedskaler teksturer i GTA V .ytd (RSC7) med Microsoft texconv.

  py ytdconv.py --texconv C:/Shift/verktoy/texconv-may2026/texconv.exe --out UTMAPPE fil1.ytd fil2.ytd ...
  py ytdconv.py ... --check fil.ytd          (bare valider en ytd: sider, overlapp, størrelser)
  py ytdconv.py ... --preview MAPPE fil.ytd  (skriv PNG av mip 0 for hver tekstur)

Regler: A8R8G8B8/X8R8G8B8 -> BC7 (nesten tapsfritt, 1 byte/piksel). Med --legacy-bc i stedet
BC3 (DXT5) hvis noen alfa < 255, ellers BC1 (DXT1) – målt 2026-10-20: BC1 gir systematisk
magentastikk (+2 R/B, -1,5 G av ~15) i nesten svarte stoffer, BC7 snittfeil 0,01. Allerede
komprimerte teksturer beholder formatet. Lengste side halveres til den er <= --max-px (2048).
Full mip-kjede genereres (som Rockstars egne 2048-teksturer: 12 nivåer ned til 1x1).
Andre teksturer i samme ytd kopieres urørt. Originalen overskrives aldri: resultatet skrives
til --out med samme filnavn.

Formatkunnskap (sjekket mot ekte filer 2026-10-20): RSC7-header 16 byte, deflate (-15). Sideflagg:
bit 0-3 base-shift (base = 0x200 << ss), antall sider per bøtte i bit 4 (1), 5-6 (2), 7-10 (4),
11-16 (6), 17-23 (7), 24, 25, 26, 27 for sidestørrelse base<<8 ... base<<0. Sidene ligger
største først. Grafikkdata = mip-nivåer etter hverandre, blokkene 4 KiB-justert, og en blokk
kan ikke krysse en side. Texture: Width u16 @0x50, Height @0x52, Stride @0x56 (= w*bpp/8),
Format u32 @0x58, Levels u8 @0x5D, DataPointer u64 @0x70 (0x6xxxxxxx).
"""
import argparse
import json
import os
import struct
import subprocess
import sys
import tempfile
import zlib

FOURCC = {"DXT1": 0x31545844, "DXT3": 0x33545844, "DXT5": 0x35545844, "ATI1": 0x31495441,
          "ATI2": 0x32495441, "BC7": 0x20374342}
CODE = dict(FOURCC, A8R8G8B8=21, X8R8G8B8=22, L8=50, A8=28)
NAME = {v: k for k, v in CODE.items()}
BLOCK = {"DXT1": 8, "ATI1": 8, "DXT3": 16, "DXT5": 16, "ATI2": 16, "BC7": 16}  # byte per 4x4
BPP = {"A8R8G8B8": 4, "X8R8G8B8": 4, "L8": 1, "A8": 1}                       # byte per piksel
TEXCONV_FMT = {"DXT1": "BC1_UNORM", "DXT3": "BC2_UNORM", "DXT5": "BC3_UNORM", "ATI1": "BC4_UNORM",
               "ATI2": "BC5_UNORM", "BC7": "BC7_UNORM"}
MAX_COUNT = [1, 3, 15, 63, 127, 1, 1, 1, 1]
SHIFT = [4, 5, 7, 11, 17, 24, 25, 26, 27]
ALIGN = 0x1000
GFX = 0x60000000


def mip_size(fmt, w, h):
    if fmt in BLOCK:
        return max(1, (w + 3) // 4) * max(1, (h + 3) // 4) * BLOCK[fmt]
    return w * h * BPP[fmt]


def data_size(fmt, w, h, levels):
    total = 0
    for _ in range(levels):
        total += mip_size(fmt, w, h)
        w, h = max(1, w // 2), max(1, h // 2)
    return total


def stride(fmt, w):
    if fmt in BLOCK:
        return w * BLOCK[fmt] // 16  # 8 byte/blokk -> w/2, 16 -> w (som i Rockstar-filene)
    return w * BPP[fmt]


def pages_from_flags(flags):
    base = 0x200 << (flags & 0xF)
    out = []
    for i, sh in enumerate(SHIFT):
        out += [base << (8 - i)] * ((flags >> sh) & (MAX_COUNT[i]))
    return out


def flags_from_pages(ss, counts, hi):
    f = ss | (hi << 28)
    for i, sh in enumerate(SHIFT):
        assert counts[i] <= MAX_COUNT[i]
        f |= counts[i] << sh
    return f


def pack(blocks, max_pages=None):
    """blocks: [(id, størrelse)] -> (ss, counts, {id: offset}, total). Minste totale størrelse.
    max_pages: høyst så mange sider (PagesInfo-tabellen i filen har bare plass til originalens antall)."""
    best = None
    sizes = sorted(blocks, key=lambda b: -b[1])
    for ss in range(16):
        base = 0x200 << ss
        psize = [base << (8 - i) for i in range(9)]
        if psize[0] < sizes[0][1]:
            continue
        counts = [0] * 9
        pages = []  # [bøtte, brukt, [(id, off)]]
        ok = True
        for bid, sz in sizes:
            fit = [p for p in pages if psize[p[0]] - p[1] >= sz]
            if fit:
                p = min(fit, key=lambda p: psize[p[0]] - p[1])
            else:
                cand = [i for i in range(8, -1, -1) if psize[i] >= sz and counts[i] < MAX_COUNT[i]]
                if not cand:
                    ok = False
                    break
                i = cand[0]
                counts[i] += 1
                p = [i, 0, []]
                pages.append(p)
            p[2].append((bid, p[1]))
            p[1] += (sz + ALIGN - 1) // ALIGN * ALIGN
        if not ok:
            continue
        # krymp sider som får plass i en mindre bøtte
        for p in sorted(pages, key=lambda p: p[1]):
            for i in range(8, p[0], -1):
                if psize[i] >= p[1] and counts[i] < MAX_COUNT[i]:
                    counts[p[0]] -= 1
                    counts[i] += 1
                    p[0] = i
                    break
        total = sum(c * s for c, s in zip(counts, psize))
        if max_pages is not None and sum(counts) > max_pages:
            continue
        if best is None or total < best[3]:
            offs, pos = {}, 0
            for p in sorted(pages, key=lambda p: p[0]):
                for bid, o in p[2]:
                    offs[bid] = pos + o
                pos += psize[p[0]]
            best = (ss, counts, offs, total)
    if best is None:
        raise ValueError("fant ingen gyldig sideinndeling")
    return best


def read_rsc7(path):
    """-> (ver, sflags, gflags, sys som bytearray, gfx som bytes)."""
    raw = open(path, "rb").read()
    magic, ver, sflags, gflags = struct.unpack_from("<4sIII", raw, 0)
    if magic != b"RSC7":
        raise ValueError("ikke RSC7")
    data = zlib.decompress(raw[16:], -15)
    ssize = sum(pages_from_flags(sflags))
    if ssize + sum(pages_from_flags(gflags)) != len(data):
        raise ValueError("sideflagg stemmer ikke med datalengden")
    return ver, sflags, gflags, bytearray(data[:ssize]), data[ssize:]


def textures_in(sys_, gfx, td):
    """Teksturene i TextureDictionary på systemoffset td (0 i en ytd, ShaderGroup+0x08 i en ydd)."""
    lst = struct.unpack_from("<Q", sys_, td + 0x30)[0] & 0x0FFFFFFF
    cnt = struct.unpack_from("<H", sys_, td + 0x38)[0]
    out = []
    for i in range(cnt):
        t = struct.unpack_from("<Q", sys_, lst + 8 * i)[0] & 0x0FFFFFFF
        w, h, depth, st = struct.unpack_from("<HHHH", sys_, t + 0x50)
        fcode = struct.unpack_from("<I", sys_, t + 0x58)[0]
        fmt = NAME.get(fcode)
        levels = sys_[t + 0x5D]
        dp = struct.unpack_from("<Q", sys_, t + 0x70)[0]
        np_ = struct.unpack_from("<Q", sys_, t + 0x28)[0] & 0x0FFFFFFF
        name = sys_[np_:sys_.index(b"\0", np_)].decode("latin1")
        if fmt is None or depth != 1 or (dp >> 28) != 6:
            raise ValueError("ukjent format/dybde/peker i %s" % name)
        off = dp & 0x0FFFFFFF
        n = data_size(fmt, w, h, levels)
        out.append(dict(at=t, name=name, w=w, h=h, fmt=fmt, levels=levels, stride=st,
                        off=off, pixels=gfx[off:off + n]))
    return out


class Ytd:
    def __init__(self, path):
        self.ver, self.sflags, self.gflags, self.sys, self.gfx = read_rsc7(path)
        self.ssize = len(self.sys)
        self.tex = textures_in(self.sys, self.gfx, 0)

    def check(self):
        """Feil som tekst-liste: blokker utenfor side, overlapp, feil stride."""
        errs, spans = [], []
        pages, pos = [], 0
        for s in pages_from_flags(self.gflags):
            pages.append((pos, pos + s))
            pos += s
        for t in self.tex:
            dp = struct.unpack_from("<Q", self.sys, t["at"] + 0x70)[0] & 0x0FFFFFFF
            n = data_size(t["fmt"], t["w"], t["h"], t["levels"])
            if not any(a <= dp and dp + n <= b for a, b in pages):
                errs.append("%s krysser/utenfor side" % t["name"])
            if t["stride"] != stride(t["fmt"], t["w"]):
                errs.append("%s stride %d != %d" % (t["name"], t["stride"], stride(t["fmt"], t["w"])))
            spans.append((dp, dp + n, t["name"]))
        spans.sort()
        for a, b in zip(spans, spans[1:]):
            if b[0] < a[1]:
                errs.append("overlapp %s/%s" % (a[2], b[2]))
        return errs

    def save(self, path):
        ss, counts, offs, total = pack([(i, len(t["pixels"])) for i, t in enumerate(self.tex)])
        gfx = bytearray(total)
        for i, t in enumerate(self.tex):
            o = offs[i]
            gfx[o:o + len(t["pixels"])] = t["pixels"]
            a = t["at"]
            struct.pack_into("<HH", self.sys, a + 0x50, t["w"], t["h"])
            struct.pack_into("<H", self.sys, a + 0x56, stride(t["fmt"], t["w"]))
            struct.pack_into("<I", self.sys, a + 0x58, CODE[t["fmt"]])
            self.sys[a + 0x5D] = t["levels"]
            struct.pack_into("<Q", self.sys, a + 0x70, GFX + o)
        gflags = flags_from_pages(ss, counts, self.gflags >> 28)
        c = zlib.compressobj(9, zlib.DEFLATED, -15)
        body = c.compress(bytes(self.sys) + bytes(gfx)) + c.flush()
        with open(path, "wb") as f:
            f.write(struct.pack("<4sIII", b"RSC7", self.ver, self.sflags, gflags) + body)
        return total


def write_dds(path, t):
    fmt, w, h = t["fmt"], t["w"], t["h"]
    flags = 0x1 | 0x2 | 0x4 | 0x1000 | 0x20000 | (0x80000 if fmt in BLOCK else 0x8)
    pitch = mip_size(fmt, w, h) if fmt in BLOCK else w * BPP[fmt]
    dx10 = b""
    if fmt == "BC7":
        pf = struct.pack("<II4sIIIII", 32, 0x4, b"DX10", 0, 0, 0, 0, 0)
        dx10 = struct.pack("<IIIII", 98, 3, 0, 1, 0)  # DXGI_FORMAT_BC7_UNORM, TEXTURE2D
    elif fmt in FOURCC:
        pf = struct.pack("<II4sIIIII", 32, 0x4, fmt.encode(), 0, 0, 0, 0, 0)
    elif fmt == "A8R8G8B8":
        pf = struct.pack("<IIIIIIII", 32, 0x41, 0, 32, 0xFF0000, 0xFF00, 0xFF, 0xFF000000)
    elif fmt == "X8R8G8B8":
        pf = struct.pack("<IIIIIIII", 32, 0x40, 0, 32, 0xFF0000, 0xFF00, 0xFF, 0)
    else:
        raise ValueError("format %s støttes ikke" % fmt)
    caps = 0x1000 | (0x400008 if t["levels"] > 1 else 0)
    hdr = struct.pack("<4sIIIIIII", b"DDS ", 124, flags, h, w, pitch, 0, t["levels"]) + b"\0" * 44 + pf
    hdr += struct.pack("<IIIII", caps, 0, 0, 0, 0) + dx10
    with open(path, "wb") as f:
        f.write(hdr + t["pixels"])


def read_dds(path, fmt):
    d = open(path, "rb").read()
    h, w = struct.unpack_from("<II", d, 12)
    levels = max(1, struct.unpack_from("<I", d, 28)[0])
    start = 128 + (20 if d[84:88] == b"DX10" else 0)
    n = data_size(fmt, w, h, levels)
    if len(d) - start != n:
        raise ValueError("uventet DDS-lengde %d != %d" % (len(d) - start, n))
    return w, h, levels, d[start:]


IDLE_PRIORITY_CLASS = 0x40  # prod kjører på samme maskin: konverteringen skal aldri konkurrere med den


def lower_priority():
    if os.name == "nt":
        import ctypes
        k = ctypes.windll.kernel32
        k.SetPriorityClass(k.GetCurrentProcess(), IDLE_PRIORITY_CLASS)


def texconv(exe, args):
    r = subprocess.run([exe, "-nologo", "-y"] + args, capture_output=True, text=True,
                       creationflags=IDLE_PRIORITY_CLASS if os.name == "nt" else 0)
    if r.returncode != 0:
        raise RuntimeError("texconv feilet: %s" % (r.stdout + r.stderr)[-800:])


def plan(t, max_px, legacy_bc):
    fmt = t["fmt"]
    if fmt in ("A8R8G8B8", "X8R8G8B8"):
        alpha = fmt == "A8R8G8B8" and min(t["pixels"][3:t["w"] * t["h"] * 4:4]) < 255
        target = ("DXT5" if alpha else "DXT1") if legacy_bc else "BC7"
    else:
        target = fmt
    w, h = t["w"], t["h"]
    while max(w, h) > max_px:
        w, h = max(4, w // 2), max(4, h // 2)
    if target == fmt and (w, h) == (t["w"], t["h"]):
        return None
    return target, w, h


def recompress(textures, exe, max_px, legacy_bc, tmp):
    """Komprimer/nedskaler teksturene på stedet (dict-ene fra textures_in). -> loggelinjer."""
    log = []
    for i, t in enumerate(textures):
        p = plan(t, max_px, legacy_bc)
        if p is None:
            continue
        target, w, h = p
        src = os.path.join(tmp, "t%d.dds" % i)
        write_dds(src, t)
        odir = os.path.join(tmp, "o%d" % i)
        os.makedirs(odir)
        args = ["-f", TEXCONV_FMT[target], "-w", str(w), "-h", str(h), "-m", "0", "-o", odir]
        if target in ("DXT3", "DXT5", "BC7"):
            args.append("-sepalpha")
        texconv(exe, args + ["--", src])
        nw, nh, lv, px = read_dds(os.path.join(odir, "t%d.dds" % i), target)
        before = (t["fmt"], t["w"], t["h"], t["levels"])
        t.update(w=nw, h=nh, fmt=target, levels=lv, pixels=px, stride=stride(target, nw))
        log.append("  %-24s %s %dx%d lv%d -> %s %dx%d lv%d" % ((t["name"],) + before + (target, nw, nh, lv)))
    return log


def convert(path, dst, exe, max_px, legacy_bc):
    y = Ytd(path)
    with tempfile.TemporaryDirectory() as tmp:
        log = recompress(y.tex, exe, max_px, legacy_bc, tmp)
        if not log:
            return None, log
        old = sum(pages_from_flags(y.gflags))
        os.makedirs(os.path.dirname(dst) or ".", exist_ok=True)
        new = y.save(dst)
        errs = Ytd(dst).check()
        if errs:
            raise RuntimeError("validering feilet for %s: %s" % (dst, errs))
        return (old, new), log


def preview(path, out_dir, exe):
    y = Ytd(path)
    with tempfile.TemporaryDirectory() as tmp:
        for i, t in enumerate(y.tex):
            t0 = dict(t, levels=1, pixels=t["pixels"][:mip_size(t["fmt"], t["w"], t["h"])])
            src = os.path.join(tmp, "%s_%s.dds" % (os.path.splitext(os.path.basename(path))[0], t["name"]))
            write_dds(src, t0)
            texconv(exe, ["-ft", "png", "-f", "R8G8B8A8_UNORM", "-o", out_dir, "--", src])


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--texconv", required=True)
    ap.add_argument("--out")
    ap.add_argument("--max-px", type=int, default=2048)
    ap.add_argument("--legacy-bc", action="store_true",
                    help="ukomprimerte -> BC1/BC3 i stedet for BC7 (halve minnet, men BC1 gir fargestikk i mørke flater)")
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--preview")
    ap.add_argument("--list", help="fil med én ytd-sti per linje (i tillegg til files)")
    ap.add_argument("--root", help="bevar mappestrukturen under --out relativt til denne mappen")
    ap.add_argument("--jobs", type=int, default=1)
    ap.add_argument("--report", help="skriv resultat per fil som JSON (ok/uendret/feil, MiB før/etter)")
    ap.add_argument("files", nargs="*")
    a = ap.parse_args()
    if a.list:
        with open(a.list, encoding="utf-8-sig") as f:
            a.files += [l.strip() for l in f if l.strip()]
    lower_priority()
    if a.check:
        bad = 0
        for f in a.files:
            e = Ytd(f).check()
            bad += bool(e)
            print(("OK  " if not e else "FEIL") + " " + f + ("" if not e else " " + "; ".join(e)))
        sys.exit(1 if bad else 0)
    if a.preview:
        os.makedirs(a.preview, exist_ok=True)
        for f in a.files:
            preview(f, a.preview, a.texconv)
        return
    os.makedirs(a.out, exist_ok=True)
    jobs = [(f, os.path.join(a.out, os.path.relpath(f, a.root) if a.root else os.path.basename(f)),
             a.texconv, a.max_px, a.legacy_bc) for f in a.files]
    results, tot_old, tot_new = [], 0, 0
    if a.jobs > 1:
        from concurrent.futures import ProcessPoolExecutor
        with ProcessPoolExecutor(a.jobs, initializer=lower_priority) as ex:
            it = ex.map(run_one, jobs, chunksize=1)
            for n, r in enumerate(it, 1):
                results.append(r)
                show(r, n, len(jobs))
    else:
        for n, j in enumerate(jobs, 1):
            r = run_one(j)
            results.append(r)
            show(r, n, len(jobs))
    for r in results:
        if r["status"] == "ok":
            tot_old += r["before"]
            tot_new += r["after"]
    if a.report:
        with open(a.report, "w", encoding="utf-8") as f:
            json.dump(results, f, ensure_ascii=False, indent=1)
    cnt = {s: sum(r["status"] == s for r in results) for s in ("ok", "uendret", "feil")}
    print("TOTALT %.1f -> %.1f MiB grafikkminne  (ok %d, uendret %d, feil %d)" % (
        tot_old / 1048576, tot_new / 1048576, cnt["ok"], cnt["uendret"], cnt["feil"]))
    sys.exit(1 if cnt["feil"] else 0)


def run_one(job):
    src, dst, exe, max_px, legacy_bc = job
    try:
        sizes, log = convert(src, dst, exe, max_px, legacy_bc)
    except Exception as e:  # én dårlig fil skal ikke stoppe resten
        return dict(file=src, out=dst, status="feil", error="%s: %s" % (type(e).__name__, e))
    if sizes is None:
        return dict(file=src, out=dst, status="uendret")
    return dict(file=src, out=dst, status="ok", before=sizes[0], after=sizes[1], log=log)


def show(r, n, total):
    name = os.path.basename(r["file"])
    if r["status"] == "ok":
        print("[%d/%d] %7.1f -> %6.1f MiB  %s" % (n, total, r["before"] / 1048576, r["after"] / 1048576, name))
        print("\n".join(r["log"]))
    else:
        print("[%d/%d] %s  %s %s" % (n, total, r["status"], name, r.get("error", "")))
    sys.stdout.flush()


if __name__ == "__main__":
    main()
