from pathlib import Path
p=Path('resources/[qbx]/shift_hud/web/src/components/Minimap/main.tsx')
p.write_text('''import { CSSProperties, useRef } from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { compassStore, minimapStore } from '../../stores/stats';
import { CompassStore, MinimapStore } from '../../typings/stats';
import { MdStraight, MdUTurnLeft, MdTurnLeft, MdTurnRight } from 'react-icons/md';
import './minimap.css';

const DIRECTIONS = [
  { label: 'N', top: '0%', left: '50%' },
  { label: 'E', top: '50%', left: '100%' },
  { label: 'S', top: '100%', left: '50%' },
  { label: 'W', top: '50%', left: '0%' },
];
const TICKS = [45, 135, 225, 315];
const ROUTE_ARROWS = { up: MdStraight, down: MdUTurnLeft, left: MdTurnLeft, right: MdTurnRight };

export const MapHud = () => {
  const { visibility, scale, top, left, width, height } = minimapStore();
  const { heading, zone, currentStreet, nextStreet, routeActive, routeDistance, routeUnit, routeDirection } = compassStore();
  useNuiEvent<Partial<MinimapStore>>('UPDATE_MINIMAP_BOX', (data) => minimapStore.setState(data));
  useNuiEvent<Partial<CompassStore>>('UPDATE_COMPASS', (data) => compassStore.setState(data));

  // Keep the shortest turn when crossing north, including rapid reversals.
  const angle = useRef(heading || 0);
  angle.current += (((heading || 0) - angle.current + 540) % 360 + 360) % 360 - 180;
  const RouteArrow = ROUTE_ARROWS[routeDirection] || MdStraight;
  const style = {
    '--map-size': `${height * 100}vh`,
    '--heading': `${angle.current}deg`,
    top: `${top * 100}vh`, left: `${left * 100}vw`,
    width: `${width * 100}vw`, height: `${height * 100}vh`,
    transform: `scale(${scale})`, visibility: visibility ? 'visible' : 'hidden',
  } as CSSProperties;

  return (
    <section className="map-hud" style={style} aria-label="Minikart" aria-hidden={!visibility}>
      <div className="map-hud__border" />
      <div className="map-hud__compass">
        {DIRECTIONS.map(({ label, top, left }) => (
          <span className={`map-hud__direction${label === 'N' ? ' map-hud__direction--north' : ''}`}
            key={label} style={{ top, left }}>
            <span>{label}</span>
          </span>
        ))}
        {TICKS.map((degrees) => {
          const radians = degrees * Math.PI / 180;
          return <i className="map-hud__tick" key={degrees} style={{
            top: `${50 - 50 * Math.cos(radians)}%`,
            left: `${50 + 50 * Math.sin(radians)}%`,
            transform: `translate(-50%, -50%) rotate(${degrees}deg)`,
          }} />;
        })}
      </div>
      {routeActive && (
        <div className="map-hud__route" aria-label={`Veipunkt ${routeDistance} ${routeUnit}`}>
          <RouteArrow aria-hidden="true" />
          <span>{routeDistance} <small>{routeUnit}</small></span>
        </div>
      )}
      <div className="map-hud__location">
        <div className="map-hud__zone">{zone || 'Ukjent'}</div>
        {currentStreet && <div className="map-hud__street">{currentStreet}</div>}
        {nextStreet && <div className="map-hud__crossing">{nextStreet}</div>}
      </div>
    </section>
  );
};
''', encoding='utf-8')
