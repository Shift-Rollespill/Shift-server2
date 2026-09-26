import type { CSSProperties } from 'react';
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

export interface FigmaVehicleHudProps {
  speed: number; speedUnit: string; gear: string | number; rpm: number;
  fuel: number; seatbeltOn: boolean; locked: boolean;
  engineHealth?: number; isElectric?: boolean;
  layout?: 'circular' | 'linear';
}
export function FigmaVehicleHud({ speed, speedUnit, gear, rpm, fuel, seatbeltOn, locked, engineHealth = 100, isElectric = false, layout = 'circular' }: FigmaVehicleHudProps) {
  // client.lua sends RPM as a percentage, including fractional transition values.
  const litCount = Math.round(clamp(rpm) / 100 * segments.length);
  const fuelLevel = clamp(fuel);
  const fuelColor = fuelLevel <= 20 ? '#FB4A4A' : fuelLevel <= 50 ? '#E3A83B' : '#C7C7C7';
  const displayedGear = isElectric && !['N', 'R', ''].includes(String(gear)) ? 'D' : gear;
  const fuelTrack = layerById('5:711');
  const engineColor = engineHealth <= 25 ? '#E7422C' : engineHealth <= 50 ? '#E7BB2C' : '#C7C7C7';
  const fuelStart = (1 - fuelLevel / 100) * 80;
  const speedText = String(Math.round(clamp(speed, 9999))).padStart(3, '0');
  const leadingZeros = speedText.match(/^0+(?=\d)/)?.[0].length ?? 0;
  const linear = layout === 'linear';
  return <div className={`shift-figma-gauge${linear ? ' shift-linear-gauge' : ''}`} role="img" aria-label={`${Math.round(clamp(speed, 9999))} ${speedUnit === 'MPH' ? 'MPH' : 'km/t'}, gir ${displayedGear}, ${isElectric ? 'batteri' : 'drivstoff'} ${Math.round(fuelLevel)} prosent`}>
    {linear ? <>
      <div className="shift-linear-rpm" aria-label={`Turtall ${Math.round(clamp(rpm))} prosent`}>
        {Array.from({ length: 16 }, (_, index) => {
          const color = index >= litCount ? '#555555' : isElectric ? '#2C9FE7' : index < 7 ? '#C7C7C7' : index < 12 ? '#E3A83B' : '#FB4A4A';
          return <span key={index} data-lit={index < litCount} style={{ backgroundColor: color, color }} />;
        })}
      </div>
      <div className="shift-linear-fuel">
        <div className="shift-linear-fuel-fill" style={{ width: `${fuelLevel}%`, backgroundColor: fuelColor }} />
      </div>
    </> : <>
    <span aria-hidden="true" className="shift-gauge-art shift-gauge-background" style={bounds(layerById('5:707'))} />
    {segments.map((segment, index) => <span key={segment.id} className="shift-gauge-art shift-gauge-segment" data-lit={index < litCount} style={{
      ...bounds(segment), ...mask(segment.asset),
      backgroundColor: index >= litCount ? '#555555' : isElectric ? '#2C9FE7' : 'transparent',
      backgroundImage: index < litCount && !isElectric ? `url("${assetUrl(segment.asset)}")` : undefined,
      backgroundSize: '100% 100%',
    }} />)}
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
    <span className="shift-gauge-speed" data-digits={speedText.length}>
      {speedText.split('').map((digit, index) => <span key={index} className={index < leadingZeros || (linear && Number(speedText) === 0) ? 'shift-gauge-leading-zero' : undefined}>{digit}</span>)}
    </span>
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
