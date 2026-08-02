import { createStyles } from '@mantine/core';
import { motion, type Variants } from 'framer-motion';
import { IconProp } from '@fortawesome/fontawesome-svg-core';
import LibIcon from '../../../../components/LibIcon';
import { isIconUrl } from '../../../../utils/isIconUrl';
import type { RadialMenuItem } from '../../../../typings';

const useStyles = createStyles((theme) => ({
  wrapper: {
    position: 'absolute',
    display: 'flex',
    flexDirection: 'column',
    alignItems: 'center',
    gap: 6,
    cursor: 'pointer',
  },
  button: {
    width: 64,
    height: 64,
    borderRadius: '50%',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: theme.other.panel,
    border: `1px solid ${theme.other.border}`,
    boxShadow: theme.other.shadowPanel,
    color: theme.other.text,
  },
  iconImage: {
    width: 28,
    height: 28,
    objectFit: 'contain',
    pointerEvents: 'none',
  },
  label: {
    maxWidth: 92,
    fontSize: 11.5,
    fontWeight: 600,
    textAlign: 'center',
    color: theme.other.text,
    whiteSpace: 'nowrap',
    overflow: 'hidden',
    textOverflow: 'ellipsis',
    textShadow: '0 1px 3px rgba(0, 0, 0, 0.85)',
  },
}));

// x/y stay pinned at -50% in every variant so the wrapper is always centered
// on its (left, top) anchor point while scale/opacity animate independently.
export const radialItemVariants: Variants = {
  hidden: { opacity: 0, scale: 0.3, x: '-50%', y: '-50%', rotateX: 40 },
  visible: {
    opacity: 1,
    scale: 1,
    x: '-50%',
    y: '-50%',
    rotateX: 0,
    transition: { type: 'spring', stiffness: 380, damping: 22 },
  },
};

interface Props {
  item: RadialMenuItem;
  left: number;
  top: number;
  onClick: () => void;
}

const RadialItemButton: React.FC<Props> = ({ item, left, top, onClick }) => {
  const { classes, theme } = useStyles();

  return (
    <motion.div
      className={classes.wrapper}
      style={{ left, top, transformPerspective: 900 }}
      variants={radialItemVariants}
      onClick={onClick}
    >
      <motion.div
        className={classes.button}
        whileHover={{
          scale: 1.08,
          borderColor: theme.other.accent,
          boxShadow: `0 0 18px rgba(0, 180, 200, 0.55), ${theme.other.shadowPanel}`,
        }}
        whileTap={{ scale: 0.92 }}
        transition={{ duration: 0.15 }}
      >
        {typeof item.icon === 'string' && isIconUrl(item.icon) ? (
          <img src={item.icon} className={classes.iconImage} alt="" />
        ) : (
          <LibIcon icon={item.icon as IconProp} fixedWidth size="lg" />
        )}
      </motion.div>
      <span className={classes.label}>{item.label}</span>
    </motion.div>
  );
};

export default RadialItemButton;
