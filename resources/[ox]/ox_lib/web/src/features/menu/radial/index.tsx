import { Box, createStyles } from '@mantine/core';
import { AnimatePresence, motion } from 'framer-motion';
import { useEffect, useRef, useState } from 'react';
import { useNuiEvent } from '../../../hooks/useNuiEvent';
import { fetchNui } from '../../../utils/fetchNui';
import type { RadialMenuItem } from '../../../typings';
import { useLocales } from '../../../providers/LocaleProvider';
import RadialHub from './components/RadialHub';
import RadialItem from './components/RadialItem';
import RadialControls from './components/RadialControls';
import {
  CENTER,
  INNER_RADIUS,
  ITEM_RADIUS,
  OUTER_RADIUS,
  POP,
  SIZE,
  polar,
  sectorPath,
  segmentBounds,
  segmentCenter,
  unwrapAngle,
} from './components/geometry';

const PAGE_ITEMS = 6;
// Keeps the hovered wedge from touching its neighbours' dividers.
const ACTIVE_INSET = (0.6 * Math.PI) / 180;
const CONTROLS_GAP = 28;

// Ring between the hub gap and the outer edge (two circles, even-odd fill),
// so the rim stroke has no seam anywhere.
const ring = (r: number) => `M${CENTER - r} ${CENTER}a${r} ${r} 0 1 0 ${r * 2} 0a${r} ${r} 0 1 0 ${-r * 2} 0Z`;
const DISC_PATH = ring(OUTER_RADIUS - 0.5) + ring(INNER_RADIUS);

const useStyles = createStyles((theme) => ({
  wrapper: {
    position: 'absolute',
    top: '50%',
    left: '50%',
    width: SIZE,
    height: SIZE,
    transform: 'translate(-50%, -50%)',
  },
  group: {
    position: 'relative',
    width: '100%',
    height: '100%',
  },
  svg: {
    position: 'absolute',
    inset: 0,
    overflow: 'visible',
  },
  disc: {
    fill: theme.other.overlay,
    stroke: theme.other.borderSubtle,
    strokeWidth: 1,
  },
  divider: {
    stroke: theme.other.borderSubtle,
    strokeWidth: 1,
  },
  segment: {
    cursor: 'pointer',
  },
  controls: {
    position: 'absolute',
    top: SIZE + CONTROLS_GAP,
    left: '50%',
    transform: 'translateX(-50%)',
  },
}));

const RadialMenu: React.FC = () => {
  const { classes, theme } = useStyles();
  const { locale } = useLocales();
  const [visible, setVisible] = useState(false);
  const [menuItems, setMenuItems] = useState<RadialMenuItem[]>([]);
  const [hovered, setHovered] = useState<number | null>(null);
  const [mouseAngle, setMouseAngle] = useState(-90);
  const arcAngle = useRef(-90);
  const [menu, setMenu] = useState<{ items: RadialMenuItem[]; sub?: boolean; page: number }>({
    items: [],
    sub: false,
    page: 1,
  });

  const changePage = async (increment?: boolean) => {
    setVisible(false);

    const didTransition: boolean = await fetchNui('radialTransition');

    if (!didTransition) return;

    setVisible(true);
    setMenu({ ...menu, page: increment ? menu.page + 1 : menu.page - 1 });
  };

  useEffect(() => {
    setHovered(null);
    if (menu.items.length <= PAGE_ITEMS) return setMenuItems(menu.items);
    const items = menu.items.slice(
      PAGE_ITEMS * (menu.page - 1) - (menu.page - 1),
      PAGE_ITEMS * menu.page - menu.page + 1
    );
    if (PAGE_ITEMS * menu.page - menu.page + 1 < menu.items.length) {
      items[items.length - 1] = { icon: 'ellipsis-h', label: locale.ui.more, isMore: true };
    }
    setMenuItems(items);
  }, [menu.items, menu.page]);

  // The menu is always centered on screen, so the cursor's angle from the
  // screen center is its angle on the disc — drives the hub arc when the
  // cursor isn't over a segment.
  useEffect(() => {
    if (!visible) return;

    const handleMouseMove = (e: MouseEvent) => {
      const dx = e.clientX - window.innerWidth / 2;
      const dy = e.clientY - window.innerHeight / 2;
      if (dx * dx + dy * dy < 16) return;
      setMouseAngle(Math.atan2(dy, dx) * (180 / Math.PI));
    };

    window.addEventListener('mousemove', handleMouseMove);
    return () => window.removeEventListener('mousemove', handleMouseMove);
  }, [visible]);

  useNuiEvent('openRadialMenu', async (data: { items: RadialMenuItem[]; sub?: boolean; option?: string } | false) => {
    if (!data) return setVisible(false);
    let initialPage = 1;
    if (data.option) {
      data.items.findIndex(
        (item, index) => item.menu == data.option && (initialPage = Math.floor(index / PAGE_ITEMS) + 1)
      );
    }
    setMenu({ ...data, page: initialPage });
    setVisible(true);
  });

  useNuiEvent('refreshItems', (data: RadialMenuItem[]) => {
    setMenu({ ...menu, items: data });
  });

  const isTopLevel = !menu.sub && menu.page < 2;

  // Hub click and right click both step back out of a page / submenu, and
  // close the menu from the top level (the controls chip advertises this).
  const goBack = async () => {
    if (menu.page > 1) await changePage();
    else if (menu.sub) fetchNui('radialBack');
    else {
      setVisible(false);
      fetchNui('radialClose');
    }
  };

  const goBackRef = useRef(goBack);
  goBackRef.current = goBack;

  // Right click anywhere on screen, not just over the disc.
  useEffect(() => {
    if (!visible) return;

    const handleContextMenu = (e: MouseEvent) => {
      e.preventDefault();
      goBackRef.current();
    };

    window.addEventListener('contextmenu', handleContextMenu);
    return () => window.removeEventListener('contextmenu', handleContextMenu);
  }, [visible]);

  const count = menuItems.length;
  const step = count > 0 ? (Math.PI * 2) / count : 0;
  // Widest a label can be while staying inside its own wedge.
  const labelWidth = Math.min(150, count > 2 ? 2 * ITEM_RADIUS * Math.sin(step / 2) - 16 : 150);

  const targetAngle = hovered !== null && count > 0 ? (segmentCenter(hovered, count) * 180) / Math.PI : mouseAngle;
  arcAngle.current = unwrapAngle(arcAngle.current, targetAngle);

  return (
    <Box className={classes.wrapper}>
      <AnimatePresence>
        {visible && (
          <motion.div
            className={classes.group}
            initial={{ opacity: 0, scale: 0.9 }}
            animate={{ opacity: 1, scale: 1, transition: { type: 'spring', stiffness: 380, damping: 26 } }}
            exit={{ opacity: 0, scale: 0.9, transition: { duration: 0.12 } }}
          >
            <svg className={classes.svg} width={SIZE} height={SIZE} viewBox={`0 0 ${SIZE} ${SIZE}`}>
              <path className={classes.disc} d={DISC_PATH} fillRule="evenodd" />
              {count > 1 &&
                menuItems.map((_, index) => {
                  const { start } = segmentBounds(index, count);
                  const a = polar(INNER_RADIUS + 1, start);
                  const b = polar(OUTER_RADIUS - 1, start);
                  return <line key={index} className={classes.divider} x1={a.x} y1={a.y} x2={b.x} y2={b.y} />;
                })}
              {menuItems.map((item, index) => {
                const { start, end } = segmentBounds(index, count);
                const active = hovered === index;
                const inset = count > 1 ? ACTIVE_INSET : 0;
                return (
                  <motion.path
                    key={index}
                    className={classes.segment}
                    initial={false}
                    animate={{
                      d: active
                        ? sectorPath(start + inset, end - inset, OUTER_RADIUS + POP, INNER_RADIUS + 2)
                        : sectorPath(start + inset, end - inset, OUTER_RADIUS, INNER_RADIUS + 2),
                      fill: active ? theme.other.accent : 'rgba(0, 180, 200, 0)',
                    }}
                    transition={{ duration: 0.15, ease: 'easeOut' }}
                    onMouseEnter={() => setHovered(index)}
                    onMouseLeave={() => setHovered((current) => (current === index ? null : current))}
                    onClick={async () => {
                      const clickIndex =
                        menu.page === 1 ? index : PAGE_ITEMS * (menu.page - 1) - (menu.page - 1) + index;
                      if (!item.isMore) fetchNui('radialClick', clickIndex);
                      else await changePage(true);
                    }}
                  />
                );
              })}
              <RadialHub
                label={isTopLevel ? locale.ui.menu || 'Menu' : locale.ui.back || 'Back'}
                angle={arcAngle.current}
                onClick={goBack}
              />
            </svg>
            {menuItems.map((item, index) => {
              const active = hovered === index;
              const center = count === 1 ? -Math.PI / 2 : segmentCenter(index, count);
              const position = polar(active ? ITEM_RADIUS + POP / 2 : ITEM_RADIUS, center);
              return (
                <RadialItem
                  key={index}
                  item={item}
                  left={position.x}
                  top={position.y}
                  active={active}
                  maxWidth={labelWidth}
                />
              );
            })}
            <Box className={classes.controls}>
              <RadialControls
                selectLabel={locale.ui.select || 'Select'}
                backLabel={isTopLevel ? locale.ui.close : locale.ui.back || 'Back'}
              />
            </Box>
          </motion.div>
        )}
      </AnimatePresence>
    </Box>
  );
};

export default RadialMenu;
