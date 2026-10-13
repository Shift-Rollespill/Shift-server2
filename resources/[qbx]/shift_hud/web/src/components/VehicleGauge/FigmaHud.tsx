import { memo, type CSSProperties } from 'react';
import layers from './figmaLayers.json';
import './gauge.css';

// Exact Figma exports, positioned inside the original 604 × 445 frame.
const assets = import.meta.glob('../../assets/figma/*.svg', { eager: true, query: '?url', import: 'default' }) as Record<string, string>;
const assetUrl = (name: string) => assets[`../../assets/figma/${name}`];
type Layer = typeof layers.gas[number];
const bounds = ({ x, y, width, height }: Layer): CSSProperties => ({ left: `${x / 604 * 100}%`, top: `${y / 445 * 100}%`, width: `${width / 604 * 100}%`, height: `${height / 445 * 100}%` });
const layerById = (id: string) => layers.gas.find(layer => layer.id === id)!;
const clamp = (value: number, max = 100) => Number.isFinite(value) ? Math.max(0, Math.min(value, max)) : 0;
function Artwork({ layer }: { layer: Layer }) {
  return <img alt="" aria-hidden="true" draggable={false} src={assetUrl(layer.asset)} className="shift-gauge-art" style={bounds(layer)} />;
}
// One upper-left segment is last in the source layer list: sort by angle.
const segments = layers.gas.filter(layer => {
  const id = Number(layer.id.split(':')[1]);
  return id >= 730 && id <= 745;
}).sort((a, b) => {
  const angle = (l: Layer) => (Math.atan2(l.y + l.height / 2 - 216.5, l.x + l.width / 2 - 208) * 180 / Math.PI + 240) % 360;
  return angle(a) - angle(b);
});
const mask = (name: string): CSSProperties => ({ WebkitMaskImage: `url("${assetUrl(name)}")`, maskImage: `url("${assetUrl(name)}")` });

const CircularRpm = memo(({ litCount, isElectric }: { litCount: number; isElectric: boolean }) => <>
  {segments.map((segment, index) => isElectric
    ? <span key={segment.id} className="shift-gauge-art shift-gauge-segment" data-lit={index < litCount} style={{
        ...bounds(segment), ...mask(segment.asset), backgroundColor: index < litCount ? '#2C9FE7' : '#555555',
      }} />
    : <img key={segment.id} alt="" aria-hidden="true" draggable={false}
        src={assetUrl(segment.asset)} className="shift-gauge-art shift-gauge-segment"
        data-lit={index < litCount} style={{ ...bounds(segment), opacity: index < litCount ? 1 : 0.22 }} />)}
</>);

const LinearRpm = memo(({ litCount, isElectric, rpm }: { litCount: number; isElectric: boolean; rpm: number }) => (
  <div className="shift-linear-rpm" aria-label={`Turtall ${Math.round(clamp(rpm))} prosent`}>
    {Array.from({ length: 16 }, (_, index) => {
      const color = index >= litCount ? '#555555' : isElectric ? '#2C9FE7' : index < 7 ? '#C7C7C7' : index < 12 ? '#E3A83B' : '#FB4A4A';
      return <span key={index} data-lit={index < litCount} style={{ backgroundColor: color, color }} />;
    })}
  </div>
), (previous, next) => previous.litCount === next.litCount && previous.isElectric === next.isElectric);

const SpeedReadout = memo(({ speed, linear }: { speed: number; linear: boolean }) => {
  // The speed arrives every 100 ms. It used to be tweened over those same 100 ms with a
  // requestAnimationFrame loop calling setState every frame (a React render at 60 Hz for
  // the whole time the vehicle HUD was open); the digits now simply follow the data.
  const speedText = String(Math.round(clamp(speed, 9999))).padStart(3, '0');
  const leadingZeros = speedText.match(/^0+(?=\d)/)?.[0].length ?? 0;
  return <span className="shift-gauge-speed" data-digits={speedText.length}>
    {speedText.split('').map((digit, index) => <span key={index} className={index < leadingZeros || (linear && Number(speedText) === 0) ? 'shift-gauge-leading-zero' : undefined}>{digit}</span>)}
  </span>;
});

export interface FigmaVehicleHudProps {
  speed: number; speedUnit: string; gear: string | number; rpm: number;
  fuel: number; seatbeltOn: boolean; locked: boolean;
  engineHealth?: number; isElectric?: boolean;
  layout?: 'circular' | 'linear';
}
function FigmaVehicleHudView({ speed, speedUnit, gear, rpm, fuel, seatbeltOn, locked, engineHealth = 100, isElectric = false, layout = 'circular' }: FigmaVehicleHudProps) {
  // client.lua sends RPM as a percentage, including fractional transition values.
  const litCount = Math.round(clamp(rpm) / 100 * segments.length);
  const fuelLevel = clamp(fuel);
  const fuelColor = fuelLevel <= 20 ? '#FB4A4A' : fuelLevel <= 50 ? '#E3A83B' : '#C7C7C7';
  const displayedGear = isElectric && !['N', 'R', ''].includes(String(gear)) ? 'D' : gear;
  const fuelTrack = layerById('5:711');
  const engineColor = engineHealth <= 25 ? '#E7422C' : engineHealth <= 50 ? '#E7BB2C' : '#C7C7C7';
  const fuelStart = (1 - fuelLevel / 100) * 80;
  const speedText = String(Math.round(clamp(speed, 9999))).padStart(3, '0');
  const linear = layout === 'linear';
  return <div className={`shift-figma-gauge${linear ? ' shift-linear-gauge' : ''}`} role="img" aria-label={`${Math.round(clamp(speed, 9999))} ${speedUnit === 'MPH' ? 'MPH' : 'km/t'}, gir ${displayedGear}, ${isElectric ? 'batteri' : 'drivstoff'} ${Math.round(fuelLevel)} prosent`}>
    {linear ? <>
      <LinearRpm litCount={litCount} isElectric={isElectric} rpm={rpm} />
      <div className="shift-linear-fuel">
        <div className="shift-linear-fuel-fill" style={{ width: `${fuelLevel}%`, backgroundColor: fuelColor }} />
      </div>
    </> : <>
    <span aria-hidden="true" className="shift-gauge-art shift-gauge-background" style={bounds(layerById('5:707'))} />
    <CircularRpm litCount={litCount} isElectric={isElectric} />
    <Artwork layer={fuelTrack} />
    <Artwork layer={layerById('5:712')} />
    <span className="shift-gauge-art shift-gauge-fuel" data-fuel={fuelLevel} style={{ ...bounds(fuelTrack), ...mask(fuelTrack.asset),
      background: `conic-gradient(from 45deg at -221% 55.9%, transparent 0deg ${fuelStart}deg, ${fuelColor} ${fuelStart}deg 80deg, transparent 80deg)`,
    }} />
    <Artwork layer={layerById('5:746')} />
    <Artwork layer={layerById('5:760')} />
    <span className="shift-gauge-gear">{displayedGear}</span>
    <span className="shift-gauge-gear-label">GIR</span>
    </>}
    <SpeedReadout speed={speed} linear={linear} />
    <span className="shift-gauge-unit">{speedUnit === 'MPH' ? 'MPH' : 'KM/T'}</span>
    <span className="shift-gauge-badge shift-gauge-belt" aria-label={seatbeltOn ? 'Belte på' : 'Belte av'}>
      <span className="shift-gauge-symbol" style={{ ...mask('gas-imgGroup7.svg'), width: '52.63%', height: '63.41%', backgroundColor: seatbeltOn ? '#27A82B' : '#A83627' }} />
    </span>
    <span className="shift-gauge-badge shift-gauge-engine" aria-label={`Motor ${Math.round(clamp(engineHealth))} prosent`}>
      <span className="shift-gauge-symbol" style={{ ...mask('gas-imgGroup.svg'), width: '59.16%', height: '35.59%', backgroundColor: engineColor }} />
    </span>
    <span className="shift-gauge-badge shift-gauge-lock" aria-label={locked ? 'Låst' : 'Ulåst'}>
      <img alt="" src={assetUrl(locked ? 'locked-imgVector7.svg' : 'gas-imgVector1.svg')} style={{ width: locked ? '38.98%' : '49.15%', height: '55.93%' }} />
    </span>
  </div>;
}

// Ignore sensor noise that cannot change anything visible. In particular,
// idle RPM can fluctuate several times per second while remaining on the same
// gauge segment; rebuilding all masked SVG layers for that is wasted work.
// Shared with Vehicle/main.tsx, which uses it to subscribe to the store so that a
// vehicle message that changes nothing visible does not even re-render the wrapper.
export const figmaVehicleHudPropsEqual = (previous: FigmaVehicleHudProps, next: FigmaVehicleHudProps) => {
  const rpmSegment = (value: number) => Math.round(clamp(value) / 100 * segments.length);

  return previous.layout === next.layout
    && Math.round(clamp(previous.speed, 9999)) === Math.round(clamp(next.speed, 9999))
    && previous.speedUnit === next.speedUnit
    && previous.gear === next.gear
    && rpmSegment(previous.rpm) === rpmSegment(next.rpm)
    && Math.round(clamp(previous.fuel)) === Math.round(clamp(next.fuel))
    && previous.seatbeltOn === next.seatbeltOn
    && previous.locked === next.locked
    && Math.round(clamp(previous.engineHealth ?? 100)) === Math.round(clamp(next.engineHealth ?? 100))
    && previous.isElectric === next.isElectric;
};

export const FigmaVehicleHud = memo(FigmaVehicleHudView, figmaVehicleHudPropsEqual);
