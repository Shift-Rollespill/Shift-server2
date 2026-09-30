import React from 'react';
import { Box, createStyles, Text, useMantineTheme } from '@mantine/core';
import tinycolor from 'tinycolor2';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import ScaleFade from '../../transitions/ScaleFade';
import LibIcon from '../../components/LibIcon';
import type { CircleProgressbarProps } from '../../typings';

// Figma "Progress / Sirkel" (from the "DRAR UT PERSON" sketch): a dark glass
// bar with a 40px ring on the left and the label in uppercase next to it.
const SIZE = 40;
const CENTER = SIZE / 2;
const STROKE_WIDTH = 4;
const RADIUS = CENTER - STROKE_WIDTH / 2;
const CIRCUMFERENCE = 2 * Math.PI * RADIUS;

const useStyles = createStyles((theme, params: { position: 'middle' | 'bottom'; accent: string; hasLabel: boolean }) => ({
  container: {
    width: '100%',
    height: params.position === 'middle' ? '100%' : '20%',
    bottom: 0,
    position: 'absolute',
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
  },
  panel: {
    display: 'flex',
    alignItems: 'center',
    gap: 14,
    padding: params.hasLabel ? '10px 22px 10px 10px' : 10,
    marginTop: params.position === 'middle' ? 25 : undefined,
    backgroundColor: theme.other.hudGlass,
    borderRadius: theme.other.radius.md,
    boxShadow: theme.other.shadowToast,
  },
  ring: {
    position: 'relative',
    width: SIZE,
    height: SIZE,
    flexShrink: 0,
  },
  track: {
    fill: 'none',
    stroke: theme.other.border,
    strokeWidth: STROKE_WIDTH,
  },
  fill: {
    fill: 'none',
    stroke: params.accent,
    strokeWidth: STROKE_WIDTH,
    strokeLinecap: 'round',
    transition: 'stroke-dashoffset 100ms linear',
  },
  icon: {
    position: 'absolute',
    inset: 0,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    color: params.accent,
    fontSize: 14,
  },
  label: {
    fontFamily: theme.other.fontFamily,
    fontSize: 18,
    lineHeight: '22px',
    fontWeight: 700,
    textTransform: 'uppercase',
    letterSpacing: '0.03em',
    color: theme.other.text,
    whiteSpace: 'nowrap',
  },
}));

const CircleProgressbar: React.FC = () => {
  const theme = useMantineTheme();
  const [visible, setVisible] = React.useState(false);
  const [position, setPosition] = React.useState<'middle' | 'bottom'>('middle');
  const [value, setValue] = React.useState(0);
  const [label, setLabel] = React.useState('');
  const [icon, setIcon] = React.useState<CircleProgressbarProps['icon']>();
  const [accent, setAccent] = React.useState<string>(theme.other.accent);
  const { classes } = useStyles({ position, accent, hasLabel: !!label });

  useNuiEvent('progressCancel', () => {
    setValue(99);
    setVisible(false);
  });

  useNuiEvent<CircleProgressbarProps>('circleProgress', (data) => {
    if (visible) return;
    setVisible(true);
    setValue(0);
    setLabel(data.label || '');
    setIcon(data.icon);
    setAccent(data.iconColor ? tinycolor(data.iconColor).toRgbString() : theme.other.accent);
    setPosition(data.position || 'middle');
    const onePercent = data.duration * 0.01;
    const updateProgress = setInterval(() => {
      setValue((previousValue) => {
        const newValue = previousValue + 1;
        if (newValue >= 100) {
          clearInterval(updateProgress);
          window.setTimeout(() => setVisible(false), 200);
        }
        return newValue;
      });
    }, onePercent);
  });

  const dashOffset = CIRCUMFERENCE * (1 - value / 100);

  return (
    <Box className={classes.container}>
      <ScaleFade visible={visible} onExitComplete={() => fetchNui('progressComplete')}>
        <Box className={classes.panel}>
          <Box className={classes.ring}>
            <svg width={SIZE} height={SIZE} viewBox={`0 0 ${SIZE} ${SIZE}`}>
              <circle className={classes.track} cx={CENTER} cy={CENTER} r={RADIUS} />
              <circle
                className={classes.fill}
                cx={CENTER}
                cy={CENTER}
                r={RADIUS}
                strokeDasharray={CIRCUMFERENCE}
                strokeDashoffset={dashOffset}
                transform={`rotate(-90 ${CENTER} ${CENTER})`}
              />
            </svg>
            {icon && (
              <Box className={classes.icon}>
                <LibIcon icon={icon} fixedWidth />
              </Box>
            )}
          </Box>
          {label && <Text className={classes.label}>{label}</Text>}
        </Box>
      </ScaleFade>
    </Box>
  );
};

export default CircleProgressbar;
