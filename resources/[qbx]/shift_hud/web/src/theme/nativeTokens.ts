// Native-GTA/FiveM pause-menu visual language — deliberately NOT kept in sync
// with resources/[ox]/ox_lib/web/src/theme/tokens.ts's dark/cyan system. This
// is a second, separate design language used by GTA-native-styled surfaces:
// this file's own Control-Hint-Bar and restyled Settings/Key-Bindings screens,
// plus a synced copy at resources/[qbx]/shift_nativeui/web/src/theme/nativeTokens.ts
// (the interaction/locations menu). If you change this palette, update both
// copies — matching how ox_lib's own tokens.ts is manually kept in sync with
// ox_inventory/ps-dispatch in this pack.
export const nativeTokens = {
  fontFamily: "'Barlow Condensed Native', 'Arial Narrow', sans-serif",

  // Faked frosted-dark panel — plain rgba only, never backdrop-filter (it
  // renders as a visible box artifact in this server's CEF).
  bgPanel: 'rgba(10, 14, 20, 0.90)',
  bgPanelSolid: '#0A0E14',
  bgRow: 'rgba(255, 255, 255, 0.05)',

  // Light cyan/sky-blue accent — distinct from ox_lib's #00B4C8 so the two
  // design languages never visually blend.
  accent: '#4FC8F5',
  accentDim: 'rgba(79, 200, 245, 0.30)',

  text: '#FFFFFF',
  textMuted: 'rgba(255, 255, 255, 0.55)',
  divider: 'rgba(255, 255, 255, 0.14)',

  glyphBg: 'rgba(0, 0, 0, 0.55)',
  glyphBorder: 'rgba(255, 255, 255, 0.18)',
} as const;
