import { tokens } from '../../../../[ox]/ox_lib/web/src/theme/tokens';

// Read the actual ox_lib palette at build time. Keep the appearance layout intact.
const colors = {
  '--black': tokens.panel,
  '--white': tokens.text,
  '--cyan': tokens.accent,
  '--mint': tokens.success,
  '--ox-bg': tokens.bg,
  '--ox-panel': tokens.panelSolid,
  '--ox-border': tokens.border,
  '--ox-muted': tokens.textMuted,
  '--ox-accent-soft': tokens.accentSoft,
  '--ox-danger': tokens.danger,
  '--ox-danger-soft': tokens.dangerSoft,
};
for (const [key, value] of Object.entries(colors)) {
  document.documentElement.style.setProperty(key, value);
}
