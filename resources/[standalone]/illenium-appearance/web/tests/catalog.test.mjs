import test from "node:test";
import assert from "node:assert/strict";
import {
  availableTabs,
  allowedSlot,
  cycleTab,
  photoCandidates,
  range,
  slotState,
} from "../src/catalog.js";
import en from "../src/locales/en.js";
import nb from "../src/locales/nb.js";
test("Norwegian covers every English UI key", () =>
  assert.deepEqual(Object.keys(nb).sort(), Object.keys(en).sort()));
test("Q/E wraps through permitted sections, skips unavailable surgery in clothing shops", () => {
  const sections = availableTabs({
    components: true,
    props: true,
    tattoos: true,
  });
  assert.deepEqual(sections, ["apparel", "other", "tattoos"]);
  assert.equal(cycleTab("apparel", -1, sections), "tattoos");
  assert.equal(cycleTab("apparel", 1, sections), "other");
  assert.equal(cycleTab("tattoos", 1, sections), "apparel");
});
test("blacklists, disabled slots and tracker restriction are respected", () => {
  assert.deepEqual(range({ min: -1, max: 3 }, [1, 3]), [-1, 0, 2]);
  assert.equal(
    allowedSlot("scarfAndChains", { components: true, hasTracker: true }),
    false,
  );
  assert.equal(
    allowedSlot("jackets", {
      components: true,
      componentConfig: { jackets: false },
    }),
    false,
  );
  assert.equal(allowedSlot("hats", { components: true, props: false }), false);
});
test("photos use actual AutoShot zero texture naming and never substitute wrong colored items", () => {
  assert.deepEqual(photoCandidates("/shots", "male", "component", 11, 5, 0), [
    "/shots/male/11/5.png",
    "/shots/male/11/5_0.png",
  ]);
  assert.deepEqual(photoCandidates("/shots", "female", "prop", 0, 8, 3), [
    "/shots/female/prop_0/8_3.png",
  ]);
  assert.deepEqual(
    photoCandidates("/shots", "female", "tattoo", "ZONE_TORSO", "TAT_1"),
    ["/shots/female/tattoo_art_ZONE_TORSO/TAT_1.png"],
  );
  assert.deepEqual(photoCandidates("/shots", "male", "prop", 0, -1), []);
});
test("slot lookup uses ids instead of array indices", () => {
  const value = { prop_id: 7, drawable: 2, texture: 1 };
  const s = slotState(
    "bracelets",
    { props: [value] },
    { props: [{ prop_id: 7, drawable: { min: -1, max: 4 } }] },
  );
  assert.equal(s.value, value);
  assert.equal(s.id, 7);
  assert.equal(s.kind, "prop");
});

// Translation coverage is a contract: switching locale requires no UI changes.
