import type { IconDefinition } from '@fortawesome/fontawesome-svg-core';
import * as I from '../icons';
import { fetchNui } from '../nui';
import { useEffect, useState } from 'react';
import { useStore } from '../store';
import { Icon } from '../ui';

type Kind = 'sol' | 'delvis' | 'sky' | 'regn' | 'torden' | 'natt';
const ICON: Record<Kind, IconDefinition> = { sol: I.faSun, delvis: I.faCloudSun, sky: I.faCloud, regn: I.faCloudRain, torden: I.faCloudBolt, natt: I.faCloudMoon };
const TEXT: Record<Kind, string> = { sol: 'Klart', delvis: 'Delvis skyet', sky: 'Skyet', regn: 'Regn', torden: 'Torden', natt: 'Skyet natt' };

type Weather = { area: string; temp: number; kind: Kind; hi: number; lo: number; hours: [string, Kind, number][]; days: [string, Kind, number, number][] };
// I spillet kommer været fra serverens værsynk (shift_telefon:getWeather); her er det eksempeldata.
const MOCK: Weather = {
  area: 'Grünerløkka', temp: 12, kind: 'delvis', hi: 14, lo: 7,
  hours: [['Nå', 'delvis', 12], ['23', 'sky', 11], ['00', 'natt', 10], ['01', 'regn', 9], ['02', 'regn', 9], ['03', 'sky', 8]],
  days: [['I dag', 'delvis', 7, 14], ['Lør', 'regn', 6, 11], ['Søn', 'sol', 5, 15], ['Man', 'sky', 8, 13], ['Tir', 'torden', 6, 10], ['Ons', 'regn', 5, 9], ['Tor', 'sky', 4, 10], ['Fre', 'sol', 3, 11], ['Lør', 'delvis', 4, 12], ['Søn', 'sky', 5, 12]],
};

export default function Vaer() {
  const live = useStore((s) => s.live);
  const [w, setW] = useState<Weather | null>(live ? null : MOCK);
  useEffect(() => { if (live) fetchNui<Weather | false>('getWeather').then((d) => d && setW(d)); }, [live]);
  const bg = 'linear-gradient(180deg,#173a63,#141619 75%)';
  if (!w) return <div className="page" style={{ background: bg }} />;
  const min = Math.min(...w.days.map((d) => d[2])), max = Math.max(...w.days.map((d) => d[3]));
  const span = max - min || 1;
  const card: React.CSSProperties = { background: 'rgba(255,255,255,.07)', borderRadius: 18, padding: 14 };
  return (
    <div className="page" style={{ background: bg, color: '#fff' }}>
      <div className="scroll col" style={{ paddingTop: 66, paddingBottom: 44 }}>
        <div className="row center gap6"><Icon i={I.faLocationDot} size={13} /><span style={{ fontSize: 16, fontWeight: 600 }}>Oslo</span></div>
        <span style={{ textAlign: 'center', fontSize: 12, color: '#c9d6e6' }}>{w.area}</span>
        <div className="center" style={{ marginTop: 14 }}><Icon i={ICON[w.kind]} size={64} /></div>
        <span style={{ textAlign: 'center', fontSize: 84, fontWeight: 300, lineHeight: 1.1 }}>{w.temp}°</span>
        <span style={{ textAlign: 'center', fontSize: 15, fontWeight: 500, color: '#dce6f2' }}>{TEXT[w.kind]}</span>
        <span style={{ textAlign: 'center', fontSize: 13, color: '#afc2d8', marginBottom: 18 }}>H: {w.hi}°&nbsp;&nbsp;&nbsp;L: {w.lo}°</span>
        <div className="row" style={{ ...card, justifyContent: 'space-between', flex: 'none' }}>
          {w.hours.map(([t, k, d], i) => (
            <div key={i} className="col center gap8">
              <span style={{ fontSize: 12, fontWeight: 500, color: '#c9d6e6' }}>{t}</span>
              <Icon i={ICON[k]} size={19} />
              <span style={{ fontSize: 14, fontWeight: 600 }}>{d}°</span>
            </div>
          ))}
        </div>
        <div className="col" style={{ ...card, marginTop: 12, flex: 'none' }}>
          <span style={{ fontSize: 11, fontWeight: 600, color: '#afc2d8', marginBottom: 2 }}>10 DAGER</span>
          {w.days.map(([d, k, lo, hi], i) => (
            <div key={i} className="row gap12" style={{ padding: '9px 0', borderTop: i ? '1px solid rgba(255,255,255,.06)' : 'none' }}>
              <span style={{ width: 52, fontSize: 14, fontWeight: 500 }}>{d}</span>
              <span style={{ width: 22 }}><Icon i={ICON[k]} size={17} /></span>
              <span style={{ width: 28, fontSize: 14, fontWeight: 500, color: '#afc2d8' }}>{lo}°</span>
              <div className="fill" style={{ height: 5, borderRadius: 3, background: 'rgba(255,255,255,.12)', position: 'relative' }}>
                <div style={{ position: 'absolute', top: 0, bottom: 0, borderRadius: 3, left: `${((lo - min) / span) * 100}%`, right: `${100 - ((hi - min) / span) * 100}%`, background: 'linear-gradient(90deg,#7cc4ff,#f5b83d)' }} />
              </div>
              <span style={{ width: 28, textAlign: 'right', fontSize: 14, fontWeight: 600 }}>{hi}°</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
