import { Box, Flex, Text } from '@mantine/core';
import type { ReactNode } from 'react';
import { useState } from 'react';
import { FaGasPump, FaShieldHalved, FaGear, FaLocationArrow } from 'react-icons/fa6';
import { PiEngineFill } from 'react-icons/pi';
import { useNuiEvent } from '../hooks/useNuiEvent';
import { colors } from '../theme';

type VehicleState = {
  visible?: boolean;
  speed?: number;
  rpm?: number;
  fuel?: number;
  engine?: boolean;
  seatbelt?: boolean;
  lights?: boolean;
  gear?: string;
};

export default function VehicleHud() {
  const [visible, setVisible] = useState(false);
  const [speed, setSpeed] = useState(0);
  const [rpm, setRpm] = useState(0);
  const [fuel, setFuel] = useState(100);
  const [engine, setEngine] = useState(true);
  const [seatbelt, setSeatbelt] = useState(false);
  const [lights, setLights] = useState(false);
  const [gear, setGear] = useState('D');
  const [speedUnit, setSpeedUnit] = useState('km/t');

  useNuiEvent<VehicleState>('updateVehicleHUD', (data) => {
    if (data.visible !== undefined) setVisible(data.visible);
    if (data.speed !== undefined) setSpeed(data.speed);
    if (data.rpm !== undefined) setRpm(data.rpm);
    if (data.fuel !== undefined) setFuel(data.fuel);
    if (data.engine !== undefined) setEngine(data.engine);
    if (data.seatbelt !== undefined) setSeatbelt(data.seatbelt);
    if (data.lights !== undefined) setLights(data.lights);
    if (data.gear !== undefined) setGear(data.gear);
  });

  // listen for minimal-hud's vehicle state messages (state::vehicle::set)
  useNuiEvent<any>('state::vehicle::set', (data) => {
    if (!data) return;
    setVisible(true);
    if (data.speedUnit) setSpeedUnit(stringToUnit(data.speedUnit));
    if (data.speed !== undefined) setSpeed(data.speed);
    if (data.rpm !== undefined) setRpm(data.rpm);
    if (data.fuel !== undefined) setFuel(data.fuel);
    if (data.engineState !== undefined) setEngine(!!data.engineState);
    if (data.currentGear !== undefined) setGear(String(data.currentGear));
    if (data.headlights !== undefined) setLights(data.headlights > 0);
  });

  function stringToUnit(s: string) {
    if (!s) return 'km/t'
    const n = s.toLowerCase()
    if (n === 'kph' || n === 'kmh') return 'km/t'
    if (n === 'mph') return 'mph'
    return s
  }

  if (!visible) {
    return null;
  }

  return (
    <Box
      style={{
        width: 340,
        border: `1px solid ${colors.border}`,
        borderRadius: 22,
        background: 'linear-gradient(180deg, rgba(10,10,10,0.88), rgba(10,10,10,0.72))',
        padding: 16,
        boxShadow: '0 20px 42px rgba(0,0,0,0.3)',
      }}
    >
      <Flex justify="space-between" align="flex-end" mb={14}>
        <Box>
          <Text c={colors.white} fw={900} fz={42} lh={0.95}>
            {Math.round(speed)}
          </Text>
          <Text c={colors.white} fw={800} fz={13} tt="uppercase" style={{ letterSpacing: 1.3 }}>
            {speedUnit}
          </Text>
        </Box>

        <Flex align="center" gap={8} mb={4}>
          <Box style={{ display: 'grid', placeItems: 'center' }}>
            <FaLocationArrow color={colors.orange} size={15} />
          </Box>
          <Text c={colors.white} fw={800} fz={16}>
            {gear}
          </Text>
        </Flex>
      </Flex>

      <Box mb={12}>
        <Flex justify="space-between" mb={6}>
          <Text c={colors.white} fw={700} fz={12}>
            RPM
          </Text>
          <Text c={colors.white} fw={700} fz={12}>
            {Math.round(rpm)}%
          </Text>
        </Flex>
        <Box style={{ height: 10, borderRadius: 999, background: '#101010', border: `1px solid ${colors.border}`, overflow: 'hidden' }}>
          <Box style={{ width: `${Math.max(0, Math.min(rpm, 100))}%`, height: '100%', background: colors.green }} />
        </Box>
      </Box>

      <Flex gap={10} wrap="wrap">
        <Chip icon={<FaGasPump size={14} />} label={`${Math.round(fuel)}%`} active color={fuel <= 20 ? colors.orange : colors.white} />
        <Chip icon={<PiEngineFill size={14} />} label={engine ? 'Engine on' : 'Engine off'} active color={engine ? colors.green : colors.muted} />
        <Chip icon={<FaShieldHalved size={14} />} label={seatbelt ? 'Belt on' : 'Belt off'} active color={seatbelt ? colors.green : colors.red} />
        <Chip icon={<FaGear size={14} />} label={lights ? 'Lights on' : 'Lights off'} active color={lights ? colors.blue : colors.muted} />
      </Flex>
    </Box>
  );
}

function Chip({ icon, label, color, active }: { icon: ReactNode; label: string; color: string; active: boolean }) {
  return (
    <Flex
      align="center"
      gap={8}
      style={{
        padding: '8px 10px',
        borderRadius: 14,
        border: `1px solid ${colors.border}`,
        background: active ? 'rgba(255,255,255,0.04)' : 'rgba(255,255,255,0.025)',
      }}
    >
      <Box style={{ color }}>{icon}</Box>
      <Text c={colors.white} fw={700} fz={12}>
        {label}
      </Text>
    </Flex>
  );
}

// small helpers to mimic Lua-like conversions
function tostring(v: any) {
  if (v === null || v === undefined) return ''
  return String(v)
}
