import { motion, AnimatePresence } from 'framer-motion';
import { useEffect, useRef, useState } from 'react';
import { APPS, DOCK, HOME_GRID, usable } from '../apps/meta';
import * as I from '../icons';
import { fetchNui } from '../nui';
import { useStore } from '../store';
import { fetchNui as nui } from '../nui';
import { Icon, Logo } from '../ui';
import { Tile, Wallpaper, useClock, useDarkText } from '../ui/shell';
import { Swipe } from '../ui/swipe';


/* ---------- oppstart ---------- */
export const Boot = () => {
  const set = useStore((s) => s.set);
  const [p, setP] = useState(0);
  useEffect(() => {
    const i = setInterval(() => setP((v) => {
      if (v >= 1) { clearInterval(i); setTimeout(() => set({ stage: 'welcome' }), 250); return 1; }
      return v + 0.04;
    }), 60);
    return () => clearInterval(i);
  }, [set]);
  return (
    <div className="page center" style={{ background: '#000', flexDirection: 'column', gap: 44 }}>
      <Logo size={96} />
      <div style={{ width: 140, height: 4, borderRadius: 2, background: 'rgba(255,255,255,.18)' }}>
        <div style={{ width: `${p * 100}%`, height: '100%', borderRadius: 2, background: '#fff', transition: 'width .06s linear' }} />
      </div>
    </div>
  );
};

export const Welcome = () => {
  const set = useStore((s) => s.set);
  return (
    <div className="page" style={{ background: '#000', color: '#fff', alignItems: 'center', padding: '0 32px' }}>
      <div style={{ height: 230 }} />
      <Logo size={64} />
      <div style={{ fontSize: 24, fontWeight: 700, marginTop: 24 }}>Velkommen til iFruit</div>
      <div className="fill" />
      <button className="btn white" style={{ background: '#fff', color: '#1a1c1f', marginBottom: 60 }} onClick={() => set({ stage: 'setup', theme: 'dark' })}>Kom i gang</button>
    </div>
  );
};

/* ---------- oppsett: velg utseende ---------- */
const MINI = ['innstillinger', 'mobilbank', 'lifeinvader', 'torget', 'garasje', 'eiendom', 'notater', 'kalender'];
const MiniHome = ({ light }: { light: boolean }) => (
  <div style={{ width: 140, height: 304, borderRadius: 22, overflow: 'hidden', position: 'relative' }}>
    <div style={{ position: 'absolute', left: 0, top: 0, width: 376, height: 818, transform: `scale(${140 / 376})`, transformOrigin: 'top left' }}>
      <Wallpaper name="Bølger" light={light} />
      {MINI.map((id, i) => (
        <div key={id} style={{ position: 'absolute', left: 25 + (i % 4) * 88, top: 70 + Math.floor(i / 4) * 102 }}>
          <Tile id={id} />
          <div style={{ width: 70, height: 8, borderRadius: 4, margin: '10px 0 0 -5px', background: light ? 'rgba(21,23,26,.5)' : 'rgba(255,255,255,.5)' }} />
        </div>
      ))}
      <div style={{ position: 'absolute', left: 72, top: 716, width: 232, height: 60, borderRadius: 30, background: 'rgba(14,15,17,.92)' }} />
      <div style={{ position: 'absolute', left: 126, top: 800, width: 124, height: 5, borderRadius: 3, background: light ? 'rgba(21,23,26,.6)' : 'rgba(255,255,255,.6)' }} />
    </div>
  </div>
);

export const Setup = () => {
  const { theme, set } = useStore();
  const light = theme === 'light';
  const tp = light ? '#15171a' : '#fff';
  return (
    <div className="page" style={{ background: light ? '#f2f3f5' : '#000', color: tp, transition: 'background .3s, color .3s' }}>
      <StepDots active={0} color={tp} />
      <div style={{ position: 'absolute', top: 120, left: 0, right: 0, textAlign: 'center', fontSize: 26, fontWeight: 700 }}>Velg utseende</div>
      {([['dark', 'Mørk'], ['light', 'Lys']] as const).map(([k, label], i) => {
        const on = theme === k;
        return (
          <motion.button key={k} whileTap={{ scale: 0.97 }} onClick={() => set({ theme: k })} className="col" style={{ position: 'absolute', left: 36 + i * 164, top: 204, width: 148, alignItems: 'center' }}>
            <div style={{ padding: 4, borderRadius: 26, boxShadow: on ? 'inset 0 0 0 2.5px #00b4c8' : `inset 0 0 0 1.5px ${light ? 'rgba(21,23,26,.12)' : 'rgba(255,255,255,.12)'}`, transition: 'box-shadow .2s' }}>
              <MiniHome light={k === 'light'} />
            </div>
            <span style={{ marginTop: 16, fontSize: 15, fontWeight: 600 }}>{label}</span>
            <span className="center" style={{ marginTop: 10, width: 24, height: 24, borderRadius: 12, background: on ? '#00b4c8' : 'transparent', boxShadow: on ? 'none' : `inset 0 0 0 1.5px ${light ? 'rgba(21,23,26,.35)' : 'rgba(255,255,255,.35)'}`, color: light ? '#fff' : '#031417' }}>
              {on && <Icon i={I.faCheck} size={11} />}
            </span>
          </motion.button>
        );
      })}
      <button className="btn" onClick={() => set({ stage: 'pin', pinSetup: true, setupFlow: true })}
        style={{ position: 'absolute', left: 32, right: 32, top: 708, width: 'auto', height: 52, borderRadius: 16, background: tp, color: light ? '#f2f3f5' : '#000', transition: 'background .3s, color .3s' }}>Fortsett</button>
      <div style={{ position: 'absolute', left: 126, top: 800, width: 124, height: 5, borderRadius: 3, background: tp, opacity: 0.85 }} />
    </div>
  );
};

/* ---------- oppsett: alt er klart ---------- */
const StepDots = ({ active, color }: { active: number; color: string }) => (
  <div className="row center" style={{ position: 'absolute', top: 76, left: 0, right: 0, gap: 6 }}>
    {[0, 1, 2].map((i) => <span key={i} style={{ width: i === active ? 22 : 6, height: 6, borderRadius: 3, background: color, opacity: i === active ? 1 : 0.3 }} />)}
  </div>
);

export const Ready = () => {
  const { theme, set } = useStore();
  const light = theme === 'light';
  const tp = light ? '#15171a' : '#fff';
  return (
    <div className="page" style={{ background: light ? '#f2f3f5' : '#000', color: tp }}>
      <StepDots active={2} color={tp} />
      <motion.div initial={{ scale: 0.6, opacity: 0 }} animate={{ scale: 1, opacity: 1 }} transition={{ type: 'spring', damping: 14, stiffness: 220 }}
        className="center" style={{ position: 'absolute', left: 140, top: 260, width: 96, height: 96, borderRadius: 48, background: 'rgba(0,180,200,.14)' }}>
        <span className="center" style={{ width: 64, height: 64, borderRadius: 32, background: '#00b4c8', color: light ? '#fff' : '#031417' }}><Icon i={I.faCheck} size={26} /></span>
      </motion.div>
      <div style={{ position: 'absolute', top: 384, left: 0, right: 0, textAlign: 'center', fontSize: 26, fontWeight: 700 }}>Alt er klart</div>
      <button className="btn" onClick={() => set({ stage: 'unlocked' })}
        style={{ position: 'absolute', left: 32, right: 32, top: 708, width: 'auto', height: 52, borderRadius: 16, background: tp, color: light ? '#f2f3f5' : '#000' }}>Start</button>
      <div style={{ position: 'absolute', left: 126, top: 800, width: 124, height: 5, borderRadius: 3, background: tp, opacity: 0.85 }} />
    </div>
  );
};

/* ---------- låseskjerm ---------- */
// Klokke og dato på låseskjermen – brukes også når telefonen titter opp mens den er lukket.
export const LockFace = () => {
  const time = useClock();
  const dark = useDarkText();
  const date = new Date().toLocaleDateString('nb-NO', { weekday: 'long', day: 'numeric', month: 'long' });
  return (
    <div className="col" style={{ position: 'relative', alignItems: 'center', paddingTop: 64, color: dark ? '#15171a' : '#fff' }}>
      <Icon i={I.faLock} size={15} />
      <div style={{ fontSize: 52, fontWeight: 600, letterSpacing: -1, marginTop: 4 }}>{time}</div>
      <div style={{ fontSize: 15, fontWeight: 500, opacity: 0.8, textTransform: 'capitalize' }}>{date}</div>
    </div>
  );
};

export const Lock = () => {
  const { set, pinEnabled, notifications, openFromNotif, torch, dismiss } = useStore();
  const unlock = () => set({ stage: pinEnabled ? 'pin' : 'unlocked' });
  const round = (on: boolean) => ({ width: 50, height: 50, borderRadius: 25, background: on ? '#fff' : 'rgba(21,22,24,.85)', color: on ? '#15171a' : '#fff', transition: 'background .2s' });
  return (
    <Swipe className="page" axis="y" dirs={['up']} threshold={110} onSwipe={unlock}
      onTap={(e) => { if (!(e.target as HTMLElement).closest('button, [data-notif]')) unlock(); }}>
      <Wallpaper />
      <LockFace />
      <div className="col gap10" style={{ position: 'relative', padding: '28px 16px 0' }}>
        <AnimatePresence>
          {notifications.slice(0, 2).map((n) => <NotifCard key={n.id} n={n} onOpen={() => openFromNotif(n.app)} onDismiss={() => dismiss(n.id)} />)}
        </AnimatePresence>
      </div>
      <div className="fill" />
      <div className="row" style={{ position: 'relative', justifyContent: 'space-between', padding: '0 44px 18px' }}>
        <motion.button aria-label="Lommelykt" whileTap={{ scale: 0.9 }} className="center" style={round(torch)} onClick={() => { set({ torch: !torch }); fetchNui('torch', { on: !torch }); }}><Icon i={I.faBolt} size={19} /></motion.button>
        <motion.button aria-label="Kamera" whileTap={{ scale: 0.9 }} className="center" style={round(false)} onClick={() => openFromNotif('kamera')}><Icon i={I.faCamera} size={19} /></motion.button>
      </div>
      <div style={{ height: 40 }} />
    </Swipe>
  );
};

export const NotifCard = ({ n, onDismiss, onOpen }: { n: { id: number; app: string; title: string; body: string; when: string }; onDismiss?: () => void; onOpen?: () => void }) => (
  <Swipe layout data-notif axis="x" dirs={onDismiss ? ['left', 'right'] : []} threshold={90} flyOut={380}
    onSwipe={() => onDismiss?.()} onTap={() => onOpen?.()} exit={{ opacity: 0 }}
    className="col gap6" style={{ background: 'rgba(23,24,27,.9)', color: '#fff', borderRadius: 18, padding: '12px 14px', cursor: onOpen ? 'pointer' : undefined }}>
    <div className="row gap8">
      <Tile id={APPS[n.app] ? n.app : 'meldinger'} size={22} />
      <span className="fill" style={{ fontSize: 11, fontWeight: 600, letterSpacing: 0.6, color: '#b4bac1' }}>{(APPS[n.app]?.name ?? n.app).toUpperCase()}</span>
      <span style={{ fontSize: 11, color: '#949aa1' }}>{n.when}</span>
    </div>
    <div style={{ fontSize: 14, fontWeight: 600 }}>{n.title}</div>
    <div style={{ fontSize: 13, color: '#c9cdd2' }}>{n.body}</div>
  </Swipe>
);

/* ---------- PIN ---------- */
export const Pin = () => {
  const { set, pin, pinSetup, pendingApp, setupFlow } = useStore();
  // Oppsett: «Hopp over» = ingen kode. Endre kode fra Innstillinger: tilbake dit. Ellers: tilbake til låseskjermen.
  const live = useStore((s) => s.live);
  const [busy, setBusy] = useState(false);
  const [blockedUntil, setBlockedUntil] = useState(0);
  const cancel = () => {
    if (setupFlow && live) { nui('setPin', { pin: false }); nui('finishSetup'); }
    set(setupFlow ? { stage: 'ready', pinEnabled: false, pinSetup: false, setupFlow: false } : pinSetup ? { stage: 'unlocked', pinSetup: false } : { stage: 'lock', pendingApp: null });
  };
  const [code, setCodeState] = useState('');
  // Koden ligger også i en ref: taster du fort (flere taster før React har tegnet på nytt) mistes ingen sifre.
  const codeRef = useRef('');
  const setCode = (v: string | ((c: string) => string)) => { codeRef.current = typeof v === 'function' ? v(codeRef.current) : v; setCodeState(codeRef.current); };
  const [first, setFirst] = useState<string | null>(null);
  const [shake, setShake] = useState(0);
  const [, tick] = useState(0);
  const waiting = blockedUntil > Date.now();
  const left = Math.ceil((blockedUntil - Date.now()) / 1000);
  const title = waiting ? (left > 60 ? `Prøv igjen om ${Math.ceil(left / 60)} min` : `Prøv igjen om ${left} s`) : !pinSetup ? 'Skriv inn kode' : first ? 'Bekreft koden' : 'Velg en kode';
  useEffect(() => { if (!waiting) return; const t = setInterval(() => tick((n) => n + 1), 1000); return () => clearInterval(t); }, [waiting]);
  const fail = () => { setShake((s) => s + 1); setCode(''); };
  const press = (d: string) => {
    if (codeRef.current.length >= 4 || busy || waiting) return;
    const next = codeRef.current + d;
    setCode(next);
    if (next.length !== 4) return;
    setTimeout(async () => {
      if (pinSetup && !first) { setFirst(next); setCode(''); return; }
      if (pinSetup) {
        if (next !== first) { setFirst(null); fail(); return; }
        // I spillet lagres koden som hash på serveren, aldri i UI-en.
        if (live) {
          setBusy(true);
          const ok = await nui<boolean>('setPin', { pin: next });
          if (ok && setupFlow) await nui('finishSetup');
          setBusy(false);
          if (!ok) { setFirst(null); fail(); return; }
        }
        set({ pin: live ? '' : next, pinEnabled: true, pinSetup: false, setupFlow: false, stage: setupFlow ? 'ready' : 'unlocked', ...(pendingApp ? { app: pendingApp, pendingApp: null } : {}) });
        return;
      }
      let ok: boolean | string = next === pin;
      if (live) { setBusy(true); ok = await nui<boolean | string>('verifyPin', { pin: next }); setBusy(false); }
      if (ok === true) set({ stage: 'unlocked', ...(pendingApp ? { app: pendingApp, pendingApp: null } : {}) });
      else {
        fail();
        // «sperret:120» = vent så mange sekunder (sperren blir lengre for hver runde med feil).
        const secs = typeof ok === 'string' && ok.startsWith('sperret') ? Number(ok.split(':')[1]) || 60 : 0;
        if (secs) setBlockedUntil(Date.now() + secs * 1000);
      }
    }, 120);
  };
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (/^[0-9]$/.test(e.key)) { press(e.key); return; }
      if (e.key === 'Backspace') { e.preventDefault(); setCode((c) => c.slice(0, -1)); return; }
      if (e.key === 'Escape') {
        e.preventDefault(); e.stopPropagation();
        if (pinSetup && first) { setFirst(null); setCode(''); }
        else if (setupFlow) set({ stage: 'setup', pinSetup: false });
        else cancel();
      }
    };
    window.addEventListener('keydown', onKey, true);
    return () => window.removeEventListener('keydown', onKey, true);
  });
  const keys = [['1', ''], ['2', 'ABC'], ['3', 'DEF'], ['4', 'GHI'], ['5', 'JKL'], ['6', 'MNO'], ['7', 'PQRS'], ['8', 'TUV'], ['9', 'WXYZ'], ['avbryt', ''], ['0', '+'], ['del', '']];
  return (
    <div className="page" style={{ color: '#fff', background: '#000' }}>
      {/* Bakgrunnen dempes med filter på ett lag – et mørkt overlegg over en lys side gir lys kant i hjørnene */}
      <div style={{ position: 'absolute', inset: 0, filter: 'brightness(.24)' }}><Wallpaper /></div>
      <div className="col fill center" style={{ position: 'relative', gap: 0 }}>
        <Icon i={I.faLock} size={20} color="#00b4c8" />
        <div style={{ fontSize: 19, fontWeight: 600, margin: '12px 0 18px' }}>{title}</div>
        <motion.div key={shake} animate={shake ? { x: [0, -12, 12, -8, 8, 0] } : {}} transition={{ duration: 0.35 }} className="row" style={{ gap: 18, marginBottom: 40 }}>
          {[0, 1, 2, 3].map((i) => (
            <span key={i} style={{ width: 13, height: 13, borderRadius: 7, background: i < code.length ? '#fff' : 'transparent', boxShadow: i < code.length ? 'none' : 'inset 0 0 0 1.5px rgba(255,255,255,.5)' }} />
          ))}
        </motion.div>
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,76px)', gap: '14px 26px' }}>
          {keys.map(([d, l], i) => d === 'avbryt' ? (
            <button key={i} className="center" style={{ height: 76, fontSize: 15, fontWeight: 500 }} onClick={cancel}>{setupFlow ? 'Hopp over' : 'Avbryt'}</button>
          ) : d === 'del' ? (
            <button key={i} className="center" style={{ height: 76, fontSize: 15, fontWeight: 500, opacity: code ? 1 : 0 }} onClick={() => setCode(code.slice(0, -1))}>Slett</button>
          ) : (
            <button key={i} className="col center press" style={{ width: 76, height: 76, borderRadius: 38, background: 'rgba(58,62,68,.75)' }} onClick={() => press(d)}>
              <span style={{ fontSize: 28, fontWeight: 500, lineHeight: 1.1 }}>{d}</span>
              {l && <span style={{ fontSize: 9, fontWeight: 500, color: '#9da3aa' }}>{l}</span>}
            </button>
          ))}
        </div>
      </div>
    </div>
  );
};

/* ---------- hjem ---------- */
export const Home = () => {
  const { open, installed, set, live } = useStore();
  const grid = HOME_GRID.filter((id) => (APPS[id].system || installed.includes(id)) && usable(id, live));
  const lt = useDarkText();
  return (
    <div className="page">
      <Wallpaper />
      <button aria-label="Kontrollsenter" onClick={() => set({ control: true })} style={{ position: 'absolute', top: 0, left: 0, right: 0, height: 46, zIndex: 5 }} />
      <div style={{ position: 'relative', display: 'grid', gridTemplateColumns: 'repeat(4, 78px)', columnGap: 10, rowGap: 18, padding: '76px 16px 0' }}>
        {grid.map((id) => (
          <motion.button key={id} whileTap={{ scale: 0.92 }} className="col center gap6" onClick={() => open(id)}>
            <Tile id={id} />
            <span style={{ fontSize: 12, fontWeight: 500, color: lt ? '#15171a' : '#fff', textShadow: lt ? 'none' : '0 1px 3px rgba(0,0,0,.45)' }}>{APPS[id].name}</span>
          </motion.button>
        ))}
      </div>
      <div className="fill" />
      <div className="row center gap8" style={{ position: 'relative', marginBottom: 18 }}>
        {Array.from({ length: Math.max(1, Math.ceil(grid.length / 24)) }, (_, i) => (
          <span key={i} style={{ width: 6, height: 6, borderRadius: 3, background: i === 0 ? (lt ? '#15171a' : '#fff') : (lt ? 'rgba(21,23,26,.35)' : 'rgba(255,255,255,.35)') }} />
        ))}
      </div>
      <div className="row" style={{ position: 'relative', alignSelf: 'center', width: 232, height: 60, borderRadius: 30, background: 'rgba(14,15,17,.88)', justifyContent: 'space-between', padding: '0 26px', marginBottom: 28 }}>
        {DOCK.map((id) => (
          <motion.button key={id} whileTap={{ scale: 0.85 }} onClick={() => open(id)} style={{ color: '#e3e6e9', fontSize: 22 }}>
            <Icon i={APPS[id].icon} />
          </motion.button>
        ))}
      </div>
    </div>
  );
};

/* ---------- kontrollsenter ---------- */
export const ControlCenter = () => {
  const s = useStore();
  const tiles: [keyof typeof s & ('silent' | 'dnd' | 'hiddenNumber'), typeof I.faBell, string][] = [['silent', I.faBellSlash, 'Lydløs'], ['dnd', I.faMoon, 'Ikke forstyrr'], ['hiddenNumber', I.faUserSecret, 'Skjult nr.']];
  return (
    <AnimatePresence>
      {s.control && (
        <motion.div className="page" style={{ background: 'rgba(11,12,14,.94)', zIndex: 55, color: '#fff' }}
          initial={{ y: '-100%' }} animate={{ y: 0 }} exit={{ y: '-100%' }} transition={{ type: 'spring', damping: 32, stiffness: 300 }}>
          <Swipe axis="y" dirs={['up']} threshold={100} onSwipe={() => s.set({ control: false })} className="col" style={{ height: '100%', padding: '64px 16px 0' }}>
          <div className="row gap10">
            {tiles.map(([k, ic, l]) => (
              <button key={k} className="col center gap8" onClick={() => s.set({ [k]: !s[k] } as never)}
                style={{ width: 79, height: 82, borderRadius: 18, background: s[k] ? '#fff' : '#2d3035', color: s[k] ? '#1a1c1f' : '#fff', fontSize: 11, fontWeight: 500 }}>
                <Icon i={ic} size={18} />{l}
              </button>
            ))}
            <button className="col center gap8" onClick={() => { s.set({ control: false }); s.open('innstillinger'); }} style={{ width: 79, height: 82, borderRadius: 18, background: '#2d3035', fontSize: 11, fontWeight: 500 }}>
              <Icon i={I.faGear} size={18} />Innstillinger
            </button>
          </div>
          <div className="col gap10" style={{ background: '#2d3035', borderRadius: 18, padding: '14px 16px', marginTop: 12 }}>
            <span style={{ fontSize: 13, fontWeight: 500 }}>Volum</span>
            <div className="row gap10">
              <Icon i={s.silent ? I.faVolumeXmark : I.faVolumeHigh} size={13} color="#949aa1" />
              <input type="range" min={0} max={100} value={s.silent ? 0 : s.volume.ring * 100} onChange={(e) => s.set({ silent: false, volume: { ...s.volume, ring: +e.target.value / 100 } })} style={{ flex: 1, accentColor: '#fff' }} />
            </div>
          </div>
          <div className="row" style={{ justifyContent: 'space-between', margin: '20px 2px 10px' }}>
            <span style={{ fontSize: 16, fontWeight: 600 }}>Varsler</span>
            {s.notifications.length > 0 && <button style={{ fontSize: 13, fontWeight: 500, color: '#00b4c8' }} onClick={() => s.clearNotifications()}>Fjern alle</button>}
          </div>
          <div className="col gap8" style={{ overflowY: 'auto', flex: 1, paddingBottom: 30 }}>
            <AnimatePresence>
              {s.notifications.map((n) => <NotifCard key={n.id} n={n} onDismiss={() => s.dismiss(n.id)} />)}
            </AnimatePresence>
            {s.notifications.length === 0 && <div style={{ textAlign: 'center', color: '#949aa1', fontSize: 13, marginTop: 30 }}>Ingen varsler</div>}
          </div>
          </Swipe>
        </motion.div>
      )}
    </AnimatePresence>
  );
};
