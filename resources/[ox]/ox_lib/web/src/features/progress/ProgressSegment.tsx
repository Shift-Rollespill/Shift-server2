import { Box, createStyles, keyframes } from '@mantine/core';

const growWidth = keyframes({
  from: { width: '0%' },
  to: { width: '100%' },
});

const useStyles = createStyles((theme, params: { duration: number; delay: number }) => ({
  track: {
    flex: 1,
    height: 16,
    borderRadius: 999,
    backgroundColor: 'rgba(255, 255, 255, 0.1)',
    border: '1px solid rgba(255, 255, 255, 0.08)',
    overflow: 'hidden',
  },
  fill: {
    height: '100%',
    borderRadius: 999,
    backgroundColor: theme.other.accent,
    boxShadow: '0 0 14px rgba(0, 180, 200, 0.85), inset 0 1px 0 rgba(255, 255, 255, 0.35)',
    animation: `${growWidth} linear forwards`,
    animationFillMode: 'both',
    animationDuration: `${params.duration}ms`,
    animationDelay: `${params.delay}ms`,
  },
}));

interface Props {
  duration: number;
  delay: number;
  onComplete?: () => void;
}

const ProgressSegment: React.FC<Props> = ({ duration, delay, onComplete }) => {
  const { classes } = useStyles({ duration, delay });

  return (
    <Box className={classes.track}>
      <Box className={classes.fill} onAnimationEnd={onComplete} />
    </Box>
  );
};

export default ProgressSegment;
