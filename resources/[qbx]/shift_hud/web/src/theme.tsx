import { createTheme } from "@mantine/core";

// Shared color/font language, kept in sync with resources/[ox]/ox_lib/web/src/theme/tokens.ts
// so this HUD reads as the same design system as ox_lib/ox_inventory/ps-dispatch.
export const oxTokens = {
  bg: "#080C12",
  panel: "rgba(8, 12, 18, 0.94)",
  border: "rgba(55, 58, 64, 0.8)",

  accent: "#00B4C8",
  accentDeep: "#00818F",
  accentSoft: "rgba(0, 180, 200, 0.14)",

  success: "#00A379",
  warning: "#E8A93D",
  danger: "#FF004E",

  text: "#ffffff",
  textMuted: "rgba(255, 255, 255, 0.6)",
} as const;

const theme = createTheme({
  defaultRadius: "xs",
  // Real San Francisco is Apple-only; Inter is the same substitute ox_lib's NUI
  // already self-hosts (@fontsource/inter, latin subset), imported once in main.tsx.
  fontFamily:
    'Inter Variable, Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif',

  other: oxTokens,

  colors: {
    // Matches ox_inventory's palette ($mainColor/$secondaryColor #080C12, border #373A40)
    dark:[
      "#C1C2C5",
      "#A6A7AB",
      "#909296",
      "#5c5f66",
      "#373A40",
      "#2C2E33",
      "#25262b",
      "#1A1B1E",
      "#080C12",
      "#04060A",
    ],
    // Matches ox_inventory's $secondaryColorHighlight accent (#00B4C8) at shade 4
    blue: [
      "#CCFAFF",
      "#99F5FF",
      "#5CEFFF",
      "#0AE7FF",
      "#00B4C8",
      "#0097A8",
      "#00808F",
      "#006A75",
      "#005761",
      "#004047",
    ],
    // Mantine's stock gray is unrelated to ox_lib's palette — components across
    // this HUD use c="gray.X" extensively for text, so remapping this array
    // (rather than touching every call site) is what actually makes that text
    // match ox_lib's white text (#ffffff) / textMuted (rgba(255,255,255,0.6))
    // convention, fading toward the border gray (#373A40) at the darker end.
    gray: [
      "#FFFFFF",
      "#F2F2F3",
      "#E0E1E3",
      "#CDCED1",
      "#B8B9BD",
      "#9A9BA1",
      "#7C7D84",
      "#5C5F66",
      "#373A40",
      "#25262B",
    ],
  },
});


export default theme;