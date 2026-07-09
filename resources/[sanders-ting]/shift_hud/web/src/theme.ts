import { createTheme } from '@mantine/core';

export const colors = {
  white: '#F2F2F2',
  black: '#0A0A0A',
  green: '#06CE6B',
  blue: '#2B78FC',
  orange: '#FB8607',
  red: '#FE2436',
  border: '#434346',
  muted: '#646260',
  panel: 'rgba(10, 10, 10, 0.72)',
  panelStrong: 'rgba(10, 10, 10, 0.88)',
};

export const theme = createTheme({
  primaryColor: 'green',
  defaultRadius: 'md',
  fontFamily: 'Inter, sans-serif',
  headings: {
    fontFamily: 'Inter, sans-serif',
  },
});
