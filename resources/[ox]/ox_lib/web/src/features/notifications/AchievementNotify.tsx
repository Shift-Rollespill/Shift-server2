import React from 'react';
import { Box, createStyles, Text } from '@mantine/core';
import { AnimatePresence, motion } from 'framer-motion';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import LibIcon from '../../components/LibIcon';
import type { AchievementNotifyProps } from '../../typings';

// Full copy of StatusNotify.tsx's structure (same clip-path diamond, same
// notch/fade text box, same phased reveal timeline) on purpose — kept as an
// independent file per variant rather than a shared component, so each
// notify style can be tuned on its own without touching the others.
const MARK_COLOR = '#3fb655';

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

// Font Awesome 7 "square" (frame) + "check" (glyph), both viewBox 0 0 640
// 640, combined into one badge icon — same pattern as StatusNotify's
// SquareInfoIcon. The square is rotated 45° so it becomes a diamond outline
// matching the badge's own diamond clip-path; only the frame rotates, the
// checkmark stays upright in the middle.
const SquareCheckIcon: React.FC<{ size: number; color: string }> = ({ size, color }) => (
  <svg width={size} height={size} viewBox="0 0 640 640" fill={color}>
    <g transform="rotate(45 320 320)">
      <path d="M480 144C488.8 144 496 151.2 496 160L496 480C496 488.8 488.8 496 480 496L160 496C151.2 496 144 488.8 144 480L144 160C144 151.2 151.2 144 160 144L480 144zM160 96C124.7 96 96 124.7 96 160L96 480C96 515.3 124.7 544 160 544L480 544C515.3 544 544 515.3 544 480L544 160C544 124.7 515.3 96 480 96L160 96z" />
    </g>
    <g transform="translate(320 320) scale(0.55) translate(-320 -320)">
      <path d="M530.8 134.1C545.1 144.5 548.3 164.5 537.9 178.8L281.9 530.8C276.4 538.4 267.9 543.1 258.5 543.9C249.1 544.7 240 541.2 233.4 534.6L105.4 406.6C92.9 394.1 92.9 373.8 105.4 361.3C117.9 348.8 138.2 348.8 150.7 361.3L252.2 462.8L486.2 141.1C496.6 126.8 516.6 123.6 530.9 134z" />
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
  // No border/border-radius here on purpose — the dark fill is clipped to a
  // diamond silhouette, and the icon sits centered inside it.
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

const AchievementNotify: React.FC = () => {
  const [visible, setVisible] = React.useState(false);
  const [shifted, setShifted] = React.useState(false);
  const [revealed, setRevealed] = React.useState(false);
  const [data, setData] = React.useState<AchievementNotifyProps | null>(null);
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

  useNuiEvent<AchievementNotifyProps>('achievementNotify', (payload) => {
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
                  <SquareCheckIcon size={BADGE_SIZE} color={MARK_COLOR} />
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

export default AchievementNotify;
