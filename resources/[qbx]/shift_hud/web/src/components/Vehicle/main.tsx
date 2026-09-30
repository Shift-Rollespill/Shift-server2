import { Flex, Transition } from '@mantine/core';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { statsStore, vehicleStore } from '../../stores/stats';
import { settingsStore } from '../../stores/settings';
import type { StatsStore, VehicleStore } from '../../typings/stats';
import { RingPlayerHud } from '../PlayerRing/main';
import { FigmaVehicleHud } from '../VehicleGauge/FigmaHud';
import { HelicopterGauge } from './helicopter';

function PlayerHud() {
  const { open, health, armor, hunger, thirst, stress, voice, talking } = statsStore();
  useNuiEvent<Partial<StatsStore>>('UPDATE_STATS', (data) => statsStore.setState(data));

  return <div style={{ position: 'fixed', left: '1vw', bottom: '1vh', zIndex: 100, pointerEvents: 'none' }}>
    <Transition mounted={open} transition="slide-right" duration={200} timingFunction="ease">
      {(styles) => <div style={styles}><RingPlayerHud health={health} armor={armor} hunger={hunger} thirst={thirst}
        stress={stress} talking={talking} voice={voice} /></div>}
    </Transition>
  </div>;
}

function VehicleHud() {
  const vehicle = vehicleStore();
  const style = settingsStore((state) => state.vehicleHudStyle);
  useNuiEvent<Partial<VehicleStore>>('UPDATE_VEHICLE', (data) => vehicleStore.setState(data));

  return <div style={{ position: 'fixed', right: '1vw', bottom: style === 'linear' ? '5.5vh' : '1vh', zIndex: 100, pointerEvents: 'none' }}>
    <Transition mounted={vehicle.open} transition="slide-left" duration={200} timingFunction="ease">
      {(styles) => <Flex align="center" justify="center" style={styles}>
        {vehicle.isHelicopter
          ? <HelicopterGauge airspeed={vehicle.speed} altitude={vehicle.altitude} pitch={vehicle.pitch} roll={vehicle.roll} />
          : <FigmaVehicleHud layout={style} speed={vehicle.speed} speedUnit={vehicle.speedUnit}
              gear={vehicle.currentGear} rpm={vehicle.rpm} isElectric={vehicle.isElectric}
              engineHealth={vehicle.engineHealth} fuel={vehicle.fuel}
              seatbeltOn={vehicle.seatbelt || vehicle.harness} locked={vehicle.locked} />}
      </Flex>}
    </Transition>
  </div>;
}

export default function Hud() {
  return <><PlayerHud /><VehicleHud /></>;
}
