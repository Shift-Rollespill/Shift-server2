import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';
import type { IconDefinition } from '@fortawesome/fontawesome-svg-core';
import { motion, AnimatePresence } from 'framer-motion';
import { useEffect, useRef, useState, type ReactNode, type CSSProperties } from 'react';
import * as I from '../icons';
import { useStore } from '../store';
import { fetchNui } from '../nui';
import { Swipe } from './swipe';

export const Icon = ({ i, size, color, style }: { i: IconDefinition; size?: number; color?: string; style?: CSSProperties }) => (
  <FontAwesomeIcon icon={i} style={{ fontSize: size, color, ...style }} />
);

// Tastatur-ikonet: 3 × 3 prikker
export const KeypadIcon = ({ size = 19 }: { size?: number }) => (
  <svg width={size} height={size} viewBox="0 0 24 24" fill="currentColor">
    {[0, 1, 2].map((r) => [0, 1, 2].map((c) => <circle key={`${r}${c}`} cx={4 + c * 8} cy={4 + r * 8} r={3} />))}
  </svg>
);

export const Logo = ({ size = 40, color = '#fff' }: { size?: number; color?: string }) => (
  <svg width={size} height={size} viewBox="0 0 100 100" fill={color}>
    <path d="M2.93 49.02H97.07c0 12.49-4.96 24.46-13.79 33.29A47.07 47.07 0 0 1 50 96.09a47.07 47.07 0 0 1-33.28-13.78A47.07 47.07 0 0 1 2.93 49.02Z" />
    <path d="M10.94 44.53a20.9 20.9 0 0 1 41.8 0H10.94Z" />
    <path d="M70.7 26.95a17.58 17.58 0 0 1 17.58 17.58H56.45c0-2.83-.48-5.55-1.36-8.08a17.6 17.6 0 0 1 15.61-9.5Z" />
    <path d="M84.18 8.4C67.38 9.96 55.86 16.4 50.39 26.56c-4.18-4.18-10.21-6.33-17.56-6.62l-.6-.02C45.31 10.16 64.84 3.9 83.01 3.9l1.17 4.49Z" />
  </svg>
);

// Bakgrunn for et bilde: lenker (Fivemanage) dekker flaten, farger og gradienter brukes som de er.
export const bgOf = (src?: string | null) => (!src ? undefined : /^https?:/.test(src) ? `url("${src}") center/cover no-repeat, #1c1e21` : src);

export const Avatar = ({ initials, photo, size = 40, square }: { initials: string; photo?: string; size?: number; square?: boolean }) => (
  <div className={`avatar${square ? ' sq' : ''}`} style={{ width: size, height: size, fontSize: size * 0.33, background: bgOf(photo) }}>
    {!photo && initials}
  </div>
);

export const PageTitle = ({ title, count, onPlus }: { title: string; count?: string; onPlus?: () => void }) => (
  <div className="col gap12" style={{ padding: '0 16px', marginBottom: 12 }}>
    <div className="t-xl">{title}</div>
    {count !== undefined && (
      <div className="count-bar">
        <span>{count}</span>
        {onPlus ? (
          <button className="round-btn" onClick={onPlus}>
            <Icon i={I.faPlus} />
          </button>
        ) : <span />}
      </div>
    )}
  </div>
);

export const Search = ({ placeholder, value, onChange }: { placeholder: string; value?: string; onChange?: (v: string) => void }) => (
  <div className="search">
    <Icon i={I.faMagnifyingGlass} size={13} />
    <input placeholder={placeholder} value={value} onChange={(e) => onChange?.(e.target.value)} />
  </div>
);

export type TabDef = { id: string; label: string; icon: IconDefinition | 'keypad' };
export const TabBar = ({ tabs, active, onChange }: { tabs: TabDef[]; active: string; onChange: (id: string) => void }) => (
  <div className="tabbar">
    {tabs.map((t) => (
      <button key={t.id} className={`tab${t.id === active ? ' on' : ''}`} onClick={() => onChange(t.id)}>
        {t.icon === 'keypad' ? <KeypadIcon /> : <Icon i={t.icon} />}
        {t.label}
      </button>
    ))}
  </div>
);

export const SubTop = ({ title, sub, onBack, avatar, right }: { title: string; sub?: string; onBack: () => void; avatar?: ReactNode; right?: ReactNode }) => (
  <div className="sub-top">
    <button className="back" onClick={onBack}><Icon i={I.faChevronLeft} /></button>
    {avatar}
    <div className="col fill">
      <div className="t-btn ellip">{title}</div>
      {sub && <div className="t-small ellip">{sub}</div>}
    </div>
    {right}
  </div>
);

export const Toggle = ({ on, onChange }: { on: boolean; onChange: (v: boolean) => void }) => (
  <button className={`toggle${on ? ' on' : ''}`} onClick={() => onChange(!on)} />
);

export const Sheet = ({ open, title, onClose, children }: { open: boolean; title: string; onClose: () => void; children: ReactNode }) => (
  <AnimatePresence>
    {open && (
      <>
        <motion.div className="dim" onClick={onClose} initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }} />
        <motion.div className="sheet-wrap" initial={{ y: '100%' }} animate={{ y: 0 }} exit={{ y: '100%' }} transition={{ type: 'spring', damping: 30, stiffness: 320 }}>
          <Swipe className="sheet" axis="y" dirs={['down']} threshold={90} onSwipe={onClose}>
            <div className="grabber" />
            <div className="t-btn" style={{ marginBottom: 4 }}>{title}</div>
            {children}
          </Swipe>
        </motion.div>
      </>
    )}
  </AnimatePresence>
);

// Velger inni telefonen (nettleserens egne nedtrekkslister åpner seg utenfor telefonen i spillet).
// Knappen ser ut som et felt; valgene kommer i et ark med det valgte markert og rullet fram.
export type PickOption = { value: string; label: string };
export const Picker = ({ title, value, options, onChange, columns = 1 }: { title: string; value: string; options: PickOption[]; onChange: (v: string) => void; columns?: number }) => {
  const [open, setOpen] = useState(false);
  const list = useRef<HTMLDivElement>(null);
  const current = options.find((o) => o.value === value)?.label ?? value;
  useEffect(() => {
    if (!open) return;
    const t = setTimeout(() => list.current?.querySelector<HTMLElement>('[data-on="1"]')?.scrollIntoView({ block: 'center' }), 60);
    return () => clearTimeout(t);
  }, [open]);
  return (
    <>
      <button type="button" className="row gap6" onClick={() => setOpen(true)}
        style={{ color: 'var(--tp)', fontSize: 14, background: 'var(--raised)', borderRadius: 8, padding: '6px 10px' }}>
        {current}<Icon i={I.faChevronDown} size={10} color="var(--ts)" />
      </button>
      <Sheet open={open} title={title} onClose={() => setOpen(false)}>
        <div ref={list} data-noswipe style={{ width: '100%', maxHeight: 340, overflowY: 'auto', display: 'grid', gridTemplateColumns: `repeat(${columns}, 1fr)`, gap: 6 }}>
          {options.map((o) => {
            const on = o.value === value;
            return (
              <button key={o.value} type="button" data-on={on ? '1' : '0'} onClick={() => { onChange(o.value); setOpen(false); }}
                className="row" style={{ justifyContent: columns > 1 ? 'center' : 'space-between', padding: columns > 1 ? '10px 0' : '12px 14px', borderRadius: 10,
                  background: on ? 'var(--acc)' : 'var(--raised)', color: on ? 'var(--on)' : 'var(--tp)', fontSize: 14, fontWeight: on ? 600 : 500 }}>
                {o.label}{columns === 1 && on && <Icon i={I.faCheck} size={12} />}
              </button>
            );
          })}
        </div>
      </Sheet>
    </>
  );
};

export const SheetRow = ({ icon, title, sub, danger, onClick }: { icon: IconDefinition; title: string; sub?: string; danger?: boolean; onClick?: () => void }) => (
  <button className={`sheet-row${danger ? ' danger' : ''}`} onClick={onClick}>
    <div className="icon-box"><Icon i={icon} /></div>
    <div className="col fill">
      <div className={`t-btn${danger ? ' danger' : ''}`}>{title}</div>
      {sub && <div className="t-small">{sub}</div>}
    </div>
  </button>
);

export const Toast = () => {
  const toast = useStore((s) => s.toast);
  return (
    <AnimatePresence>
      {toast && (
        <motion.div className="toast" initial={{ opacity: 0, y: 10, x: '-50%' }} animate={{ opacity: 1, y: 0, x: '-50%' }} exit={{ opacity: 0, x: '-50%' }}>
          <Icon i={I.faCheck} size={12} />
          {toast}
        </motion.div>
      )}
    </AnimatePresence>
  );
};

export const Spacer = ({ h }: { h: number }) => <div style={{ height: h, flex: 'none' }} />;

/* ---------- bekreftelse (slett osv.) ---------- */
export const ConfirmDialog = () => {
  const { confirm, set } = useStore();
  const close = () => set({ confirm: null });
  return (
    <AnimatePresence>
      {confirm && (
        <div className="dialog-wrap">
          <motion.div className="dim" style={{ zIndex: 0 }} onClick={close} initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }} />
          <motion.div className="dialog" style={{ position: 'relative' }} initial={{ opacity: 0, scale: 0.88 }} animate={{ opacity: 1, scale: 1 }} exit={{ opacity: 0, scale: 0.92 }} transition={{ type: 'spring', damping: 24, stiffness: 380 }}>
            <div className="t-btn">{confirm.title}</div>
            {confirm.body && <div className="t-small">{confirm.body}</div>}
            <div className="row">
              <button className="btn grey" onClick={close}>Avbryt</button>
              <button className="btn danger" onClick={() => { confirm.onYes(); close(); }}>{confirm.yes}</button>
            </div>
          </motion.div>
        </div>
      )}
    </AnimatePresence>
  );
};

/* ---------- skeleton ---------- */
export const useLoading = (ms = 450) => {
  const [loading, setLoading] = useState(true);
  useEffect(() => { const t = setTimeout(() => setLoading(false), ms); return () => clearTimeout(t); }, [ms]);
  return loading;
};

export const SkeletonList = ({ rows = 6, height = 62, avatar = true }: { rows?: number; height?: number; avatar?: boolean }) => (
  <div className="col gap6">
    {Array.from({ length: rows }, (_, i) => (
      <div key={i} className="row gap12" style={{ height, padding: '0 14px', background: 'var(--card)', borderRadius: 8, opacity: 1 - i * 0.1 }}>
        {avatar && <div className="skel" style={{ width: 40, height: 40, borderRadius: 20 }} />}
        <div className="col gap6 fill"><div className="skel" style={{ width: '55%', height: 12 }} /><div className="skel" style={{ width: '35%', height: 10 }} /></div>
      </div>
    ))}
  </div>
);

/* ---------- personer i nærheten ---------- */
// Navnet kommer bare for folk du har lagret som kontakt; fremmede vises som «Person i nærheten» med ID.
export type NearbyPerson = { id: number; name?: string; dist: number };
export const NEARBY: NearbyPerson[] = [
  { id: 14, name: 'Henrik Dahl', dist: 1.4 },
  { id: 27, dist: 2.6 },
  { id: 9, dist: 4.1 },
];
export const nearName = (p: NearbyPerson) => p.name ?? 'Person i nærheten';

export const NearbySheet = ({ open, title, action, onClose, onPick }: { open: boolean; title: string; action: string; onClose: () => void; onPick: (p: NearbyPerson) => void }) => {
  const [scanning, setScanning] = useState(true);
  const [people, setPeople] = useState<NearbyPerson[]>([]);
  // I spillet: ekte spillere i nærheten (avstanden sjekkes på serveren). I nettleseren: testpersoner.
  useEffect(() => {
    if (!open) return;
    setScanning(true);
    const started = Date.now();
    const done = (list: NearbyPerson[]) => setTimeout(() => { setPeople(list); setScanning(false); }, Math.max(0, 700 - (Date.now() - started)));
    if (useStore.getState().live) fetchNui<NearbyPerson[]>('nearby').then((r) => done(r || []));
    else done(NEARBY);
  }, [open]);
  return (
    <Sheet open={open} title={title} onClose={onClose}>
      <div className="t-small" style={{ marginTop: -4, marginBottom: 4 }}>{scanning ? 'Ser etter personer i nærheten …' : people.length ? `${people.length} ${people.length === 1 ? 'person' : 'personer'} i nærheten` : 'Ingen i nærheten'}</div>
      {scanning ? <div style={{ width: '100%' }}><SkeletonList rows={3} height={58} /></div> : people.map((p) => (
        <div key={p.id} className="sheet-row">
          {p.name ? <Avatar initials={p.name.split(' ').map((w) => w[0]).join('').slice(0, 2)} size={36} /> : <div className="avatar" style={{ width: 36, height: 36 }}><Icon i={I.faUser} size={13} /></div>}
          <div className="col fill"><span className="t-btn">{nearName(p)}</span><span className="t-small">ID {p.id} · {p.dist.toLocaleString('nb-NO')} m unna</span></div>
          <button className="chip" style={{ background: 'var(--tp)', color: 'var(--bg-app)', fontWeight: 600 }} onClick={() => onPick(p)}>{action}</button>
        </div>
      ))}
    </Sheet>
  );
};

/* ---------- del (melding / i nærheten) ---------- */
// Hva som deles. Kontakt, bilde og notat kan også gis til noen i nærheten (havner rett på telefonen deres).
export type SharePayload =
  | { kind: 'contact'; name: string; number: string }
  | { kind: 'photo'; photo: string }
  | { kind: 'note'; title: string; body: string }
  | { kind: 'text'; text: string; photo?: string };

const digitsOf = (n: string) => n.replace(/\D/g, '');

/** Velg en kontakt med søk (alle kontaktene, ikke bare de første). */
export const ContactPicker = ({ open, title, onClose, onPick, exclude = [] }: { open: boolean; title: string; onClose: () => void; onPick: (c: { name: string; number: string }) => void; exclude?: string[] }) => {
  const contacts = useStore((s) => s.contacts);
  const [q, setQ] = useState('');
  useEffect(() => { if (open) setQ(''); }, [open]);
  const list = contacts.filter((c) => !exclude.includes(digitsOf(c.number)) && (c.name.toLowerCase().includes(q.toLowerCase()) || (digitsOf(q) && digitsOf(c.number).includes(digitsOf(q)))));
  return (
    <Sheet open={open} title={title} onClose={onClose}>
      <div style={{ width: '100%' }}><Search placeholder="Søk i kontakter" value={q} onChange={setQ} /></div>
      <div data-noswipe className="col" style={{ width: '100%', maxHeight: 330, overflowY: 'auto' }}>
        {list.map((c) => (
          <button key={c.id} className="sheet-row" onClick={() => onPick({ name: c.name, number: digitsOf(c.number) })}>
            <Avatar initials={c.initials} photo={c.photo} size={32} /><div className="col fill"><span className="t-btn">{c.name}</span><span className="t-small">{c.number}</span></div>
          </button>
        ))}
        {list.length === 0 && <div className="t-small" style={{ padding: '10px 0' }}>{contacts.length ? 'Ingen treff' : 'Ingen kontakter'}</div>}
      </div>
    </Sheet>
  );
};

export const ShareSheet = ({ open, what, payload, onClose }: { open: boolean; what: string; payload: SharePayload | null; onClose: () => void }) => {
  const { showToast, live, loadContacts } = useStore();
  const [step, setStep] = useState<'menu' | 'contacts' | 'nearby'>('menu');
  useEffect(() => { if (open) { setStep('menu'); loadContacts(); } }, [open, loadContacts]);
  const nearby = payload && payload.kind !== 'text';
  const finish = (ok: boolean, to: string) => { onClose(); showToast(ok ? `${what} er sendt til ${to}` : `Kunne ikke sende ${what.toLowerCase()}`); };
  const toMessage = async (c: { name: string; number: string }) => {
    if (!payload) return;
    if (!live) return finish(true, c.name);
    const to = [c.number];
    const send = (d: Record<string, unknown>) => fetchNui<unknown>('sendMessage', { to, ...d });
    let ok: unknown = false;
    if (payload.kind === 'contact') ok = await send({ kind: 'contact', contact: { name: payload.name, number: payload.number } });
    else if (payload.kind === 'photo') ok = await send({ kind: 'photo', photo: payload.photo });
    else if (payload.kind === 'note') ok = await send({ kind: 'text', text: [payload.title, payload.body].filter(Boolean).join(' · ').slice(0, 1000) });
    else {
      ok = await send({ kind: 'text', text: payload.text.slice(0, 1000) });
      if (ok && payload.photo) await send({ kind: 'photo', photo: payload.photo });
    }
    finish(!!ok, c.name);
  };
  const toNearby = async (p: NearbyPerson) => {
    if (!payload) return;
    const ok = !live || await fetchNui<boolean>('shareNearby', { target: p.id, ...payload });
    finish(!!ok, nearName(p).toLowerCase() === 'person i nærheten' ? 'personen i nærheten' : nearName(p));
  };
  return (
    <>
      <Sheet open={open && step === 'menu'} title={`Del ${what.toLowerCase()}`} onClose={onClose}>
        <SheetRow icon={I.faComment} title="Send i melding" onClick={() => setStep('contacts')} />
        {nearby && <SheetRow icon={I.faUsers} title="Del med noen i nærheten" onClick={() => setStep('nearby')} />}
      </Sheet>
      <ContactPicker open={open && step === 'contacts'} title="Send til" onClose={onClose} onPick={toMessage} />
      <NearbySheet open={open && step === 'nearby'} title="Del med noen i nærheten" action="Send" onClose={onClose} onPick={toNearby} />
    </>
  );
};
