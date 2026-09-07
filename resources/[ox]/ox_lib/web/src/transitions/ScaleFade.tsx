import { AnimatePresence, motion } from 'framer-motion';

interface Props {
  visible: boolean;
  children: React.ReactNode;
  onExitComplete?: () => void;
}

const ScaleFade: React.FC<Props> = ({ visible, children, onExitComplete }) => {
  return (
    <>
      <AnimatePresence onExitComplete={onExitComplete}>
        {visible && (
          <motion.div
            initial={{ opacity: 0, scale: 0.95, y: 6 }}
            animate={{ opacity: 1, scale: 1, y: 0, transition: { duration: 0.25, ease: [0, 0, 0.2, 1] } }}
            exit={{ opacity: 0, scale: 0.95, y: 6, transition: { duration: 0.14, ease: [0.4, 0, 1, 1] } }}
          >
            {children}
          </motion.div>
        )}
      </AnimatePresence>
    </>
  );
};

export default ScaleFade;
