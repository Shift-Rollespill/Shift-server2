import React from 'react';
import { Box, createStyles, Group, Text, keyframes } from '@mantine/core';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import ScaleFade from '../../transitions/ScaleFade';
import LibIcon from '../../components/LibIcon';
import type { ProgressbarProps } from '../../typings';

const growWidth = keyframes({
  from: { width: '0%' },
  to: { width: '100%' },
});

const useStyles = createStyles((theme, params: { duration: number }) => ({
  wrapper: {
    width: '100%',
    display: 'flex',
    justifyContent: 'center',
    bottom: '12%',
    position: 'absolute',
  },
  container: {
    width: 460,
  },
  header: {
    marginBottom: 8,
  },
  label: {
    fontSize: 17,
    fontWeight: 700,
    color: theme.other.text,
    textShadow: '0 1px 2px rgba(0, 0, 0, 0.9), 0 0 6px rgba(0, 0, 0, 0.75)',
  },
  timer: {
    color: theme.other.accent,
  },
  timerIcon: {
    color: theme.other.accent,
  },
  timerText: {
    fontSize: 13,
    fontWeight: 700,
    color: theme.other.accent,
    textShadow: '0 1px 2px rgba(0, 0, 0, 0.9)',
  },
  track: {
    height: 10,
    borderRadius: 999,
    backgroundColor: theme.other.border,
    overflow: 'hidden',
  },
  fill: {
    height: '100%',
    borderRadius: 999,
    backgroundColor: theme.other.accentDeep,
    animation: `${growWidth} linear forwards`,
    animationDuration: `${params.duration}ms`,
  },
}));

const Progressbar: React.FC = () => {
  const [visible, setVisible] = React.useState(false);
  const [label, setLabel] = React.useState('');
  const [duration, setDuration] = React.useState(0);
  const [remainingSeconds, setRemainingSeconds] = React.useState(0);
  const { classes } = useStyles({ duration });

  useNuiEvent('progressCancel', () => setVisible(false));

  useNuiEvent<ProgressbarProps>('progress', (data) => {
    setVisible(true);
    setLabel(data.label);
    setDuration(data.duration);
    setRemainingSeconds(Math.ceil(data.duration / 1000));

    const startTime = Date.now();
    const tick = setInterval(() => {
      const elapsed = Date.now() - startTime;
      setRemainingSeconds(Math.max(0, Math.ceil((data.duration - elapsed) / 1000)));
      if (elapsed >= data.duration) clearInterval(tick);
    }, 200);
  });

  return (
    <>
      <Box className={classes.wrapper}>
        <ScaleFade visible={visible} onExitComplete={() => fetchNui('progressComplete')}>
          <Box className={classes.container}>
            <Group className={classes.header} position="apart" noWrap>
              <Text className={classes.label}>{label}</Text>
              <Group spacing={4} noWrap className={classes.timer}>
                <LibIcon icon="clock" fixedWidth className={classes.timerIcon} style={{ fontSize: 14 }} />
                <Text className={classes.timerText}>{remainingSeconds} sec</Text>
              </Group>
            </Group>
            <Box className={classes.track}>
              <Box className={classes.fill} onAnimationEnd={() => setVisible(false)} />
            </Box>
          </Box>
        </ScaleFade>
      </Box>
    </>
  );
};

export default Progressbar;
