import { useNuiEvent } from '../../hooks/useNuiEvent';
import { toast, Toaster } from 'react-hot-toast';
import ReactMarkdown from 'react-markdown';
import { Box, createStyles } from '@mantine/core';
import { motion } from 'framer-motion';
import React from 'react';
import tinycolor from 'tinycolor2';
import type { NotificationProps } from '../../typings';
import MarkdownComponents from '../../config/MarkdownComponents';
import LibIcon from '../../components/LibIcon';
import { tokens } from '../../theme/tokens';

// Same look as the Figma "Notify" component (pixel-measured from the reference
// screenshot) at ~80% of its size: a square icon block, a small gap, then the
// message bar. Both pieces are translucent, square-cornered, no shadow.
const BLOCK_SIZE = 40;
const GAP = 5;
const BAR_MIN_WIDTH = 260;
const BAR_MAX_WIDTH = 420;
const GLYPH_SCALE = 0.8;
// Every notification is shown here, whatever position the script asked for.
const POSITION = 'top-left';
const MAX_VISIBLE = 4;
// Gap between stacked toasts.
const TOASTER_GUTTER = 6;

const useStyles = createStyles((theme, params: { color: string; compact: boolean }) => ({
  container: {
    display: 'flex',
    alignItems: 'flex-start',
    gap: GAP,
    fontFamily: theme.other.fontFamilyCondensed,
    color: theme.other.text,
  },
  // Always square: its side follows the message bar's height (see NotificationCard).
  iconBlock: {
    flexShrink: 0,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: theme.other.notifyBg,
  },
  // Glow sits on the glyph only — on the block it would outline the whole box.
  glyph: {
    display: 'flex',
    color: params.color,
    filter: `drop-shadow(0 0 6px ${tinycolor(params.color).setAlpha(0.75).toRgbString()})`,
  },
  bar: {
    minWidth: BAR_MIN_WIDTH,
    maxWidth: BAR_MAX_WIDTH,
    minHeight: BLOCK_SIZE,
    padding: params.compact ? '6px 18px 7px' : '8px 18px',
    display: 'flex',
    alignItems: 'center',
    gap: 12,
    backgroundColor: theme.other.notifyBg,
  },
  // auto basis so the bar grows with the text (up to BAR_MAX_WIDTH) before wrapping.
  text: {
    flex: '1 1 auto',
    minWidth: 0,
  },
  message: {
    fontFamily: theme.other.fontFamilyCondensed,
    fontWeight: 500,
    fontSize: params.compact ? 17 : 20,
    lineHeight: params.compact ? '20px' : '24px',
    color: theme.other.text,
    overflowWrap: 'anywhere',
    '& p': { margin: 0 },
  },
  description: {
    fontFamily: theme.other.fontFamilyCondensed,
    fontWeight: 400,
    fontSize: 14,
    lineHeight: '17px',
    color: theme.other.textMuted,
    overflowWrap: 'anywhere',
    '& p': { margin: 0 },
  },
  count: {
    flexShrink: 0,
    fontFamily: theme.other.fontFamilyCondensed,
    fontWeight: 500,
    fontSize: 17,
    lineHeight: '20px',
    color: params.color,
  },
}));

type Glyph = 'exclamation' | 'check' | 'cross';

// Same shapes as the Figma glyphs: a thick "!" for info/warning, a check for
// success and an X for errors — all filled with currentColor so the icon
// block's type color drives them. Drawn at GLYPH_SCALE of the Figma size.
const NotifyGlyph: React.FC<{ glyph: Glyph }> = ({ glyph }) => {
  if (glyph === 'check')
    return (
      <svg width={28 * GLYPH_SCALE} height={22 * GLYPH_SCALE} viewBox="0 0 28 22" fill="none">
        <path d="M3 11.5 10 18.5 25 3.5" stroke="currentColor" strokeWidth={5} strokeLinecap="round" strokeLinejoin="round" />
      </svg>
    );

  if (glyph === 'cross')
    return (
      <svg width={22 * GLYPH_SCALE} height={22 * GLYPH_SCALE} viewBox="0 0 22 22" fill="none">
        <path d="M3.5 3.5 18.5 18.5M18.5 3.5 3.5 18.5" stroke="currentColor" strokeWidth={5} strokeLinecap="round" />
      </svg>
    );

  return (
    <svg width={10 * GLYPH_SCALE} height={34 * GLYPH_SCALE} viewBox="0 0 10 34" fill="currentColor">
      <rect x={2.5} y={0} width={5} height={23} rx={2} />
      <circle cx={5} cy={30.5} r={3.5} />
    </svg>
  );
};

const getTypeStyle = (type?: string): { color: string; glyph: Glyph } => {
  switch (type) {
    case 'error':
      return { color: tokens.danger, glyph: 'cross' };
    case 'success':
      return { color: tokens.success, glyph: 'check' };
    case 'warning':
      return { color: tokens.warning, glyph: 'exclamation' };
    default:
      return { color: tokens.accent, glyph: 'exclamation' };
  }
};

// Straight in from (and back out to) the left screen edge. No fade — older
// toasts are pushed down by react-hot-toast itself.
const slideOffset = { x: '-120%' };
const enterTransition = { duration: 0.3, ease: [0.22, 1, 0.36, 1] };
const exitTransition = { duration: 0.25, ease: [0.4, 0, 1, 1] };

// Toasts currently on screen, in the order they were last shown. Kept outside
// React so a burst of notifies in one tick still sees each other.
interface ActiveNotify {
  groupKey: string;
  contentKey: string;
  count: number;
}
const active = new Map<string, ActiveNotify>();
let nextId = 0;

const Notifications: React.FC = () => {
  useNuiEvent<NotificationProps>('notify', (data) => {
    if (!data.title && !data.description) return;

    const duration = data.duration || 3000;
    const contentKey = [data.type, data.title, data.description, data.icon?.toString()].join('|');
    // A script-supplied id updates that notification in place; otherwise the
    // same text again is folded into the one already showing as x2, x3, ...
    const groupKey = data.id !== undefined ? `id:${data.id}` : contentKey;

    let toastId: string | undefined;
    let count = 1;

    for (const [id, entry] of active) {
      if (entry.groupKey !== groupKey) continue;
      toastId = id;
      count = entry.contentKey === contentKey ? entry.count + 1 : 1;
      break;
    }

    if (!toastId) {
      toastId = data.id !== undefined ? data.id.toString() : `notify-${++nextId}`;

      // Oldest ones make room (Map keeps insertion order, and a repeat is
      // re-inserted below so it counts as the newest).
      for (const id of active.keys()) {
        if (active.size < MAX_VISIBLE) break;
        active.delete(id);
        toast.dismiss(id);
      }
    }

    active.delete(toastId);
    active.set(toastId, { groupKey, contentKey, count });

    const typeStyle = getTypeStyle(data.type);
    const color = data.iconColor ? tinycolor(data.iconColor).toRgbString() : typeStyle.color;
    const id = toastId;

    // Reusing the id makes react-hot-toast update the existing toast in place
    // and restart its timer, instead of stacking a copy.
    toast.custom(
      (t) => <NotificationCard id={id} visible={t.visible} color={color} glyph={typeStyle.glyph} data={data} count={count} />,
      {
        id,
        duration: duration,
        position: POSITION,
      }
    );
  });

  return <Toaster gutter={TOASTER_GUTTER} />;
};

const NotificationCard: React.FC<{
  id: string;
  visible: boolean;
  color: string;
  glyph: Glyph;
  data: NotificationProps;
  count: number;
}> = ({ id, visible, color, glyph, data, count }) => {
  // One line of text when only a title or only a description is sent (the
  // reference look); with both, the two lines are set a bit tighter.
  const message = data.title || data.description!;
  const secondary = data.title ? data.description : undefined;
  const { classes } = useStyles({ color, compact: !!secondary });

  // Timed out or pushed out: free the slot and stop counting repeats into it.
  React.useEffect(() => {
    if (!visible) active.delete(id);
  }, [visible, id]);

  // The icon block is a square as tall as the message bar, so a two-line
  // (or wrapped) notification gets a bigger square instead of a tall strip.
  const barRef = React.useRef<HTMLDivElement>(null);
  const [blockSize, setBlockSize] = React.useState(BLOCK_SIZE);

  React.useLayoutEffect(() => {
    const bar = barRef.current;
    if (!bar) return;

    const update = () => setBlockSize(Math.max(BLOCK_SIZE, Math.round(bar.offsetHeight)));
    update();

    const observer = new ResizeObserver(update);
    observer.observe(bar);
    return () => observer.disconnect();
  }, []);

  return (
    <motion.div
      initial={slideOffset}
      animate={visible ? { x: 0, transition: enterTransition } : { ...slideOffset, transition: exitTransition }}
    >
      <Box className={classes.container} sx={data.style}>
        <div className={classes.iconBlock} style={{ width: blockSize, height: blockSize }}>
          <div className={classes.glyph}>
            {data.icon ? (
              <LibIcon icon={data.icon} fixedWidth style={{ fontSize: 19 }} animation={data.iconAnimation} />
            ) : (
              <NotifyGlyph glyph={glyph} />
            )}
          </div>
        </div>
        <div ref={barRef} className={classes.bar}>
          <div className={classes.text}>
            {data.title ? (
              <div className={classes.message}>{message}</div>
            ) : (
              <ReactMarkdown components={MarkdownComponents} className={`${classes.message} description`}>
                {message}
              </ReactMarkdown>
            )}
            {secondary && (
              <ReactMarkdown components={MarkdownComponents} className={`${classes.description} description`}>
                {secondary}
              </ReactMarkdown>
            )}
          </div>
          {count > 1 && (
            <motion.span
              key={count}
              className={classes.count}
              initial={{ scale: 1.5 }}
              animate={{ scale: 1 }}
              transition={{ type: 'spring', stiffness: 500, damping: 18 }}
            >
              x{count}
            </motion.span>
          )}
        </div>
      </Box>
    </motion.div>
  );
};

export default Notifications;
