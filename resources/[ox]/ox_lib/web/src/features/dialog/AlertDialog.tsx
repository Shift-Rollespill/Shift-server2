import { Button, createStyles, Group, Modal, Stack, Text } from '@mantine/core';
import { useState } from 'react';
import ReactMarkdown from 'react-markdown';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import { useLocales } from '../../providers/LocaleProvider';
import remarkGfm from 'remark-gfm';
import type { AlertProps } from '../../typings';
import MarkdownComponents from '../../config/MarkdownComponents';
import LibIcon from '../../components/LibIcon';
import { modalShellStyles, modalEntranceTransition } from './dialogTheme';

const useStyles = createStyles((theme) => ({
  contentStack: {
    color: theme.other.text,
  },
  message: {
    fontSize: 14,
    color: theme.other.textMuted,
    lineHeight: 1.45,
  },
  actionInner: {
    justifyContent: 'flex-start',
  },
  actionLabel: {
    width: '100%',
  },
  cancelText: {
    fontWeight: 700,
    fontSize: 14,
    textTransform: 'uppercase',
    letterSpacing: 0.3,
    color: theme.other.textMuted,
  },
  confirmText: {
    fontWeight: 700,
    fontSize: 14,
    textTransform: 'uppercase',
    letterSpacing: 0.3,
    color: theme.other.accent,
  },
}));

// Mantine's default-variant Button styling out-specifies a plain className
// override, so the transparent bg + hover edge (matching ContextButton) has
// to go through `sx`, not a createStyles class applied via className.
const actionSx = (theme: import('@mantine/core').MantineTheme) => ({
  height: 'fit-content',
  width: '100%',
  padding: '10px 12px',
  borderRadius: theme.other.radius.sm,
  backgroundColor: 'transparent',
  transition: 'box-shadow 120ms ease',
  '&:hover': {
    boxShadow: `inset 3px 0 0 ${theme.other.accent}`,
  },
});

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
        transition={modalEntranceTransition}
        styles={(theme) => {
          const shell = modalShellStyles(theme);
          return { ...shell, title: { ...shell.title, textAlign: 'left', color: theme.other.accent } };
        }}
        title={<ReactMarkdown components={MarkdownComponents}>{dialogData.header}</ReactMarkdown>}
      >
        <Stack className={classes.contentStack} spacing={18}>
          <ReactMarkdown
            remarkPlugins={[remarkGfm]}
            className={classes.message}
            components={{
              ...MarkdownComponents,
              img: ({ ...props }) => <img style={{ maxWidth: '100%', maxHeight: '100%' }} {...props} />,
            }}
          >
            {dialogData.content}
          </ReactMarkdown>
          <Stack spacing={2}>
            {dialogData.cancel && (
              <Button
                classNames={{ inner: classes.actionInner, label: classes.actionLabel }}
                sx={actionSx}
                variant="default"
                onClick={() => closeAlert('cancel')}
              >
                <Group spacing={10} noWrap>
                  <LibIcon icon="xmark" fixedWidth className={classes.cancelText} />
                  <Text className={classes.cancelText}>{dialogData.labels?.cancel || locale.ui.cancel}</Text>
                </Group>
              </Button>
            )}
            <Button
              classNames={{ inner: classes.actionInner, label: classes.actionLabel }}
              sx={actionSx}
              variant="default"
              onClick={() => closeAlert('confirm')}
            >
              <Group spacing={10} noWrap>
                <LibIcon icon="check" fixedWidth className={classes.confirmText} />
                <Text className={classes.confirmText}>{dialogData.labels?.confirm || locale.ui.confirm}</Text>
              </Group>
            </Button>
          </Stack>
        </Stack>
      </Modal>
    </>
  );
};

export default AlertDialog;
