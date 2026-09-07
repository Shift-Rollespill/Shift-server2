import { useNuiEvent } from '../../../hooks/useNuiEvent';
import { Box, createStyles, Flex, Stack, Text } from '@mantine/core';
import { useEffect, useState } from 'react';
import { ContextMenuProps } from '../../../typings';
import ContextButton from './components/ContextButton';
import { fetchNui } from '../../../utils/fetchNui';
import ReactMarkdown from 'react-markdown';
import HeaderButton from './components/HeaderButton';
import ScaleFade from '../../../transitions/ScaleFade';
import MarkdownComponents from '../../../config/MarkdownComponents';

const openMenu = (id: string | undefined) => {
  fetchNui<ContextMenuProps>('openContext', { id: id, back: true });
};

const useStyles = createStyles((theme) => ({
  container: {
    position: 'absolute',
    top: '15%',
    right: '25%',
  },
  panel: {
    display: 'flex',
    flexDirection: 'column',
    // Shrink-wraps to content (so a short menu isn't stretched to a fixed
    // size) up to a hard cap, past which the scrollable button list below
    // takes over instead of the panel just growing off-screen.
    // Both bounds are tuned to land on the original fixed 320x580 size at a
    // reference 1920x1080 (320/1920 = 16.67vw, 580/1080 ≈ 54vh) — so on a
    // normal/large monitor this renders identically to before, and only
    // shrinks below that on a smaller window/resolution instead of growing
    // past it.
    maxHeight: 'min(54vh, 620px)',
    width: 'clamp(280px, 16.67vw, 320px)',
    overflow: 'hidden',
    boxSizing: 'border-box',
    backgroundColor: theme.other.bg,
    borderRadius: theme.other.radius.lg,
    boxShadow: '0 12px 32px rgba(0, 0, 0, 0.55)',
    padding: 14,
    gap: 10,
  },
  header: {
    justifyContent: 'center',
    alignItems: 'center',
    gap: 6,
  },
  titleText: {
    flex: 1,
    color: theme.other.text,
    textAlign: 'center',
    fontWeight: 700,
    fontSize: 19,
    textTransform: 'uppercase',
    letterSpacing: 0.4,
  },
  buttonsContainer: {
    flex: 1,
    minHeight: 0,
    overflowY: 'auto',
    paddingRight: 2,
  },
  buttonsFlexWrapper: {
    gap: 2,
  },
}));

const ContextMenu: React.FC = () => {
  const { classes } = useStyles();
  const [visible, setVisible] = useState(false);
  const [contextMenu, setContextMenu] = useState<ContextMenuProps>({
    title: '',
    options: { '': { description: '', metadata: [] } },
  });

  const closeContext = () => {
    if (contextMenu.canClose === false) return;
    setVisible(false);
    fetchNui('closeContext');
  };

  // Hides the context menu on ESC
  useEffect(() => {
    if (!visible) return;

    const keyHandler = (e: KeyboardEvent) => {
      if (['Escape'].includes(e.code)) closeContext();
    };

    window.addEventListener('keydown', keyHandler);

    return () => window.removeEventListener('keydown', keyHandler);
  }, [visible]);

  useNuiEvent('hideContext', () => setVisible(false));

  useNuiEvent<ContextMenuProps>('showContext', async (data) => {
    if (visible) {
      setVisible(false);
      await new Promise((resolve) => setTimeout(resolve, 100));
    }
    setContextMenu(data);
    setVisible(true);
  });

  return (
    <Box className={classes.container}>
      <ScaleFade visible={visible}>
        <Box className={classes.panel}>
          <Flex className={classes.header}>
            {contextMenu.menu && (
              <HeaderButton icon="chevron-left" iconSize={16} handleClick={() => openMenu(contextMenu.menu)} />
            )}
            <Text className={classes.titleText}>
              <ReactMarkdown components={MarkdownComponents}>{contextMenu.title}</ReactMarkdown>
            </Text>
            <HeaderButton icon="xmark" canClose={contextMenu.canClose} iconSize={16} handleClick={closeContext} />
          </Flex>
          <Box className={classes.buttonsContainer}>
            <Stack className={classes.buttonsFlexWrapper}>
              {Object.entries(contextMenu.options).map((option, index) => (
                <ContextButton option={option} key={`context-item-${index}`} />
              ))}
            </Stack>
          </Box>
        </Box>
      </ScaleFade>
    </Box>
  );
};

export default ContextMenu;
