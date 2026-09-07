import type { MantineTheme, MantineTransition } from '@mantine/core';

// Plain fade+scale entrance for the two blocking Modals — no 3D tilt.
export const modalEntranceTransition: MantineTransition = {
  in: { opacity: 1, transform: 'scale(1)' },
  out: { opacity: 0, transform: 'scale(0.96)' },
  common: { transformOrigin: 'top center' },
  transitionProperty: 'transform, opacity',
};

// Shared Modal shell + button theming reused by InputDialog and AlertDialog
// so both blocking dialogs read as the same visual family as the rest of
// the redesigned NUI.
export const modalShellStyles = (theme: MantineTheme) => ({
  modal: {
    backgroundColor: theme.other.bg,
    borderRadius: theme.other.radius.lg,
    boxShadow: '0 12px 32px rgba(0, 0, 0, 0.55)',
  },
  header: {
    backgroundColor: 'transparent',
    marginBottom: 4,
  },
  title: {
    color: theme.other.text,
    fontWeight: 700,
    textAlign: 'center' as const,
    width: '100%',
    fontSize: 20,
    textTransform: 'uppercase' as const,
    letterSpacing: 0.4,
  },
  body: {
    color: theme.other.text,
  },
});

export const cancelButtonSx = (theme: MantineTheme) => ({
  backgroundColor: 'transparent',
  border: `1px solid ${theme.other.border}`,
  color: theme.other.textMuted,
  transition: 'background-color 120ms ease, border-color 120ms ease',
  '&:hover': {
    backgroundColor: 'rgba(255, 255, 255, 0.05)',
    borderColor: theme.other.textMuted,
  },
});

export const confirmButtonSx = (theme: MantineTheme) => ({
  backgroundColor: theme.other.accent,
  color: '#04141a',
  border: 'none',
  transition: 'background-color 120ms ease',
  '&:hover': {
    backgroundColor: '#20c7dc',
  },
});
