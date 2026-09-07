import { useNuiEvent } from '../../hooks/useNuiEvent';
import { toast, Toaster } from 'react-hot-toast';
import ReactMarkdown from 'react-markdown';
import { Box, createStyles, Group, keyframes, Stack, Text } from '@mantine/core';
import { motion } from 'framer-motion';
import React from 'react';
import tinycolor from 'tinycolor2';
import type { NotificationProps } from '../../typings';
import MarkdownComponents from '../../config/MarkdownComponents';
import LibIcon from '../../components/LibIcon';
import { notificationColors, type NotificationColorKey } from '../../theme/tokens';

const shrinkWidth = keyframes({
  '0%': { transform: 'scaleX(1)' },
  '100%': { transform: 'scaleX(0)' },
});

const useStyles = createStyles((theme, params: { accent: string; duration: number }) => ({
  container: {
    position: 'relative',
    overflow: 'hidden',
    // 300/1920 = 15.6vw reproduces the original fixed 300px at a reference
    // 1920x1080 instead of growing past it on a normal/large monitor.
    width: 'clamp(240px, 15.6vw, 300px)',
    height: 'fit-content',
    backgroundColor: theme.other.bg,
    color: theme.other.text,
    padding: '14px 16px 17px 18px',
    borderRadius: theme.other.radius.lg,
    fontFamily: theme.other.fontFamily,
    boxShadow: `inset 3px 0 0 ${params.accent}, 0 12px 32px rgba(0, 0, 0, 0.55)`,
  },
  icon: {
    flexShrink: 0,
    color: params.accent,
  },
  title: {
    fontWeight: 700,
    fontSize: 15,
    lineHeight: 'normal',
    color: theme.other.text,
  },
  description: {
    fontSize: 12.5,
    color: theme.other.textMuted,
    fontFamily: theme.other.fontFamily,
    lineHeight: 1.35,
  },
  descriptionOnly: {
    fontSize: 14,
    color: theme.other.text,
    fontFamily: theme.other.fontFamily,
    lineHeight: 1.35,
  },
  progressTrack: {
    position: 'absolute',
    left: 0,
    right: 0,
    bottom: 0,
    height: 3,
    backgroundColor: theme.other.border,
  },
  progressFill: {
    height: '100%',
    backgroundColor: params.accent,
    transformOrigin: 'left',
    animation: `${shrinkWidth} linear forwards`,
    animationDuration: `${params.duration}ms`,
  },
}));

const enterTransition = { duration: 0.25, ease: [0, 0, 0.2, 1] };
const exitTransition = { duration: 0.35, ease: [0.4, 0, 1, 1] };

const getEnterOffset = (position: string) => (position.includes('bottom') ? { y: 24 } : { y: -24 });

const getExitOffset = (position: string) => {
  if (position.includes('right')) return { x: '100%' };
  if (position.includes('left')) return { x: '-100%' };
  if (position === 'top-center') return { y: '-100%' };
  if (position === 'bottom-center') return { y: '100%' };
  return { x: '100%' };
};

const getNotificationColorKey = (type?: string): NotificationColorKey => {
  switch (type) {
    case 'error':
      return 'danger';
    case 'success':
      return 'success';
    case 'warning':
      return 'warning';
    default:
      return 'info';
  }
};

const Notifications: React.FC = () => {
  useNuiEvent<NotificationProps>('notify', (data) => {
    if (!data.title && !data.description) return;

    const toastId = data.id?.toString();
    const duration = data.duration || 3000;

    let position = data.position || 'top-right';

    data.showDuration = data.showDuration !== undefined ? data.showDuration : true;

    // Backwards compat with old notifications
    switch (position) {
      case 'top':
        position = 'top-center';
        break;
      case 'bottom':
        position = 'bottom-center';
        break;
    }

    if (!data.icon) {
      switch (data.type) {
        case 'error':
          data.icon = 'circle-xmark';
          break;
        case 'success':
          data.icon = 'circle-check';
          break;
        case 'warning':
          data.icon = 'circle-exclamation';
          break;
        default:
          data.icon = 'circle-info';
          break;
      }
    }

    const colorKey = getNotificationColorKey(data.type);
    const accentColor = data.iconColor ? tinycolor(data.iconColor).toRgbString() : notificationColors[colorKey].solid;

    toast.custom(
      (t) => {
        const enterOffset = getEnterOffset(position);
        const exitOffset = getExitOffset(position);

        return (
          <NotificationCard
            visible={t.visible}
            enterOffset={enterOffset}
            exitOffset={exitOffset}
            position={position}
            accentColor={accentColor}
            data={data}
            duration={duration}
            style={data.style}
          />
        );
      },
      {
        id: toastId,
        duration: duration,
        position: position,
      }
    );
  });

  return <Toaster />;
};

const NotificationCard: React.FC<{
  visible: boolean;
  enterOffset: { x?: number | string; y?: number | string };
  exitOffset: { x?: number | string; y?: number | string };
  position: string;
  accentColor: string;
  data: NotificationProps;
  duration: number;
  style?: NotificationProps['style'];
}> = ({ visible, enterOffset, exitOffset, position, accentColor, data, duration, style }) => {
  const { classes } = useStyles({ accent: accentColor, duration });

  return (
    <motion.div
      initial={{ opacity: 0, ...enterOffset }}
      animate={
        visible
          ? { opacity: 1, x: 0, y: 0, transition: enterTransition }
          : { opacity: 0, ...exitOffset, transition: exitTransition }
      }
    >
      <Box className={classes.container} sx={style}>
        <Group noWrap spacing={12}>
          {data.icon && (
            <Box
              className={classes.icon}
              style={{ alignSelf: !data.alignIcon || data.alignIcon === 'center' ? 'center' : 'start' }}
            >
              <LibIcon icon={data.icon} fixedWidth size="lg" animation={data.iconAnimation} />
            </Box>
          )}
          <Stack spacing={2}>
            {data.title && <Text className={classes.title}>{data.title}</Text>}
            {data.description && (
              <ReactMarkdown
                components={MarkdownComponents}
                className={`${!data.title ? classes.descriptionOnly : classes.description} description`}
              >
                {data.description}
              </ReactMarkdown>
            )}
          </Stack>
        </Group>
        {data.showDuration && (
          <Box className={classes.progressTrack}>
            <Box className={classes.progressFill} />
          </Box>
        )}
      </Box>
    </motion.div>
  );
};

export default Notifications;
