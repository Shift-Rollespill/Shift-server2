import type { MantineTheme } from '@mantine/core';

// Shared Styles API object reused by every input-dialog field (TextInput,
// PasswordInput, NumberInput, Select, MultiSelect, ColorInput, DatePicker,
// DateRangePicker, TimeInput, Textarea) — they all share the same Input
// style-key contract (`input`/`label`/`description`/`icon`/...), so one
// themed object keeps every field visually consistent without duplicating
// it nine times. Checkbox and Slider have their own style-key shapes and
// are themed individually where they're used.
export const fieldStyles = (theme: MantineTheme) => ({
  root: { width: '100%' },
  label: {
    color: theme.other.text,
    fontWeight: 700,
    fontSize: 15,
    marginBottom: 5,
  },
  description: {
    color: 'rgba(255, 255, 255, 0.75)',
    fontSize: 13,
    marginBottom: 7,
  },
  required: {
    color: theme.other.danger,
  },
  input: {
    backgroundColor: theme.other.panelSolid,
    border: `1px solid ${theme.other.border}`,
    borderRadius: theme.other.radius.md,
    color: theme.other.text,
    fontSize: 14,
    minHeight: 42,
    transition: 'border-color 120ms ease, box-shadow 120ms ease',
    '&:focus, &:focus-within': {
      borderColor: theme.other.accent,
      boxShadow: `0 0 0 1px ${theme.other.accent}`,
    },
    '&::placeholder': {
      color: theme.other.textMuted,
    },
    '&:disabled': {
      opacity: 0.5,
    },
  },
  icon: {
    color: theme.other.textMuted,
  },
  rightSection: {
    color: theme.other.textMuted,
  },
  controlUp: {
    borderColor: theme.other.border,
    color: theme.other.textMuted,
    '&:hover': { backgroundColor: theme.other.accentSoft },
  },
  controlDown: {
    borderColor: theme.other.border,
    color: theme.other.textMuted,
    '&:hover': { backgroundColor: theme.other.accentSoft },
  },
  dropdown: {
    backgroundColor: theme.other.panelSolid,
    border: `1px solid ${theme.other.border}`,
    borderRadius: theme.other.radius.md,
    boxShadow: theme.other.shadowPanel,
  },
  item: {
    color: theme.other.text,
    '&[data-hovered]': {
      backgroundColor: 'rgba(255, 255, 255, 0.06)',
    },
    '&[data-selected]': {
      backgroundColor: theme.other.accent,
      color: '#04141a',
      '&:hover': { backgroundColor: theme.other.accent },
    },
  },
});
