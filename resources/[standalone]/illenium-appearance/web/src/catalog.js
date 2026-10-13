export const tabs = [
  "faceBody",
  "faceAdjustments",
  "overlays",
  "hair",
  "apparel",
  "other",
  "tattoos",
];
export const components = {
  masks: 1,
  upperBody: 3,
  lowerBody: 4,
  bags: 5,
  shoes: 6,
  scarfAndChains: 7,
  shirts: 8,
  bodyArmor: 9,
  decals: 10,
  jackets: 11,
};
export const props = { hats: 0, glasses: 1, ear: 2, watches: 6, bracelets: 7 };
export const apparel = {
  outfits: ["savedOutfits"],
  clothing: ["jackets", "lowerBody", "shoes", "shirts"],
  upperAccessories: ["scarfAndChains", "bags", "bodyArmor", "decals"],
  handAccessories: ["upperBody", "watches", "bracelets"],
  headAccessories: ["hats", "glasses", "ear", "masks"],
};
export const faceGroups = {
  nose: [
    "noseWidth",
    "nosePeakHigh",
    "nosePeakSize",
    "noseBoneHigh",
    "nosePeakLowering",
    "noseBoneTwist",
  ],
  brows: ["eyeBrownHigh", "eyeBrownForward"],
  cheeks: ["cheeksBoneHigh", "cheeksBoneWidth", "cheeksWidth"],
  eyes: ["eyesOpening"],
  lips: ["lipsThickness"],
  jaw: ["jawBoneWidth", "jawBoneBackSize"],
  chin: ["chinBoneLowering", "chinBoneLenght", "chinBoneSize", "chinHole"],
  neck: ["neckThickness"],
};
export const overlayKeys = [
  "blemishes",
  "beard",
  "eyebrows",
  "ageing",
  "makeUp",
  "blush",
  "complexion",
  "sunDamage",
  "lipstick",
  "moleAndFreckles",
  "chestHair",
  "bodyBlemishes",
];
// v5: "Klær" (arms right under the top) and "Annet" (accessory, watch and other things that are not clothes).
export const clothingRows = [
  "hats",
  "masks",
  "jackets",
  "shirts",
  "upperBody",
  "bodyArmor",
  "lowerBody",
  "shoes",
];
export const otherRows = [
  "glasses",
  "ear",
  "scarfAndChains",
  "watches",
  "bracelets",
  "bags",
  "decals",
];
export const rowsForTab = (tab) =>
  tab === "apparel" ? clothingRows : tab === "other" ? otherRows : [];
// Same camera targets the old "open subcategory" step used, per slot.
export function cameraArea(key) {
  if (["hats", "glasses", "ear", "masks"].includes(key)) return "head";
  if (key === "shoes") return "feet";
  if (["watches", "bracelets", "upperBody"].includes(key)) return "hands";
  if (key === "lowerBody") return "bottom";
  return "body";
}
export const zones = [
  "ZONE_HEAD",
  "ZONE_TORSO",
  "ZONE_LEFT_ARM",
  "ZONE_RIGHT_ARM",
  "ZONE_LEFT_LEG",
  "ZONE_RIGHT_LEG",
];
export function availableTabs(c) {
  return tabs.filter(
    (t) =>
      ({
        faceBody: c.ped || c.headBlend,
        faceAdjustments: c.faceFeatures,
        overlays: c.headOverlays,
        hair: c.headOverlays,
        apparel: c.components || c.props,
        other: c.components || c.props,
        tattoos: c.tattoos,
      })[t],
  );
}
export function allowedSlot(key, c) {
  return key in components
    ? !!c.components &&
        c.componentConfig?.[key] !== false &&
        !(key === "scarfAndChains" && c.hasTracker)
    : key in props
      ? !!c.props && c.propConfig?.[key] !== false
      : key === "savedOutfits";
}
export function range(s, excluded = []) {
  if (!s || s.max < s.min) return [];
  return Array.from({ length: s.max - s.min + 1 }, (_, i) => s.min + i).filter(
    (v) => !excluded.includes(v),
  );
}
export function cycleTab(current, direction, available) {
  return available[
    (available.indexOf(current) + direction + available.length) %
      available.length
  ];
}
export function photoCandidates(base, gender, kind, id, drawable, texture = 0) {
  if (drawable < 0) return [];
  if (kind === "tattoo") return [`${base}/${gender}/tattoo_art_${id}/${drawable}.png`];
  const folder = `${base}/${gender}/${kind === "component" ? id : `${kind}_${id}`}`;
  if (kind === "overlay" || kind === "tattoo")
    return [`${folder}/${drawable}.png`];
  return texture > 0
    ? [`${folder}/${drawable}_${texture}.png`]
    : [`${folder}/${drawable}.png`, `${folder}/${drawable}_0.png`];
}
export function slotState(key, data, settings) {
  const prop = key in props,
    id = prop ? props[key] : components[key];
  const field = prop ? "props" : "components",
    idKey = prop ? "prop_id" : "component_id";
  return {
    kind: prop ? "prop" : "component",
    field,
    idKey,
    id,
    value: data[field]?.find((x) => x[idKey] === id) ?? {
      [idKey]: id,
      drawable: prop ? -1 : 0,
      texture: 0,
    },
    settings: settings[field]?.find((x) => x[idKey] === id),
  };
}
