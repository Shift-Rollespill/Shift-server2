import React from 'react';
import { Box, createStyles, Group, Text } from '@mantine/core';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import ScaleFade from '../../transitions/ScaleFade';
import LibIcon from '../../components/LibIcon';
import ProgressSegment from './ProgressSegment';
import type { ProgressbarProps } from '../../typings';

const SEGMENT_COUNT = 5;

const useStyles = createStyles((theme) => ({
  wrapper: {
    width: '100%',
    display: 'flex',
    justifyContent: 'center',
    bottom: '12%',
    position: 'absolute',
  },
  container: {
    width: 440,
    padding: '16px 20px',
    borderRadius: theme.other.radius.lg,
    backgroundColor: 'rgba(4, 8, 14, 0.6)',
    boxShadow: '0 12px 28px rgba(0, 0, 0, 0.4)',
  },
  header: {
    marginBottom: 10,
  },
  label: {
    fontSize: 17,
    fontWeight: 600,
    color: theme.other.text,
    textShadow: '0 1px 3px rgba(0, 0, 0, 0.8)',
  },
  timer: {
    color: theme.other.accent,
  },
  timerIcon: {
    color: theme.other.accent,
  },
  timerText: {
    fontSize: 14,
    fontWeight: 700,
    color: theme.other.accent,
  },
  segments: {
    height: 16,
  },
  percent: {
    marginTop: 8,
    textAlign: 'right',
    fontSize: 16,
    fontWeight: 700,
    color: theme.other.text,
  },
}));

const Progressbar: React.FC = () => {
  const { classes } = useStyles();
  const [visible, setVisible] = React.useState(false);
  const [label, setLabel] = React.useState('');
  const [duration, setDuration] = React.useState(0);
  const [percent, setPercent] = React.useState(0);
  const [remainingSeconds, setRemainingSeconds] = React.useState(0);

  useNuiEvent('progressCancel', () => setVisible(false));

  useNuiEvent<ProgressbarProps>('progress', (data) => {
    setVisible(true);
    setLabel(data.label);
    setDuration(data.duration);
    setPercent(0);
    setRemainingSeconds(Math.ceil(data.duration / 1000));

    const startTime = Date.now();
    const tick = setInterval(() => {
      const elapsed = Date.now() - startTime;
      const newPercent = Math.min(100, Math.round((elapsed / data.duration) * 100));
      setPercent(newPercent);
      setRemainingSeconds(Math.max(0, Math.ceil((data.duration - elapsed) / 1000)));
      if (elapsed >= data.duration) clearInterval(tick);
    }, 200);
  });

  const segmentDuration = duration / SEGMENT_COUNT;

  return (
    <>
      <Box className={classes.wrapper}>
        <ScaleFade visible={visible} onExitComplete={() => fetchNui('progressComplete')}>
          <Box className={classes.container}>
            <Group className={classes.header} spacing={6} noWrap>
              <Text className={classes.label}>{label}</Text>
              <Group spacing={4} noWrap className={classes.timer}>
                <LibIcon icon="clock" fixedWidth className={classes.timerIcon} style={{ fontSize: 14 }} />
                <Text className={classes.timerText}>{remainingSeconds} sec</Text>
              </Group>
            </Group>
            <Group spacing={6} noWrap className={classes.segments}>
              {Array.from({ length: SEGMENT_COUNT }).map((_, index) => (
                <ProgressSegment
                  key={index}
                  duration={segmentDuration}
                  delay={index * segmentDuration}
                  onComplete={index === SEGMENT_COUNT - 1 ? () => setVisible(false) : undefined}
                />
              ))}
            </Group>
            <Text className={classes.percent}>{percent}%</Text>
          </Box>
        </ScaleFade>
      </Box>
    </>
  );
};

export default Progressbar;
