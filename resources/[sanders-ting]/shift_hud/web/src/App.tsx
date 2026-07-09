import { Box, Flex } from '@mantine/core';
import { useState } from 'react';
import Cinematic from './components/Cinematic';
import MapPanel from './components/MapPanel';
import Status from './components/Status';
import VehicleHud from './components/VehicleHud';
import { useNuiEvent } from './hooks/useNuiEvent';

export default function App() {
  const [hideAll, setHideAll] = useState(false);

  useNuiEvent<boolean>('setHideAll', (state) => {
    setHideAll(state);
  });

  return (
    <Box className="hud-root">
      <Cinematic />
      {!hideAll && (
        <Flex className="hud-layout" align="flex-end" justify="space-between" gap={24}>
          <Box className="hud-left-column">
            <MapPanel />
            <Status />
          </Box>

          <VehicleHud />
        </Flex>
      )}
    </Box>
  );
}
