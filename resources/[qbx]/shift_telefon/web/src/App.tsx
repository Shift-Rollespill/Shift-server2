import { AnimatePresence, motion } from 'framer-motion';
import { Suspense, useEffect, useState } from 'react';
import { APP_COMPONENTS } from './apps/registry';
import { APPS } from './apps/meta';
import { CallOverlay } from './apps/telefon';
import { emitDev, isBrowser, onNui } from './nui';
import { Boot, ControlCenter, Home, Lock, LockFace, Pin, Ready, Setup, Welcome } from './screens/system';
import { useStore } from './store';
import * as I from './icons';
import { ConfirmDialog, Icon, Toast } from './ui';
import { HomeIndicator, StatusBar, TopCards, Wallpaper, useDarkText } from './ui/shell';

const BODY_H = 866;
// ?ikon i nettleseren: bare telefonen på låseskjermen, gjennomsiktig bakgrunn (brukes til gjenstandsbildet).
const ICON = isBrowser && new URLSearchParams(window.location.search).has('ikon');
const PEEK_VISIBLE = 196; // så mye av telefonen (uskalert) som titter opp når den er lukket: varselet og litt av klokka

// Størrelsen følger skjermhøyden, så telefonen ser lik ut på alle oppløsninger (0.82 på 1080p, som før).
const fitScale = () => (isBrowser
  ? Math.min(1, (window.innerHeight - 40) / BODY_H)
  : Math.max(0.45, Math.min(1.8, (window.innerHeight * 0.66) / BODY_H)));

export default function App() {
  const s = useStore();
  const [scale, setScale] = useState(fitScale);

  useEffect(() => {
    const off = [
    onNui('setVisible', (v: boolean) => {
      const st = useStore.getState();
      if (v) return useStore.setState({ visible: true, peek: false });
      // Lagt bort: låst neste gang, men appen du var i ligger klar bak koden.
      useStore.setState({ visible: false, peek: false, control: false, landscape: false, torch: false, ...(st.stage === 'unlocked' || st.stage === 'pin' ? { stage: 'lock' } : {}) });
    }),
    onNui('incomingCall', (d: { name: string; callId?: number }) => useStore.getState().incoming(d.name, d.callId)),
    onNui('callUpdate', (d) => useStore.getState().callUpdate(d)),
    onNui('callEnded', (d) => useStore.getState().callEnded(d)),
    onNui('notify', (d: { app: string; title: string; body: string }) => useStore.getState().notify(d)),
    onNui('bank', (d: { title: string; body: string }) => useStore.getState().notify({ app: 'mobilbank', ...d }, 'bank')),
    ];
    const esc = (e: KeyboardEvent) => {
      if (e.key !== 'Escape' || isBrowser) return;
      if (useStore.getState().stage === 'pin') return; // PIN-skjermen håndterer Escape selv
      if (useStore.getState().landscape) { useStore.getState().set({ landscape: false }); return; } // fullskjerm-kamera: tilbake til stående
      useStore.getState().close();
    };
    window.addEventListener('keydown', esc);
    if (isBrowser) document.body.classList.add('browser');
    if (ICON) {
      document.body.classList.add('ikon');
      useStore.setState({ stage: 'lock', notifications: [], visible: true, peek: false, banner: null });
    }
    const fit = () => {
      const v = fitScale();
      setScale(v);
      const root = document.documentElement.style;
      root.setProperty('--scale', String(v));
      // Avstand til kanten følger skjermen; hele telefonen skal alltid synes.
      root.setProperty('--edge', `${Math.round(window.innerWidth * 0.022)}px`);
      root.setProperty('--lift', `${Math.round(window.innerHeight * 0.025)}px`);
    };
    fit(); window.addEventListener('resize', fit);
    return () => { off.forEach((f) => f()); window.removeEventListener('keydown', esc); window.removeEventListener('resize', fit); };
  }, []);

  // Helt ut av synet når den lukkes; når den titter opp vises bare toppen.
  const hidden = typeof window !== 'undefined' ? window.innerHeight + 200 : 1200;
  const peekY = (BODY_H - PEEK_VISIBLE) * scale;

  return (
    <>
      {isBrowser && !ICON && <DevPanel />}
      <AnimatePresence>
        {s.visible && (
          <div className="phone-anchor" key="phone">
            <motion.div initial={{ y: hidden }} animate={{ y: 0 }} exit={{ y: hidden }} transition={{ type: 'spring', damping: 26, stiffness: 220 }}>
              <PhoneBody />
            </motion.div>
          </div>
        )}
        {!s.visible && s.peek && (
          <div className="phone-anchor peek" key="peek">
            <motion.div initial={{ y: hidden }} animate={{ y: peekY }} exit={{ y: hidden }} transition={{ type: 'spring', damping: 24, stiffness: 200 }}>
              <PhoneBody peek />
            </motion.div>
          </div>
        )}
      </AnimatePresence>
    </>
  );
}

function SideButtons() {
  const { changeVolume, close } = useStore();
  return (
    <>
      <button aria-label="Volum opp" className="side-btn" style={{ left: -3, top: 196, height: 56 }} onClick={() => changeVolume(0.1)} />
      <button aria-label="Volum ned" className="side-btn" style={{ left: -3, top: 262, height: 56 }} onClick={() => changeVolume(-0.1)} />
      <button aria-label="Legg bort telefonen" className="side-btn" style={{ right: -3, top: 236, height: 80 }} onClick={close} />
    </>
  );
}

function VolumeHud() {
  const { volumeHud, volume, silent } = useStore();
  const [show, setShow] = useState(false);
  useEffect(() => { if (!volumeHud) return; setShow(true); const t = setTimeout(() => setShow(false), 1400); return () => clearTimeout(t); }, [volumeHud]);
  return (
    <AnimatePresence>
      {show && (
        <motion.div initial={{ opacity: 0, x: -20 }} animate={{ opacity: 1, x: 0 }} exit={{ opacity: 0, x: -20 }} transition={{ duration: 0.18 }}
          className="col center gap8" style={{ position: 'absolute', left: 10, top: 150, width: 34, padding: '12px 0', borderRadius: 17, background: 'rgba(23,24,27,.92)', color: '#fff', zIndex: 75 }}>
          <div style={{ width: 6, height: 110, borderRadius: 3, background: 'rgba(255,255,255,.18)', position: 'relative', overflow: 'hidden' }}>
            <motion.div animate={{ height: `${volume.ring * 100}%` }} style={{ position: 'absolute', left: 0, right: 0, bottom: 0, background: '#fff' }} />
          </div>
          <Icon i={silent ? I.faVolumeXmark : I.faVolumeHigh} size={12} />
        </motion.div>
      )}
    </AnimatePresence>
  );
}

function PhoneBody({ peek }: { peek?: boolean }) {
  const s = useStore();
  const darkText = useDarkText();
  const [near, setNear] = useState(false);
  const AppView = s.app ? APP_COMPONENTS[s.app] : null;
  const booting = s.stage === 'boot' || s.stage === 'welcome';
  // Samtaleskjermen legger seg over det du holder på med – appen under endres aldri.
  const showCall = !booting && (s.call.status === 'active' || s.call.status === 'outgoing' || s.call.status === 'voicemail') && !s.call.minimized;
  const inApp = s.stage === 'unlocked' && (!!s.app || showCall) && !s.control;
  // Mørk statuslinje/strek: følger bakgrunnen på hjem og lås, temaet i apper og samtaler.
  const onWall = peek || s.stage === 'lock' || (s.stage === 'unlocked' && !s.app && !showCall);
  const barsDark = s.control || s.stage === 'pin' ? false : s.stage === 'setup' || s.stage === 'ready' ? s.theme === 'light' : onWall ? darkText : s.theme === 'light';
  const indClick = () => {
    if (showCall) { s.set({ call: { ...s.call, minimized: true } }); return; }
    if (s.stage === 'lock') s.set({ stage: s.pinEnabled ? 'pin' : 'unlocked' });
    else if (s.stage === 'unlocked') s.set({ app: null, control: false });
  };
  return (
    <div className={`phone-body${s.landscape && !peek ? ' landscape' : ''}`}>
      <div className="bezel-cam"><span className="spk" /><span className="cam" /></div>
      {!peek && <SideButtons />}
      <div className="screen" data-theme={s.theme} onMouseMove={(e) => { const r = e.currentTarget.getBoundingClientRect(); setNear(e.clientY > r.bottom - 70 * (r.height / 818)); }} onMouseLeave={() => setNear(false)}>
        {peek ? (
          <div className="page"><Wallpaper /><LockFace /></div>
        ) : (
          <>
            {s.stage === 'boot' && <Boot />}
            {s.stage === 'welcome' && <Welcome />}
            {s.stage === 'setup' && <Setup />}
            {s.stage === 'ready' && <Ready />}
            {s.stage === 'lock' && <Lock />}
            {s.stage === 'pin' && <Pin />}
            {s.stage === 'unlocked' && (
              <>
                <Home />
                <AnimatePresence>
                  {AppView && s.app && (
                    <motion.div key={s.app} className={`page ${APPS[s.app]?.accent ?? 'app-default'}`} style={{ zIndex: 20 }}
                      initial={{ opacity: 0, scale: 0.94 }} animate={{ opacity: 1, scale: 1 }} exit={{ opacity: 0, scale: 0.96 }} transition={{ duration: 0.2, ease: [0.2, 0.8, 0.2, 1] }}>
                      <Suspense fallback={null}><AppView /></Suspense>
                    </motion.div>
                  )}
                </AnimatePresence>
                <ControlCenter />
              </>
            )}
            <AnimatePresence>
              {showCall && (
                <motion.div key="call" className="page app-telefon" style={{ zIndex: 40 }} initial={{ opacity: 0, y: 30 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: 30 }} transition={{ duration: 0.22 }}>
                  <CallOverlay />
                </motion.div>
              )}
            </AnimatePresence>
          </>
        )}
        {!booting && !s.landscape && <StatusBar dark={barsDark} />}
        {!booting && !s.landscape && <TopCards />}
        {!peek && <VolumeHud />}
        {!peek && <ConfirmDialog />}
        {!peek && <Toast />}
        {!peek && !s.landscape && (s.stage === 'unlocked' || s.stage === 'lock') && <HomeIndicator dark={barsDark} faded={inApp && !near} onClick={indClick} />}
      </div>
    </div>
  );
}

function DevPanel() {
  const s = useStore();
  const closed = (fn: () => void) => { s.set({ visible: false, peek: false }); setTimeout(fn, 700); };
  return (
    <div className="devpanel">
      <b>iFruit – testpanel</b>
      <button onClick={() => (s.visible ? s.close() : s.set({ visible: true, peek: false }))}>{s.visible ? 'Lukk telefonen' : 'Åpne telefonen'}</button>
      <button onClick={() => closed(() => emitDev('notify', { app: 'meldinger', title: 'Mia Berg', body: 'Ring meg når du kan' }))}>Varsel mens lukket</button>
      <button onClick={() => closed(() => emitDev('incomingCall', { name: 'Mia Berg' }))}>Anrop mens lukket</button>
      <button onClick={() => s.set({ stage: 'boot', app: null, visible: true })}>Start på nytt (ny telefon)</button>
      <button onClick={() => s.set({ stage: 'lock', app: null })}>Lås telefonen (PIN 1234)</button>
      <button onClick={() => emitDev('incomingCall', { name: 'Mia Berg' })}>Innkommende anrop</button>
      <button onClick={() => emitDev('notify', { app: 'meldinger', title: 'Jonas H.', body: 'Hvor er du?' })}>Ny melding</button>
      <button onClick={() => emitDev('bank', { title: 'Kortkjøp', body: '− 86 kr · Rema 1000 Grünerløkka' })}>Betal med kort</button>
      <button onClick={() => s.set({ theme: s.theme === 'dark' ? 'light' : 'dark' })}>Bytt tema ({s.theme === 'dark' ? 'mørk' : 'lys'})</button>
      <select value={s.app ?? ''} onChange={(e) => s.set({ stage: 'unlocked', app: e.target.value || null, control: false, visible: true })} style={{ background: '#2d3035', color: '#fff', padding: 7, borderRadius: 8, border: 'none' }}>
        <option value="">Hjem</option>
        {Object.values(APPS).map((a) => <option key={a.id} value={a.id}>{a.name}</option>)}
      </select>
    </div>
  );
}
