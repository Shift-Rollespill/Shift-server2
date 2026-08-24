import React from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { Box, createStyles, Group, Stack } from '@mantine/core';
import ReactMarkdown from 'react-markdown';
import ScaleFade from '../../transitions/ScaleFade';
import remarkGfm from 'remark-gfm';
import type { TextUiPosition, TextUiProps, TextUiWorldPosition } from '../../typings';
import MarkdownComponents from '../../config/MarkdownComponents';
import LibIcon from '../../components/LibIcon';

// Matches lines like "[E] - Open garage" or "[E] Open garage" — the
// bracketed token becomes a standalone key-cap badge, the remainder becomes
// the label next to it. Lines that don't match render as plain text so
// arbitrary/non-keybind textUi calls still work unchanged.
const KEY_LINE = /^\[([^\]]{1,10})\]\s*-?\s*(.*)$/;

type ParsedLine = { key: string; label: string } | { key: null; label: string };

const parseLines = (text: string): ParsedLine[] =>
  text
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter((line) => line.length > 0)
    .map((line) => {
      const match = line.match(KEY_LINE);
      return match ? { key: match[1], label: match[2] } : { key: null, label: line };
    });

// Same non-Latin-layout fallback used by the skill check's key handling, so a
// pressed physical key still resolves to the same letter the badge shows.
const CAPITAL_HETA_CODE = 880;
const resolveKey = (e: KeyboardEvent) => {
  const isNonLatin = e.key.charCodeAt(0) >= CAPITAL_HETA_CODE;
  let key = e.key.toLowerCase();
  if (isNonLatin) {
    if (e.code.indexOf('Key') === 0 && e.code.length === 4) key = e.code.charAt(3);
    if (e.code.indexOf('Digit') === 0 && e.code.length === 6) key = e.code.charAt(5);
  }
  return key.toLowerCase();
};

const useStyles = createStyles((theme, params: { position?: TextUiPosition }) => ({
  wrapper: {
    height: '100%',
    width: '100%',
    position: 'absolute',
    display: 'flex',
    alignItems:
      params.position === 'top-center' ? 'baseline' : params.position === 'bottom-center' ? 'flex-end' : 'center',
    justifyContent:
      params.position === 'right-center' ? 'flex-end' : params.position === 'left-center' ? 'flex-start' : 'center',
  },
  worldWrapper: {
    position: 'absolute',
    transform: 'translate(-50%, -100%)',
    marginTop: -12,
    pointerEvents: 'none',
  },
  container: {
    position: 'relative',
    fontSize: 13,
    padding: '9px 14px',
    margin: 8,
    backgroundColor: theme.other.panel,
    color: theme.other.text,
    fontFamily: theme.other.fontFamily,
    borderRadius: theme.other.radius.lg,
    border: `1px solid ${theme.other.border}`,
    boxShadow: theme.other.shadowPanel,
  },
  cornerMark: {
    position: 'absolute',
    width: 9,
    height: 9,
    opacity: 0.55,
    pointerEvents: 'none',
  },
  cornerTopRight: {
    top: 5,
    right: 5,
    borderTop: `1.5px solid ${theme.other.accent}`,
    borderRight: `1.5px solid ${theme.other.accent}`,
  },
  cornerBottomRight: {
    bottom: 5,
    right: 5,
    borderBottom: `1.5px solid ${theme.other.accent}`,
    borderRight: `1.5px solid ${theme.other.accent}`,
  },
  keyRow: {
    margin: 6,
  },
  keyBadge: {
    flexShrink: 0,
    width: 32,
    height: 32,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: theme.other.panelSolid,
    color: theme.other.text,
    fontWeight: 800,
    fontSize: 16,
    borderRadius: theme.other.radius.sm,
    border: `1px solid ${theme.other.border}`,
    boxShadow: theme.other.shadowPanel,
    transition: 'background-color 80ms ease, color 80ms ease',
  },
  keyBadgeActive: {
    flexShrink: 0,
    width: 32,
    height: 32,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: theme.other.accent,
    color: theme.other.panelSolid,
    fontWeight: 800,
    fontSize: 16,
    borderRadius: theme.other.radius.sm,
    border: `1px solid ${theme.other.accent}`,
    boxShadow: theme.other.shadowPanel,
    transition: 'background-color 80ms ease, color 80ms ease',
  },
  label: {
    color: theme.other.text,
    fontWeight: 700,
    fontSize: 14,
    letterSpacing: 0.3,
    textShadow: '0 1px 3px rgba(0, 0, 0, 0.85)',
    whiteSpace: 'nowrap',
  },
}));

const TextUI: React.FC = () => {
  const [data, setData] = React.useState<TextUiProps>({
    text: '',
    position: 'right-center',
  });
  const [visible, setVisible] = React.useState(false);
  const [worldPos, setWorldPos] = React.useState<TextUiWorldPosition | null>(null);
  const [pressedKeys, setPressedKeys] = React.useState<Record<string, boolean>>({});
  const { classes, theme } = useStyles({ position: data.position });

  useNuiEvent<TextUiProps>('textUi', (data) => {
    if (!data.position) data.position = 'right-center'; // Default right position
    if (!data.world) setWorldPos(null);
    setData(data);
    setVisible(true);
  });

  useNuiEvent('textUiHide', () => {
    setVisible(false);
    setWorldPos(null);
  });

  useNuiEvent<TextUiWorldPosition>('textUiWorldPosition', (pos) => setWorldPos(pos));

  const lines = parseLines(data.text);
  const hasKeyLines = lines.some((line) => line.key);

  // In world mode we're still waiting on the first textUiWorldPosition tick,
  // or the anchor point has walked off-screen — either way, nothing to show.
  const isVisible = data.world ? visible && !!worldPos?.onScreen : visible;

  // Live key-press feedback on the badges — only listens while a key-line
  // prompt is actually showing, and tracks each displayed key independently
  // so e.g. "[E]" and "[G]" can light up separately.
  React.useEffect(() => {
    if (!isVisible || !hasKeyLines) return;

    const down = (e: KeyboardEvent) => {
      const key = resolveKey(e);
      setPressedKeys((prev) => (prev[key] ? prev : { ...prev, [key]: true }));
    };
    const up = (e: KeyboardEvent) => {
      const key = resolveKey(e);
      setPressedKeys((prev) => {
        if (!(key in prev)) return prev;
        const next = { ...prev };
        delete next[key];
        return next;
      });
    };

    window.addEventListener('keydown', down);
    window.addEventListener('keyup', up);
    return () => {
      window.removeEventListener('keydown', down);
      window.removeEventListener('keyup', up);
      setPressedKeys({});
    };
  }, [isVisible, hasKeyLines]);

  const content = (
    <ScaleFade visible={isVisible}>
      {hasKeyLines ? (
        <Stack spacing={6} className={classes.keyRow} style={data.style}>
          {lines.map((line, index) => (
            <Group key={index} spacing={8} noWrap align="center">
              {line.key && (
                <Box className={pressedKeys[line.key.toLowerCase()] ? classes.keyBadgeActive : classes.keyBadge}>
                  {line.key.toUpperCase()}
                </Box>
              )}
              <Box className={classes.label}>{line.label}</Box>
            </Group>
          ))}
        </Stack>
      ) : (
        <Box style={data.style} className={classes.container}>
          <Box className={`${classes.cornerMark} ${classes.cornerTopRight}`} />
          <Box className={`${classes.cornerMark} ${classes.cornerBottomRight}`} />
          <Group spacing={12}>
            {data.icon && (
              <LibIcon
                icon={data.icon}
                fixedWidth
                size="lg"
                animation={data.iconAnimation}
                style={{
                  color: data.iconColor || theme.other.accent,
                  alignSelf: !data.alignIcon || data.alignIcon === 'center' ? 'center' : 'start',
                }}
              />
            )}
            <ReactMarkdown components={MarkdownComponents} remarkPlugins={[remarkGfm]}>
              {data.text}
            </ReactMarkdown>
          </Group>
        </Box>
      )}
    </ScaleFade>
  );

  if (data.world) {
    return (
      <Box
        className={classes.worldWrapper}
        style={{ left: `${(worldPos?.x ?? 0) * 100}%`, top: `${(worldPos?.y ?? 0) * 100}%` }}
      >
        {content}
      </Box>
    );
  }

  return <Box className={classes.wrapper}>{content}</Box>;
};

export default TextUI;
