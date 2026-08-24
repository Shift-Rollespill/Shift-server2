import React from 'react';
import { Box, createStyles, Text } from '@mantine/core';
import { AnimatePresence, motion } from 'framer-motion';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import LibIcon from '../../components/LibIcon';
import type { StatusNotifyProps } from '../../typings';

// Separate from NotificationWrapper on purpose — this is a distinct, simpler
// notify style (status toggles like "Seatbelt ON/OFF") that only ever slides
// up from the bottom, with a fixed neutral look, so it doesn't share state,
// styles, or the toast queue with the main `notify` action.
const MARK_COLOR = '#ffffff';

// Timeline (entrance): badge rises from the bottom + pops in -> after SETTLE_DELAY
// it shifts left by LEFT_SHIFT -> once that shift finishes, the text box grows
// out from the badge to the right. Exit runs the exact same steps in reverse.
const SETTLE_DELAY = 150;
const SHIFT_DURATION = 0.28;
const BOX_RETRACT_DELAY = 180;
const LEFT_SHIFT = 46;
const BADGE_SIZE = 38;
// Depth of the socket cut into the text box's left edge — roughly half the
// badge size so the notch's angle matches the diamond's own 45° point,
// letting it nest in snugly rather than at a mismatched angle.
const NOTCH_DEPTH = BADGE_SIZE / 2;

// Font Awesome 7 "square" (frame) + "info" (glyph), both viewBox 0 0 640 640,
// combined into one badge icon. The square is rotated 45° so it becomes a
// diamond outline matching the badge's own diamond clip-path (a square this
// size, ~448 wide inset in a 640 canvas, has a 45°-rotated bounding box of
// ~634 — just inside 640, so it doesn't get clipped by the SVG viewport).
// Only the frame rotates; the "i" stays upright in the middle.
const SquareInfoIcon: React.FC<{ size: number; color: string }> = ({ size, color }) => (
  <svg width={size} height={size} viewBox="0 0 640 640" fill={color}>
    <g transform="rotate(45 320 320)">
      <path d="M480 144C488.8 144 496 151.2 496 160L496 480C496 488.8 488.8 496 480 496L160 496C151.2 496 144 488.8 144 480L144 160C144 151.2 151.2 144 160 144L480 144zM160 96C124.7 96 96 124.7 96 160L96 480C96 515.3 124.7 544 160 544L480 544C515.3 544 544 515.3 544 480L544 160C544 124.7 515.3 96 480 96L160 96z" />
    </g>
    <g transform="translate(320 320) scale(0.55) translate(-320 -320)">
      <path d="M272 112C272 85.5 293.5 64 320 64C346.5 64 368 85.5 368 112C368 138.5 346.5 160 320 160C293.5 160 272 138.5 272 112zM224 256C224 238.3 238.3 224 256 224L320 224C337.7 224 352 238.3 352 256L352 512L384 512C401.7 512 416 526.3 416 544C416 561.7 401.7 576 384 576L256 576C238.3 576 224 561.7 224 544C224 526.3 238.3 512 256 512L288 512L288 288L256 288C238.3 288 224 273.7 224 256z" />
    </g>
  </svg>
);

// Same panel treatment TextUI already uses (theme.other.panel/border/radius.lg/
// shadowPanel) so the badge and text box read as "dark, like the rest of the
// UI" rather than inventing a new surface style.
const useStyles = createStyles((theme) => ({
  wrapper: {
    width: '100%',
    height: '100%',
    position: 'absolute',
    display: 'flex',
    alignItems: 'flex-end',
    justifyContent: 'center',
    paddingBottom: '9%',
    pointerEvents: 'none',
  },
  // Zero-footprint anchor: badge and text box are both absolutely positioned
  // off this point, so mounting/unmounting the text box never changes the
  // row's own layout size — which is what previously let the wrapper's
  // `justifyContent: center` re-center around the box's full width and yank
  // the badge further left than the intended fixed LEFT_SHIFT the moment the
  // box appeared. Both children now only ever move via the row's own `x`.
  row: {
    position: 'relative',
    height: BADGE_SIZE,
  },
  // No border/border-radius here on purpose — the diamond-exclamation SVG's
  // own outline is the badge's edge. The dark fill is clipped to the same
  // diamond silhouette (sized to match the SVG filling the box) so the icon's
  // line work sits right at the fill's boundary instead of floating inside an
  // unrelated rounded-square panel.
  badge: {
    position: 'absolute',
    top: 0,
    left: -BADGE_SIZE / 2,
    width: BADGE_SIZE,
    height: BADGE_SIZE,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: theme.other.panel,
    clipPath: 'polygon(50% 0%, 100% 50%, 50% 100%, 0% 50%)',
    filter: `drop-shadow(0 4px 10px rgba(0, 0, 0, 0.55))`,
  },
  // Flush against the badge (no gap), with a wedge cut *into* the left edge
  // (concave — a socket) instead of a point sticking out. The diamond's own
  // right point is convex, so this is the shape it can actually nest into —
  // two points touching tip-to-tip would just look like two separate spikes.
  // No border here: a plain CSS border only ever draws along the box's
  // original rectangular edges, so it wouldn't follow this clipped notch —
  // same reason the badge uses a filter drop-shadow instead of box-shadow
  // (box-shadow gets clipped too, but a border painted pre-clip would just
  // vanish along the cut edges).
  // Extra right padding reserves a "tail" past the text for the fade to
  // dissolve into, so the gradient never eats into the letters themselves.
  textBox: {
    position: 'absolute',
    top: '50%',
    left: BADGE_SIZE / 2 - 8,
    transformOrigin: 'left center',
    padding: `9px 44px 9px ${NOTCH_DEPTH + 10}px`,
    background: `linear-gradient(90deg, ${theme.other.panel} 0%, ${theme.other.panel} 65%, rgba(8, 12, 18, 0) 100%)`,
    clipPath: `polygon(0 0, 100% 0, 100% 100%, 0 100%, ${NOTCH_DEPTH}px 50%)`,
    filter: `drop-shadow(0 4px 10px rgba(0, 0, 0, 0.4))`,
  },
  text: {
    fontSize: 15,
    fontWeight: 700,
    letterSpacing: 0.3,
    color: theme.other.text,
    whiteSpace: 'nowrap',
  },
}));

const StatusNotify: React.FC = () => {
  const [visible, setVisible] = React.useState(false);
  const [shifted, setShifted] = React.useState(false);
  const [revealed, setRevealed] = React.useState(false);
  const [data, setData] = React.useState<StatusNotifyProps | null>(null);
  const timers = React.useRef<number[]>([]);
  const { classes } = useStyles();

  const clearTimers = () => {
    timers.current.forEach((id) => window.clearTimeout(id));
    timers.current = [];
  };

  const beginHide = () => {
    setRevealed(false);
    timers.current.push(
      window.setTimeout(() => {
        setShifted(false);
        timers.current.push(window.setTimeout(() => setVisible(false), SHIFT_DURATION * 1000));
      }, BOX_RETRACT_DELAY)
    );
  };

  useNuiEvent<StatusNotifyProps>('statusNotify', (payload) => {
    clearTimers();
    setData(payload);
    setShifted(false);
    setRevealed(false);
    setVisible(true);

    timers.current.push(window.setTimeout(() => setShifted(true), SETTLE_DELAY));
    timers.current.push(
      window.setTimeout(() => setRevealed(true), SETTLE_DELAY + SHIFT_DURATION * 1000)
    );
    timers.current.push(window.setTimeout(beginHide, payload.duration || 3000));
  });

  return (
    <Box className={classes.wrapper}>
      <AnimatePresence>
        {visible && data && (
          <motion.div
            initial={{ opacity: 0, y: 24 }}
            animate={{ opacity: 1, y: 0, transition: { duration: 0.22, ease: [0, 0, 0.2, 1] } }}
            exit={{ opacity: 0, y: 24, transition: { duration: 0.22, ease: [0.4, 0, 1, 1] } }}
          >
            <motion.div
              className={classes.row}
              initial={{ x: 0 }}
              animate={{ x: shifted ? -LEFT_SHIFT : 0, transition: { duration: SHIFT_DURATION, ease: [0.4, 0, 0.2, 1] } }}
            >
              <motion.div
                className={classes.badge}
                initial={{ scale: 0.4, opacity: 0 }}
                animate={{ scale: 1, opacity: 1, transition: { duration: 0.18, ease: [0, 0, 0.2, 1] } }}
              >
                {data.icon ? (
                  <LibIcon icon={data.icon} fixedWidth animation={data.iconAnimation} style={{ color: MARK_COLOR, fontSize: 16 }} />
                ) : (
                  <SquareInfoIcon size={BADGE_SIZE} color={MARK_COLOR} />
                )}
              </motion.div>

              <AnimatePresence>
                {revealed && (
                  <motion.div
                    className={classes.textBox}
                    style={{ translateY: '-50%' }}
                    initial={{ scaleX: 0, opacity: 0 }}
                    animate={{ scaleX: 1, opacity: 1, transition: { duration: 0.22, ease: [0.4, 0, 0.2, 1] } }}
                    exit={{ scaleX: 0, opacity: 0, transition: { duration: 0.16, ease: [0.4, 0, 1, 1] } }}
                  >
                    <Text className={classes.text}>{data.text}</Text>
                  </motion.div>
                )}
              </AnimatePresence>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>
    </Box>
  );
};

export default StatusNotify;
