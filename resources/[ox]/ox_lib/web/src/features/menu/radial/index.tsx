import { Box, createStyles } from '@mantine/core';
import { AnimatePresence, motion, type Variants } from 'framer-motion';
import { useEffect, useState } from 'react';
import { useNuiEvent } from '../../../hooks/useNuiEvent';
import { fetchNui } from '../../../utils/fetchNui';
import type { RadialMenuItem } from '../../../typings';
import { useLocales } from '../../../providers/LocaleProvider';
import RadialItemButton from './components/RadialItemButton';
import RadialHub from './components/RadialHub';

const PAGE_ITEMS = 6;
const WRAPPER_SIZE = 440;
const CENTER = WRAPPER_SIZE / 2;
const ITEM_RADIUS = 150;

const useStyles = createStyles((theme) => ({
  wrapper: {
    position: 'absolute',
    top: '50%',
    left: '50%',
    width: WRAPPER_SIZE,
    height: WRAPPER_SIZE,
    transform: 'translate(-50%, -50%)',
  },
  group: {
    position: 'relative',
    width: '100%',
    height: '100%',
  },
  spokes: {
    position: 'absolute',
    inset: 0,
    pointerEvents: 'none',
  },
}));

const groupVariants: Variants = {
  hidden: { transition: { staggerChildren: 0.02, staggerDirection: -1 } },
  visible: { transition: { staggerChildren: 0.035 } },
};

const degToRad = (deg: number) => deg * (Math.PI / 180);

const RadialMenu: React.FC = () => {
  const { classes, theme } = useStyles();
  const { locale } = useLocales();
  const [visible, setVisible] = useState(false);
  const [menuItems, setMenuItems] = useState<RadialMenuItem[]>([]);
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

  const isTopLevelClosed = !menu.sub && menu.page < 2;

  const itemPositions = menuItems.map((item, index) => {
    const angle = degToRad((360 / menuItems.length) * index);
    return {
      item,
      index,
      left: CENTER + ITEM_RADIUS * Math.sin(angle),
      top: CENTER - ITEM_RADIUS * Math.cos(angle),
    };
  });

  return (
    <Box
      className={classes.wrapper}
      onContextMenu={async () => {
        if (menu.page > 1) await changePage();
        else if (menu.sub) fetchNui('radialBack');
      }}
    >
      <AnimatePresence>
        {visible && (
          <motion.div
            className={classes.group}
            initial="hidden"
            animate="visible"
            exit="hidden"
            variants={groupVariants}
          >
            <svg className={classes.spokes} width={WRAPPER_SIZE} height={WRAPPER_SIZE}>
              {itemPositions.map(({ left, top, index }) => (
                <line
                  key={index}
                  x1={CENTER}
                  y1={CENTER}
                  x2={left}
                  y2={top}
                  stroke={theme.other.border}
                  strokeWidth={1.5}
                  strokeDasharray="5 5"
                />
              ))}
            </svg>
            <RadialHub
              left={CENTER}
              top={CENTER}
              icon={isTopLevelClosed ? 'xmark' : 'arrow-rotate-left'}
              onClick={async () => {
                if (menu.page > 1) await changePage();
                else if (menu.sub) fetchNui('radialBack');
                else {
                  setVisible(false);
                  fetchNui('radialClose');
                }
              }}
            />
            {itemPositions.map(({ item, index, left, top }) => (
              <RadialItemButton
                key={index}
                item={item}
                left={left}
                top={top}
                onClick={async () => {
                  const clickIndex =
                    menu.page === 1 ? index : PAGE_ITEMS * (menu.page - 1) - (menu.page - 1) + index;
                  if (!item.isMore) fetchNui('radialClick', clickIndex);
                  else await changePage(true);
                }}
              />
            ))}
          </motion.div>
        )}
      </AnimatePresence>
    </Box>
  );
};

export default RadialMenu;
