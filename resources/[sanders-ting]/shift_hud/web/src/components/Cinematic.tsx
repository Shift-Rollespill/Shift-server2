import { Box } from '@mantine/core';
import { useState } from 'react';
import { useNuiEvent } from '../hooks/useNuiEvent';

export default function Cinematic() {
  const [active, setActive] = useState(false);

  useNuiEvent<boolean>('setCinematic', (state) => {
    setActive(state);
  });

  return (
    <>
      <Box
        className="cinematic-bar"
        style={{ transform: active ? 'translateY(0)' : 'translateY(-100%)' }}
      />
      <Box
        className="cinematic-bar"
        style={{ transform: active ? 'translateY(0)' : 'translateY(100%)' }}
      />
      <style>{`
        .cinematic-bar {
          position: absolute;
          left: 0;
          width: 100%;
          height: 11vh;
          background: #000;
          pointer-events: none;
          z-index: 50;
          transition: transform 0.45s ease;
        }
        .cinematic-bar:first-child {
          top: 0;
        }
        .cinematic-bar:last-child {
          bottom: 0;
        }
      `}</style>
    </>
  );
}
