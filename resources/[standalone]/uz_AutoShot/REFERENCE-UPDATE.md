# Reference update — 9 September 2026

## Current behavior

- React catalog: separate Face, Skin and Variation sections, parent A/B selectors,
  inline three-column portraits, eye cards, overlay cards and retained opacity/color
  controls. Clothing textures stay grouped under the drawable and remain free.
- Wide confirmation dialog and a processing overlay during confirmed transactions.
- Photo capture uses the intact supporting ped. Head categories share a 25-degree
  front camera anchored to the head bone; hand categories frame a hand bone.
  The processor makes the supporting head/skin gray while preserving item colors.
  This is compositing, **not a standalone head/hand model**. No such models were
  found in the workspace. Camera framing and compositing still need an in-game review.
- The appearance catalog reads `tattoo_art_ZONE_*` only. Old photographs of tattooed
  body parts are never used as a fallback.
- Five male hairstyle names were assigned after inspecting the existing images.
  Other items use their category and drawable ID until images can be reviewed.

## First in-game review

Restart `uz_AutoShot` and `illenium-appearance` outside an active photo session.
Open `/appearancephotos`:

1. **Capture reference samples**: fourteen images covering both genders, with hair,
   mask, top, shoes, gloves, glasses and eyebrows. These replace the corresponding
   existing sample filenames; other images are untouched.
2. **Capture original tattoo artwork**: currently a single test mapping for
   `MP_Buis_M_Back_000` / Makin' Paper. It tries the YTD dictionary
   `mp_bus_tat_m_003` and same-named texture. The YTD path was confirmed from the
   [public Forge record](https://forge.plebmasters.de/decorations/MjM0OTIwOTQ1Nw).
   The internal texture name is a candidate checked by the client at runtime,
   not verified against a local GTA installation. Failure gives an explicit error.
3. **Capture eye colors**: actual in-game closeups of the eye colors and lenses.
   Eye camera alignment and blink artifacts also need in-game review.

Inspect these samples before starting the full clothing library. The new images
cannot be generated or visually verified on this server workspace without a GTA client.

## Original tattoo artwork

`client/flat_art.lua` renders a mapped game texture over black and white backgrounds.
`recoverSprite` reconstructs alpha and preserves black, white and colored ink.
Empty renders are rejected before overwriting an existing image. Captures use the
existing bounded, acknowledged upload transport and studio protection/cleanup.

Extend `Customize.TattooTextures` with **verified** dictionary/texture pairs keyed
by the exact tattoo hash name. Missing mappings are counted and reported; no dummy
art or photographed skin is substituted. One mapped trial is not the complete library.

Alternatively import original transparent PNGs:

```text
node server/import_tattoo_art.js "C:/path/to/exported-textures" [mapping.json]
```

The importer matches filenames to the tattoo ID or male/female hash, supports an
explicit JSON filename map, validates transparency and writes an import report.
Use separate hash mappings if the male and female artwork differs.

Pleb Masters' public previews were inspected. They have a blue background and
watermarks; several displayed names also led to hair textures. The user explicitly
chose clean original artwork, so none of those images are included or hotlinked.
Do not assume a matching display name proves the image is the correct tattoo.

## Still to resolve

- Complete and verify the original tattoo texture mappings (869 catalog entries).
- Verify sample framing, gray skin, clothing isolation and eye closeups in-game.
- Generate the remaining library and review the images before assigning names.
- Body Type currently uses male/female freemode models; Medium/Large needs actual
  matching models. The question about available body models is still unanswered.
- Character Presets currently lists permitted character models; reference-specific
  custom character presets/body models have not been supplied.

## Verification

React production build passed; 29 logic tests passed. The browser suite's 19 cases
passed across the main run and the corrected accessibility-case rerun. Four changed
Lua files parsed successfully. Fourteen image/transport integration tests passed,
including gray skin, colored accessory preservation, and transparent flat artwork.
