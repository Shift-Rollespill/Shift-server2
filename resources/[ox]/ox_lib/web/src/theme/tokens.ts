// Shared palette — kept in sync with the design language already used by
// resources/[ox]/ox_inventory/web/src/index.scss and
// resources/[ps]/ps-dispatch/ui/tailwind.config.cjs, so ox_lib's NUI matches
// the rest of the server's UI.
export const tokens = {
  // True San Francisco can't ship here — it's Apple-exclusive and the
  // system-font stack falls back to Segoe UI on Windows (where FiveM's CEF
  // actually runs), not SF. Inter is self-hosted (@fontsource/inter) so it
  // renders identically everywhere and is the same closest-to-SF substitute
  // already used by the reference mockups.
  fontFamily: 'Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif',
  fontFamilyMono: 'ui-monospace, "SF Mono", Menlo, Consolas, monospace',
  // Notify only — matched against the reference screenshot the notify was
  // copied 1:1 from (word widths line up within 1px at 25px Medium).
  fontFamilyCondensed: '"Barlow Condensed", "Roboto Condensed", "Arial Narrow", sans-serif',

  bg: '#080C12',
  panel: 'rgba(8, 12, 18, 0.94)',
  panelSolid: '#0c1119',
  border: 'rgba(55, 58, 64, 0.8)',
  // Translucent variants of bg, mirrored from the Figma file
  // (color/bg/hud-glass, color/bg/overlay, color/bg/notify, color/border/subtle).
  hudGlass: 'rgba(8, 12, 18, 0.92)',
  overlay: 'rgba(8, 12, 18, 0.78)',
  notifyBg: 'rgba(8, 12, 18, 0.68)',
  borderSubtle: 'rgba(255, 255, 255, 0.08)',

  accent: '#00B4C8',
  accentDeep: '#00818F',
  accentSoft: 'rgba(0, 180, 200, 0.14)',

  info: '#2284D9',
  infoDeep: '#1B6294',
  infoSoft: 'rgba(34, 132, 217, 0.14)',

  success: '#00A379',
  successDeep: '#008563',
  successSoft: 'rgba(0, 163, 121, 0.14)',

  danger: '#FF004E',
  dangerDeep: '#850032',
  dangerSoft: 'rgba(255, 0, 78, 0.14)',

  warning: '#E8A93D',
  warningDeep: '#B9791F',
  warningSoft: 'rgba(232, 169, 61, 0.14)',

  text: '#ffffff',
  textMuted: 'rgba(255, 255, 255, 0.6)',
  // Grayish stand-in for the corner-notch accents on boxes/cards — deliberately
  // not white, so decorative edges read as muted metal rather than a bright outline.
  cornerLine: 'rgba(148, 158, 168, 0.75)',

  radius: { sm: 4, md: 6, lg: 8 },

  shadowPanel: '0 18px 42px rgba(0, 0, 0, 0.45), 0 0 0 1px rgba(55, 58, 64, 0.8)',
  shadowToast: '0 10px 30px rgba(0, 0, 0, 0.4)',
} as const;

export type NotificationColorKey = 'info' | 'success' | 'danger' | 'warning';

export const notificationColors: Record<
  NotificationColorKey,
  { solid: string; deep: string; soft: string }
> = {
  info: { solid: tokens.info, deep: tokens.infoDeep, soft: tokens.infoSoft },
  success: { solid: tokens.success, deep: tokens.successDeep, soft: tokens.successSoft },
  danger: { solid: tokens.danger, deep: tokens.dangerDeep, soft: tokens.dangerSoft },
  warning: { solid: tokens.warning, deep: tokens.warningDeep, soft: tokens.warningSoft },
};
