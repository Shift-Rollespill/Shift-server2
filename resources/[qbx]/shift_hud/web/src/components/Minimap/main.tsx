import { CSSProperties, useRef } from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { compassStore, minimapStore } from '../../stores/stats';
import { CompassStore, MinimapStore } from '../../typings/stats';
import './minimap.css';

const DIRECTIONS = [
  { label: 'N', degrees: 0 },
  { label: 'E', degrees: 90 },
  { label: 'S', degrees: 180 },
  { label: 'W', degrees: 270 },
];
const TICKS = [0, 45, 90, 135, 180, 225, 270, 315];
const onRing = (degrees: number, radius: number) => {
  const radians = degrees * Math.PI / 180;
  return { top: `${50 - radius * Math.cos(radians)}%`, left: `${50 + radius * Math.sin(radians)}%` };
};
const ROUTE_PATHS = {
  up: 'M12 20V4M6 10l6-6 6 6',
  down: 'M19 20V10a7 7 0 0 0-14 0v10M1 15l4 5 4-5',
  left: 'M20 19v-7a5 5 0 0 0-5-5H5M11 2L5 7l6 5',
  right: 'M4 19v-7a5 5 0 0 1 5-5h10M13 2l6 5-6 5',
};

// Heading changes far more often than street, route and minimap geometry.
// Isolate that subscription so camera movement only rerenders the small
// compass rose instead of the complete map HUD subtree.
const CompassRose = () => {
  const heading = compassStore((state) => state.heading);
  const angle = useRef(heading || 0);
  angle.current += (((heading || 0) - angle.current + 540) % 360 + 360) % 360 - 180;

  return (
    <div className="map-hud__compass" style={{ '--heading': `${angle.current}deg` } as CSSProperties}>
      {DIRECTIONS.map(({ label, degrees }) => (
        <span className={`map-hud__direction${label === 'N' ? ' map-hud__direction--north' : ''}`}
          key={label} style={onRing(degrees, 47)}>
          <span>{label}</span>
        </span>
      ))}
      {TICKS.map((degrees) => (
        <i className={`map-hud__tick${degrees % 90 === 0 ? ' map-hud__tick--cardinal' : ''}`}
          key={degrees} style={{
          ...onRing(degrees, 50),
          transform: `translate(-50%, -50%) rotate(${degrees}deg) translateY(calc(-1 * var(--ring-halo) + var(--tick-half)))`,
        }} />
      ))}
    </div>
  );
};

export const MapHud = () => {
  const { visibility, scale, top, left, width, height } = minimapStore();
  const zone = compassStore((state) => state.zone);
  const currentStreet = compassStore((state) => state.currentStreet);
  const nextStreet = compassStore((state) => state.nextStreet);
  const routeActive = compassStore((state) => state.routeActive);
  const routeDistance = compassStore((state) => state.routeDistance);
  const routeUnit = compassStore((state) => state.routeUnit);
  const routeDirection = compassStore((state) => state.routeDirection);
  useNuiEvent<Partial<MinimapStore>>('UPDATE_MINIMAP_BOX', (data) => minimapStore.setState(data));
  useNuiEvent<Partial<CompassStore>>('UPDATE_COMPASS', (data) => compassStore.setState(data));

  const routePath = ROUTE_PATHS[routeDirection] || ROUTE_PATHS.up;
  const style = {
    '--map-size': `${height * 100}vh`,
    top: `${top * 100}vh`, left: `${left * 100}vw`,
    width: `${width * 100}vw`, height: `${height * 100}vh`,
    transform: `scale(${scale})`, visibility: visibility ? 'visible' : 'hidden',
  } as CSSProperties;

  return (
    <section className="map-hud" style={style} aria-label="Minikart" aria-hidden={!visibility}>
      <div className="map-hud__halo" />
      <div className="map-hud__border" />
      <CompassRose />
      {routeActive && (
        <div className="map-hud__route" aria-label={`Veipunkt ${routeDistance} ${routeUnit}`}>
          <span className="map-hud__route-icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3"
              strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <path d={routePath} />
            </svg>
          </span>
          <span>{routeDistance} <small>{routeUnit}</small></span>
        </div>
      )}
      <div className="map-hud__location">
        <div className="map-hud__zone">{zone || 'Ukjent'}</div>
        {currentStreet && <div className="map-hud__street">{currentStreet}</div>}
        {nextStreet && !currentStreet && <div className="map-hud__street">{nextStreet}</div>}
      </div>
    </section>
  );
};
