#!/usr/bin/env python3
"""
Stream-audit: finner det som spiser strømmeminne (teksturtap) på serveren.

Kjør fra hvor som helst:   python tools/stream-audit/audit.py
Skriver:
  tools/stream-audit/out/report.md                              (lesbar rapport)
  resources/[standalone]/shift_streamdebug/data/assets.json     (brukes av /strdebug i spillet)

Bare ressurser som faktisk blir ensuret i server.cfg tas med.
"""
import json
import os
import re
import sys
from collections import defaultdict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import scripts_scan
import optimize

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
RES = os.path.join(ROOT, "resources")
OUT = os.path.join(HERE, "out")
DATA_DIR = os.path.join(RES, "[standalone]", "shift_streamdebug", "data")
ASSETS_JSON = os.path.join(DATA_DIR, "assets.json")
STATIC_JSON = os.path.join(DATA_DIR, "static.json")

EXTS = {".ytd", ".ydr", ".ydd", ".yft", ".ybn", ".ymap", ".ytyp", ".ycd", ".ymf", ".ypt", ".ynv", ".ynd"}
MB = 1024 * 1024

# Grenser for "overstor" fil. Vanlige størrelser: ytd 1-6 MB, ydd (klær) < 2 MB, yft (bil) 3-12 MB.
LIMITS = {".ytd": 8 * MB, ".ydd": 4 * MB, ".yft": 12 * MB, ".ydr": 6 * MB}
MODEL_EXTS = {".yft", ".ydr", ".ytd", ".ydd"}
MIN_INDEX_BYTES = 256 * 1024  # mindre modeller utelates fra assets.json


def joaat(s):
    h = 0
    for c in s.lower().encode():
        h = (h + c) & 0xFFFFFFFF
        h = (h + (h << 10)) & 0xFFFFFFFF
        h ^= h >> 6
    h = (h + (h << 3)) & 0xFFFFFFFF
    h ^= h >> 11
    h = (h + (h << 15)) & 0xFFFFFFFF
    return h - (1 << 32) if h >= (1 << 31) else h


def ensured_names():
    names = set()
    cfg = os.path.join(ROOT, "server.cfg.pre-bisect")   # originalen mens en bisect pågår
    if not os.path.exists(cfg):
        cfg = os.path.join(ROOT, "server.cfg")
    with open(cfg, encoding="utf8", errors="ignore") as f:
        for line in f:
            line = line.split("#")[0].split(";")[0].strip()
            m = re.match(r"^(?:ensure|start|restart)\s+(\S+)", line)
            if m:
                names.add(m.group(1))
    return names


def find_resources():
    """(navn, mappe, aktiv). Aktiv = ensuret direkte eller via [gruppe]."""
    ens = ensured_names()
    found = []
    for dp, dn, fn in os.walk(RES):
        dn[:] = [d for d in dn if d not in ("node_modules", ".git", "stream", "web", "html", "ui", "dist")]
        if "fxmanifest.lua" in fn or "__resource.lua" in fn:
            rel = os.path.relpath(dp, RES).split(os.sep)
            groups = [p for p in rel[:-1] if p.startswith("[")]
            name = rel[-1]
            active = name in ens or any(g in ens for g in groups)
            found.append((name, dp, active))
            dn[:] = []  # ikke gå inn i ressursen
    return found


def stream_files(res_dir):
    for dp, dn, fn in os.walk(res_dir):
        dn[:] = [d for d in dn if d not in ("node_modules", ".git")]
        parts = os.path.relpath(dp, res_dir).split(os.sep)
        if "stream" not in parts:
            continue
        for f in fn:
            ext = os.path.splitext(f)[1].lower()
            if ext in EXTS:
                p = os.path.join(dp, f)
                try:
                    yield p, f, ext, os.path.getsize(p)
                except OSError:
                    pass


def main():
    resources = find_resources()
    active = [r for r in resources if r[2]]
    inactive = [r for r in resources if not r[2]]

    per_res = {}                   # navn -> (bytes, filer)
    big = []                       # overstore filer
    by_size = defaultdict(list)    # (bytes) -> [sti]  (polstring)
    by_name = defaultdict(set)     # filnavn -> {ressurs}
    stems = defaultdict(lambda: [0, ""])  # stamme -> [bytes, ressurs]
    clothing = {}

    for name, d, _ in active:
        total, count = 0, 0
        cloth_bytes = 0
        for p, f, ext, size in stream_files(d):
            total += size
            count += 1
            rel = os.path.relpath(p, RES)
            if "^" in f:
                cloth_bytes += size
            lim = LIMITS.get(ext)
            if lim and size > lim:
                big.append((size, ext, rel))
            if size >= 8 * MB:
                by_size[size].append(rel)
            if ext in (".ytd", ".ydr", ".yft", ".ydd") and "^" not in f:
                by_name[f.lower()].add(name)
            if ext in MODEL_EXTS and "^" not in f:
                stem = os.path.splitext(f)[0].lower()
                if stem.endswith("_hi"):
                    stem = stem[:-3]
                s = stems[stem]
                s[0] += size
                if not s[1] or size > 0:
                    s[1] = name
        per_res[name] = (total, count)
        if cloth_bytes:
            clothing[name] = cloth_bytes

    total_all = sum(v[0] for v in per_res.values())
    lines = []
    w = lines.append
    w("# Stream-audit\n")
    w(f"Aktive ressurser med stream-filer: {sum(1 for v in per_res.values() if v[1])} "
      f"(av {len(active)} aktive, {len(inactive)} ikke ensuret)")
    w(f"**Total stream-størrelse (aktive): {total_all / MB:,.0f} MB**  "
      f"(klær: {sum(clothing.values()) / MB:,.0f} MB)\n")

    w("## Største ressurser\n")
    w("| MB | Filer | Ressurs |\n|---:|---:|---|")
    for name, (b, c) in sorted(per_res.items(), key=lambda kv: -kv[1][0])[:30]:
        w(f"| {b / MB:,.0f} | {c} | {name} |")

    w("\n## Overstore filer\n")
    w("Grenser: ytd > 8 MB, ydd > 4 MB, yft > 12 MB, ydr > 6 MB.\n")
    w("| MB | Fil |\n|---:|---|")
    for size, ext, rel in sorted(big, reverse=True)[:60]:
        w(f"| {size / MB:,.1f} | {rel} |")
    if len(big) > 60:
        w(f"\n... og {len(big) - 60} til ({len(big)} totalt)")

    w("\n## Mistenkelig polstring (flere filer med identisk størrelse, >= 8 MB)\n")
    w("Ekte filer er nesten aldri byte-identiske. Dette er ofte escrow-/FXAP-polstring.\n")
    shown = 0
    for size, paths in sorted(by_size.items(), reverse=True):
        if len(paths) >= 2:
            w(f"- {size:,} byte x{len(paths)}: " + ", ".join(paths[:4]))
            shown += 1
    if not shown:
        w("(ingen)")

    w("\n## Samme filnavn i flere ressurser (siste ensuret vinner, de andre er bortkastet)\n")
    dups = [(f, sorted(r)) for f, r in by_name.items() if len(r) > 1]
    for f, r in sorted(dups, key=lambda x: -len(x[1]))[:40]:
        w(f"- `{f}`: {', '.join(r)}")
    if not dups:
        w("(ingen)")
    w(f"\n({len(dups)} duplikater totalt)")

    w("\n## Vanilla-lignende navn utenfor MLO/biler/klær (mulige overstyringer)\n")
    pat = re.compile(r"^(prop_|proc_|v_|bkr_|hei_|ex_|cs\d|vb_|lr_|bh1_|ss1_)")
    ov = defaultdict(lambda: [0, 0])
    for stem, (b, r) in stems.items():
        if pat.match(stem):
            ov[r][0] += 1
            ov[r][1] += b
    for r, (n, b) in sorted(ov.items(), key=lambda kv: -kv[1][1])[:15]:
        w(f"- {r}: {n} modeller, {b / MB:,.0f} MB")

    # --- scripts og konfig ---
    findings = scripts_scan.run(active, RES, ROOT)
    SEV = {3: "HØY", 2: "MIDDELS", 1: "LAV/INFO"}
    w("\n## Script- og konfigurasjonsfunn\n")
    w(f"{len(findings)} funn ({sum(1 for f in findings if f['sev'] == 3)} høye, {sum(1 for f in findings if f['sev'] == 2)} middels). "
      "Funnene er statisk analyse: de peker på steder som ER MULIGE årsaker, ikke bevis. "
      "Kjør /strdiag etter at spillere har rapportert teksturtap for å se hva som faktisk henger sammen.\n")
    for f in findings:
        w(f"- **[{SEV[f['sev']]}] {f['res']}** `{f['rule']}`: {f['text']}")
        for loc in f["where"][:4]:
            w(f"    - {loc}")

    os.makedirs(OUT, exist_ok=True)
    report = os.path.join(OUT, "report.md")
    with open(report, "w", encoding="utf8") as f:
        f.write("\n".join(lines) + "\n")

    # assets.json til /strdebug
    idx = {}
    for stem, (b, r) in stems.items():
        if b >= MIN_INDEX_BYTES:
            idx[str(joaat(stem))] = [stem, round(b / MB, 2), r]
    os.makedirs(os.path.dirname(ASSETS_JSON), exist_ok=True)
    with open(ASSETS_JSON, "w", encoding="utf8") as f:
        json.dump(idx, f, separators=(",", ":"))

    # --- /optimize: tunge scripts ---
    opt = optimize.run(active, RES)
    with open(os.path.join(OUT, "optimize.md"), "w", encoding="utf8") as f:
        f.write(optimize.to_markdown(opt))
    with open(os.path.join(DATA_DIR, "optimize.json"), "w", encoding="utf8") as f:
        json.dump({"rules": {k: {"title": v[0], "why": v[1], "fix": v[2], "code": v[3]} for k, v in optimize.RULES.items()},
                   "resources": opt}, f, ensure_ascii=False, separators=(",", ":"))

    with open(STATIC_JSON, "w", encoding="utf8") as f:
        json.dump([{"sev": x["sev"], "res": x["res"], "rule": x["rule"], "text": x["text"], "where": x["where"][:3]} for x in findings[:80]],
                  f, ensure_ascii=False, separators=(",", ":"))
    print("\n".join(lines))
    print(f"\nRapport: {report}")
    print(f"Modell-indeks: {ASSETS_JSON} ({len(idx)} modeller)  -> restart shift_streamdebug")


if __name__ == "__main__":
    sys.exit(main())
