// Shared geometry for the radial menu, same numbers as the Figma
// "Radial Menu" component (440×440 frame, everything around its center).
export const SIZE = 440;
export const CENTER = SIZE / 2;
export const OUTER_RADIUS = 200;
export const INNER_RADIUS = 76;
export const HUB_RADIUS = 68;
// Hovered segment grows outward by this much (and its content moves out by half).
export const POP = 12;
export const ITEM_RADIUS = (INNER_RADIUS + OUTER_RADIUS) / 2 + 2;
// Direction arc sits in the gap between the hub and the disc.
export const ARC_RADIUS = HUB_RADIUS + 4;
export const ARC_WIDTH = 3;
export const ARC_SPAN_DEG = 46;

const TAU = Math.PI * 2;

// Segment i is centered on this angle (radians, 0 = 3 o'clock, clockwise),
// with segment 0 at 12 o'clock — same order the old button layout used.
export const segmentCenter = (index: number, count: number) => -Math.PI / 2 + (index * TAU) / count;

export const polar = (radius: number, angle: number) => ({
  x: CENTER + radius * Math.cos(angle),
  y: CENTER + radius * Math.sin(angle),
});

const f = (n: number) => n.toFixed(2);

// Annular sector between two angles. Both the resting and the popped-out
// version come from here, so the command structure is identical and
// framer-motion can tween between them.
export const sectorPath = (start: number, end: number, outer: number, inner: number) => {
  const large = end - start > Math.PI ? 1 : 0;
  const o0 = polar(outer, start);
  const o1 = polar(outer, end);
  const i1 = polar(inner, end);
  const i0 = polar(inner, start);

  return (
    `M${f(o0.x)} ${f(o0.y)}` +
    `A${f(outer)} ${f(outer)} 0 ${large} 1 ${f(o1.x)} ${f(o1.y)}` +
    `L${f(i1.x)} ${f(i1.y)}` +
    `A${f(inner)} ${f(inner)} 0 ${large} 0 ${f(i0.x)} ${f(i0.y)}Z`
  );
};

export const segmentBounds = (index: number, count: number) => {
  const step = TAU / count;
  const center = segmentCenter(index, count);
  // A lone item gets (almost) the full ring — an arc can't start and end on the same point.
  const half = count === 1 ? Math.PI - 0.0005 : step / 2;
  return { start: center - half, end: center + half };
};

// Continuous angle (degrees) so a CSS rotate transition always takes the
// short way round instead of spinning back across the ±180° seam.
export const unwrapAngle = (previous: number, next: number) => {
  let delta = (next - previous) % 360;
  if (delta > 180) delta -= 360;
  if (delta < -180) delta += 360;
  return previous + delta;
};
