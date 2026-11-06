import { useEffect, useRef, useState, type ReactNode } from 'react';
import { me } from '../data';
import * as I from '../icons';
import { fetchNui } from '../nui';
import { formatNumber } from '../bridge';
import { useStore, type CustomWallpaper, type Wallpaper as WP } from '../store';
import { Icon, Logo, NearbySheet, Sheet, SheetRow, Spacer, SubTop, Toggle, bgOf, nearName } from '../ui';
import { CustomWall, WALLPAPERS, Wallpaper } from '../ui/shell';
import { PhotoPicker } from '../ui/camera';

type Sub = null | 'profil' | 'lyd' | 'tema' | 'bakgrunn' | 'pin' | 'om';

const Row = ({ icon, title, sub, right, onClick }: { icon?: typeof I.faGear; title: string; sub?: string; right?: ReactNode; onClick?: () => void }) => (
  <div className="group-row" onClick={onClick} style={{ cursor: onClick ? 'pointer' : undefined }}>
    {icon && <div className="icon-box"><Icon i={icon} /></div>}
    <div className="col fill"><span className="t-name">{title}</span>{sub && <span className="t-small">{sub}</span>}</div>
    {right ?? (onClick && <Icon i={I.faChevronRight} size={11} color="var(--tm)" />)}
  </div>
);
const Value = ({ v }: { v: string }) => <span className="row gap8 t-small muted">{v}<Icon i={I.faChevronRight} size={11} /></span>;

export default function Innstillinger() {
  const s = useStore();
  const [sub, setSub] = useState<Sub>(null);
  const [sharing, setSharing] = useState(false);
  const back = () => setSub(null);
  if (sub === 'profil') return <Profil onBack={back} />;
  if (sub === 'lyd') return <Lyd onBack={back} />;
  if (sub === 'tema') return <Tema onBack={back} />;
  if (sub === 'bakgrunn') return <Bakgrunn onBack={back} />;
  if (sub === 'pin') return <PinPage onBack={back} />;
  if (sub === 'om') return <Om onBack={back} />;
  return (
    <div className="page">
      <div className="pad-top" />
      <div className="scroll">
        <div className="t-xl" style={{ marginBottom: 12 }}>Innstillinger</div>
        <button className="list-card" style={{ height: 68 }} onClick={() => setSub('profil')}>
          <div className="avatar" style={{ width: 44, height: 44, background: bgOf(s.myPhoto) ?? 'linear-gradient(180deg,#8ca6bf,#333d4d)' }} />
          <div className="col fill"><span className="t-name">{s.myName}</span><span className="t-small">{formatNumber(s.myNumber)} · Min profil</span></div>
          <Icon i={I.faChevronRight} size={11} color="var(--tm)" />
        </button>
        <div className="section-label">Samtaler</div>
        <div className="group">
          <Row icon={I.faUserSecret} title="Skjult nummer" sub="Nummeret ditt vises ikke" right={<Toggle on={s.hiddenNumber} onChange={(v) => s.set({ hiddenNumber: v })} />} />
          <Row icon={I.faPaperPlane} title="Del kontakten min" sub="Til nærmeste person" right={<button className="chip white on" style={{ background: 'var(--tp)', color: 'var(--bg-app)', fontWeight: 600 }} onClick={() => setSharing(true)}>Send</button>} />
        </div>
        <div className="section-label">Lyd og utseende</div>
        <div className="group">
          <Row icon={I.faBellSlash} title="Lydløs" right={<Toggle on={s.silent} onChange={(v) => s.set({ silent: v })} />} />
          <Row icon={I.faVolumeHigh} title="Lyd og volum" onClick={() => setSub('lyd')} />
          <Row icon={I.faMoon} title="Tema" right={<Value v={s.theme === 'dark' ? 'Mørk' : 'Lys'} />} onClick={() => setSub('tema')} />
          <Row icon={I.faPaintbrush} title="Bakgrunn" right={<Value v={s.wallpaper} />} onClick={() => setSub('bakgrunn')} />
        </div>
        <div className="section-label">Sikkerhet og telefon</div>
        <div className="group">
          <Row icon={I.faLock} title="PIN-kode" right={<Value v={s.pinEnabled ? 'På' : 'Av'} />} onClick={() => setSub('pin')} />
          <Row icon={I.faCircleInfo} title="Om iFruit" onClick={() => setSub('om')} />
        </div>
        <Spacer h={20} />
      </div>
      <ShareMine open={sharing} onClose={() => setSharing(false)} />
    </div>
  );
}

const ShareMine = ({ open, onClose }: { open: boolean; onClose: () => void }) => {
  const showToast = useStore((s) => s.showToast);
  return (
    <NearbySheet open={open} title="Del kontakten min" action="Send" onClose={onClose}
      onPick={(p) => { onClose(); (useStore.getState().live ? fetchNui<boolean>('shareContact', { target: p.id }) : Promise.resolve(true)).then((ok) => showToast(ok ? `Kontakten din er delt med ${nearName(p).toLowerCase() === "person i nærheten" ? "personen i nærheten" : nearName(p)}` : 'Kunne ikke dele kontakten')); }} />
  );
};

const SubPage = ({ title, onBack, children, footer }: { title: string; onBack: () => void; children: ReactNode; footer?: ReactNode }) => (
  <div className="page">
    <Spacer h={50} />
    <SubTop title={title} onBack={onBack} />
    <div className="scroll" style={{ paddingTop: 14 }}>{children}</div>
    {footer && <div style={{ padding: '0 16px 44px' }}>{footer}</div>}
  </div>
);

function Profil({ onBack }: { onBack: () => void }) {
  const { myName, myPhoto, set } = useStore();
  const [name, setName] = useState(myName);
  const [sharing, setSharing] = useState(false);
  const [pick, setPick] = useState(false);
  // Navnet lagres mens du skriver; serveren får det når feltet forlates.
  const typeName = (v: string) => { setName(v); if (v.trim()) set({ myName: v.trim() }); };
  // Navn og bilde lagres med de andre innstillingene (bridge.ts).
  const saveName = () => { if (!name.trim()) setName(myName); };
  return (
    <SubPage title="Min profil" onBack={onBack} footer={<><button className="btn white" onClick={() => setSharing(true)}>Del kontakten min</button><ShareMine open={sharing} onClose={() => setSharing(false)} /></>}>
      <div className="col center" style={{ paddingTop: 10 }}>
        <div style={{ position: 'relative' }}>
          <div className="avatar" style={{ width: 112, height: 112, background: bgOf(myPhoto) ?? 'linear-gradient(180deg,#8ca6bf,#333d4d)' }} />
          <button aria-label="Endre profilbilde" className="center" onClick={() => setPick(true)} style={{ position: 'absolute', right: -4, bottom: 0, width: 36, height: 36, borderRadius: 18, background: 'var(--tp)', color: 'var(--bg-app)', boxShadow: '0 0 0 4px var(--bg-app)' }}><Icon i={I.faCamera} size={14} /></button>
        </div>
        <button style={{ color: 'var(--acc)', fontSize: 13, fontWeight: 500, margin: '12px 0 20px' }} onClick={() => setPick(true)}>Endre profilbilde</button>
      </div>
      <div className="field-label">Navn</div>
      <input className="field" value={name} maxLength={30} onChange={(e) => typeName(e.target.value)} onBlur={saveName} onKeyDown={(e) => e.key === 'Enter' && (e.target as HTMLInputElement).blur()} />
      <PhotoPicker open={pick} title="Profilbilde" onClose={() => setPick(false)} onPick={(photo) => set({ myPhoto: photo })} onRemove={myPhoto ? () => set({ myPhoto: null }) : undefined} />
      <div className="field-label" style={{ marginTop: 14 }}>Telefonnummer</div>
      <div className="field">{formatNumber(useStore.getState().myNumber)}</div>
    </SubPage>
  );
}

const RINGTONES = [['ifruit', 'iFruit'], ['bord', 'Bordtelefon'], ['gammel', 'Gammel telefon'], ['vibrer', 'Stille vibrering']] as const;
const NOTIF_SOUNDS = [['standard', 'Standard'], ['michael', 'Michael'], ['trevor', 'Trevor'], ['franklin', 'Franklin'], ['ingen', 'Ingen']] as const;

function Lyd({ onBack }: { onBack: () => void }) {
  const s = useStore();
  const slider = (label: string, key: 'ring' | 'notif' | 'media', ic: typeof I.faBell) => (
    <div className="col gap8">
      <div className="row" style={{ justifyContent: 'space-between' }}><span className="t-name" style={{ fontSize: 14 }}>{label}</span><span className="t-small">{Math.round(s.volume[key] * 100)} %</span></div>
      <div className="row gap10">
        <Icon i={ic} size={13} color="var(--tm)" />
        <input type="range" min={0} max={100} value={s.volume[key] * 100} onChange={(e) => s.set({ volume: { ...s.volume, [key]: +e.target.value / 100 } })} style={{ flex: 1, accentColor: 'var(--tp)' }} />
        <Icon i={I.faVolumeHigh} size={13} color="var(--tm)" />
      </div>
    </div>
  );
  return (
    <SubPage title="Lyd og volum" onBack={onBack}>
      <div className="card col gap16" style={{ padding: 16 }}>
        {/* Ringetonen og varsellyden er GTA sine egne lyder og har fast styrke. Lydløs (eller volumknappen
            helt ned) skrur dem av; denne glidebryteren gjelder tastetoner og lyder i apper. */}
        {slider('Tastetoner og apper', 'media', I.faPlay)}
      </div>
      <div className="section-label">Ringetone</div>
      <div className="group">
        {RINGTONES.map(([id, label]) => (
          <Row key={id} title={label} onClick={() => { s.set({ ringtone: id }); if (id !== 'vibrer') fetchNui('soundPreview', { ringtone: id }); }}
            right={s.ringtone === id ? <Icon i={I.faCheck} size={13} color="var(--acc)" /> : <span />} />
        ))}
      </div>
      <div className="section-label">Meldingslyd</div>
      <div className="group">
        {NOTIF_SOUNDS.map(([id, label]) => (
          <Row key={id} title={label} onClick={() => { s.set({ notifSound: id }); if (id !== 'ingen') fetchNui('soundPreview', { notifSound: id }); }}
            right={s.notifSound === id ? <Icon i={I.faCheck} size={13} color="var(--acc)" /> : <span />} />
        ))}
      </div>
    </SubPage>
  );
}

function Tema({ onBack }: { onBack: () => void }) {
  const s = useStore();
  return (
    <SubPage title="Tema" onBack={onBack}>
      <div className="row gap16" style={{ justifyContent: 'center', paddingTop: 8 }}>
        {(['dark', 'light'] as const).map((t) => (
          <button key={t} className="col center gap10" onClick={() => s.set({ theme: t })}>
            <div style={{ width: 150, height: 290, borderRadius: 18, overflow: 'hidden', position: 'relative', boxShadow: s.theme === t ? '0 0 0 2.5px var(--acc)' : '0 0 0 1px var(--line)' }}>
              <div style={{ position: 'absolute', inset: 0, transform: 'scale(.4)', transformOrigin: 'top left', width: 376, height: 818 }}><Wallpaper light={t === 'light'} /></div>
              <div className="col gap8" style={{ position: 'absolute', inset: '24px 14px', }}>
                <span style={{ width: 70, height: 9, borderRadius: 4, background: t === 'light' ? '#15171a' : '#fff' }} />
                {[0, 1, 2, 3].map((i) => <span key={i} style={{ height: 30, borderRadius: 6, background: t === 'light' ? '#fff' : '#2d3035' }} />)}
              </div>
            </div>
            <span className="row gap8 t-name" style={{ fontSize: 14 }}>
              <span style={{ width: 18, height: 18, borderRadius: 9, background: s.theme === t ? 'var(--acc)' : 'var(--raised)', boxShadow: s.theme === t ? 'inset 0 0 0 5px var(--acc), inset 0 0 0 9px var(--on)' : 'none' }} />
              {t === 'dark' ? 'Mørk' : 'Lys'}
            </span>
          </button>
        ))}
      </div>
    </SubPage>
  );
}

// Snittlysstyrke for bildet, så tekstfargen kan velges automatisk (Auto).
const hexes = (src: string) => [...src.matchAll(/#([0-9a-f]{6})/gi)].map((m) => m[1]);
const lum = (r: number, g: number, b: number) => (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;
const isCss = (src: string) => src.includes('gradient(') || src.startsWith('#');
const measure = (src: string): Promise<boolean> => new Promise((done) => {
  if (isCss(src)) {
    const hs = hexes(src);
    if (!hs.length) return done(false);
    const v = hs.reduce((a, h) => a + lum(parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)), 0) / hs.length;
    return done(v > 0.6);
  }
  const img = new Image();
  img.crossOrigin = 'anonymous';
  img.onload = () => {
    try {
      const c = document.createElement('canvas'); c.width = 24; c.height = 24;
      const ctx = c.getContext('2d')!; ctx.drawImage(img, 0, 0, 24, 24);
      const d = ctx.getImageData(0, 0, 24, 10).data; // øvre del, der klokka står
      let v = 0; for (let i = 0; i < d.length; i += 4) v += lum(d[i], d[i + 1], d[i + 2]);
      done(v / (d.length / 4) > 0.6);
    } catch { done(false); }
  };
  img.onerror = () => done(false);
  img.src = src;
});

const SAMPLE = 'linear-gradient(180deg,#bfe3ff,#f6e6c8 55%,#d98c5f)';

function WallEditor({ src, onCancel, onDone }: { src: string; onCancel: () => void; onDone: (cw: CustomWallpaper) => void }) {
  const [zoom, setZoom] = useState(1);
  const [pos, setPos] = useState({ x: 0, y: 0 });
  const [text, setText] = useState<CustomWallpaper['text']>('auto');
  const [autoDark, setAutoDark] = useState(false);
  const drag = useRef<{ x: number; y: number; ox: number; oy: number } | null>(null);
  useEffect(() => { measure(src).then(setAutoDark); }, [src]);
  const dark = text === 'dark' || (text === 'auto' && autoDark);
  const col = dark ? '#15171a' : '#fff';
  const time = new Date().toLocaleTimeString('nb-NO', { hour: '2-digit', minute: '2-digit' });
  const date = new Date().toLocaleDateString('nb-NO', { weekday: 'long', day: 'numeric', month: 'long' });
  return (
    <div className="page" style={{ background: '#000', touchAction: 'none', cursor: 'grab' }}
      onPointerDown={(e) => { if ((e.target as HTMLElement).closest('.wall-panel')) return; drag.current = { x: e.clientX, y: e.clientY, ox: pos.x, oy: pos.y }; }}
      onPointerMove={(e) => { if (drag.current) setPos({ x: drag.current.ox + e.clientX - drag.current.x, y: drag.current.oy + e.clientY - drag.current.y }); }}
      onPointerUp={() => (drag.current = null)} onPointerLeave={() => (drag.current = null)}>
      <CustomWall cw={{ src, zoom, x: pos.x, y: pos.y }} />
      <div className="col" style={{ position: 'relative', alignItems: 'center', paddingTop: 64, color: col, pointerEvents: 'none' }}>
        <Icon i={I.faLock} size={15} />
        <div style={{ fontSize: 52, fontWeight: 600, letterSpacing: -1, marginTop: 4 }}>{time}</div>
        <div style={{ fontSize: 15, fontWeight: 500, opacity: 0.8, textTransform: 'capitalize' }}>{date}</div>
      </div>
      <div style={{ position: 'absolute', left: 16, top: 200, width: 344, height: 340, borderRadius: 20, border: '1.5px dashed rgba(255,255,255,.85)', pointerEvents: 'none' }} />
      <div className="wall-panel col gap12" style={{ position: 'absolute', left: 12, right: 12, bottom: 40, padding: '14px 16px 16px', borderRadius: 22, background: 'rgba(20,21,23,.94)', color: '#fff', cursor: 'default' }}>
        <div className="row gap10">
          <span style={{ fontSize: 13, fontWeight: 500 }}>Zoom</span>
          <input type="range" min={100} max={300} value={zoom * 100} onChange={(e) => setZoom(+e.target.value / 100)} style={{ flex: 1, accentColor: '#fff' }} />
        </div>
        <div className="row gap10">
          <span className="fill" style={{ fontSize: 13, fontWeight: 500 }}>Tekstfarge</span>
          <div className="row" style={{ gap: 4, padding: 3, borderRadius: 10, background: '#2d3035' }}>
            {([['auto', 'Auto'], ['light', 'Lys'], ['dark', 'Mørk']] as const).map(([k, l]) => (
              <button key={k} onClick={() => setText(k)} style={{ width: 56, height: 28, borderRadius: 8, fontSize: 12, fontWeight: 600, background: text === k ? '#fff' : 'transparent', color: text === k ? '#15171a' : '#b4bac1' }}>{l}</button>
            ))}
          </div>
        </div>
        <div className="row gap10">
          <button className="btn" style={{ background: '#2d3035', color: '#fff' }} onClick={onCancel}>Avbryt</button>
          <button className="btn" style={{ background: '#fff', color: '#15171a' }} onClick={() => onDone({ src, zoom, x: pos.x, y: pos.y, text, autoDark })}>Bruk</button>
        </div>
      </div>
    </div>
  );
}

function Bakgrunn({ onBack }: { onBack: () => void }) {
  const s = useStore();
  const [adding, setAdding] = useState(false);
  const [url, setUrl] = useState('');
  const [preview, setPreview] = useState<string | null>(null);
  const [picking, setPicking] = useState(false);
  if (preview) return <WallEditor src={preview} onCancel={() => setPreview(null)} onDone={(cw) => { s.set({ customWallpaper: cw, wallpaper: 'Egen' }); setPreview(null); }} />;
  const items = ['Egen', ...Object.keys(WALLPAPERS)] as (WP)[];
  return (
    <SubPage title="Bakgrunn" onBack={onBack}>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: '14px 10px' }}>
        {items.map((w) => w === 'Egen' && !s.customWallpaper ? (
          <button key="add" className="col center gap6" onClick={() => setAdding(true)}>
            <div className="center" style={{ width: '100%', height: 168, borderRadius: 14, background: 'var(--card)', border: '1.5px dashed var(--tm)' }}><Icon i={I.faPlus} size={18} /></div>
            <span className="t-small" style={{ color: 'var(--tp)' }}>Legg til egen</span>
          </button>
        ) : (
          <button key={w} className="col center gap6" onClick={() => (w === 'Egen' && s.wallpaper === 'Egen' ? setPreview(s.customWallpaper!.src) : s.set({ wallpaper: w }))}>
            <div style={{ width: '100%', height: 168, borderRadius: 14, overflow: 'hidden', position: 'relative', boxShadow: s.wallpaper === w ? '0 0 0 2.5px var(--acc)' : '0 0 0 1px var(--line)' }}>
              <div style={{ position: 'absolute', top: 0, left: 0, width: 376, height: 818, transform: 'scale(.29)', transformOrigin: 'top left' }}><Wallpaper name={w} /></div>
              {s.wallpaper === w && <span className="center" style={{ position: 'absolute', right: 8, top: 8, width: 22, height: 22, borderRadius: 11, background: 'var(--acc)', color: 'var(--on)' }}><Icon i={I.faCheck} size={11} /></span>}
            </div>
            <span className="t-small" style={{ color: s.wallpaper === w ? 'var(--tp)' : undefined }}>{w === 'Bølger' ? 'Bølger (standard)' : w}</span>
          </button>
        ))}
      </div>
      {s.customWallpaper && <button className="btn grey" style={{ marginTop: 18 }} onClick={() => setAdding(true)}>Bytt eget bilde</button>}
      <Sheet open={adding} title="Legg til egen bakgrunn" onClose={() => setAdding(false)}>
        <SheetRow icon={I.faImages} title="Velg fra Bilder" onClick={() => { setAdding(false); setTimeout(() => setPicking(true), 200); }} />
        <input className="field" placeholder="Lim inn bildelenke (https://)" value={url} onChange={(e) => setUrl(e.target.value)} />
        <button className="btn white" onClick={() => { if (url) { setAdding(false); setPreview(url); } }}>Hent bilde</button>
      </Sheet>
      <PhotoPicker open={picking} title="Velg bakgrunn" onClose={() => setPicking(false)} onPick={(src) => setPreview(src || SAMPLE)} />
    </SubPage>
  );
}

function PinPage({ onBack }: { onBack: () => void }) {
  const s = useStore();
  // På: velg en kode (lagres på serveren). Av: serveren sletter koden. Bryteren alene endret bare skjermen før.
  const toggle = (v: boolean) => {
    if (v) return s.set({ pinSetup: true, stage: 'pin' });
    s.ask('Slå av PIN-kode?', async () => {
      const ok = !s.live || await fetchNui<boolean>('setPin', { pin: false });
      if (ok) { s.set({ pinEnabled: false }); s.showToast('PIN-koden er slått av'); } else s.showToast('Kunne ikke slå av koden');
    }, 'Slå av', 'Alle som har telefonen kan da åpne den');
  };
  return (
    <SubPage title="PIN-kode" onBack={onBack}>
      <div className="group">
        <Row icon={I.faLock} title="Bruk PIN-kode" sub="Kreves når skjermen låses opp" right={<Toggle on={s.pinEnabled} onChange={toggle} />} />
        <Row icon={I.faPen} title={s.pinEnabled ? 'Endre kode' : 'Velg kode'} onClick={() => s.set({ pinSetup: true, stage: 'pin' })} />
      </div>
    </SubPage>
  );
}

function Om({ onBack }: { onBack: () => void }) {
  const { photos, contacts, loadPhotos, loadContacts, photosLoaded, live } = useStore();
  useEffect(() => { if (live) { if (!photosLoaded) loadPhotos(); loadContacts(); } }, [live, photosLoaded, loadPhotos, loadContacts]);
  return (
    <SubPage title="Om iFruit" onBack={onBack}>
      <div className="row center gap10" style={{ margin: '20px 0 26px', color: 'var(--tp)' }}><Logo size={42} color="currentColor" /><span style={{ fontSize: 34, fontWeight: 700, letterSpacing: -1 }}>iFruit</span></div>
      <div className="group">
        {[['Modell', 'iFruit P1 · Grafitt'], ['Nummer', formatNumber(useStore.getState().myNumber)], ['Serienummer', useStore.getState().serial], ['Programvare', 'iFruitOS 1.0'], ['Lagring', `${photos.length} bilder · ${contacts.length} kontakter`]].map(([a, b]) => (
          <Row key={a} title={a} right={<span className="t-small">{b}</span>} />
        ))}
      </div>
    </SubPage>
  );
}
