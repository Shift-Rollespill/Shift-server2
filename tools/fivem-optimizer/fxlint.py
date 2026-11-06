"""Smale kodesjekker for kjente ytelsesfeil i FiveM-ressurser. Kjører uten spillet.

Hver regel er laget for få, sikre treff (presisjon >= 80 % ved manuell sjekk, se
RAPPORT/PLAN), ikke for å finne alt. En bred «Wait(0)-teller» ga nesten bare falske treff.

Regler:
  nui-raf-loop      NUI: requestAnimationFrame som alltid planlegger seg selv på nytt
                    (ingen return/vilkår før kallet) -> tegner hvert bilde for alltid.
  nui-dead-action   Lua sender en NUI-melding som ingen fil i ressursens UI nevner.
  nui-cef-css       backdrop-filter / paint-order i NUI-CSS (feiltegnes i FiveM sin CEF).
  lua-frame-draw    while true-løkke med Wait(0) som tegner (Draw*) uten noe vilkår i løkka.
  lua-frame-pool    while true-løkke med Wait(0) som henter GetGamePool hvert bilde.
"""
import os
import re

SKIP_DIRS = {"node_modules", ".git", "stream", "__pycache__", ".vite"}
WEB_EXT = (".html", ".htm", ".js", ".mjs", ".jsx", ".ts", ".tsx", ".css", ".vue", ".svelte")
BUILD_DIRS = {"build", "dist", "out"}


def iter_files(root, exts):
    for dp, dn, fn in os.walk(root):
        dn[:] = [d for d in dn if d not in SKIP_DIRS]
        for f in fn:
            if f.lower().endswith(exts):
                yield os.path.join(dp, f)


def read(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def line_of(text, pos):
    return text.count("\n", 0, pos) + 1


def find_resources(root):
    found = {}
    for dp, dn, fn in os.walk(root):
        dn[:] = [d for d in dn if d not in SKIP_DIRS]
        if "fxmanifest.lua" in fn or "__resource.lua" in fn:
            found[dp] = os.path.basename(dp)
            dn[:] = [d for d in dn if d not in SKIP_DIRS]
    return found


def is_minified(text):
    return any(len(l) > 500 for l in text.splitlines()[:200])


# ---------------------------------------------------------------- JS-hjelpere
def strip_js(text):
    """Fjerner kommentarer og innholdet i strenger (beholder posisjoner og linjeskift)."""
    out, i, n = [], 0, len(text)
    while i < n:
        c, nxt = text[i], text[i + 1] if i + 1 < n else ""
        if c == "/" and nxt == "/":
            j = text.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif c == "/" and nxt == "*":
            j = text.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", text[i:j])); i = j
        elif c in "'\"`":
            j = i + 1
            while j < n and text[j] != c:
                j += 2 if text[j] == "\\" else 1
            out.append(c + re.sub(r"[^\n]", " ", text[i + 1:j]) + (c if j < n else "")); i = j + 1
        else:
            out.append(c); i += 1
    return "".join(out)


def rule_nui_raf_loop(path, text):
    if is_minified(text):
        return []
    code = strip_js(text)
    hits = []
    for m in re.finditer(r"requestAnimationFrame\(\s*([A-Za-z_$][\w$]*)\s*\)", code):
        name = m.group(1)
        # Funksjonen som kallet ligger i, og som det planlegger på nytt.
        defs = [d for d in re.finditer(r"(?:function\s+%s\s*\([^)]*\)\s*\{|(?:const|let|var)\s+%s\s*=\s*(?:function\s*)?\([^)]*\)\s*(?:=>\s*)?\{)" % (re.escape(name), re.escape(name)), code)
                if d.end() <= m.start()]
        if not defs:
            continue
        body_start = defs[-1].end()
        depth, ok_top = 1, True
        segment = code[body_start:m.start()]
        # Kallet må stå på øverste nivå i funksjonen (dybde 1), og ingen return på
        # øverste nivå før det (f.eks. «if (!on) return;»).
        for tok in re.finditer(r"[{}]|\breturn\b", segment):
            t = tok.group(0)
            if t == "{":
                depth += 1
            elif t == "}":
                depth -= 1
                if depth == 0:
                    ok_top = False
                    break
            elif depth == 1:
                ok_top = False
                break
        if not (ok_top and depth == 1):
            continue
        # Betinget i samme setning («raf = on ? requestAnimationFrame(f) : null», «on && ...»).
        stmt = re.split(r"[;{}]", code[body_start:m.start()])[-1]
        if re.search(r"\?|&&|\|\||\bif\b", stmt):
            continue
        # Har løkka en stoppvei (cancelAnimationFrame, f.eks. i en React-cleanup), kjører den
        # bare mens noe er åpent eller aktivt.
        if "cancelAnimationFrame" in code:
            continue
        hits.append((line_of(text, m.start()), f"requestAnimationFrame({name}) planlegger seg selv uten vilkår og stoppes aldri: tegner hvert bilde så lenge siden er lastet"))
    return hits


def rule_nui_cef_css(path, text):
    hits = []
    for m in re.finditer(r"(?<![\w-])(backdrop-filter|paint-order)\s*:", strip_js(text) if not path.lower().endswith((".css", ".html", ".htm")) else text):
        hits.append((line_of(text, m.start()), f"{m.group(1)} feiltegnes i FiveM sin CEF (se prosjektregel); bruk ren rgba / text-shadow"))
    return hits


# ---------------------------------------------------------------- Lua-hjelpere
def strip_lua(text):
    """Fjerner kommentarer og strenginnhold (beholder posisjoner/linjeskift)."""
    out, i, n = [], 0, len(text)
    while i < n:
        if text.startswith("--", i):
            lb = re.match(r"--\[(=*)\[", text[i:])
            if lb:
                close = "]" + lb.group(1) + "]"
                j = text.find(close, i)
                j = n if j < 0 else j + len(close)
            else:
                j = text.find("\n", i)
                j = n if j < 0 else j
            out.append(re.sub(r"[^\n]", " ", text[i:j])); i = j
            continue
        lb = re.match(r"\[(=*)\[", text[i:])
        if lb:
            close = "]" + lb.group(1) + "]"
            j = text.find(close, i)
            j = n if j < 0 else j + len(close)
            out.append('"' + re.sub(r"[^\n]", " ", text[i + 1:j - 1]) + '"'); i = j
            continue
        c = text[i]
        if c in "'\"":
            j = i + 1
            while j < n and text[j] != c and text[j] != "\n":
                j += 2 if text[j] == "\\" else 1
            out.append(c + " " * (j - i - 1) + (c if j < n else "")); i = j + 1
            continue
        out.append(c); i += 1
    return "".join(out)


TOKEN_RE = re.compile(r"\b(function|do|if|repeat|end|until|while|Wait|Citizen\.Wait)\b|[()]")


def lua_loops(code):
    """[(start, end, body)] for hver «while true do ... end»."""
    loops = []
    for m in re.finditer(r"\bwhile\s+true\s+do\b", code):
        depth, i = 1, m.end()
        for t in re.finditer(r"\b(function|do|if|repeat|end|until)\b", code[i:]):
            w = t.group(1)
            if w in ("function", "do", "if", "repeat"):
                depth += 1
            else:
                depth -= 1
            if depth == 0:
                loops.append((m.start(), i + t.start(), code[i:i + t.start()]))
                break
    return loops


def top_level_wait0(body):
    """Har løkka Wait(0)/Wait() på øverste nivå (alltid, hvert bilde)?"""
    depth = 0
    for t in re.finditer(r"\b(function|do|if|repeat|end|until)\b|\b(?:Citizen\.)?Wait\s*\(\s*(0|)\s*\)", body):
        w = t.group(1)
        if w in ("function", "do", "if", "repeat"):
            depth += 1
        elif w in ("end", "until"):
            depth -= 1
        elif w is None and depth == 0:
            return True
    return False


def rule_lua_frame(path, text):
    code = strip_lua(text)
    hits = []
    for start, end, body in lua_loops(code):
        if not top_level_wait0(body):
            continue
        has_if = re.search(r"\bif\b", body) is not None
        draws = re.findall(r"\b(DrawMarker|DrawText3D|DrawText|DrawRect|DrawSprite|DrawLine|DrawPoly|DrawLightWithRange)\b", body)
        if draws and not has_if:
            hits.append(("lua-frame-draw", line_of(text, start), f"tegner ({', '.join(sorted(set(draws)))}) hvert bilde uten noe vilkår i løkka (ingen avstand/tilstand)"))
        if re.search(r"\bGetGamePool\b", body):
            hits.append(("lua-frame-pool", line_of(text, start), "GetGamePool hvert bilde (hele entity-listen kopieres per bilde)"))
    return hits


# ---------------------------------------------------------------- NUI-meldinger
SEND_RES = [
    re.compile(r"\bSendNUIMessage\s*\(\s*\{[^{}]*?\b(?:action|type)\s*=\s*(['\"])([\w:.\-]+)\1", re.S),
    re.compile(r"\b\w*[Ss]end\w*(?:NUI|Nui|React|UI|Ui)\w*(?:Message|Msg)\s*\(\s*(['\"])([\w:.\-]+)\1"),
]


def served_ui_files(res_path, manifest):
    """Filene NUI-siden faktisk laster: ui_page og det den henter (script src / link href),
    og det de igjen importerer. Gamle bundler som ligger igjen i mappa teller ikke."""
    m = re.search(r"\bui_page\s*\(?\s*['\"]([^'\"]+)['\"]", manifest)
    if not m or m.group(1).startswith(("http://", "https://")):
        return None
    start = os.path.normpath(os.path.join(res_path, m.group(1)))
    seen, queue = [], [start]
    while queue:
        path = queue.pop()
        if path in seen or not os.path.isfile(path):
            continue
        seen.append(path)
        text = read(path)
        base = os.path.dirname(path)
        refs = re.findall(r"""(?:src|href)\s*=\s*['"]([^'"#?]+)""", text) + \
            re.findall(r"""(?:import|from)\s*\(?\s*['"](\.{1,2}/[^'"]+)['"]""", text)
        for ref in refs:
            if ref.startswith(("http:", "https:", "data:", "//", "nui:", "cfx-nui")):
                continue
            ref = ref.lstrip("/") if ref.startswith("/") else ref
            target = os.path.normpath(os.path.join(res_path if ref.startswith(("web/", "html/")) else base, ref))
            if target.lower().endswith(WEB_EXT):
                queue.append(target)
    return seen


def rule_nui_dead_action(res_path):
    manifest = read(os.path.join(res_path, "fxmanifest.lua")) or read(os.path.join(res_path, "__resource.lua"))
    files = served_ui_files(res_path, manifest)
    if not files:
        return []
    web_text = "\n".join(read(p) for p in files)
    if not web_text:
        return []
    hits = []
    seen = set()
    for lua in iter_files(res_path, (".lua",)):
        if os.sep + "tests" + os.sep in lua:
            continue
        text = read(lua)
        code_mask = strip_lua(text)
        for rx in SEND_RES:
            for m in rx.finditer(text):
                if code_mask[m.start()] == " ":  # i en kommentar
                    continue
                action = m.group(2)
                if action in seen:
                    continue
                # Nevnt i UI-et: som streng, som navn (f.eks. Vue-metode «ON_MESSAGE(...)» med
                # this[type]-oppslag), eller som starten på et dynamisk navn («setVisible${navn}»).
                if re.search(r"(?<![\w$])" + re.escape(action) + r"(?![\w$])", web_text):
                    continue
                if any(re.search(re.escape(action[:k]) + r"(?:\$\{|['\"`]\s*\+)", web_text) for k in range(4, len(action))):
                    continue
                seen.add(action)
                hits.append((lua, line_of(text, m.start()), f"NUI-meldingen '{action}' sendes, men ingen UI-fil i ressursen nevner den (ingen mottaker)"))
    return hits


# ---------------------------------------------------------------- kjøring
def lint(root, only=None):
    results = []
    resources = find_resources(root)
    for res_path, res in sorted(resources.items()):
        if os.path.exists(os.path.join(res_path, ".fxap")):
            continue  # escrow: koden kan ikke leses
        for path in iter_files(res_path, WEB_EXT):
            parts = set(os.path.normpath(path).split(os.sep))
            text = read(path)
            if path.lower().endswith((".js", ".mjs", ".jsx", ".ts", ".tsx", ".html", ".htm")):
                for line, msg in rule_nui_raf_loop(path, text):
                    results.append(("nui-raf-loop", res, path, line, msg))
            if not (parts & BUILD_DIRS) or not os.path.isdir(os.path.join(res_path, "web", "src")):
                for line, msg in rule_nui_cef_css(path, text):
                    results.append(("nui-cef-css", res, path, line, msg))
        for path in iter_files(res_path, (".lua",)):
            if os.sep + "tests" + os.sep in path:
                continue
            for rule, line, msg in rule_lua_frame(path, read(path)):
                results.append((rule, res, path, line, msg))
        for path, line, msg in rule_nui_dead_action(res_path):
            results.append(("nui-dead-action", res, path, line, msg))
    results = [r for r in results if r[0] in (only or DEFAULT_RULES)]
    return results


# Presisjonssjekk 2026-10-27 på hele dev (treffene lest for hånd):
#   nui-dead-action  5/5 ekte (shift_hud x3, shift_multikarakter, illenium-appearance)
#   nui-raf-loop     finner /me-feilen; 0 falske på dev etter ternær/cancel-unntak (før: 0/5)
#   nui-cef-css      15 treff, alle reelle brudd på prosjektregelen (visuelt, ikke FPS)
#   lua-frame-draw   0/2 (debug-løkke bak if DevModeStatus) -> bare med --rule
#   lua-frame-pool   0 treff, ikke validert -> bare med --rule
DEFAULT_RULES = {"nui-dead-action", "nui-raf-loop", "nui-cef-css"}
