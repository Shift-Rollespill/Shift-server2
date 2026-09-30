import { useEffect, useState } from 'react';
import { Box, Flex, Text, Transition, UnstyledButton } from '@mantine/core';
import { FaX } from 'react-icons/fa6';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import { settingsStore, type VehicleHudStyle } from '../../stores/settings';
import { nativeTokens } from '../../theme/nativeTokens';

const choices: { value: VehicleHudStyle; label: string; description: string }[] = [
  { value: 'circular', label: 'Sirkulær', description: 'Klassisk rund turteller' },
  { value: 'linear', label: 'Lineær', description: 'Kompakt vannrett måler' },
];

export default function Settings() {
  const [opened, setOpened] = useState(false);
  const vehicleHudStyle = settingsStore((state) => state.vehicleHudStyle);
  const setVehicleHudStyle = settingsStore((state) => state.setVehicleHudStyle);

  const close = () => {
    setOpened(false);
    void fetchNui('closeSettings');
  };

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (opened && event.key === 'Escape') close();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [opened]);

  useNuiEvent<boolean>('TOGGLE_SETTINGS', setOpened);
  useNuiEvent<{ vehicleHudStyle?: VehicleHudStyle }>('UPDATE_SETTINGS', (data) => {
    if (data.vehicleHudStyle === 'circular' || data.vehicleHudStyle === 'linear') setVehicleHudStyle(data.vehicleHudStyle);
  });

  const select = (style: VehicleHudStyle) => {
    setVehicleHudStyle(style);
    void fetchNui('setVehicleHudStyle', { style });
  };

  return <Transition mounted={opened} transition="fade" duration={120}>
    {(transitionStyle) => <Flex pos="fixed" inset={0} align="center" justify="center"
      style={{ ...transitionStyle, zIndex: 2000, background: 'rgba(0,0,0,.42)' }}>
      <Box w={460} p={24} style={{ background: nativeTokens.bgPanelSolid, border: `1px solid ${nativeTokens.divider}`,
        borderRadius: 4, fontFamily: nativeTokens.fontFamily }}>
        <Flex justify="space-between" align="center" mb={20}>
          <div><Text c={nativeTokens.text} fw={700} fz={20}>Speedometer</Text>
            <Text c={nativeTokens.textMuted} fz={13}>Velg utseendet på kjøretøy-HUD-en</Text></div>
          <UnstyledButton onClick={close} aria-label="Lukk"><FaX color={nativeTokens.textMuted} /></UnstyledButton>
        </Flex>
        <Flex gap={12}>
          {choices.map((choice) => {
            const active = vehicleHudStyle === choice.value;
            return <UnstyledButton key={choice.value} onClick={() => select(choice.value)} style={{ flex: 1 }}>
              <Box p={16} style={{ borderRadius: 3, border: `1px solid ${active ? nativeTokens.accent : nativeTokens.divider}`,
                background: active ? nativeTokens.accentDim : nativeTokens.bgRow }}>
                <Text c={nativeTokens.text} fw={700}>{choice.label}</Text>
                <Text c={nativeTokens.textMuted} fz={12} mt={4}>{choice.description}</Text>
              </Box>
            </UnstyledButton>;
          })}
        </Flex>
      </Box>
    </Flex>}
  </Transition>;
}
