import React from 'react';
import { Box, createStyles, useMantineTheme } from '@mantine/core';
import tinycolor from 'tinycolor2';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import { useLocales } from '../../providers/LocaleProvider';
import ScaleFade from '../../transitions/ScaleFade';
import type { ProgressbarProps } from '../../typings';

// No panel at all: an italic uppercase label with the cancel hint on the
// right ("[X] AVBRYT", only when the resource passed canCancel, using whatever
// key 'cancelprogress' is bound to — see resource/interface/client/progress.lua),
// and a thick bar underneath.
const WIDTH = 440;
const BAR_HEIGHT = 8;

const textShadow = '0 1px 2px rgba(0, 0, 0, 0.8), 0 0 6px rgba(0, 0, 0, 0.45)';

const useStyles = createStyles((theme, params: { accent: string }) => ({
  wrapper: {
    width: '100%',
    display: 'flex',
    justifyContent: 'center',
    bottom: '12%',
    position: 'absolute',
  },
  container: {
    width: WIDTH,
  },
  header: {
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 16,
    marginBottom: 6,
  },
  label: {
    fontFamily: theme.other.fontFamilyCondensed,
    fontStyle: 'italic',
    fontWeight: 700,
    fontSize: 17,
    lineHeight: '20px',
    letterSpacing: '0.02em',
    textTransform: 'uppercase',
    color: theme.other.text,
    textShadow,
    minWidth: 0,
    whiteSpace: 'nowrap',
    overflow: 'hidden',
    textOverflow: 'ellipsis',
  },
  cancel: {
    display: 'flex',
    alignItems: 'center',
    gap: 6,
    flexShrink: 0,
    fontFamily: theme.other.fontFamilyCondensed,
    fontStyle: 'italic',
    fontWeight: 700,
    fontSize: 17,
    lineHeight: '20px',
    textTransform: 'uppercase',
    color: theme.other.text,
    textShadow,
  },
  key: {
    minWidth: 22,
    padding: '0 5px',
    borderRadius: 2,
    backgroundColor: theme.other.text,
    color: theme.other.bg,
    fontStyle: 'normal',
    fontSize: 14,
    lineHeight: '19px',
    textAlign: 'center',
    textShadow: 'none',
  },
  track: {
    height: BAR_HEIGHT,
    borderRadius: 2,
    backgroundColor: 'rgba(8, 12, 18, 0.7)',
    overflow: 'hidden',
  },
  fill: {
    height: '100%',
    borderRadius: 2,
    backgroundColor: params.accent,
  },
}));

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

    // requestAnimationFrame so the fill slides every painted frame instead of
    // stepping on a fixed interval.
    const step = () => {
      if (runId.current !== thisRun) return;

      const elapsed = Date.now() - startTime;
      setPercent(Math.min(100, (elapsed / data.duration) * 100));

      if (elapsed >= data.duration) {
        setVisible(false);
        return;
      }

      frame.current = requestAnimationFrame(step);
    };

    frame.current = requestAnimationFrame(step);
  });

  return (
    <Box className={classes.wrapper}>
      <ScaleFade visible={visible} onExitComplete={() => fetchNui('progressComplete')}>
        <Box className={classes.container}>
          <Box className={classes.header}>
            <span className={classes.label}>{label}</span>
            {canCancel && (
              <span className={classes.cancel}>
                <span className={classes.key}>{cancelKeyLabel}</span>
                {locale.ui.cancel}
              </span>
            )}
          </Box>
          <Box className={classes.track}>
            <Box className={classes.fill} style={{ width: `${percent}%` }} />
          </Box>
        </Box>
      </ScaleFade>
    </Box>
  );
};

export default Progressbar;
