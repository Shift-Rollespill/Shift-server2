import { motion, AnimatePresence } from 'framer-motion';
import { useEffect, useState } from 'react';
import { APPS } from '../apps/meta';
import * as I from '../icons';
import { useStore, type Wallpaper as WP } from '../store';
import { Icon } from './index';
import { Swipe } from './swipe';

/* ---------- app-ikon ---------- */
export const Tile = ({ id, size = 60 }: { id: string; size?: number }) => {
  const a = APPS[id];
  const s = size / 60;
  const style = { width: size, height: size, borderRadius: 16 * s, fontSize: 26 * s, ...(a.colors ? { background: `linear-gradient(135deg, ${a.colors[0]}, ${a.colors[1]})` } : {}) };
  if (id === 'kalender') {
    const d = new Date();
    return (
      <div className="tile" style={{ ...style, flexDirection: 'column' }}>
        <span style={{ fontSize: 10 * s, fontWeight: 500, color: '#a0a6ad', lineHeight: 1 }}>{['SØN', 'MAN', 'TIR', 'ONS', 'TOR', 'FRE', 'LØR'][d.getDay()]}</span>
        <span style={{ fontSize: 24 * s, fontWeight: 600, color: '#f2f3f5', lineHeight: 1.1 }}>{d.getDate()}</span>
      </div>
    );
  }
  return (
    <div className={`tile${a.colors ? ' colored' : ''}`} style={style}>
      <Icon i={a.icon} />
      {id === 'appstore' && (
        <span style={{ position: 'absolute', right: 6 * s, bottom: 6 * s, width: 18 * s, height: 18 * s, borderRadius: '50%', background: '#f2f3f5', color: '#1c1e21', fontSize: 10 * s, display: 'flex', alignItems: 'center', justifyContent: 'center', boxShadow: '0 0 0 2.5px #1c1e21' }}>
          <Icon i={I.faArrowDown} />
        </span>
      )}
    </div>
  );
};

/* ---------- bakgrunner ---------- */
type WPDef = { dark: string; light: string; layer?: (light: boolean) => JSX.Element };
const lines = (light: boolean) => (
  <div style={{ position: 'absolute', inset: '-50%', backgroundImage: `repeating-linear-gradient(-30deg, ${light ? 'rgba(0,0,0,.045)' : 'rgba(255,255,255,.045)'} 0 1px, transparent 1px 22px)` }} />
);
const dots = (light: boolean) => (
  <div style={{ position: 'absolute', inset: 0, backgroundImage: `radial-gradient(${light ? 'rgba(0,0,0,.1)' : 'rgba(255,255,255,.1)'} 1.2px, transparent 1.3px)`, backgroundSize: '24px 24px', maskImage: 'linear-gradient(180deg,#000,rgba(0,0,0,.35))', WebkitMaskImage: 'linear-gradient(180deg,#000,rgba(0,0,0,.35))' }} />
);
export const WALLPAPERS: Record<Exclude<WP, 'Egen'>, WPDef> = {
  Grafitt: {
    dark: 'linear-gradient(180deg,#3c4045,#2a2d31 55%,#1c1e21)', light: 'linear-gradient(180deg,#f3f4f6,#e4e6e9 55%,#d6d9dd)',
    layer: (l) => (<>
      <div style={{ position: 'absolute', width: 700, height: 260, left: -120, top: 330, transform: 'rotate(32deg)', background: l ? 'rgba(255,255,255,.5)' : 'rgba(255,255,255,.035)' }} />
      <div style={{ position: 'absolute', width: 700, height: 200, left: -60, top: 560, transform: 'rotate(32deg)', background: l ? 'rgba(0,0,0,.04)' : 'rgba(0,0,0,.14)' }} />
    </>),
  },
  Skifer: { dark: 'linear-gradient(180deg,#2e3238,#141619)', light: 'linear-gradient(180deg,#f5f6f8,#dcdfe3)', layer: (l) => <div style={{ position: 'absolute', width: 520, height: 520, left: -80, top: -200, borderRadius: '50%', background: `radial-gradient(${l ? 'rgba(255,255,255,.9)' : 'rgba(255,255,255,.10)'}, transparent 70%)` }} /> },
  Natt: { dark: 'linear-gradient(180deg,#161b26,#07090d)', light: 'linear-gradient(180deg,#eef2f8,#d6dee9)', layer: (l) => <>{[700, 520, 340].map((s, i) => <div key={s} style={{ position: 'absolute', width: s, height: s, left: 188 - s / 2, top: 507 - s / 2, borderRadius: '50%', border: `1.5px solid ${l ? 'rgba(26,35,51,.06)' : 'rgba(255,255,255,.06)'}`, opacity: 0.8 + i * 0.1 }} />)}</> },
  Linjer: { dark: '#1b1d20', light: '#eef0f2', layer: lines },
  Prikker: { dark: '#16181b', light: '#f0f1f3', layer: dots },
  Bølger: { dark: 'linear-gradient(180deg,#191b1f,#0d0e10)', light: 'linear-gradient(180deg,#f4f5f7,#e9ebee)', layer: (l) => <>{(l ? ['#e2e5e9', '#d7dbe0', '#ccd1d7'] : ['#24272c', '#2a2e34', '#30353c']).map((c, i) => <div key={c} style={{ position: 'absolute', width: 900, height: 900, left: -260 + i * 100, top: 300 + i * 130, borderRadius: '50%', background: c }} />)}</> },
  Ensfarget: { dark: '#1e2023', light: '#eceef0' },
};

export const Wallpaper = ({ name, light }: { name?: WP; light?: boolean }) => {
  const st = useStore();
  const w = name ?? st.wallpaper;
  const l = light ?? st.theme === 'light';
  const cw = st.customWallpaper;
  if (w === 'Egen' && cw) return <CustomWall cw={cw} />;
  const d = WALLPAPERS[w === 'Egen' ? 'Skifer' : w];
  return (
    <div style={{ position: 'absolute', inset: 0, overflow: 'hidden', background: l ? d.light : d.dark }}>
      {d.layer?.(l)}
    </div>
  );
};

export const CustomWall = ({ cw }: { cw: { src: string; zoom: number; x: number; y: number } }) => (
  <div style={{ position: 'absolute', inset: 0, overflow: 'hidden', background: '#000' }}>
    <div style={{ position: 'absolute', inset: 0, background: cw.src.includes('gradient(') || cw.src.startsWith('#') ? cw.src : `url(${cw.src}) center/cover`, transform: `translate(${cw.x}px, ${cw.y}px) scale(${cw.zoom})` }} />
  </div>
);

/* ---------- statuslinje ---------- */
export const useClock = () => {
  const [t, setT] = useState(() => new Date());
  useEffect(() => { const i = setInterval(() => setT(new Date()), 10000); return () => clearInterval(i); }, []);
  return t.toLocaleTimeString('nb-NO', { hour: '2-digit', minute: '2-digit' });
};

// Mørk tekst på lyse bakgrunner: lyst tema, eller egen bakgrunn som er lys (Auto) / valgt Mørk.
export const useDarkText = () => {
  const { theme, wallpaper, customWallpaper: cw } = useStore();
  if (wallpaper === 'Egen' && cw) return cw.text === 'dark' || (cw.text === 'auto' && cw.autoDark);
  return theme === 'light';
};

export const StatusBar = ({ dark }: { dark?: boolean }) => {
  const time = useClock();
  const coverage = useStore((s) => s.coverage);
  return (
    <div className="row" style={{ position: 'absolute', top: 0, left: 0, right: 0, height: 50, padding: '18px 30px 0 34px', justifyContent: 'space-between', alignItems: 'flex-start', fontSize: 13, fontWeight: 600, zIndex: 50, color: dark ? '#15171a' : '#fff', pointerEvents: 'none' }}>
      <span>{time}</span>
      {coverage
        ? <span className="row gap8" style={{ fontSize: 14 }}><Icon i={I.faSignal} /><Icon i={I.faWifi} /></span>
        : <span style={{ fontSize: 12, fontWeight: 600 }}>Ingen dekning</span>}
    </div>
  );
};

/* ---------- kort som faller ned øverst (varsel, bank, samtale, innkommende) ---------- */
const SquareAvatar = ({ name, badge }: { name: string; badge?: boolean }) => (
  <div style={{ position: 'relative', flex: 'none' }}>
    <div className="center" style={{ width: 48, height: 48, borderRadius: 14, background: '#33363b', color: '#fff', fontSize: 16, fontWeight: 600 }}>
      {name.split(' ').map((w) => w[0]).join('').slice(0, 2).toUpperCase()}
    </div>
    {badge && <span className="center" style={{ position: 'absolute', right: -5, bottom: -5, width: 22, height: 22, borderRadius: 11, background: '#2ecc52', color: '#fff', fontSize: 10, boxShadow: '0 0 0 2px #1d1f22' }}><Icon i={I.faPhone} /></span>}
  </div>
);
const RoundBtn = ({ color, icon, onClick, label }: { color: string; icon: typeof I.faPhone; onClick: () => void; label: string }) => (
  <motion.button whileTap={{ scale: 0.9 }} aria-label={label} className="center" onClick={(e) => { e.stopPropagation(); onClick(); }} style={{ width: 42, height: 42, borderRadius: 21, background: color, color: '#fff', flex: 'none' }}>
    <Icon i={icon} size={16} />
  </motion.button>
);

export const useCallTimer = () => {
  const call = useStore((s) => s.call);
  const [secs, setSecs] = useState(0);
  useEffect(() => {
    if (call.status !== 'active') return;
    const tick = () => setSecs(Math.floor((Date.now() - call.started) / 1000));
    tick(); const i = setInterval(tick, 500); return () => clearInterval(i);
  }, [call.status, call.started]);
  return `${String(Math.floor(secs / 60)).padStart(2, '0')}:${String(secs % 60).padStart(2, '0')}`;
};

export const TopCards = () => {
  const { call, banner, set, answer, endCall, openFromNotif } = useStore();
  const mmss = useCallTimer();
  const callName = call.names.length > 1 ? `${call.names[0]} +${call.names.length - 1}` : call.names[0] ?? '';
  let key = '';
  let content: JSX.Element | null = null;
  let onTap: (() => void) | undefined;
  if (call.status === 'incoming') {
    key = 'incoming';
    content = (<>
      <SquareAvatar name={callName} />
      <div className="col fill"><span className="ellip" style={{ fontSize: 16, fontWeight: 700 }}>{callName}</span><span style={{ fontSize: 13, fontWeight: 500, color: '#c9cdd2' }}>Ringer …</span></div>
      <RoundBtn color="#e8194b" icon={I.faPhoneSlash} onClick={endCall} label="Avvis" />
      <RoundBtn color="#2ecc52" icon={I.faPhone} onClick={answer} label="Svar" />
    </>);
  } else if ((call.status === 'active' || call.status === 'outgoing') && call.minimized) {
    key = 'call';
    onTap = () => set({ call: { ...call, minimized: false } });
    content = (<>
      <SquareAvatar name={callName} badge />
      <div className="col fill"><span className="ellip" style={{ fontSize: 16, fontWeight: 700 }}>{callName}</span><span style={{ fontSize: 13, fontWeight: 500, color: '#c9cdd2' }}>{call.status === 'outgoing' ? 'Ringer …' : mmss}</span></div>
      <RoundBtn color="#e8194b" icon={I.faPhoneSlash} onClick={endCall} label="Avslutt" />
    </>);
  } else if (banner) {
    key = 'b' + banner.title + banner.body;
    onTap = () => openFromNotif(banner.app);
    content = (<>
      <div style={{ borderRadius: 11, overflow: 'hidden', flex: 'none' }}><Tile id={APPS[banner.app] ? banner.app : 'meldinger'} size={40} /></div>
      <div className="col fill" style={{ minWidth: 0 }}>
        <span style={{ fontSize: 10, fontWeight: 600, letterSpacing: 0.4, color: '#9da3aa' }}>{(APPS[banner.app]?.name ?? banner.app).toUpperCase()}</span>
        <span className="ellip" style={{ fontSize: 14, fontWeight: 600 }}>{banner.title}</span>
        <span className="ellip" style={{ fontSize: 13, color: '#c9cdd2' }}>{banner.body}</span>
      </div>
      <span style={{ fontSize: 11, color: '#9da3aa', alignSelf: 'flex-start' }}>nå</span>
    </>);
  }
  return (
    <AnimatePresence>
      {content && (
        <motion.div key={key}
          initial={{ y: -110, opacity: 0 }} animate={{ y: 0, opacity: 1 }} exit={{ y: -110, opacity: 0, transition: { duration: 0.35, ease: 'easeIn' } }} transition={{ type: 'spring', damping: 26, stiffness: 300 }}
          style={{ position: 'absolute', top: 8, left: 12, right: 12, zIndex: 72 }}>
          <Swipe className="row gap12" axis="y" dirs={key.startsWith('b') ? ['up'] : []} threshold={30} onSwipe={() => set({ banner: null })} onTap={() => onTap?.()}
            style={{ padding: 14, borderRadius: 22, background: '#1d1f22', color: '#fff', boxShadow: '0 10px 24px rgba(0,0,0,.35), inset 0 0 0 1px rgba(255,255,255,.06)', cursor: onTap ? 'pointer' : 'default' }}>
            {content}
          </Swipe>
        </motion.div>
      )}
    </AnimatePresence>
  );
};

// I apper blir streken nesten gjennomsiktig til musa nærmer seg bunnen.
export const HomeIndicator = ({ dark, onClick, faded }: { dark?: boolean; onClick?: () => void; faded?: boolean }) => (
  <button className="home-ind" onClick={onClick} style={{ position: 'absolute', bottom: 0, left: 100, right: 100, height: 22, zIndex: 65, display: 'flex', justifyContent: 'center', alignItems: 'flex-start' }}>
    <span style={{ width: 124, height: 5, borderRadius: 3, background: dark ? 'rgb(21,23,26)' : '#fff', opacity: faded ? 0.12 : 0.85 }} />
  </button>
);
