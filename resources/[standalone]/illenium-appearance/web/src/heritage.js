export const fathers = [...Array.from({ length: 21 }, (_, i) => i), 42, 43, 44];
export const mothers = [...Array.from({ length: 21 }, (_, i) => i + 21), 45];
export function parentTexture(id) {
  if (id <= 20) return `male_${id}`;
  if (id <= 41) return `female_${id - 21}`;
  if (id <= 44) return `special_male_${id - 42}`;
  return "special_female_0";
}
export const parentPortrait = (id) =>
  `https://nui-img/char_creator_portraits/${parentTexture(id)}`;
// Swatches identify GTA eye-colour IDs, including the special lenses after 11.
export const eyeColors = [
  "#55724b",
  "#2c7849",
  "#9cbccd",
  "#447c99",
  "#967c53",
  "#49352b",
  "#948863",
  "#43484a",
  "#adb1b0",
  "#dda5b8",
  "#ccb04a",
  "#90679b",
  "#171717",
  "#858585",
  "#c7945a",
  "#e4a95a",
  "#bb8d39",
  "#d72928",
  "#759080",
  "#252525",
  "#bc5756",
  "#838d4d",
  "#ad9a35",
  "#865040",
  "#96816b",
  "#dddddf",
  "#f2eeee",
  "#c33d3d",
  "#5a442f",
  "#737d83",
  "#b2b699",
];
