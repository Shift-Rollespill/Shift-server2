import { Box, Button, createStyles, Group, Modal, Stack } from '@mantine/core';
import { useState } from 'react';
import ReactMarkdown from 'react-markdown';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import { useLocales } from '../../providers/LocaleProvider';
import remarkGfm from 'remark-gfm';
import type { AlertProps } from '../../typings';
import MarkdownComponents from '../../config/MarkdownComponents';
import LibIcon from '../../components/LibIcon';
import { cancelButtonSx, confirmButtonSx, modalShellStyles, modalTiltTransition } from './dialogTheme';

// Small diagonal notches cut from two opposite corners of each button —
// the distinctive beveled-button motif from the reference design.
const CUT_CORNERS = 'polygon(0 0, calc(100% - 10px) 0, 100% 10px, 100% 100%, 10px 100%, 0 calc(100% - 10px))';

const useStyles = createStyles((theme) => ({
  contentStack: {
    color: theme.other.text,
  },
  callout: {
    display: 'flex',
    alignItems: 'center',
    gap: 10,
    padding: '10px 14px',
    backgroundColor: 'rgba(255, 255, 255, 0.04)',
    border: `1px solid ${theme.other.border}`,
    borderRadius: theme.other.radius.md,
  },
  calloutIcon: {
    flexShrink: 0,
    width: 26,
    height: 26,
    borderRadius: '50%',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: theme.other.infoSoft,
    color: theme.other.info,
  },
  calloutText: {
    color: theme.other.text,
    fontSize: 14,
  },
}));

const AlertDialog: React.FC = () => {
  const { locale } = useLocales();
  const { classes } = useStyles();
  const [opened, setOpened] = useState(false);
  const [dialogData, setDialogData] = useState<AlertProps>({
    header: '',
    content: '',
  });

  const closeAlert = (button: string) => {
    setOpened(false);
    fetchNui('closeAlert', button);
  };

  useNuiEvent('sendAlert', (data: AlertProps) => {
    setDialogData(data);
    setOpened(true);
  });

  useNuiEvent('closeAlertDialog', () => {
    setOpened(false);
  });

  return (
    <>
      <Modal
        opened={opened}
        centered={dialogData.centered}
        size={dialogData.size || 'md'}
        overflow={dialogData.overflow ? 'inside' : 'outside'}
        closeOnClickOutside={false}
        onClose={() => {
          setOpened(false);
          closeAlert('cancel');
        }}
        withCloseButton={false}
        overlayOpacity={0.5}
        exitTransitionDuration={150}
        transition={modalTiltTransition}
        styles={(theme) => {
          const shell = modalShellStyles(theme);
          return { ...shell, title: { ...shell.title, textAlign: 'left', color: theme.other.accent } };
        }}
        title={<ReactMarkdown components={MarkdownComponents}>{dialogData.header}</ReactMarkdown>}
      >
        <Stack className={classes.contentStack}>
          <Group className={classes.callout} noWrap align="flex-start">
            <Box className={classes.calloutIcon}>
              <LibIcon icon="circle-info" fixedWidth size="sm" />
            </Box>
            <ReactMarkdown
              remarkPlugins={[remarkGfm]}
              className={classes.calloutText}
              components={{
                ...MarkdownComponents,
                img: ({ ...props }) => <img style={{ maxWidth: '100%', maxHeight: '100%' }} {...props} />,
              }}
            >
              {dialogData.content}
            </ReactMarkdown>
          </Group>
          <Group position="right" spacing={10}>
            {dialogData.cancel && (
              <Button
                uppercase
                variant="default"
                sx={(theme) => ({ ...cancelButtonSx(theme), clipPath: CUT_CORNERS })}
                onClick={() => closeAlert('cancel')}
                mr={3}
              >
                {dialogData.labels?.cancel || locale.ui.cancel}
              </Button>
            )}
            <Button
              uppercase
              variant={dialogData.cancel ? 'filled' : 'default'}
              sx={(theme) => ({
                ...(dialogData.cancel ? confirmButtonSx(theme) : cancelButtonSx(theme)),
                clipPath: CUT_CORNERS,
              })}
              onClick={() => closeAlert('confirm')}
            >
              {dialogData.labels?.confirm || locale.ui.confirm}
            </Button>
          </Group>
        </Stack>
      </Modal>
    </>
  );
};

export default AlertDialog;
