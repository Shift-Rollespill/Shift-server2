"""Tester for fxprofile (profiler-JSON) og fxlint (kodesjekker). Kjør:
    py -m unittest discover -s tools/fivem-optimizer/tests -v
"""
import json
import os
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import fxlint  # noqa: E402
import fxprofile  # noqa: E402


def frame(ts):
    return {"name": "BeginFrame", "ph": "I", "ts": ts, "tid": 1}


def B(name, ts, tid=2):
    return {"name": name, "ph": "B", "ts": ts, "tid": tid}


def E(name, ts, tid=2):
    return {"name": name, "ph": "E", "ts": ts, "tid": tid}


class ProfileTests(unittest.TestCase):
    def test_empty(self):
        r = fxprofile.analyze([])
        self.assertEqual(r["frames"], 0)
        self.assertEqual(r["resources"], {})

    def test_one_resource_per_frame(self):
        # 4 bilder, shift_hud bruker 500 µs hvert bilde i en tråd.
        ev = []
        for i in range(4):
            t = i * 16000
            ev += [frame(t), B("tick (shift_hud)", t + 100), B("thread @shift_hud/client/client.lua[752..771]", t + 120),
                   E("thread @shift_hud/client/client.lua[752..771]", t + 600), E("tick (shift_hud)", t + 600)]
        r = fxprofile.analyze(ev)
        hud = r["resources"]["shift_hud"]
        self.assertEqual(r["frames"], 4)
        self.assertAlmostEqual(hud["perFrameMs"], 0.5, places=3)
        self.assertAlmostEqual(hud["threads"]["thread @shift_hud/client/client.lua[752..771]"], 4 * 0.48, places=3)
        self.assertEqual(fxprofile.thread_location("thread @shift_hud/client/client.lua[752..771]"), "client/client.lua:752-771")

    def test_nested_other_resource_not_double_counted(self):
        # ox_target sin tick kaller et export i qbx_core (300 µs). ox_target skal få 700, qbx_core 300.
        ev = [frame(0), B("tick (ox_target)", 0), B("event:x (qbx_core)", 100), E("event:x (qbx_core)", 400),
              E("tick (ox_target)", 1000)]
        r = fxprofile.analyze(ev)["resources"]
        self.assertAlmostEqual(r["ox_target"]["ms"], 0.7, places=3)
        self.assertAlmostEqual(r["qbx_core"]["ms"], 0.3, places=3)

    def test_unmatched_end_counted(self):
        r = fxprofile.analyze([E("tick (a)", 10)])
        self.assertEqual(r["unmatched"], 1)

    def test_load_file_and_diff(self):
        ev = [frame(0), B("tick (a)", 0), E("tick (a)", 1000)]
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "t.json")
            with open(p, "w", encoding="utf-8") as f:
                json.dump({"traceEvents": ev}, f)
            before = fxprofile.analyze(fxprofile.load(p))
        after = fxprofile.analyze([frame(0), B("tick (a)", 0), E("tick (a)", 400)])
        text = fxprofile.diff(before, after)
        self.assertIn("-0.600", text)


def make_resource(root, name, manifest, files):
    path = os.path.join(root, name)
    for rel, content in files.items():
        full = os.path.join(path, rel)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        with open(full, "w", encoding="utf-8") as f:
            f.write(content)
    with open(os.path.join(path, "fxmanifest.lua"), "w", encoding="utf-8") as f:
        f.write(manifest)


RAF_ENDLESS = "<script>function frame(){ var x = 1; for (var k in o) { if (a) { continue; } } requestAnimationFrame(frame); }</script>"
RAF_GATED_RETURN = "<script>function frame(){ if (!on) return; requestAnimationFrame(frame); }</script>"
RAF_TERNARY = "<script>function loop(t){ draw(); raf = running ? requestAnimationFrame(loop) : null; }</script>"
RAF_CANCEL = "<script>const tick = () => { requestAnimationFrame(tick) }; window.stop = () => cancelAnimationFrame(id)</script>"
RAF_NESTED = "<script>function frame(){ for (var any in items) { requestAnimationFrame(frame); return; } running = false; }</script>"


class LintTests(unittest.TestCase):
    def lint(self, files, manifest="fx_version 'cerulean'\nui_page 'html/index.html'\n", rules=None):
        with tempfile.TemporaryDirectory() as d:
            make_resource(d, "res", manifest, files)
            return fxlint.lint(d, set(rules) if rules else None)

    def rules(self, hits):
        return sorted(h[0] for h in hits)

    def test_raf_endless_flagged(self):
        self.assertEqual(self.rules(self.lint({"html/index.html": RAF_ENDLESS})), ["nui-raf-loop"])

    def test_raf_gated_variants_not_flagged(self):
        for src in (RAF_GATED_RETURN, RAF_TERNARY, RAF_CANCEL, RAF_NESTED):
            with self.subTest(src=src[:40]):
                self.assertEqual(self.lint({"html/index.html": src}), [])

    def test_raf_ignores_comments_and_minified(self):
        commented = "<script>function frame(){ /* requestAnimationFrame(frame) */ }</script>"
        self.assertEqual(self.lint({"html/index.html": commented}), [])
        minified = "x" * 600 + "\n" + RAF_ENDLESS
        self.assertEqual(self.lint({"html/index.html": minified}), [])

    def test_dead_action(self):
        files = {
            "html/index.html": "<script src='app.js'></script>",
            "html/app.js": "window.addEventListener('message', e => { if (e.data.action === 'show') {} })",
            "client.lua": "SendNUIMessage({ action = 'show' })\nSendNUIMessage({ action = 'ghost' })\n-- SendNUIMessage({ action = 'kommentar' })",
        }
        hits = self.lint(files)
        self.assertEqual([h[4].split("'")[1] for h in hits if h[0] == "nui-dead-action"], ["ghost"])

    def test_dead_action_only_counts_served_bundle(self):
        files = {
            "web/build/index.html": "<script type='module' src='./assets/new.js'></script>",
            "web/build/assets/new.js": "on('A')",
            "web/build/assets/old.js": "on('ROUTE')",  # gammel bundle som ikke lastes
            "client.lua": "SendReactMessage('ROUTE', {})\nSendReactMessage('A', {})",
        }
        hits = self.lint(files, manifest="ui_page 'web/build/index.html'\n")
        self.assertEqual([h[4].split("'")[1] for h in hits], ["ROUTE"])

    def test_dead_action_dynamic_and_identifier(self):
        files = {
            "html/index.html": "<script src='a.js'></script>",
            "html/a.js": "useNuiEvent(`setVisible${name}`); methods: { ON_OPEN() {} }",
            "client.lua": "SendNUIMessage({ action = 'setVisibleTimer' })\nSendNUIMessage({ type = 'ON_OPEN' })",
        }
        self.assertEqual(self.lint(files), [])

    def test_no_ui_page_no_dead_action(self):
        self.assertEqual(self.lint({"client.lua": "SendNUIMessage({ action = 'x' })"}, manifest="fx_version 'cerulean'\n"), [])

    def test_cef_css(self):
        hits = self.lint({"html/index.html": "<style>.a{backdrop-filter: blur(4px)} .b{paint-order: stroke}</style>"})
        self.assertEqual(self.rules(hits), ["nui-cef-css", "nui-cef-css"])

    def test_lua_rules_off_by_default_and_opt_in(self):
        lua = "CreateThread(function()\n  while true do\n    DrawMarker(1)\n    local p = GetGamePool('CPed')\n    Wait(0)\n  end\nend)\n"
        self.assertEqual(self.lint({"client.lua": lua}, manifest="fx_version 'cerulean'\n"), [])
        hits = self.lint({"client.lua": lua}, manifest="fx_version 'cerulean'\n", rules=["lua-frame-draw", "lua-frame-pool"])
        self.assertEqual(self.rules(hits), ["lua-frame-draw", "lua-frame-pool"])

    def test_lua_gated_loop_not_flagged(self):
        lua = "CreateThread(function()\n  while true do\n    if near then DrawMarker(1) end\n    Wait(0)\n  end\nend)\n" \
              "CreateThread(function()\n  while true do\n    DrawMarker(1)\n    Wait(500)\n  end\nend)\n"
        self.assertEqual(self.lint({"client.lua": lua}, manifest="fx_version 'cerulean'\n", rules=["lua-frame-draw"]), [])

    def test_escrow_skipped(self):
        with tempfile.TemporaryDirectory() as d:
            make_resource(d, "res", "ui_page 'html/index.html'\n", {"html/index.html": RAF_ENDLESS, ".fxap": "x"})
            self.assertEqual(fxlint.lint(d), [])


class ShimInjectorTests(unittest.TestCase):
    def test_add_remove_roundtrip_and_escrow(self):
        import perflab_shim
        with tempfile.TemporaryDirectory() as d:
            make_resource(d, "vanlig", "fx_version 'cerulean'\nclient_script 'c.lua'\n", {"c.lua": ""})
            make_resource(d, "betalt", "fx_version 'cerulean'\n", {".fxap": "x"})
            perflab_shim.BACKUP = os.path.join(d, "_backup")
            perflab_shim.DEV_RESOURCES = d
            mf = os.path.join(d, "vanlig", "fxmanifest.lua")
            original = open(mf, encoding="utf-8").read()
            self.assertEqual(perflab_shim.main(["add", "vanlig", "betalt", "--root", d]), 0)
            text = open(mf, encoding="utf-8").read()
            self.assertTrue(text.startswith(perflab_shim.LINE))
            self.assertNotIn("perflab-shim", open(os.path.join(d, "betalt", "fxmanifest.lua"), encoding="utf-8").read())
            perflab_shim.main(["add", "vanlig", "--root", d])  # to ganger = fortsatt én linje
            self.assertEqual(open(mf, encoding="utf-8").read().count("perflab-shim"), 1)
            perflab_shim.main(["remove", "--all", "--root", d])
            self.assertEqual(open(mf, encoding="utf-8").read(), original)

    def test_refuses_prod(self):
        import perflab_shim
        self.assertEqual(perflab_shim.main(["status", "--root", r"C:\Shift\prod\resources"]), 2)


if __name__ == "__main__":
    unittest.main()
