import { createStyles } from '@mantine/core';
import { ARC_RADIUS, ARC_SPAN_DEG, ARC_WIDTH, CENTER, HUB_RADIUS } from './geometry';

const ARC_CIRCUMFERENCE = 2 * Math.PI * ARC_RADIUS;
const ARC_LENGTH = (ARC_SPAN_DEG / 360) * ARC_CIRCUMFERENCE;

const useStyles = createStyles((theme) => ({
  hub: {
    cursor: 'pointer',
    '& circle.hub': {
      fill: theme.other.bg,
      stroke: theme.other.border,
      strokeWidth: 1,
      transition: 'stroke 120ms ease',
    },
    '&:hover circle.hub': {
      stroke: theme.other.accent,
    },
  },
  arc: {
    fill: 'none',
    stroke: theme.other.accent,
    strokeWidth: ARC_WIDTH,
    strokeLinecap: 'round',
    transformOrigin: `${CENTER}px ${CENTER}px`,
    transition: 'transform 120ms ease-out',
    pointerEvents: 'none',
  },
  label: {
    fill: theme.other.text,
    fontFamily: theme.other.fontFamily,
    fontSize: 15,
    fontWeight: 700,
    letterSpacing: '0.1em',
    textTransform: 'uppercase',
    pointerEvents: 'none',
  },
}));

interface Props {
  label: string;
  // Degrees, 0 = 3 o'clock. Already unwrapped by the caller.
  angle: number;
  onClick: () => void;
}

// Solid hub in the middle of the disc plus the thin cyan arc just outside it
// that points at whatever the cursor is on — the Figma "Hub" + "Hub direction".
const RadialHub: React.FC<Props> = ({ label, angle, onClick }) => {
  const { classes } = useStyles();

  return (
    <>
      <circle
        className={classes.arc}
        cx={CENTER}
        cy={CENTER}
        r={ARC_RADIUS - ARC_WIDTH / 2}
        strokeDasharray={`${ARC_LENGTH} ${ARC_CIRCUMFERENCE - ARC_LENGTH}`}
        style={{ transform: `rotate(${angle - ARC_SPAN_DEG / 2}deg)` }}
      />
      <g className={classes.hub} onClick={onClick}>
        <circle className="hub" cx={CENTER} cy={CENTER} r={HUB_RADIUS - 0.5} />
        <text className={classes.label} x={CENTER} y={CENTER} textAnchor="middle" dominantBaseline="central">
          {label}
        </text>
      </g>
    </>
  );
};

export default RadialHub;
