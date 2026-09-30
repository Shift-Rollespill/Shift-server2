import { createStyles, useMantineTheme } from '@mantine/core';

const useStyles = createStyles((theme) => ({
  chip: {
    display: 'flex',
    alignItems: 'center',
    gap: 14,
    padding: '8px 14px 8px 12px',
    backgroundColor: theme.other.hudGlass,
    borderRadius: theme.other.radius.md,
    fontFamily: theme.other.fontFamily,
    fontSize: 12,
    fontWeight: 700,
    lineHeight: '15px',
    letterSpacing: '0.06em',
    textTransform: 'uppercase',
    color: theme.other.text,
    whiteSpace: 'nowrap',
  },
  action: {
    display: 'flex',
    alignItems: 'center',
    gap: 6,
  },
  separator: {
    color: theme.other.textMuted,
  },
}));

// Mouse outline with the pressed button filled in accent — the Figma
// "Icon / Mouse left" / "Icon / Mouse right" pair.
const MouseIcon: React.FC<{ button: 'left' | 'right' }> = ({ button }) => {
  const theme = useMantineTheme();

  return (
    <svg width={20} height={20} viewBox="0 0 24 24" fill="none">
      <path
        d={button === 'left' ? 'M12 3a6 6 0 0 0-6 6v1h6z' : 'M12 3a6 6 0 0 1 6 6v1h-6z'}
        fill={theme.other.accent}
      />
      <g stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
        <rect x={6} y={3} width={12} height={18} rx={6} />
        <path d="M12 3v7M6 10h12" />
      </g>
    </svg>
  );
};

interface Props {
  selectLabel: string;
  backLabel: string;
}

const RadialControls: React.FC<Props> = ({ selectLabel, backLabel }) => {
  const { classes } = useStyles();

  return (
    <div className={classes.chip}>
      <span className={classes.action}>
        <MouseIcon button="left" />
        {selectLabel}
      </span>
      <span className={classes.separator}>/</span>
      <span className={classes.action}>
        <MouseIcon button="right" />
        {backLabel}
      </span>
    </div>
  );
};

export default RadialControls;
