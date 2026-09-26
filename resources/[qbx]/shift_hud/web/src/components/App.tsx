import { BackgroundImage, MantineProvider, Stack } from '@mantine/core';
import React from "react";
import theme from '../theme';
import { isEnvBrowser } from '../utils/misc';
import "./App.css";
import VehicleHud from './Vehicle/main';
import { MapHud } from './Minimap/main';
import SettingsModal from './Settings/main';
import CombinedHud from './Vehicle/main';
import { ControlHints } from './ControlHints/main';

const App: React.FC = () => {
  return (
    <MantineProvider theme={theme} defaultColorScheme='dark'>
      <Wrapper>
        <SettingsModal />
        <CombinedHud />
        <MapHud/>
        <ControlHints/>
      </Wrapper>
    </MantineProvider>
  );
};

export default App;

function Wrapper({ children }: { children: React.ReactNode }) {
  return isEnvBrowser() ? (
    <BackgroundImage w='100vw' h='100vh' style={{ overflow:'hidden', zIndex: -999, backgroundColor: '#1e1e1e' }}
      src="https://i.imgur.com/kiK65kg.jpeg"
    >
      {children}
    </BackgroundImage>
  ) : (
    <>{children}</>
  )
}
