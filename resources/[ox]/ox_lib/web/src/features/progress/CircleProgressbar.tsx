import React from 'react';
import { Box, createStyles, Stack, Text } from '@mantine/core';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import ScaleFade from '../../transitions/ScaleFade';
import type { CircleProgressbarProps } from '../../typings';

const PETAL_COUNT = 8;
const SIZE = 130;
const CENTER = SIZE / 2;
const INNER_RADIUS = 22;
const PETAL_LENGTH = 26;
const PETAL_WIDTH = 11;

const petals = Array.from({ length: PETAL_COUNT }, (_, i) => i * (360 / PETAL_COUNT));

const useStyles = createStyles((theme, params: { position: 'middle' | 'bottom' }) => ({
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
  petalDim: {
    fill: 'rgba(255, 255, 255, 0.12)',
    transition: 'fill 150ms ease',
  },
  petalLit: {
    fill: theme.other.accent,
    filter: 'drop-shadow(0 0 5px rgba(0, 180, 200, 0.85))',
    transition: 'fill 150ms ease',
  },
  label: {
    fontSize: 14,
    fontWeight: 600,
    color: theme.other.text,
    marginTop: 10,
    textAlign: 'center',
    textShadow: '0 1px 3px rgba(0, 0, 0, 0.7)',
    maxWidth: SIZE + 80,
  },
}));

const CircleProgressbar: React.FC = () => {
  const [visible, setVisible] = React.useState(false);
  const [progressDuration, setProgressDuration] = React.useState(0);
  const [position, setPosition] = React.useState<'middle' | 'bottom'>('middle');
  const [value, setValue] = React.useState(0);
  const [label, setLabel] = React.useState('');
  const { classes } = useStyles({ position });

  useNuiEvent('progressCancel', () => {
    setValue(99);
    setVisible(false);
  });

  useNuiEvent<CircleProgressbarProps>('circleProgress', (data) => {
    if (visible) return;
    setVisible(true);
    setValue(0);
    setLabel(data.label || '');
    setProgressDuration(data.duration);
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

  const litCount = Math.round((value / 100) * PETAL_COUNT);

  return (
    <>
      <Stack spacing={0} className={classes.container}>
        <ScaleFade visible={visible} onExitComplete={() => fetchNui('progressComplete')}>
          <Stack spacing={0} align="center" className={classes.wrapper}>
            <svg width={SIZE} height={SIZE} viewBox={`0 0 ${SIZE} ${SIZE}`}>
              {petals.map((angle, index) => (
                <rect
                  key={index}
                  x={-PETAL_WIDTH / 2}
                  y={-(INNER_RADIUS + PETAL_LENGTH)}
                  width={PETAL_WIDTH}
                  height={PETAL_LENGTH}
                  rx={PETAL_WIDTH / 2}
                  className={index < litCount ? classes.petalLit : classes.petalDim}
                  transform={`translate(${CENTER}, ${CENTER}) rotate(${angle})`}
                />
              ))}
            </svg>
            <Text className={classes.label}>
              {label ? `${label} · ${value}%` : `${value}%`}
            </Text>
          </Stack>
        </ScaleFade>
      </Stack>
    </>
  );
};

export default CircleProgressbar;
