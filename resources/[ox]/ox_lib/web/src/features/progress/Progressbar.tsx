import React from 'react';
import { Box, createStyles, Group, Text, useMantineTheme } from '@mantine/core';
import tinycolor from 'tinycolor2';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import { useLocales } from '../../providers/LocaleProvider';
import ScaleFade from '../../transitions/ScaleFade';
import LibIcon from '../../components/LibIcon';
import type { ProgressbarProps } from '../../typings';

// No panel/box behind this at all — it floats directly over the world like
// a HUD element. Countdown seconds (not a percentage readout) plus an
// optional cancel hint line, shown only when the resource actually passed
// canCancel, with whatever key the player currently has 'cancelprogress'
// bound to (lib.progressBar resolves that via GetControlInstructionalButton
// and sends it as cancelKey — see resource/interface/client/progress.lua).
const useStyles = createStyles((theme, params: { accent: string }) => ({
  wrapper: {
    width: '100%',
    display: 'flex',
    justifyContent: 'center',
    bottom: '12%',
    position: 'absolute',
  },
  container: {
    // 420/1920 = 21.9vw reproduces the original fixed 420px at a reference
    // 1920x1080 instead of growing past it on a normal/large monitor.
    width: 'clamp(300px, 21.9vw, 420px)',
  },
  header: {
    marginBottom: 8,
  },
  label: {
    fontFamily: theme.other.fontFamily,
    fontSize: 17,
    fontWeight: 700,
    color: theme.other.text,
    textShadow: '0 1px 3px rgba(0, 0, 0, 0.9), 0 0 8px rgba(0, 0, 0, 0.6)',
  },
  timerIcon: {
    color: theme.other.accent,
    fontSize: 13,
  },
  timerText: {
    fontFamily: theme.other.fontFamily,
    fontSize: 14,
    fontWeight: 700,
    color: theme.other.accent,
    textShadow: '0 1px 2px rgba(0, 0, 0, 0.9)',
  },
  rail: {
    position: 'relative',
    height: 10,
    borderRadius: 999,
    backgroundColor: 'rgba(0, 0, 0, 0.55)',
    overflow: 'hidden',
  },
  fill: {
    height: '100%',
    borderRadius: 999,
    backgroundColor: params.accent,
  },
  cancelHint: {
    fontFamily: theme.other.fontFamily,
    marginTop: 8,
    fontSize: 13,
    fontWeight: 600,
    color: theme.other.textMuted,
    textShadow: '0 1px 2px rgba(0, 0, 0, 0.9)',
  },
  cancelKey: {
    color: theme.other.danger,
    fontWeight: 800,
  },
  cancelWord: {
    color: theme.other.danger,
    fontWeight: 800,
  },
}));

// The **word** markers pick out the "cancel"/"avbryte" word so it can be
// colored separately from the surrounding sentence — see locales/en.json and
// locales/no.json for the actual translated templates.
const DEFAULT_CANCEL_HINT = 'Press %s to **cancel**';

const Progressbar: React.FC = () => {
  const theme = useMantineTheme();
  const { locale } = useLocales();
  const [visible, setVisible] = React.useState(false);
  const [label, setLabel] = React.useState('');
  const [remainingSeconds, setRemainingSeconds] = React.useState(0);
  const [percent, setPercent] = React.useState(0);
  const [canCancel, setCanCancel] = React.useState(false);
  const [cancelKeyLabel, setCancelKeyLabel] = React.useState('X');
  const [accent, setAccent] = React.useState<string>(theme.other.accent);
  const { classes } = useStyles({ accent });
  const frame = React.useRef<number>();
  const runId = React.useRef(0);

  useNuiEvent('progressCancel', () => setVisible(false));

  useNuiEvent<ProgressbarProps>('progress', (data) => {
    if (frame.current) cancelAnimationFrame(frame.current);
    const thisRun = ++runId.current;

    setVisible(true);
    setLabel(data.label);
    setCanCancel(!!data.canCancel);
    setCancelKeyLabel(data.cancelKey || 'X');
    setAccent(data.iconColor ? tinycolor(data.iconColor).toRgbString() : theme.other.accent);
    setPercent(0);
    setRemainingSeconds(Math.ceil(data.duration / 1000));

    const startTime = Date.now();

    // requestAnimationFrame instead of a fixed setInterval tick — the bar
    // was visibly stepping/jumping every 100ms rather than sliding smoothly,
    // since a discrete width change with no interpolation between ticks
    // reads as lag. This updates every frame the browser actually paints.
    const step = () => {
      if (runId.current !== thisRun) return;

      const elapsed = Date.now() - startTime;
      const nextPercent = Math.min(100, (elapsed / data.duration) * 100);
      setPercent(nextPercent);
      setRemainingSeconds(Math.max(0, Math.ceil((data.duration - elapsed) / 1000)));

      if (elapsed >= data.duration) {
        setVisible(false);
        return;
      }

      frame.current = requestAnimationFrame(step);
    };

    frame.current = requestAnimationFrame(step);
  });

  const [beforeKey, afterKeyRaw] = (locale.progress_cancel_hint || DEFAULT_CANCEL_HINT).split('%s');
  const [afterKey, cancelWord, afterWord] = afterKeyRaw.split('**');

  return (
    <>
      <Box className={classes.wrapper}>
        <ScaleFade visible={visible} onExitComplete={() => fetchNui('progressComplete')}>
          <Box className={classes.container}>
            <Group className={classes.header} position="apart" noWrap>
              <Text className={classes.label}>{label}</Text>
              <Group spacing={4} noWrap>
                <LibIcon icon="clock" fixedWidth className={classes.timerIcon} />
                <Text className={classes.timerText}>{remainingSeconds}s</Text>
              </Group>
            </Group>
            <Box className={classes.rail}>
              <Box className={classes.fill} style={{ width: `${percent}%` }} />
            </Box>
            {canCancel && (
              <Text className={classes.cancelHint}>
                {beforeKey}
                <span className={classes.cancelKey}>{cancelKeyLabel}</span>
                {afterKey}
                <span className={classes.cancelWord}>{cancelWord}</span>
                {afterWord}
              </Text>
            )}
          </Box>
        </ScaleFade>
      </Box>
    </>
  );
};

export default Progressbar;
