import { AnimatePresence, motion } from 'framer-motion';

// ox_inventory-style 3D entrance: transformPerspective bakes a perspective()
// into this element's own transform (no ancestor perspective needed), and the
// panel tips in from a slight forward tilt (rotateX) to flat, like a card
// settling face-up instead of a flat fade/scale.
const ScaleFade: React.FC<{ visible: boolean; children: React.ReactNode; onExitComplete?: () => void }> = ({
  visible,
  children,
  onExitComplete,
}) => {
  return (
    <>
      <AnimatePresence onExitComplete={onExitComplete}>
        {visible && (
          <motion.div
            style={{ transformPerspective: 1200 }}
            initial={{ opacity: 0, scale: 0.95, y: 6, rotateX: 14 }}
            animate={{
              opacity: 1,
              scale: 1,
              y: 0,
              rotateX: 0,
              transition: { duration: 0.25, ease: [0, 0, 0.2, 1] },
            }}
            exit={{ opacity: 0, scale: 0.95, y: 6, rotateX: 14, transition: { duration: 0.14, ease: [0.4, 0, 1, 1] } }}
          >
            {children}
          </motion.div>
        )}
      </AnimatePresence>
    </>
  );
};

export default ScaleFade;
