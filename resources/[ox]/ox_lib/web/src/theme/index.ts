import { MantineThemeOverride } from '@mantine/core';
import { tokens } from './tokens';

export const theme: MantineThemeOverride = {
  colorScheme: 'dark',
  fontFamily: tokens.fontFamily,
  shadows: { sm: '1px 1px 3px rgba(0, 0, 0, 0.5)' },
  other: tokens,
  components: {
    Button: {
      styles: {
        root: {
          border: 'none',
        },
      },
    },
  },
};
