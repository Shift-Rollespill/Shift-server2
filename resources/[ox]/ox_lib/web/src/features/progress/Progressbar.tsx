import React from 'react';
import { Box, createStyles, Group, Text, useMantineTheme } from '@mantine/core';
import tinycolor from 'tinycolor2';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import { useLocales } from '../../providers/LocaleProvider';
import ScaleFade from '../../transitions/ScaleFade';
import type { ProgressbarProps } from '../../typings';

// Figma "Progress / Linear": a dark glass bar — uppercase label left, percent
// right, and a 3px fill line flush along the bottom edge. The cancel hint
// (only when the resource passed canCancel, with whatever key the player has
// 'cancelprogress' bound to — see resource/interface/client/progress.lua)
// sits under the bar.
const useStyles = createStyles((theme, params: { accent: string }) => ({
  wrapper: {
    width: '100%',
    display: 'flex',
    justifyContent: 'center',
    bottom: '12%',
    position: 'absolute',
  },
  container: {
    width: 380,
  },
  panel: {
    backgroundColor: theme.other.hudGlass,
    borderRadius: theme.other.radius.md,
    overflow: 'hidden',
    boxShadow: theme.other.shadowToast,
  },
  row: {
    padding: '14px 16px 13px',
  },
  label: {
    fontFamily: theme.other.fontFamily,
    fontSize: 14,
    lineHeight: '18px',
    fontWeight: 700,
    textTransform: 'uppercase',
    letterSpacing: '0.03em',
    color: theme.other.text,
    minWidth: 0,
    whiteSpace: 'nowrap',
    overflow: 'hidden',
    textOverflow: 'ellipsis',
  },
  value: {
    fontFamily: theme.other.fontFamily,
    fontSize: 14,
    lineHeight: '18px',
    fontWeight: 700,
    letterSpacing: '0.03em',
    fontVariantNumeric: 'tabular-nums',
    color: params.accent,
    flexShrink: 0,
  },
  track: {
    height: 3,
    backgroundColor: theme.other.border,
  },
  fill: {
    height: '100%',
    backgroundColor: params.accent,
  },
  cancelHint: {
    fontFamily: theme.other.fontFamily,
    marginTop: 8,
    fontSize: 12,
    fontWeight: 600,
    textAlign: 'center',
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
            <Box className={classes.panel}>
              <Group className={classes.row} position="apart" noWrap spacing={12}>
                <Text className={classes.label}>{label}</Text>
                <Text className={classes.value}>{Math.floor(percent)}%</Text>
              </Group>
              <Box className={classes.track}>
                <Box className={classes.fill} style={{ width: `${percent}%` }} />
              </Box>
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
