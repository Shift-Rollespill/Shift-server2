"""Leser FiveM sin profiler-fil (`profiler saveJSON`, Chrome trace) og gir tid per ressurs og tråd.

Formatet (citizen-scripting-core/src/Profiler.cpp, ConvertToJSON):
  - "BeginFrame" (ph=I) for hver tick/bilde.
  - B/E-par per tid for hver gang en ressurs kjører: navn "<årsak> (<ressurs>)", der årsak er
    "tick" eller "event:<eventnavn>".
  - B/E-par for scopes inne i ressursen, bl.a. Lua-tråder: "thread <fil>[<første>..<siste>]".
  - ts i mikrosekunder.
Egen tid (self) = varighet minus tiden i scopes under. Ressurstid = egen tid i ressursens
scope + alle scopes under den (inkludert), som resmon sin «CPU msec».
"""
import json
import re
from collections import defaultdict

RESOURCE_RE = re.compile(r"^(?P<cause>.+) \((?P<res>[^()]+)\)$")


def load(path):
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    return data["traceEvents"] if isinstance(data, dict) else data


def analyze(events):
    """Returnerer {frames, resources: {res: {ms, perFrameMs, causes{}, threads{}}}}."""
    frames = sum(1 for e in events if e.get("name") == "BeginFrame")
    stacks = defaultdict(list)  # tid -> [ {name, ts, child, res} ]
    res_total = defaultdict(float)
    res_causes = defaultdict(lambda: defaultdict(float))
    res_threads = defaultdict(lambda: defaultdict(float))
    unmatched = 0

    for e in sorted((e for e in events if e.get("ph") in ("B", "E")), key=lambda e: (e["ts"], 0 if e["ph"] == "E" else 1)):
        tid = e.get("tid")
        stack = stacks[tid]
        if e["ph"] == "B":
            m = RESOURCE_RE.match(e.get("name", ""))
            res = m.group("res") if m else (stack[-1]["res"] if stack else None)
            stack.append({"name": e.get("name", ""), "ts": e["ts"], "child": 0.0, "other": 0.0, "res": res,
                          "isres": bool(m), "cause": m.group("cause") if m else None})
            continue
        if not stack:
            unmatched += 1
            continue
        top = stack.pop()
        dur = max(0.0, e["ts"] - top["ts"])
        self_us = max(0.0, dur - top["child"])
        if stack:
            parent = stack[-1]
            parent["child"] += dur
            # Tid i en ANNEN ressurs (f.eks. et export-kall) skal ikke telle på forelderen,
            # samme som resmon sin egen tid.
            parent["other"] += top["other"] + (dur if top["isres"] and top["res"] != parent["res"] else 0.0)
        if top["res"]:
            if top["isres"]:
                parent_is_same = stack and stack[-1]["res"] == top["res"]
                own = max(0.0, dur - top["other"])
                if not parent_is_same:
                    res_total[top["res"]] += own
                res_causes[top["res"]][top["cause"]] += own
            else:
                res_threads[top["res"]][top["name"]] += self_us

    out = {}
    for res, us in res_total.items():
        ms = us / 1000.0
        out[res] = {
            "ms": round(ms, 3),
            "perFrameMs": round(ms / frames, 4) if frames else None,
            "causes": {k: round(v / 1000.0, 3) for k, v in sorted(res_causes[res].items(), key=lambda kv: -kv[1])},
            "threads": {k: round(v / 1000.0, 3) for k, v in sorted(res_threads[res].items(), key=lambda kv: -kv[1])},
        }
    return {"frames": frames, "unmatched": unmatched, "resources": out}


def thread_location(name):
    """'thread @shift_hud/client/client.lua[752..771]' -> 'client/client.lua:752-771'."""
    m = re.match(r"^thread (?:@[^/]+/)?(?P<file>.+)\[(?P<a>\d+)\.\.(?P<b>\d+)\]$", name)
    return f"{m.group('file')}:{m.group('a')}-{m.group('b')}" if m else name


def report(result, top=25):
    lines = [f"{result['frames']} bilder/ticks i opptaket" + (f", {result['unmatched']} umatchede slutt-hendelser" if result["unmatched"] else ""),
             f"{'ressurs':34} {'ms/bilde':>9} {'totalt ms':>10}  tyngste tråd / årsak"]
    ranked = sorted(result["resources"].items(), key=lambda kv: -kv[1]["ms"])[:top]
    for res, r in ranked:
        thread = next(iter(r["threads"].items()), None)
        cause = next(iter(r["causes"].items()), None)
        hint = f"{thread_location(thread[0])} ({thread[1]:.2f} ms)" if thread else (f"{cause[0]} ({cause[1]:.2f} ms)" if cause else "")
        per = f"{r['perFrameMs']:.3f}" if r["perFrameMs"] is not None else "–"
        lines.append(f"{res:34} {per:>9} {r['ms']:>10.2f}  {hint}")
    return "\n".join(lines)


def diff(before, after, top=25):
    """Forskjell i ms/bilde per ressurs (etter - før)."""
    names = set(before["resources"]) | set(after["resources"])
    rows = []
    for n in names:
        a = (before["resources"].get(n) or {}).get("perFrameMs") or 0.0
        b = (after["resources"].get(n) or {}).get("perFrameMs") or 0.0
        rows.append((b - a, n, a, b))
    rows.sort()
    lines = [f"{'ressurs':34} {'før':>9} {'etter':>9} {'endring':>9}  (ms/bilde)"]
    for d, n, a, b in rows[:top]:
        lines.append(f"{n:34} {a:>9.3f} {b:>9.3f} {d:>+9.3f}")
    return "\n".join(lines)
