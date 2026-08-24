import { AnimatePresence, motion } from 'framer-motion';

// ox_inventory hinges its two panels from the edge facing screen-center (left
// panel pivots on its right edge, right panel on its left edge), swinging in
// from rotateY(12deg)/(-12deg) and settling at a *persistent* rotateY(-5deg)/
// (5deg) — the panel stays visibly bent the whole time it's on screen, not
// just during the open animation. `side` mirrors that: a component anchored
// to the right half of the screen behaves like ox_inventory's right panel.
const HINGE_CONFIG = {
  left: { transformOrigin: 'right center', start: -12, rest: 5 },
  right: { transformOrigin: 'left center', start: 12, rest: -5 },
} as const;

interface Props {
  visible: boolean;
  children: React.ReactNode;
  onExitComplete?: () => void;
  // Omit for the plain flat-settling tilt (progress bars, TextUI, etc).
  // Provide for the ox_inventory-style persistent edge hinge.
  hinge?: { side: keyof typeof HINGE_CONFIG };
}

const ScaleFade: React.FC<Props> = ({ visible, children, onExitComplete, hinge }) => {
  const config = hinge ? HINGE_CONFIG[hinge.side] : null;

  return (
    <>
      <AnimatePresence onExitComplete={onExitComplete}>
        {visible && (
          <motion.div
            style={{ transformPerspective: 1200, transformOrigin: config?.transformOrigin }}
            initial={
              config
                ? { opacity: 0, scale: 0.95, y: 6, rotateY: config.start }
                : { opacity: 0, scale: 0.95, y: 6, rotateX: 14 }
            }
            animate={{
              opacity: 1,
              scale: 1,
              y: 0,
              ...(config ? { rotateY: config.rest } : { rotateX: 0 }),
              transition: { duration: 0.25, ease: [0, 0, 0.2, 1] },
            }}
            exit={
              config
                ? {
                    opacity: 0,
                    scale: 0.95,
                    y: 6,
                    rotateY: config.start,
                    transition: { duration: 0.14, ease: [0.4, 0, 1, 1] },
                  }
                : { opacity: 0, scale: 0.95, y: 6, rotateX: 14, transition: { duration: 0.14, ease: [0.4, 0, 1, 1] } }
            }
          >
            {children}
          </motion.div>
        )}
      </AnimatePresence>
    </>
  );
};

export default ScaleFade;
