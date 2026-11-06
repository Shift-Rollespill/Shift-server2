import { components, props, faceGroups, overlayKeys, zones } from "./catalog";
document.body.classList.add("preview");
// ?preview&shop=clothing|barber|tattoo|new|ped  ·  &slow=ms delays get_data/save  ·  &hang never answers  ·  &white
const query = new URLSearchParams(location.search);
if (query.has("white")) document.body.classList.add("white");
const shop = query.get("shop") || "ped";
const slow = Number(query.get("slow") || 0);
// &hint=clothing|wardrobe|barber|tattoo|surgeon shows only the open hint (editor closed).
window.previewHint = query.get("hint");
if (window.previewHint)
  setTimeout(() => window.postMessage({ type: "appearance_hint", kind: window.previewHint, locale: "nb" }), 50);
const shopConfigs = {
  ped: { ped: true, headBlend: true, faceFeatures: true, headOverlays: true, components: true, props: true, tattoos: true, enableExit: true },
  new: { ped: false, headBlend: true, faceFeatures: true, headOverlays: true, components: true, props: true, tattoos: true, enableExit: false },
  clothing: { components: true, props: true, enableExit: true },
  barber: { headOverlays: true, enableExit: true },
  tattoo: { tattoos: true, enableExit: true },
  surgeon: { headBlend: true, faceFeatures: true, enableExit: true },
  job: { components: true, props: true, enableExit: true, freeCustomization: true, jobWardrobe: "police", jobLabel: "Politiet" },
  outfits: { outfitsMenu: true, maxOutfits: 8, enableExit: true },
  hair: { outfitsMenu: "hair", maxOutfits: 8, headOverlays: true, enableExit: true },
  uniform: { outfitsMenu: "uniform", uniformJob: "police", jobLabel: "Politiet", components: true, props: true, enableExit: true },
};
// &outfits=n preloads n saved outfits (default 5, like Figma 64:2).
const outfitNames = ["Hverdag", "Jobb – verksted", "Dress", "Trening", "Vinter", "Fest", "Regn", "Tur", "Gammel", "Ekstra"];
let savedOutfits = Array.from({ length: Number(query.get("outfits") ?? 5) }, (_, i) => ({
  id: i + 1,
  name: outfitNames[i] || `Antrekk ${i + 1}`,
  model: "mp_m_freemode_01",
  components: [{ component_id: 11, drawable: i + 1, texture: 0 }],
  props: [],
}));
// &shop=uniform: ready job uniforms grouped by grade, «SIVILE KLÆR» first.
if (shop === "uniform") {
  const groups = [["PHS", ["Kortermet", "Langermet", "Vinter"]], ["Politibetjent og oppover", ["Trooper beige", "Trooper svart"]], ["Innsatspersonell", ["Innsats", "Innsats med hjelm"]]];
  savedOutfits = [{ id: 0, name: "SIVILE KLÆR", model: "mp_m_freemode_01", civilian: true, components: [], props: [] }];
  groups.forEach(([group, names], gi) =>
    names.forEach((name, ui) =>
      savedOutfits.push({ id: (gi + 1) * 1000 + ui + 1, group, name, model: "mp_m_freemode_01", components: [{ component_id: 11, drawable: gi * 3 + ui + 1, texture: 0 }], props: [] }),
    ),
  );
}
let nextOutfitId = 100;
// Colours for a few textures so both swatch kinds show in the preview.
window.previewCatalog = {
  "male/component/11/0/0": { color: "#17181c" },
  "male/component/11/0/1": { color: "#f2f2f2" },
  "male/component/11/0/2": { color: "#8e8e93" },
  "male/component/11/0/3": { color: "#1f3a5f" },
  "male/component/11/0/4": { color: "#7a1f2b" },
  "male/component/11/0/5": { color: "#2e5a3c" },
};
// 64 hair colours like GTA (dark → blond → red → greys), for the rows-of-8 picker.
const hairColors = Array.from({ length: 64 }, (_, i) => {
  const t = i / 63;
  return [Math.round(20 + 210 * t), Math.round(14 + 160 * t * t), Math.round(10 + 90 * t * t * t)];
});
const coloured = ["beard", "eyebrows", "chestHair", "makeUp", "blush", "lipstick"];
const range = { min: 0, max: 45 },
  colors = [
    [15, 13, 12],
    [46, 30, 22],
    [78, 49, 30],
    [129, 87, 48],
    [190, 151, 89],
    [224, 208, 154],
    [104, 29, 34],
    [173, 77, 45],
    [211, 206, 188],
    [85, 68, 104],
    [38, 74, 70],
    [21, 23, 31],
  ];
let appearance = {
  model: "mp_m_freemode_01",
  components: Object.values(components).map((id) => ({
    component_id: id,
    drawable: 0,
    texture: 0,
  })),
  props: Object.values(props).map((id) => ({
    prop_id: id,
    drawable: -1,
    texture: 0,
  })),
  headBlend: Object.fromEntries(
    [
      "shapeFirst",
      "shapeSecond",
      "shapeThird",
      "skinFirst",
      "skinSecond",
      "skinThird",
      "shapeMix",
      "skinMix",
      "thirdMix",
    ].map((k) => [k, k.includes("Mix") ? 0.5 : 0]),
  ),
  faceFeatures: Object.fromEntries(
    Object.values(faceGroups)
      .flat()
      .map((k) => [k, 0]),
  ),
  headOverlays: Object.fromEntries(
    overlayKeys.map((k) => [
      k,
      { style: 0, opacity: 0, color: 0, secondColor: 0 },
    ]),
  ),
  hair: { style: 0, texture: 0, color: 0, highlight: 0 },
  eyeColor: 0,
  tattoos: {},
};
const settings = {
  components: appearance.components.map((x) => ({
    ...x,
    drawable: { min: 0, max: { 1: 196, 3: 194, 4: 131, 5: 80, 6: 98, 7: 121, 8: 164, 9: 55, 10: 92, 11: 87 }[x.component_id] ?? 45 },
    texture: { min: 0, max: x.component_id === 11 ? 5 : 11 },
    blacklist: { drawables: [7], textures: [] },
  })),
  props: appearance.props.map((x) => ({
    ...x,
    drawable: { min: -1, max: { 0: 141, 1: 37, 2: 40, 6: 45, 7: 14 }[x.prop_id] ?? 18 },
    texture: { min: 0, max: 4 },
    blacklist: { drawables: [], textures: [] },
  })),
  headBlend: Object.fromEntries(
    Object.keys(appearance.headBlend).map((k) => [
      k,
      k.includes("Mix") ? { min: 0, max: 1, factor: 0.01 } : range,
    ]),
  ),
  faceFeatures: Object.fromEntries(
    Object.keys(appearance.faceFeatures).map((k) => [
      k,
      { min: -1, max: 1, factor: 0.01 },
    ]),
  ),
  headOverlays: Object.fromEntries(
    overlayKeys.map((k) => [
      k,
      {
        style: { min: 0, max: { makeUp: 70, blush: 6, lipstick: 9, ageing: 14, complexion: 11, moleAndFreckles: 17, beard: 28, eyebrows: 33 }[k] ?? 10 },
        opacity: { min: 0, max: 1, factor: 0.1 },
        ...(coloured.includes(k) ? { color: { items: ["beard", "eyebrows", "chestHair"].includes(k) ? hairColors : colors } } : {}),
      },
    ]),
  ),
  hair: {
    style: range,
    texture: { min: 0, max: 3 },
    color: { items: hairColors },
    highlight: { items: hairColors },
    blacklist: { drawables: [], textures: [] },
  },
  eyeColor: { min: 0, max: 30 },
  ped: { model: { items: ["mp_m_freemode_01", "mp_f_freemode_01"] } },
  tattoos: {
    items: Object.fromEntries(
      zones.map((zone) => [
        zone,
        Array.from({ length: 9 }, (_, i) => ({
          name: `tattoo_${i}`,
          label: `Tattoo ${i}`,
          zone,
          collection: "preview",
          hashMale: "preview",
          hashFemale: "preview",
          opacity: 1,
          cost: 100,
        })),
      ]),
    ),
    opacity: { min: 0.1, max: 1, factor: 0.1 },
  },
};
window.appearanceCalls = [];
window.appearanceMock = (event, data) => {
  window.appearanceCalls.push({ event, data: structuredClone(data) });
  if (query.has("hang") && ["appearance_get_data", "appearance_save"].includes(event)) return new Promise(() => {});
  if (slow && ["appearance_get_data", "appearance_save"].includes(event))
    return new Promise((resolve) => setTimeout(() => resolve(mock(event, data)), slow));
  return mock(event, data);
};
function mock(event, data) {
  if (event === "appearance_get_data")
    return {
      appearanceData: structuredClone(appearance),
      config: structuredClone(shopConfigs[shop]),
    };
  if (event === "appearance_get_settings")
    return { appearanceSettings: structuredClone(settings) };
  if (event === "appearance_get_context")
    return {
      locale: "nb",
      cash: 100,
      bank: 250,
      shopCost: 100,
      tattooCost: 100,
      chargePerTattoo: true,
      photoBase: "/preview-shots",
    };
  if (event === "appearance_get_outfits") return structuredClone(savedOutfits);
  if (event === "appearance_preview_outfit") {
    const outfit = savedOutfits.find((o) => o.id === data);
    if (!outfit) return false;
    for (const c of outfit.components) {
      const i = appearance.components.findIndex((x) => x.component_id === c.component_id);
      appearance.components[i] = { ...c };
    }
    return { appearanceData: structuredClone(appearance), appearanceSettings: structuredClone(settings) };
  }
  const max = 8;
  const count = () => savedOutfits.filter((o) => o.model === appearance.model).length;
  const taken = (name, id) => savedOutfits.some((o) => o.name.toLowerCase() === String(name).trim().toLowerCase() && o.id !== id);
  if (event === "appearance_outfits_save") {
    const name = String(data.name || "").trim();
    if (!name || name.length > 50) return { ok: false, error: "name" };
    if (count() >= max) return { ok: false, error: "full" };
    if (taken(name)) return { ok: false, error: "duplicate" };
    savedOutfits.push({ id: nextOutfitId++, name, model: appearance.model, components: structuredClone(appearance.components), props: [] });
    return { ok: true, outfits: structuredClone(savedOutfits) };
  }
  if (event === "appearance_outfits_rename") {
    const name = String(data.name || "").trim();
    if (!name || name.length > 50) return { ok: false, error: "name" };
    if (taken(name, data.id)) return { ok: false, error: "duplicate" };
    savedOutfits = savedOutfits.map((o) => (o.id === data.id ? { ...o, name } : o));
    return { ok: true, outfits: structuredClone(savedOutfits) };
  }
  if (event === "appearance_outfits_delete") {
    savedOutfits = savedOutfits.filter((o) => o.id !== data.id);
    return { ok: true, outfits: structuredClone(savedOutfits) };
  }
  if (event === "appearance_outfits_code") return { ok: true, code: "K7F29QXD" + data.id };
  if (event === "appearance_outfits_import") {
    if (!/^K7F2/.test(String(data.code))) return { ok: false, error: "invalid" };
    if (count() >= max) return { ok: false, error: "full" };
    savedOutfits.push({ id: nextOutfitId++, name: "Importert", model: appearance.model, components: [], props: [] });
    return { ok: true, outfits: structuredClone(savedOutfits) };
  }
  if (event === "appearance_change_model") {
    appearance.model = data;
    return {
      appearanceData: structuredClone(appearance),
      appearanceSettings: structuredClone(settings),
    };
  }
  if (event === "appearance_change_component")
    return structuredClone(
      settings.components.find((x) => x.component_id === data.component_id),
    );
  if (event === "appearance_change_prop")
    return structuredClone(
      settings.props.find((x) => x.prop_id === data.prop_id),
    );
  if (event === "appearance_change_hair") return structuredClone(settings.hair);
  if (event === "appearance_exit") return shopConfigs[shop].enableExit === false ? { ok: false, error: "exitDisabled" } : 1;
  return 1;
}
