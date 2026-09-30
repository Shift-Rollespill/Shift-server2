import { createStyles } from '@mantine/core';
import { IconProp } from '@fortawesome/fontawesome-svg-core';
import LibIcon from '../../../../components/LibIcon';
import { isIconUrl } from '../../../../utils/isIconUrl';
import type { RadialMenuItem } from '../../../../typings';

const useStyles = createStyles((theme, params: { active: boolean; maxWidth: number }) => ({
  item: {
    position: 'absolute',
    transform: 'translate(-50%, -50%)',
    display: 'flex',
    flexDirection: 'column',
    alignItems: 'center',
    gap: 7,
    pointerEvents: 'none',
    color: params.active ? theme.other.bg : theme.other.text,
    transition: 'left 150ms ease-out, top 150ms ease-out, color 150ms ease-out',
  },
  icon: {
    fontSize: 24,
    lineHeight: 1,
  },
  iconImage: {
    objectFit: 'contain',
  },
  label: {
    maxWidth: params.maxWidth,
    fontFamily: theme.other.fontFamily,
    fontSize: 11,
    fontWeight: 700,
    lineHeight: '14px',
    letterSpacing: '0.06em',
    textTransform: 'uppercase',
    textAlign: 'center',
    whiteSpace: 'nowrap',
    overflow: 'hidden',
    textOverflow: 'ellipsis',
  },
}));

interface Props {
  item: RadialMenuItem;
  left: number;
  top: number;
  active: boolean;
  maxWidth: number;
}

// Icon + label drawn on top of a segment. Purely visual — the segment path
// underneath handles hover and clicks.
const RadialItem: React.FC<Props> = ({ item, left, top, active, maxWidth }) => {
  const { classes } = useStyles({ active, maxWidth });

  return (
    <div className={classes.item} style={{ left, top }}>
      {typeof item.icon === 'string' && isIconUrl(item.icon) ? (
        <img
          src={item.icon}
          className={classes.iconImage}
          style={{ width: item.iconWidth || 28, height: item.iconHeight || 28 }}
          alt=""
        />
      ) : (
        <LibIcon icon={item.icon as IconProp} fixedWidth className={classes.icon} />
      )}
      <span className={classes.label}>{item.label}</span>
    </div>
  );
};

export default RadialItem;
