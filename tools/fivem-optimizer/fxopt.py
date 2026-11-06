"""
fxopt - kartlegging og baseline for Shift-serveren (FiveM/Qbox).

Tre avgrensede kommandoer, ingen av dem endrer serveren:

  inventory  Leser alle fxmanifest.lua / __resource.lua under resources/, finner
             avhengigheter, kildefiler, escrow (.fxap), stream-størrelse og om
             ressursen startes av server.cfg. Skriver JSON + Markdown.
  logs       Leser txAdmin sine fxserver*.log og teller hitch-varsler (per oppstart
             og under drift), trege oxmysql-spørringer, SCRIPT ERROR og
             gjentatte linjer. Dette er den målte baselinen.
  compare    Sammenligner to `logs`-JSON-filer (før/etter).
  textures   Leser teksturhodene i alle .ytd under stream/ i startede ressurser
             (krever inventory.json) og finner ukomprimerte (A8R8G8B8) og for
             store (>2048 px) teksturer. Bare lesing.

Loop-rangering (Wait(0), natives per frame) ligger i tools/stream-audit/optimize.py
og gjentas ikke her. Ekte CPU-tall får du bare fra `resmon 1` og `profiler record`.

Bruk (fra repo-roten):
  py tools/fivem-optimizer/fxopt.py inventory --root . --out tools/fivem-optimizer/out
  py tools/fivem-optimizer/fxopt.py logs --logs C:/Shift/txData/default/logs --out tools/fivem-optimizer/out/baseline.json
  py tools/fivem-optimizer/fxopt.py compare før.json etter.json
  py tools/fivem-optimizer/fxopt.py textures --root . --inventory tools/fivem-optimizer/out/inventory.json --out tools/fivem-optimizer/out/textures.json
"""
import argparse
import json
import os
import re
import struct
import sys
import zlib
from collections import Counter, defaultdict

SKIP_WALK = {"node_modules", ".git", ".svn", "cache"}
SOURCE_EXT = {".lua": "lua", ".js": "js", ".ts": "ts", ".tsx": "ts", ".jsx": "js", ".mjs": "js", ".cjs": "js",
              ".html": "html", ".css": "css", ".sql": "sql", ".json": "json", ".cfg": "cfg"}
STREAM_EXT = {".ytd", ".ydr", ".ydd", ".yft", ".ybn", ".ymap", ".ytyp", ".ycd", ".ynv", ".awc", ".rel", ".ymf", ".gfx",
              ".meta", ".dat", ".nametable", ".ypt", ".yld", ".ynd", ".ysc"}


# ---------------------------------------------------------------------------
# server.cfg
# ---------------------------------------------------------------------------
def read_cfg_starts(root):
    """Returnerer (ensures, stops) med navn slik de står i server.cfg (inkl. [kategori])."""
    ensures, stops = [], []
    path = os.path.join(root, "server.cfg")
    if not os.path.exists(path):
        return ensures, stops
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            for part in line.split(";"):
                part = part.split("#")[0].strip()
                m = re.match(r"^(ensure|start|stop)\s+(\S+)", part)
                if m:
                    (stops if m.group(1) == "stop" else ensures).append(m.group(2))
    return ensures, stops


def start_state(name, categories, ensures, stops):
    started = name in ensures or any(c in ensures for c in categories)
    if name in stops:
        return "stoppet (stop i server.cfg)"
    if started:
        return "startes"
    return "startes ikke"


# ---------------------------------------------------------------------------
# fxmanifest
# ---------------------------------------------------------------------------
LIST_KEYS = ("client_scripts", "server_scripts", "shared_scripts", "files", "dependencies", "escrow_ignore", "provide")
SINGLE_KEYS = {"client_script": "client_scripts", "server_script": "server_scripts",
               "shared_script": "shared_scripts", "file": "files", "dependency": "dependencies", "provides": "provide"}


def strip_lua_comments(text):
    text = re.sub(r"--\[(=*)\[.*?\]\1\]", "", text, flags=re.S)
    return re.sub(r"--[^\n]*", "", text)


def parse_manifest(path):
    with open(path, encoding="utf-8", errors="replace") as f:
        text = strip_lua_comments(f.read())
    out = {k: [] for k in LIST_KEYS}
    # key { 'a', "b" }   eller   key 'a'
    for m in re.finditer(r"\b(\w+)\s*(\{[^}]*\}|'[^']*'|\"[^\"]*\")", text):
        key, val = m.group(1), m.group(2)
        key = SINGLE_KEYS.get(key, key)
        if key in out:
            out[key].extend(re.findall(r"['\"]([^'\"]+)['\"]", val))
    for key in ("fx_version", "game", "lua54", "ui_page", "author", "description", "version", "node_version"):
        m = re.search(r"\b" + key + r"\s*['\"]([^'\"]*)['\"]", text)
        out[key] = m.group(1) if m else None
    return out


# ---------------------------------------------------------------------------
# inventory
# ---------------------------------------------------------------------------
def find_resources(res_root):
    for dp, dn, fn in os.walk(res_root):
        dn[:] = [d for d in dn if d not in SKIP_WALK]
        if "fxmanifest.lua" in fn or "__resource.lua" in fn:
            manifest = "fxmanifest.lua" if "fxmanifest.lua" in fn else "__resource.lua"
            yield dp, manifest
            dn[:] = []  # en ressurs inne i en ressurs startes ikke


def is_encrypted(path):
    try:
        with open(path, "rb") as f:
            head = f.read(64)
    except OSError:
        return False
    return head.startswith(b"FXAP") or b"\x00" in head


def scan_resource(path):
    files = Counter()
    lines = Counter()
    encrypted = 0
    stream_bytes = 0
    stream_files = 0
    biggest = []
    for dp, dn, fn in os.walk(path):
        dn[:] = [d for d in dn if d not in SKIP_WALK]
        for name in fn:
            full = os.path.join(dp, name)
            ext = os.path.splitext(name)[1].lower()
            try:
                size = os.path.getsize(full)
            except OSError:
                continue
            # FiveM strømmer bare filer som ligger under en mappe som heter 'stream'.
            if ext in STREAM_EXT and "stream" in os.path.relpath(dp, path).lower().split(os.sep):
                stream_bytes += size
                stream_files += 1
                biggest.append((size, os.path.relpath(full, path)))
            kind = SOURCE_EXT.get(ext)
            if not kind:
                continue
            files[kind] += 1
            if kind in ("lua", "js", "ts") and size < 3_000_000:
                if kind == "lua" and is_encrypted(full):
                    encrypted += 1
                    continue
                with open(full, "rb") as f:
                    lines[kind] += f.read().count(b"\n") + 1
    biggest.sort(reverse=True)
    return {
        "files": dict(files), "lines": dict(lines), "encrypted_lua": encrypted,
        "stream_mb": round(stream_bytes / 1048576, 1), "stream_files": stream_files,
        "biggest_stream": [(round(s / 1048576, 1), p) for s, p in biggest[:3]],
    }


def risk_for(entry):
    """Grov endringsrisiko. Brukes bare til å sortere hva som må testes mest."""
    name = entry["name"].lower()
    core = ("ox_lib", "qbx_core", "ox_inventory", "ox_target", "oxmysql", "pma-voice", "illenium-appearance",
            "waveshield", "luxu_admin", "tgg-banking", "renewed-banking", "lb-tablet", "ps-dispatch")
    if any(c in name for c in core):
        return "høy (kjerne/avhengighet for mange)"
    if entry["escrow"]:
        return "kan ikke endres (escrow)"
    if entry["dependents"] >= 3:
        return "høy (%d ressurser avhenger av den)" % entry["dependents"]
    if name.startswith("shift") or name.startswith("sander"):
        return "middels (egen kode, kan testes på dev)"
    return "middels (tredjepart, oppdateringer overskriver endringer)"


def cmd_inventory(args):
    root = os.path.abspath(args.root)
    res_root = os.path.join(root, "resources")
    ensures, stops = read_cfg_starts(root)
    entries = []
    for path, manifest in find_resources(res_root):
        rel = os.path.relpath(path, res_root)
        parts = rel.split(os.sep)
        name = parts[-1]
        categories = [p for p in parts[:-1] if p.startswith("[")]
        man = parse_manifest(os.path.join(path, manifest))
        scan = scan_resource(path)
        escrow = os.path.exists(os.path.join(path, ".fxap"))
        entries.append({
            "name": name, "path": "resources/" + rel.replace(os.sep, "/"), "categories": categories,
            "manifest": manifest, "fx_version": man["fx_version"], "lua54": man["lua54"],
            # '/server:5181', '/onesync' o.l. er krav til serveren, ikke ressurser.
            "dependencies": sorted(set(d for d in man["dependencies"] if not d.startswith("/"))),
            "provides": man["provide"],
            "client_scripts": man["client_scripts"], "server_scripts": man["server_scripts"],
            "shared_scripts": man["shared_scripts"], "ui_page": man["ui_page"],
            "escrow": escrow, "escrow_ignore": man["escrow_ignore"],
            "state": start_state(name, categories, ensures, stops), **scan,
        })
    by_name = {e["name"]: e for e in entries}
    for e in entries:
        for p in e["provides"]:  # qbx_core: provide 'qb-core'
            by_name.setdefault(p, e)
    dependents = defaultdict(list)
    for e in entries:
        for d in e["dependencies"]:
            target = by_name.get(d)
            dependents[target["name"] if target else d].append(e["name"])
    # FXServer starter avhengigheter automatisk, også når server.cfg ikke nevner dem.
    changed = True
    while changed:
        changed = False
        for e in entries:
            if e["state"] != "startes":
                continue
            for d in e["dependencies"]:
                t = by_name.get(d)
                if t and t["state"] == "startes ikke":
                    t["state"] = "startes (som avhengighet)"
                    changed = True
        for e in entries:
            if e["state"] == "startes (som avhengighet)":
                e["state"] = "startes"
                e["auto_started"] = True
    for e in entries:
        e["dependents"] = len(dependents.get(e["name"], []))
        e["dependent_names"] = sorted(dependents.get(e["name"], []))
        e["missing_deps"] = [d for d in e["dependencies"] if d not in by_name]
        e["risk"] = risk_for(e)
        if e["escrow"]:
            e["source"] = "escrow: %d krypterte lua, åpne: %s" % (e["encrypted_lua"], ", ".join(e["escrow_ignore"][:6]) or "-")
        else:
            e["source"] = "åpen kildekode"
    entries.sort(key=lambda e: e["path"].lower())
    os.makedirs(args.out, exist_ok=True)
    with open(os.path.join(args.out, "inventory.json"), "w", encoding="utf-8") as f:
        json.dump(entries, f, ensure_ascii=False, indent=1)
    write_inventory_md(entries, os.path.join(args.out, "inventory.md"))
    started = [e for e in entries if e["state"] == "startes"]
    print("%d ressurser funnet, %d startes, %d escrow, %d med stream (%.0f MB)." % (
        len(entries), len(started), sum(e["escrow"] for e in entries),
        sum(1 for e in entries if e["stream_files"]), sum(e["stream_mb"] for e in entries)))


def write_inventory_md(entries, path):
    started = [e for e in entries if e["state"] == "startes"]
    out = ["# Ressursoversikt", "",
           "Generert av `tools/fivem-optimizer/fxopt.py inventory`. Statisk: sier ingenting om målt CPU-tid.", "",
           "- Ressurser funnet: %d" % len(entries),
           "- Startes av server.cfg: %d" % len(started),
           "- Escrow (.fxap): %d (av dem startes %d)" % (sum(e["escrow"] for e in entries), sum(e["escrow"] for e in started)),
           "- Streamet innhold i startede ressurser: %.0f MB i %d filer" % (
               sum(e["stream_mb"] for e in started), sum(e["stream_files"] for e in started)), ""]
    missing = [(e["name"], d) for e in started for d in e["missing_deps"]]
    if missing:
        out += ["## Avhengigheter som ikke finnes på disk", ""] + ["- %s → `%s`" % m for m in missing] + [""]
    out += ["## Største stream-ressurser (startes)", "", "| Ressurs | MB | Filer | Største fil |", "|---|---:|---:|---|"]
    for e in sorted(started, key=lambda e: -e["stream_mb"])[:25]:
        big = e["biggest_stream"][0] if e["biggest_stream"] else (0, "")
        out.append("| %s | %.0f | %d | %s (%.0f MB) |" % (e["name"], e["stream_mb"], e["stream_files"], big[1], big[0]))
    out += ["", "## Alle ressurser", "",
            "| Ressurs | Mappe | Status | Kilde | Lua-linjer | JS/TS-linjer | Stream MB | Avh. | Brukes av | Risiko |",
            "|---|---|---|---|---:|---:|---:|---|---:|---|"]
    for e in entries:
        out.append("| %s | %s | %s | %s | %d | %d | %.0f | %s | %d | %s |" % (
            e["name"], "/".join(e["categories"]) or "-", e["state"], "escrow" if e["escrow"] else "åpen",
            e["lines"].get("lua", 0), e["lines"].get("js", 0) + e["lines"].get("ts", 0), e["stream_mb"],
            ", ".join(e["dependencies"]) or "-", e["dependents"], e["risk"]))
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")


# ---------------------------------------------------------------------------
# logs
# ---------------------------------------------------------------------------
HITCH = re.compile(r"(server|sync|network) thread hitch warning: timer interval of (\d+) milliseconds")
SLOW = re.compile(r"\[\s*script:oxmysql\]\s*\[[^\]]*\]\s*(\S+) took ([\d.]+)ms to execute a query")
BOOT = re.compile(r"Server license key authentication succeeded|Started resource oxmysql")
PLAYER_LOADED = re.compile(r"has successfully loaded!")
RES_PREFIX = re.compile(r"^\[\s*(?:script:)?([^\]]+?)\s*\]\s*(.*)$")
ERROR = re.compile(r"SCRIPT ERROR|Error loading script|Couldn't start resource|failed to start", re.I)


def normalize(msg):
    msg = re.sub(r"\b\d+(\.\d+)?\b", "N", msg)
    return re.sub(r"\"[^\"]{0,80}\"", '"…"', msg)[:160]


def parse_log(path):
    """Deler loggen i oppstarter. Hitches i de første BOOT_WINDOW linjene etter en oppstart regnes som oppstart."""
    boots = []
    cur = None
    with open(path, encoding="utf-8", errors="replace") as f:
        lines = f.read().splitlines()
    for i, raw in enumerate(lines):
        line = raw.strip()
        if "Server license key authentication succeeded" in line:
            cur = {"line": i + 1, "boot_hitches": [], "run_hitches": [], "slow": [], "players": 0,
                   "first_player": None, "errors": Counter(), "repeats": Counter(), "markers": []}
            boots.append(cur)
            continue
        if cur is None:
            cur = {"line": 0, "boot_hitches": [], "run_hitches": [], "slow": [], "players": 0,
                   "first_player": None, "errors": Counter(), "repeats": Counter(), "markers": []}
            boots.append(cur)
        m = HITCH.search(line)
        if m:
            # Oppstart = før første spiller er lastet og innen 1400 linjer etter boot.
            in_boot = cur["first_player"] is None and (i + 1 - cur["line"]) < 1400
            (cur["boot_hitches"] if in_boot else cur["run_hitches"]).append(
                {"thread": m.group(1), "ms": int(m.group(2)), "after": last_resource_line(lines, i)})
            continue
        m = SLOW.search(line)
        if m:
            q = lines[i + 1].strip() if i + 1 < len(lines) else ""
            q = re.sub(r"^\[\s*script:oxmysql\]\s*", "", q)
            cur["slow"].append({"res": m.group(1), "ms": float(m.group(2)), "query": q[:140],
                                "during_boot": cur["first_player"] is None})
            continue
        if PLAYER_LOADED.search(line):
            cur["players"] += 1
            if cur["first_player"] is None:
                cur["first_player"] = i + 1
        if ERROR.search(line):
            cur["errors"][normalize(line)] += 1
        m = RES_PREFIX.match(line)
        if m and m.group(1) not in ("citizen-server-impl", "resources", "svadhesive"):
            cur["repeats"][m.group(1) + ": " + normalize(m.group(2))] += 1
    return boots


def last_resource_line(lines, i):
    """Nærmeste foregående logglinje fra et script (hint om hvem som holdt tråden)."""
    for j in range(i - 1, max(i - 8, -1), -1):
        m = RES_PREFIX.match(lines[j].strip())
        if m and m.group(1) not in ("citizen-server-impl",):
            return (m.group(1) + ": " + m.group(2))[:110]
    return ""


def cmd_logs(args):
    files = sorted(f for f in os.listdir(args.logs) if f.startswith("fxserver") and f.endswith(".log"))
    if args.since:
        files = [f for f in files if f == "fxserver.log" or f[9:19] >= args.since]
    result = {"files": [], "boots": 0}
    boot_ms, run_ms, slow_all, errors, repeats = [], [], [], Counter(), Counter()
    boot_hitch_after = Counter()
    run_hitch_after = Counter()
    for name in files:
        boots = parse_log(os.path.join(args.logs, name))
        real = [b for b in boots if b["line"] > 0]
        result["files"].append({"file": name, "boots": len(real)})
        result["boots"] += len(real)
        for b in boots:
            boot_ms += [h["ms"] for h in b["boot_hitches"] if h["thread"] == "server"]
            run_ms += [h["ms"] for h in b["run_hitches"] if h["thread"] == "server"]
            for h in b["boot_hitches"]:
                if h["ms"] >= 500:
                    boot_hitch_after[h["after"].split(":")[0]] += 1
            for h in b["run_hitches"]:
                run_hitch_after[h["after"].split(":")[0]] += 1
            slow_all += b["slow"]
            errors.update(b["errors"])
            repeats.update(b["repeats"])
    slow_by = defaultdict(list)
    for s in slow_all:
        slow_by[(s["res"], s["query"][:90], s["during_boot"])].append(s["ms"])
    result["hitch"] = {
        "boot_server_count": len(boot_ms), "boot_server_ms_total": sum(boot_ms),
        "boot_server_ms_max": max(boot_ms, default=0),
        "boot_server_ms_per_boot": round(sum(boot_ms) / max(result["boots"], 1)),
        "run_server_count": len(run_ms), "run_server_ms_total": sum(run_ms), "run_server_ms_max": max(run_ms, default=0),
        "boot_big_hitch_preceded_by": boot_hitch_after.most_common(10),
        "run_hitch_preceded_by": run_hitch_after.most_common(10),
    }
    result["slow_queries"] = sorted(
        [{"res": k[0], "query": k[1], "during_boot": k[2], "count": len(v), "max_ms": round(max(v)), "avg_ms": round(sum(v) / len(v))}
         for k, v in slow_by.items()], key=lambda r: -r["count"] * r["avg_ms"])
    result["errors"] = errors.most_common(25)
    result["repeated_lines"] = [r for r in repeats.most_common(40) if r[1] >= 20]
    if args.out:
        os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
        with open(args.out, "w", encoding="utf-8") as f:
            json.dump(result, f, ensure_ascii=False, indent=1)
    h = result["hitch"]
    print("Filer: %d, oppstarter: %d" % (len(files), result["boots"]))
    print("Hitch (server-tråd) under oppstart: %d stk, %d ms totalt, %d ms per oppstart, maks %d ms" % (
        h["boot_server_count"], h["boot_server_ms_total"], h["boot_server_ms_per_boot"], h["boot_server_ms_max"]))
    print("Hitch (server-tråd) under drift:    %d stk, %d ms totalt, maks %d ms" % (
        h["run_server_count"], h["run_server_ms_total"], h["run_server_ms_max"]))
    print("Store oppstart-hitches kom etter:", h["boot_big_hitch_preceded_by"][:5])
    print("Drift-hitches kom etter:", h["run_hitch_preceded_by"][:5])
    print("\nTrege spørringer (topp 10):")
    for r in result["slow_queries"][:10]:
        print("  %3dx %5d/%5d ms %-14s %s %s" % (r["count"], r["avg_ms"], r["max_ms"], r["res"],
                                                "[oppstart]" if r["during_boot"] else "[drift]   ", r["query"][:70]))
    print("\nFeil (topp 10):")
    for e, c in result["errors"][:10]:
        print("  %4dx %s" % (c, e[:120]))
    print("\nMest gjentatte logglinjer (topp 12):")
    for e, c in result["repeated_lines"][:12]:
        print("  %5dx %s" % (c, e[:120]))


def cmd_compare(args):
    with open(args.before, encoding="utf-8") as f:
        a = json.load(f)
    with open(args.after, encoding="utf-8") as f:
        b = json.load(f)
    print("%-32s %12s %12s" % ("", "før", "etter"))
    for key in ("boot_server_ms_per_boot", "boot_server_ms_max", "run_server_count", "run_server_ms_total", "run_server_ms_max"):
        print("%-32s %12s %12s" % (key, a["hitch"][key], b["hitch"][key]))
    print("%-32s %12s %12s" % ("oppstarter i grunnlaget", a["boots"], b["boots"]))
    sa = {(r["res"], r["query"]): r for r in a["slow_queries"]}
    sb = {(r["res"], r["query"]): r for r in b["slow_queries"]}
    print("\nTrege spørringer (antall før → etter):")
    for k in sorted(set(sa) | set(sb), key=lambda k: -(sa.get(k, {}).get("count", 0))):
        print("  %3s → %-3s %-14s %s" % (sa.get(k, {}).get("count", 0), sb.get(k, {}).get("count", 0), k[0], k[1][:70]))
    print("\nObs: tallene er bare sammenlignbare med samme antall spillere og oppstarter.")


# ---------------------------------------------------------------------------
# textures
# ---------------------------------------------------------------------------
# YTD = RSC7-ressurs, deflate-komprimert. Layout fra CodeWalker: TextureDictionary @0 har
# teksturpekerlisten @0x30 (u64 peker, u16 antall). Texture: navnepeker @0x28, Width u16 @0x50,
# Height u16 @0x52, Format u32 @0x58, mip-nivåer u8 @0x5D. Pekere 0x5xxxxxxx = systemdata.
TEX_FORMATS = {0x31545844: "DXT1", 0x33545844: "DXT3", 0x35545844: "DXT5", 0x31495441: "ATI1",
               0x32495441: "ATI2", 0x20374342: "BC7", 21: "A8R8G8B8", 22: "X8R8G8B8", 50: "L8", 28: "A8"}
TEX_BYTES_PER_PX = {"DXT1": 0.5, "ATI1": 0.5, "DXT3": 1, "DXT5": 1, "ATI2": 1, "BC7": 1,
                    "A8R8G8B8": 4, "X8R8G8B8": 4, "L8": 1, "A8": 1}
UNCOMPRESSED = ("A8R8G8B8", "X8R8G8B8")


def read_ytd(path):
    """[(navn, bredde, høyde, format, mips, MiB i minnet)] for hver tekstur i en .ytd."""
    with open(path, "rb") as f:
        raw = f.read()
    if raw[:4] != b"RSC7":
        raise ValueError("ikke RSC7")
    data = zlib.decompress(raw[16:], -15)

    def ptr(o):
        p = struct.unpack_from("<Q", data, o)[0]
        return p & 0x0FFFFFFF if (p >> 28) == 5 else None

    lst, count = ptr(0x30), struct.unpack_from("<H", data, 0x38)[0]
    out = []
    for i in range(count):
        t = ptr(lst + 8 * i)
        w, h = struct.unpack_from("<HH", data, t + 0x50)
        fmt = TEX_FORMATS.get(struct.unpack_from("<I", data, t + 0x58)[0], "ukjent")
        mips = data[t + 0x5D]
        name_at = ptr(t + 0x28)
        name = data[name_at:data.index(b"\0", name_at)].decode("latin1") if name_at is not None else "?"
        mib = w * h * TEX_BYTES_PER_PX.get(fmt, 4) * (4 / 3 if mips > 1 else 1) / 1048576
        out.append((name, w, h, fmt, mips, mib))
    return out


def cmd_textures(args):
    with open(args.inventory, encoding="utf-8") as f:
        inv = json.load(f)
    root = os.path.abspath(args.root)
    per = {}
    flagged = []
    for e in inv:
        if e["state"] != "startes" or not e["stream_files"]:
            continue
        base = os.path.join(root, e["path"])
        r = per.setdefault(e["name"], {"ytd": 0, "textures": 0, "uncompressed": 0, "over_max": 0,
                                       "mib": 0.0, "mib_saved_estimate": 0.0, "unreadable": 0})
        for dp, dn, fn in os.walk(base):
            if "stream" not in os.path.relpath(dp, base).lower().split(os.sep):
                continue
            for name in fn:
                if not name.lower().endswith(".ytd"):
                    continue
                full = os.path.join(dp, name)
                r["ytd"] += 1
                try:
                    texs = read_ytd(full)
                except Exception:
                    r["unreadable"] += 1
                    continue
                for tname, w, h, fmt, mips, mib in texs:
                    r["textures"] += 1
                    r["mib"] += mib
                    unc, big = fmt in UNCOMPRESSED, max(w, h) > args.max_px
                    if not (unc or big):
                        continue
                    # Anslag etter fiks: BC3/DXT5 (DXT1 forblir DXT1) og maks args.max_px på lengste side.
                    scale = min(1.0, args.max_px / max(w, h))
                    bpp = 0.5 if fmt in ("DXT1", "ATI1") else 1
                    after = (w * scale) * (h * scale) * bpp * (4 / 3) / 1048576
                    r["uncompressed"] += unc
                    r["over_max"] += big
                    r["mib_saved_estimate"] += max(mib - after, 0)
                    flagged.append({"resource": e["name"], "file": os.path.relpath(full, base).replace(os.sep, "/"),
                                    "texture": tname, "w": w, "h": h, "format": fmt, "mib": round(mib, 1),
                                    "mib_after": round(after, 1)})
    flagged.sort(key=lambda x: -(x["mib"] - x["mib_after"]))
    if args.out:
        with open(args.out, "w", encoding="utf-8") as f:
            json.dump({"max_px": args.max_px, "per_resource": per, "textures": flagged}, f, ensure_ascii=False, indent=0)
    print("%-38s %6s %6s %8s %7s %9s %11s" % ("ressurs", "ytd", "tex", "ukompr.", ">%d" % args.max_px, "MiB nå", "kan spares"))
    for k, r in sorted(per.items(), key=lambda kv: -kv[1]["mib_saved_estimate"])[:args.top]:
        if r["mib_saved_estimate"] < 1:
            continue
        print("%-38s %6d %6d %8d %7d %9.0f %11.0f" % (k, r["ytd"], r["textures"], r["uncompressed"], r["over_max"],
                                                      r["mib"], r["mib_saved_estimate"]))
    print("TOTALT: %d ukomprimerte, %d over %d px, anslått %.0f MiB mindre hvis alt var lastet samtidig. Uleselige ytd: %d" % (
        sum(r["uncompressed"] for r in per.values()), sum(r["over_max"] for r in per.values()), args.max_px,
        sum(r["mib_saved_estimate"] for r in per.values()), sum(r["unreadable"] for r in per.values())))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    i = sub.add_parser("inventory")
    i.add_argument("--root", default=".")
    i.add_argument("--out", default="tools/fivem-optimizer/out")
    l = sub.add_parser("logs")
    l.add_argument("--logs", required=True)
    l.add_argument("--since", help="YYYY-MM-DD, bare loggfiler fra og med denne datoen")
    l.add_argument("--out")
    c = sub.add_parser("compare")
    c.add_argument("before")
    c.add_argument("after")
    t = sub.add_parser("textures")
    t.add_argument("--root", default=".")
    t.add_argument("--inventory", default="tools/fivem-optimizer/out/inventory.json")
    t.add_argument("--max-px", type=int, default=2048)
    t.add_argument("--top", type=int, default=25)
    t.add_argument("--out")
    pr = sub.add_parser("profile", help="les FiveM profiler-JSON (profiler saveJSON)")
    pr.add_argument("trace")
    pr.add_argument("--diff", help="en eldre profiler-fil å sammenligne med")
    pr.add_argument("--top", type=int, default=25)
    pr.add_argument("--out", help="skriv analysen som JSON")
    li = sub.add_parser("lint", help="smale kodesjekker for kjente ytelsesfeil")
    li.add_argument("--root", default="resources")
    li.add_argument("--rule", action="append", help="bare denne regelen (kan gjentas)")
    li.add_argument("--out", help="skriv treffene som JSON")
    args = p.parse_args()
    {"inventory": cmd_inventory, "logs": cmd_logs, "compare": cmd_compare, "textures": cmd_textures,
     "profile": cmd_profile, "lint": cmd_lint}[args.cmd](args)


def cmd_profile(args):
    import fxprofile
    result = fxprofile.analyze(fxprofile.load(args.trace))
    if args.diff:
        print(fxprofile.diff(fxprofile.analyze(fxprofile.load(args.diff)), result, args.top))
    else:
        print(fxprofile.report(result, args.top))
    if args.out:
        with open(args.out, "w", encoding="utf-8") as f:
            json.dump(result, f, ensure_ascii=False, indent=1)


def cmd_lint(args):
    import fxlint
    hits = fxlint.lint(args.root, set(args.rule) if args.rule else None)
    root = os.path.abspath(args.root)
    for rule, res, path, line, msg in hits:
        print(f"[{rule}] {res}  {os.path.relpath(path, root)}:{line}  {msg}")
    counts = {}
    for h in hits:
        counts[h[0]] = counts.get(h[0], 0) + 1
    print("TOTALT: " + (", ".join(f"{k} {v}" for k, v in sorted(counts.items())) or "ingen treff"))
    if args.out:
        with open(args.out, "w", encoding="utf-8") as f:
            json.dump([dict(zip(("rule", "resource", "path", "line", "message"), h)) for h in hits], f, ensure_ascii=False, indent=1)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
