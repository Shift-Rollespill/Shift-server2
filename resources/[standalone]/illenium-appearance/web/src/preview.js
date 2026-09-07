import { components, props, faceGroups, overlayKeys, zones } from "./catalog";
document.body.classList.add("preview");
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
    drawable: range,
    texture: { min: 0, max: 11 },
    blacklist: { drawables: [7], textures: [] },
  })),
  props: appearance.props.map((x) => ({
    ...x,
    drawable: { min: -1, max: 18 },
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
        style: { min: 0, max: 10 },
        opacity: { min: 0, max: 1, factor: 0.1 },
        color: { items: colors },
      },
    ]),
  ),
  hair: {
    style: range,
    texture: { min: 0, max: 3 },
    color: { items: colors },
    highlight: { items: colors },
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
  if (event === "appearance_get_data")
    return {
      appearanceData: structuredClone(appearance),
      config: {
        ped: true,
        headBlend: true,
        faceFeatures: true,
        headOverlays: true,
        components: true,
        props: true,
        tattoos: true,
        enableExit: true,
      },
    };
  if (event === "appearance_get_settings")
    return { appearanceSettings: structuredClone(settings) };
  if (event === "appearance_get_context")
    return {
      locale: "en",
      cash: 100,
      bank: 250,
      shopCost: 100,
      tattooCost: 100,
      chargePerTattoo: true,
      photoBase: "/preview-shots",
    };
  if (event === "appearance_get_outfits") return [];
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
  return 1;
};
