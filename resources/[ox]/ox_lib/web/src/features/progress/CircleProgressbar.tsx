import React from 'react';
import { Box, createStyles, Stack, Text, useMantineTheme } from '@mantine/core';
import tinycolor from 'tinycolor2';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import ScaleFade from '../../transitions/ScaleFade';
import LibIcon from '../../components/LibIcon';
import type { CircleProgressbarProps } from '../../typings';

const SIZE = 130;
const CENTER = SIZE / 2;
const RADIUS = 52;
const STROKE_WIDTH = 8;
const CIRCUMFERENCE = 2 * Math.PI * RADIUS;

const useStyles = createStyles((theme, params: { position: 'middle' | 'bottom'; accent: string }) => ({
  container: {
    width: '100%',
    height: params.position === 'middle' ? '100%' : '20%',
    bottom: 0,
    position: 'absolute',
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
  },
  wrapper: {
    marginTop: params.position === 'middle' ? 25 : undefined,
  },
  ring: {
    position: 'relative',
    width: SIZE,
    height: SIZE,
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
  center: {
    position: 'absolute',
    inset: 0,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
  },
  centerValue: {
    fontSize: 22,
    fontWeight: 800,
    color: theme.other.text,
    fontVariantNumeric: 'tabular-nums',
    textShadow: '0 1px 2px rgba(0, 0, 0, 0.9)',
  },
  label: {
    fontSize: 15,
    fontWeight: 700,
    color: theme.other.text,
    marginTop: 10,
    textAlign: 'center',
    textShadow: '0 1px 2px rgba(0, 0, 0, 0.9), 0 0 6px rgba(0, 0, 0, 0.75)',
    maxWidth: SIZE + 80,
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
  const { classes } = useStyles({ position, accent });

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
    <>
      <Stack spacing={0} className={classes.container}>
        <ScaleFade visible={visible} onExitComplete={() => fetchNui('progressComplete')}>
          <Stack spacing={0} align="center" className={classes.wrapper}>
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
              <Box className={classes.center}>
                {icon ? (
                  <LibIcon icon={icon} fixedWidth style={{ color: accent, fontSize: 28 }} />
                ) : (
                  <Text className={classes.centerValue}>{value}%</Text>
                )}
              </Box>
            </Box>
            {label && <Text className={classes.label}>{label}</Text>}
          </Stack>
        </ScaleFade>
      </Stack>
    </>
  );
};

export default CircleProgressbar;
