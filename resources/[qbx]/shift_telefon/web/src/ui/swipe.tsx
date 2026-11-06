import { animate, motion, useMotionValue } from 'framer-motion';
import { useRef, type ComponentProps, type MouseEvent as ReactMouseEvent } from 'react';

// Sveip bygget på vanlige musehendelser. framer-motion sin «drag» reagerer ikke i spillets nettleser,
// men mousedown/mousemove/mouseup gjør alltid det. Telefonen er skalert, så avstanden regnes om.
export type SwipeDir = 'up' | 'down' | 'left' | 'right';

type Props = Omit<ComponentProps<typeof motion.div>, 'onClick'> & {
  axis: 'x' | 'y';
  dirs: SwipeDir[];
  threshold?: number;
  onSwipe: (dir: SwipeDir) => void;
  onTap?: (e: ReactMouseEvent<HTMLDivElement>) => void;
  // Flytt elementet ut av skjermen før onSwipe kalles (kort, 0.15 s).
  flyOut?: number;
};

const phoneScale = () => {
  const v = parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--scale'));
  return Number.isFinite(v) && v > 0 ? v : 1;
};

export function Swipe({ axis, dirs, threshold = 80, onSwipe, onTap, flyOut, style, children, ...rest }: Props) {
  const offset = useMotionValue(0);
  const moved = useRef(false);
  const negDir: SwipeDir = axis === 'x' ? 'left' : 'up';
  const posDir: SwipeDir = axis === 'x' ? 'right' : 'down';

  const onMouseDown = (e: ReactMouseEvent<HTMLDivElement>) => {
    if (e.button !== 0) return;
    // Innerste sveip vinner (et varselkort inni kontrollsenteret skal ikke også lukke panelet).
    e.stopPropagation();
    // Felt og knapper inni kortet skal virke som vanlig.
    if ((e.target as HTMLElement).closest('input, textarea, select, [data-noswipe]')) return;
    const scale = phoneScale();
    const start = axis === 'x' ? e.clientX : e.clientY;
    const t0 = performance.now();
    moved.current = false;

    const move = (ev: MouseEvent) => {
      let d = ((axis === 'x' ? ev.clientX : ev.clientY) - start) / scale;
      if (Math.abs(d) > 6) moved.current = true;
      if ((d < 0 && !dirs.includes(negDir)) || (d > 0 && !dirs.includes(posDir))) d *= 0.15;
      offset.set(d);
    };
    const up = () => {
      window.removeEventListener('mousemove', move);
      window.removeEventListener('mouseup', up);
      const d = offset.get();
      const speed = (d / Math.max(performance.now() - t0, 1)) * 1000;
      let dir: SwipeDir | null = null;
      if ((d < -threshold || speed < -700) && dirs.includes(negDir)) dir = negDir;
      else if ((d > threshold || speed > 700) && dirs.includes(posDir)) dir = posDir;
      if (!dir) {
        animate(offset, 0, { type: 'spring', damping: 28, stiffness: 320 });
        return;
      }
      const chosen = dir;
      if (flyOut) {
        animate(offset, chosen === negDir ? -flyOut : flyOut, { duration: 0.15, ease: 'easeIn' }).then(() => onSwipe(chosen));
      } else {
        onSwipe(chosen);
        animate(offset, 0, { duration: 0.2 });
      }
    };
    window.addEventListener('mousemove', move);
    window.addEventListener('mouseup', up);
  };

  return (
    <motion.div {...rest} style={{ ...style, [axis]: offset }} onMouseDown={onMouseDown}
      onClickCapture={(e) => { if (moved.current) { e.stopPropagation(); e.preventDefault(); moved.current = false; } }}
      onClick={onTap}>
      {children}
    </motion.div>
  );
}
