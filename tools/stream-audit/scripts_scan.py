"""
Statisk analyse av scripts og konfig som kan gi teksturtap / strømmeproblemer.
Brukes av audit.py. Returnerer en liste funn: {sev, res, rule, text, where}.
sev: 3 = høy, 2 = middels, 1 = lav/info
"""
import os
import re
from collections import defaultdict

SKIP_DIRS = {"node_modules", ".git", "web", "html", "ui", "dist", "server", "stream", "locales", "locale"}
MAX_FILE = 1_500_000

P = lambda s: re.compile(s)
FOCUS_SET = P(r"\b(SetFocusPosAndVel|SetFocusArea|SetFocusEntity)\s*\(")
FOCUS_CLEAR = P(r"\bClearFocus\s*\(")
LS_START = P(r"\bNewLoadSceneStart(Sphere)?\s*\(")
LS_STOP = P(r"\bNewLoadSceneStop\s*\(")
MODEL_REQ = P(r"\b(RequestModel|lib\.requestModel|requestModel\w*)\s*\(")
MODEL_REL = P(r"\bSetModelAsNoLongerNeeded\s*\(")
TXD_REQ = P(r"\b(RequestStreamedTextureDict|lib\.requestStreamedTextureDict)\s*\(")
TXD_REL = P(r"\bSetStreamedTextureDictAsNoLongerNeeded\s*\(")
ANIM_REQ = P(r"\b(RequestAnimDict|lib\.requestAnimDict)\s*\(")
ANIM_REL = P(r"\bRemoveAnimDict\s*\(")
DUI_NEW = P(r"\b(CreateDui|lib\.dui\.new)\s*\(")
DUI_DEL = P(r"\bDestroyDui\s*\(|:remove\s*\(")
SCALE_REQ = P(r"\bRequestScaleformMovie(Interactive)?\s*\(")
SCALE_REL = P(r"\bSetScaleformMovieAsNoLongerNeeded\s*\(")
PTFX_REQ = P(r"\b(RequestNamedPtfxAsset|lib\.requestNamedPtfxAsset)\s*\(")
PTFX_REL = P(r"\bRemoveNamedPtfxAsset\s*\(")
ENT_NEW = P(r"\b(CreateObject|CreateObjectNoOffset|CreatePed|CreateVehicle|CreatePedInsideVehicle|CreateRandomPed)\s*\(")
ENT_DEL = P(r"\b(DeleteEntity|DeleteObject|DeleteVehicle|DeletePed|SetEntityAsNoLongerNeeded)\s*\(")
IPL = P(r"\bRequestIpl\s*\(\s*['\"]([^'\"]+)['\"]")
POP = P(r"\b(SetPedPopulationBudget|SetVehiclePopulationBudget|SetReducePedModelBudget|SetReduceVehicleModelBudget|OverrideLodscaleThisFrame|SetFarDrawVehicles|SetDistantCarsEnabled|SetPedDensityMultiplierThisFrame|SetVehicleDensityMultiplierThisFrame|SetRandomVehicleDensityMultiplierThisFrame|SetParkedVehicleDensityMultiplierThisFrame)\s*\(")
FUNC_START = P(r"^\s*(?:local\s+)?function\s+([\w\.:]+)\s*\(|^\s*([\w\.]+)\s*=\s*function\s*\(")

HEAVY_IPL = re.compile(r"(carrier|yacht|cargoship|smboat|^h4_|prologue|^xm_|^xm3_|^sm_smugdlc|^gr_|^ch_|^reh_|^m24|^dlc_|bkr_biker|farm|lab_|aircraft|arena|^imp_|^ex_|^vw_|^tr_|^lr_|island|north_yankton)", re.I)


def active_lua(res_dir):
    for dp, dn, fn in os.walk(res_dir):
        dn[:] = [d for d in dn if d.lower() not in SKIP_DIRS]
        for f in fn:
            low = f.lower()
            if not low.endswith(".lua") or low.startswith("server") or "_server" in low or low.endswith("sv.lua"):
                continue
            p = os.path.join(dp, f)
            try:
                if os.path.getsize(p) > MAX_FILE:
                    continue
            except OSError:
                continue
            yield p


def strip(line):
    i = line.find("--")
    return line if i < 0 else line[:i]


def scan_resource(name, d, res_root):
    c = defaultdict(int)
    where = defaultdict(list)
    ipls = set()
    setter_only = []   # funksjoner som setter fokus uten å rydde
    for p in active_lua(d):
        try:
            lines = open(p, encoding="utf8", errors="ignore").read().splitlines()
        except OSError:
            continue
        rel = os.path.relpath(p, res_root).replace("\\", "/")
        cur = None
        cur_set = cur_clear = 0
        cur_line = 0
        for n, raw in enumerate(lines, 1):
            if len(raw) > 2000:
                continue
            line = strip(raw)
            m = FUNC_START.match(line)
            if m:
                if cur and cur_set and not cur_clear:
                    setter_only.append((rel, cur_line, cur))
                cur, cur_set, cur_clear, cur_line = (m.group(1) or m.group(2)), 0, 0, n
            is_def = bool(re.match(r"^\s*(local\s+)?function\b", line))
            for key, rx in (("focus_set", FOCUS_SET), ("focus_clear", FOCUS_CLEAR), ("ls_start", LS_START), ("ls_stop", LS_STOP),
                            ("model_req", MODEL_REQ), ("model_rel", MODEL_REL), ("txd_req", TXD_REQ), ("txd_rel", TXD_REL),
                            ("anim_req", ANIM_REQ), ("anim_rel", ANIM_REL), ("dui_new", DUI_NEW), ("dui_del", DUI_DEL),
                            ("scale_req", SCALE_REQ), ("scale_rel", SCALE_REL), ("ptfx_req", PTFX_REQ), ("ptfx_rel", PTFX_REL),
                            ("ent_new", ENT_NEW), ("ent_del", ENT_DEL), ("pop", POP)):
                if is_def and key.endswith("_req"):
                    continue
                if rx.search(line):
                    c[key] += 1
                    if len(where[key]) < 6:
                        where[key].append(f"{rel}:{n}")
                    if key == "focus_set":
                        cur_set += 1
                    elif key == "focus_clear":
                        cur_clear += 1
            for mm in IPL.finditer(line):
                ipls.add(mm.group(1))
        if cur and cur_set and not cur_clear:
            setter_only.append((rel, cur_line, cur))
    return c, where, ipls, setter_only


def finding(sev, res, rule, text, where=None):
    return {"sev": sev, "res": res, "rule": rule, "text": text, "where": where or []}


def run(active_resources, res_root, root):
    out = []
    ipl_by_res = {}
    for name, d, _ in active_resources:
        c, w, ipls, setter_only = scan_resource(name, d, res_root)

        fs, fc = c["focus_set"], c["focus_clear"]
        if fs and fc == 0:
            out.append(finding(3, name, "fokus-lekkasje", f"Setter strømmefokus {fs} sted(er) men kaller aldri ClearFocus(). Verden strømmer rundt det faste punktet i stedet for spilleren.", w["focus_set"]))
        elif fs > fc and setter_only:
            fn = ", ".join(f"{n} ({r}:{l})" for r, l, n in setter_only[:6])
            out.append(finding(2, name, "fokus-ubalanse", f"{fs} SetFocus* mot {fc} ClearFocus. Funksjoner som setter fokus uten å rydde selv (sjekk at ALLE veier etterpå ender i ClearFocus): {fn}", w["focus_set"]))
        if c["ls_start"] > c["ls_stop"]:
            out.append(finding(2 if c["ls_stop"] == 0 else 1, name, "loadscene-lekkasje", f"{c['ls_start']} NewLoadSceneStart mot {c['ls_stop']} NewLoadSceneStop. En aktiv load scene holder strømming låst på et punkt.", w["ls_start"]))

        def leak(req, rel, label, sev_none=2, min_diff=2):
            r, l = c[req], c[rel]
            if r - l >= min_diff or (r >= 1 and l == 0 and r >= min_diff):
                sev = sev_none if l == 0 else 1
                out.append(finding(sev, name, f"{label}-lekkasje", f"{r} forespørsler mot {l} frigjøringer ({label}).", w[req]))

        leak("model_req", "model_rel", "modell", 2, 2)
        leak("txd_req", "txd_rel", "teksturordbok", 2, 2)
        leak("scale_req", "scale_rel", "scaleform", 1, 2)
        leak("ptfx_req", "ptfx_rel", "ptfx", 1, 2)
        leak("anim_req", "anim_rel", "animasjon", 1, 4)
        if c["dui_new"] > c["dui_del"]:
            out.append(finding(2 if c["dui_del"] == 0 else 1, name, "dui-lekkasje", f"{c['dui_new']} CreateDui mot {c['dui_del']} DestroyDui. Hver DUI holder en nettleser-tekstur i GPU-minnet.", w["dui_new"]))
        if c["ent_new"] >= 3 and c["ent_del"] == 0:
            out.append(finding(1, name, "entitet-lekkasje", f"{c['ent_new']} Create*-kall og ingen Delete*. Entiteter (modeller) blir liggende.", w["ent_new"]))
        if c["pop"]:
            out.append(finding(1, name, "streaming-budsjett", f"Endrer population/LOD/budsjett ({c['pop']} kall).", w["pop"]))
        if ipls:
            heavy = sorted(i for i in ipls if HEAVY_IPL.search(i))
            ipl_by_res[name] = (ipls, heavy)

    for name, (ipls, heavy) in ipl_by_res.items():
        if len(ipls) >= 10 or heavy:
            out.append(finding(2 if heavy else 1, name, "ipl",
                               f"Laster {len(ipls)} IPL-er" + (f", derav tunge: {', '.join(heavy[:12])}" if heavy else "") +
                               ". Hver aktiv IPL holder kartdata/tekstur i minnet permanent."))

    # manifester
    repl, maps, itypes, apparel, vehmeta = [], [], 0, 0, 0
    for name, d, _ in active_resources:
        mf = os.path.join(d, "fxmanifest.lua")
        try:
            t = open(mf, encoding="utf8", errors="ignore").read()
        except OSError:
            continue
        if "replace_level_meta" in t:
            repl.append(name)
        if re.search(r"this_is_a_map\s+['\"]yes", t):
            maps.append(name)
        itypes += len(re.findall(r"DLC_ITYP_REQUEST", t))
        apparel += len(re.findall(r"SHOP_PED_APPAREL_META_FILE", t))
        vehmeta += len(re.findall(r"VEHICLE_METADATA_FILE", t))
    if len(repl) > 1:
        out.append(finding(2, ", ".join(repl), "replace_level_meta", f"{len(repl)} ressurser bruker replace_level_meta 'gta5'. Kun én kan gjelde; de andre sin innholdsliste overstyres. Bør være en eneste, oppdatert kopi."))
    out.append(finding(1, "(serveren)", "manifest-oversikt", f"{len(maps)} kart-ressurser (this_is_a_map), {itypes} ytyp-registreringer, {apparel} klespakke-metafiler, {vehmeta} kjøretøy-metafiler."))

    # kjøretøymodeller som er definert flere steder
    names = defaultdict(set)
    rx = re.compile(r"<modelName>\s*([^<\s]+)\s*</modelName>", re.I)
    for name, d, _ in active_resources:
        for dp, dn, fn in os.walk(d):
            dn[:] = [x for x in dn if x not in ("node_modules", ".git", "stream")]
            for f in fn:
                if f.lower() == "vehicles.meta":
                    try:
                        for m in rx.finditer(open(os.path.join(dp, f), encoding="utf8", errors="ignore").read()):
                            names[m.group(1).lower()].add(name)
                    except OSError:
                        pass
    dup = {k: v for k, v in names.items() if len(v) > 1}
    if dup:
        sample = ", ".join(f"{k} ({'/'.join(sorted(v))})" for k, v in list(dup.items())[:8])
        out.append(finding(2, "(biler)", "dupliserte-kjøretøy", f"{len(dup)} kjøretøymodeller er registrert i flere ressurser (konflikt). Eksempler: {sample}"))

    # server.cfg
    try:
        cfg = open(os.path.join(root, "server.cfg"), encoding="utf8", errors="ignore").read()
        odd = [k for k in ("sv_pedstreamdistance", "sv_vehiclestreamdistance", "resources_use_high_memory") if re.search(r"^\s*set[r]?\s+" + k + r"\b", cfg, re.M)]
        if odd:
            out.append(finding(1, "server.cfg", "ukjente-konvars", f"{', '.join(odd)} er ikke konvars jeg kjenner igjen fra FiveM-dokumentasjonen, og har sannsynligvis ingen effekt. Ikke noe som løser teksturtap."))
    except OSError:
        pass

    out.sort(key=lambda f: (-f["sev"], f["res"], f["rule"]))
    return out
