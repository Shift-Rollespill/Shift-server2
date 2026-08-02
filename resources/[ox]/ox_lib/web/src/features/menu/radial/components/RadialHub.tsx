import { Box, createStyles } from '@mantine/core';
import { motion, type Variants } from 'framer-motion';
import { useEffect, useState } from 'react';
import { IconProp } from '@fortawesome/fontawesome-svg-core';
import LibIcon from '../../../../components/LibIcon';

const HUB_SIZE = 84;
const HUB_CENTER_SIZE = 58;
const HUB_RING_RADIUS = 36;
const HUB_RING_STROKE = 5;
const HUB_RING_CIRCUMFERENCE = 2 * Math.PI * HUB_RING_RADIUS;
// Angular width of the highlighted arc — wide enough to read clearly as
// "pointing" in the mouse's direction without looking like a full gauge.
const HUB_ARC_WIDTH_DEG = 56;
const HUB_ARC_LENGTH = (HUB_ARC_WIDTH_DEG / 360) * HUB_RING_CIRCUMFERENCE;

const useStyles = createStyles((theme) => ({
  hub: {
    position: 'absolute',
    cursor: 'pointer',
    width: HUB_SIZE,
    height: HUB_SIZE,
  },
  hubCenter: {
    position: 'absolute',
    left: '50%',
    top: '50%',
    transform: 'translate(-50%, -50%)',
    width: HUB_CENTER_SIZE,
    height: HUB_CENTER_SIZE,
    borderRadius: '50%',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: theme.other.panel,
    border: `1px solid ${theme.other.border}`,
    boxShadow: theme.other.shadowPanel,
    color: theme.other.text,
  },
  hubArc: {
    filter: 'drop-shadow(0 0 6px rgba(0, 180, 200, 0.7))',
    transition: 'transform 90ms linear',
  },
}));

// x/y stay pinned at -50% in every variant so the hub is always centered on
// its (left, top) anchor point while scale/opacity animate independently —
// same trick as RadialItemButton.
export const hubVariants: Variants = {
  hidden: { opacity: 0, scale: 0.5, x: '-50%', y: '-50%', rotateX: 40 },
  visible: {
    opacity: 1,
    scale: 1,
    x: '-50%',
    y: '-50%',
    rotateX: 0,
    transition: { type: 'spring', stiffness: 380, damping: 24 },
  },
};

interface Props {
  left: number;
  top: number;
  icon: IconProp;
  onClick: () => void;
}

// The ring's highlighted arc always points toward the current mouse
// position relative to the screen center (the radial menu is always
// centered on screen), so the hub doubles as a directional compass instead
// of a static close button.
const RadialHub: React.FC<Props> = ({ left, top, icon, onClick }) => {
  const { classes, theme } = useStyles();
  const [mouseAngle, setMouseAngle] = useState(0);

  useEffect(() => {
    const handleMouseMove = (e: MouseEvent) => {
      const dx = e.clientX - window.innerWidth / 2;
      const dy = e.clientY - window.innerHeight / 2;
      setMouseAngle(Math.atan2(dy, dx) * (180 / Math.PI));
    };

    window.addEventListener('mousemove', handleMouseMove);
    return () => window.removeEventListener('mousemove', handleMouseMove);
  }, []);

  return (
    <motion.div
      className={classes.hub}
      style={{ left, top, transformPerspective: 900 }}
      variants={hubVariants}
      whileHover={{ scale: 1.08 }}
      whileTap={{ scale: 0.92 }}
      onClick={onClick}
    >
      <svg width={HUB_SIZE} height={HUB_SIZE} viewBox={`0 0 ${HUB_SIZE} ${HUB_SIZE}`}>
        <circle
          cx={HUB_SIZE / 2}
          cy={HUB_SIZE / 2}
          r={HUB_RING_RADIUS}
          fill="none"
          stroke={theme.other.border}
          strokeWidth={HUB_RING_STROKE}
        />
        <circle
          cx={HUB_SIZE / 2}
          cy={HUB_SIZE / 2}
          r={HUB_RING_RADIUS}
          fill="none"
          stroke={theme.other.accent}
          strokeWidth={HUB_RING_STROKE}
          strokeLinecap="round"
          strokeDasharray={`${HUB_ARC_LENGTH} ${HUB_RING_CIRCUMFERENCE - HUB_ARC_LENGTH}`}
          transform={`rotate(${mouseAngle - HUB_ARC_WIDTH_DEG / 2} ${HUB_SIZE / 2} ${HUB_SIZE / 2})`}
          className={classes.hubArc}
        />
      </svg>
      <Box className={classes.hubCenter}>
        <LibIcon icon={icon} fixedWidth size="lg" />
      </Box>
    </motion.div>
  );
};

export default RadialHub;
