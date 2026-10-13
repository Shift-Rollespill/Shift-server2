import { Flex, Transition } from '@mantine/core';
import { useShallow } from 'zustand/react/shallow';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { useSelectedStore } from '../../utils/useSelectedStore';
import { statsStore, vehicleStore } from '../../stores/stats';
import { settingsStore } from '../../stores/settings';
import type { StatsStore, VehicleStore } from '../../typings/stats';
import { RingPlayerHud } from '../PlayerRing/main';
import { FigmaVehicleHud, figmaVehicleHudPropsEqual, type FigmaVehicleHudProps } from '../VehicleGauge/FigmaHud';
import { HelicopterGauge } from './helicopter';

function PlayerHud() {
  // Only what is drawn: `stamina` (not shown here) used to re-render this on every update.
  const { open, health, armor, hunger, thirst, stress, voice, talking } = statsStore(useShallow((state) => ({
    open: state.open, health: state.health, armor: state.armor, hunger: state.hunger,
    thirst: state.thirst, stress: state.stress, voice: state.voice, talking: state.talking,
  })));
  useNuiEvent<Partial<StatsStore>>('UPDATE_STATS', (data) => statsStore.setState(data));

  return <div style={{ position: 'fixed', left: '1vw', bottom: '1vh', zIndex: 100, pointerEvents: 'none' }}>
    <Transition mounted={open} transition="slide-right" duration={200} timingFunction="ease">
      {(styles) => <div style={styles}><RingPlayerHud health={health} armor={armor} hunger={hunger} thirst={thirst}
        stress={stress} talking={talking} voice={voice} /></div>}
    </Transition>
  </div>;
}

// Each piece subscribes to exactly the values it draws, with the same rounding the gauge
// uses, so a vehicle message that changes nothing visible (idle RPM jitter, fractional
// fuel) triggers no React work at all. Used to be `vehicleStore()` -- the whole store.
function CarGauge({ layout }: { layout: FigmaVehicleHudProps['layout'] }) {
  const props = useSelectedStore(vehicleStore, (vehicle): FigmaVehicleHudProps => ({
    layout, speed: vehicle.speed, speedUnit: vehicle.speedUnit, gear: vehicle.currentGear,
    rpm: vehicle.rpm, isElectric: vehicle.isElectric, engineHealth: vehicle.engineHealth,
    fuel: vehicle.fuel, seatbeltOn: vehicle.seatbelt || vehicle.harness, locked: vehicle.locked,
  }), figmaVehicleHudPropsEqual);
  return <FigmaVehicleHud {...props} />;
}

function HeliGauge() {
  const { speed, altitude, pitch, roll } = vehicleStore(useShallow((vehicle) => ({
    speed: vehicle.speed, altitude: vehicle.altitude, pitch: vehicle.pitch, roll: vehicle.roll,
  })));
  return <HelicopterGauge airspeed={speed} altitude={altitude} pitch={pitch} roll={roll} />;
}

function VehicleHud() {
  const { open, isHelicopter } = vehicleStore(useShallow((vehicle) => ({ open: vehicle.open, isHelicopter: vehicle.isHelicopter })));
  const style = settingsStore((state) => state.vehicleHudStyle);
  useNuiEvent<Partial<VehicleStore>>('UPDATE_VEHICLE', (data) => vehicleStore.setState(data));

  return <div style={{ position: 'fixed', right: '1vw', bottom: style === 'linear' ? '5.5vh' : '1vh', zIndex: 100, pointerEvents: 'none' }}>
    <Transition mounted={open} transition="slide-left" duration={550} exitDuration={300} timingFunction="cubic-bezier(0.22, 1, 0.36, 1)">
      {(styles) => <Flex align="center" justify="center" style={styles}>
        {isHelicopter ? <HeliGauge /> : <CarGauge layout={style} />}
      </Flex>}
    </Transition>
  </div>;
}

export default function Hud() {
  return <><PlayerHud /><VehicleHud /></>;
}
