import { useEffect, useMemo, useRef, useState } from 'react';
import { motion } from 'framer-motion';
import { EMERGENCY, calls as seedCalls, voicemails as seedVoicemails, type Contact } from '../data';
import { formatNumber } from '../bridge';
import * as I from '../icons';
import { PhotoPicker } from '../ui/camera';
import { fetchNui } from '../nui';
import { dtmf } from '../ui/dtmf';
import { cancelGreeting, playGreeting, record, sendVoicemail, type Recording } from '../ui/voicemail';
import { SaveContactSheet, canSave } from '../ui/contact';
import { useStore } from '../store';
import { Avatar, ContactPicker, Icon, PageTitle, Search, ShareSheet, Sheet, SheetRow, SkeletonList, Spacer, SubTop, TabBar, useLoading, type TabDef, bgOf } from '../ui';

const TABS: TabDef[] = [
  { id: 'kontakter', label: 'Kontakter', icon: I.faAddressBook },
  { id: 'anrop', label: 'Anrop', icon: I.faClockRotateLeft },
  { id: 'tastatur', label: 'Tastatur', icon: 'keypad' },
  { id: 'talepost', label: 'Talepost', icon: I.faVoicemail },
];

export const startCall = (names: string[], targets?: string[]) => useStore.getState().startCall(names, targets);
const digits = (n: string) => n.replace(/\D/g, '');
const initialsOf = (n: string) => n.split(' ').map((w) => w[0] ?? '').join('').slice(0, 2).toUpperCase();
const mss = (sec: number) => `${Math.floor(sec / 60)}:${String(sec % 60).padStart(2, '0')}`;
const ago = (ts: number) => {
  const d = new Date(ts * 1000);
  const today = new Date();
  if (d.toDateString() === today.toDateString()) return d.toLocaleTimeString('nb-NO', { hour: '2-digit', minute: '2-digit' });
  const y = new Date(today); y.setDate(today.getDate() - 1);
  if (d.toDateString() === y.toDateString()) return 'I går';
  return d.toLocaleDateString('nb-NO', { day: 'numeric', month: 'short' });
};

export default function Telefon() {
  const [tab, setTab] = useState('kontakter');
  const [contact, setContact] = useState<Contact | null>(null);
  const { contacts: list, live, ask, showToast, loadContacts } = useStore();
  useEffect(() => { loadContacts(); }, [loadContacts]);
  const setList = (fn: (l: Contact[]) => Contact[]) => useStore.setState({ contacts: fn(useStore.getState().contacts) });
  const current = contact && list.find((x) => x.id === contact.id);
  const update = (id: number, patch: Partial<Contact>) => {
    const c = list.find((x) => x.id === id);
    setList((l) => l.map((x) => (x.id === id ? { ...x, ...patch } : x)));
    if (!live || !c) return;
    if ('fav' in patch) fetchNui('favContact', { id, fav: patch.fav });
    if ('blocked' in patch) fetchNui('block', { number: digits(c.number), on: patch.blocked });
    if (patch.name || patch.number || 'photo' in patch) fetchNui('saveContact', { id, name: patch.name ?? c.name, number: digits(patch.number ?? c.number), photo: 'photo' in patch ? patch.photo : c.photo });
  };
  const remove = (id: number) => { setList((l) => l.filter((x) => x.id !== id)); if (live) fetchNui('deleteContact', { id }); };
  const add = async (c: Contact) => {
    if (live) {
      const id = await fetchNui<number | false>('saveContact', { name: c.name, number: digits(c.number), photo: c.photo });
      if (!id) return showToast('Kunne ikke lagre kontakten');
      c = { ...c, id, number: digits(c.number) };
    }
    setList((l) => [...l, c]);
  };
  if (current) return <ContactPage c={current} onBack={() => setContact(null)} onUpdate={(p) => update(current.id, p)} onDelete={() => ask('Slette kontakten?', () => { remove(current.id); setContact(null); }, 'Slett', current.name)} />;
  return (
    <div className="page">
      <div className="pad-top" />
      {tab === 'kontakter' && <Contacts list={list} onOpen={setContact} onAdd={add} />}
      {tab === 'anrop' && <Calls />}
      {tab === 'tastatur' && <Dialer />}
      {tab === 'talepost' && <Voicemail />}
      <TabBar tabs={TABS} active={tab} onChange={setTab} />
    </div>
  );
}

/* ---------- kontakter ---------- */
function Contacts({ list, onOpen, onAdd }: { list: Contact[]; onOpen: (c: Contact) => void; onAdd: (c: Contact) => void }) {
  const [q, setQ] = useState('');
  const [mode, setMode] = useState<'p' | 'b'>('p');
  const [adding, setAdding] = useState(false);
  const businesses = useStore((s) => s.businesses);
  const loading = useLoading();
  const refs = useRef<Record<string, HTMLDivElement | null>>({});
  const groups = useMemo(() => {
    const g: Record<string, Contact[]> = {};
    [...list].filter((c) => c.name.toLowerCase().includes(q.toLowerCase())).sort((a, b) => a.name.localeCompare(b.name, 'nb')).forEach((c) => {
      const k = c.name[0].toUpperCase(); (g[k] ||= []).push(c);
    });
    return g;
  }, [list, q]);
  const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZÆØÅ'.split('');
  return (
    <>
      <PageTitle title="Kontakter" count={mode === 'p' ? `${list.length} kontakter` : `${businesses.length} bedrifter`} onPlus={mode === 'p' ? () => setAdding(true) : undefined} />
      <div className="col gap10" style={{ padding: '0 16px 10px' }}>
        <Search placeholder="Søk" value={q} onChange={setQ} />
        <div className="row" style={{ background: 'var(--bg-bar)', borderRadius: 10, padding: 4, gap: 4 }}>
          {(['p', 'b'] as const).map((m) => (
            <button key={m} onClick={() => setMode(m)} style={{ flex: 1, height: 32, borderRadius: 8, fontSize: 13, fontWeight: 600, background: mode === m ? 'var(--raised)' : 'transparent', color: mode === m ? 'var(--tp)' : 'var(--tm)' }}>
              {m === 'p' ? 'Personer' : 'Bedrifter'}
            </button>
          ))}
        </div>
      </div>
      {mode === 'p' ? (
        <div className="row fill" style={{ minHeight: 0, alignItems: 'stretch' }}>
          <div className="scroll" style={{ paddingRight: 4 }}>
            {loading && <SkeletonList rows={7} />}
            {!loading && Object.keys(groups).length === 0 && (
              <div className="t-small" style={{ position: 'absolute', top: '42%', left: 0, right: 0, textAlign: 'center' }}>{q ? 'Ingen treff' : 'Ingen kontakter'}</div>
            )}
            {!loading && Object.entries(groups).map(([k, cs]) => (
              <div key={k} ref={(el) => (refs.current[k] = el)} className="col gap6" style={{ marginBottom: 6 }}>
                <span style={{ fontSize: 13, fontWeight: 600, color: 'var(--app)' }}>{k}</span>
                {cs.map((c) => (
                  <button key={c.id} className="list-card" onClick={() => onOpen(c)}>
                    <Avatar initials={c.initials} photo={c.photo} />
                    <div className="col fill"><span className="t-name ellip">{c.name}</span><span className="t-small">{formatNumber(c.number)}</span></div>
                    {c.blocked && <Icon i={I.faBan} size={12} color="var(--danger-text)" />}
                    {c.fav && <Icon i={I.faStar} size={11} color="var(--tm)" />}
                  </button>
                ))}
              </div>
            ))}
          </div>
          <div className="col" style={{ width: 18, alignItems: 'center', gap: 1, paddingTop: 2 }}>
            {letters.map((l) => (
              <button key={l} onClick={() => refs.current[l]?.scrollIntoView({ behavior: 'smooth', block: 'start' })} style={{ fontSize: 9, fontWeight: 600, lineHeight: '13px', color: groups[l] ? 'var(--app)' : 'var(--tm)' }}>{l}</button>
            ))}
          </div>
        </div>
      ) : (
        <div className="scroll col gap6">
          {[...businesses].sort((a, b) => Number(b.open) - Number(a.open) || a.name.localeCompare(b.name, 'nb')).map((b) => (
            <div key={b.name} className="list-card">
              <div className="avatar"><Icon i={{ wrench: I.faWrench, info: I.faCircleInfo, shield: I.faShieldHalved, car: I.faCarSide, store: I.faStore }[b.icon as 'wrench']} size={15} /></div>
              <div className="col fill">
                <span className="t-name ellip">{b.name}</span>
                <span className="row gap6 t-small"><span style={{ width: 6, height: 6, borderRadius: 3, background: b.open ? 'var(--success)' : 'var(--tm)' }} />{b.category} · {b.number ?? (b.open ? 'Åpen' : 'Stengt')}</span>
              </div>
              <button className="center" disabled={!b.open} onClick={() => startCall([b.name], [b.number ?? (b.job ? `job:${b.job}` : b.name)])} style={{ width: 36, height: 36, borderRadius: 18, background: b.open ? 'var(--success)' : 'var(--raised)', color: b.open ? '#fff' : 'var(--tm)' }}><Icon i={I.faPhone} size={13} /></button>
            </div>
          ))}
        </div>
      )}
      <NewContact open={adding} onClose={() => setAdding(false)} onSave={(n, num, photo) => { onAdd({ id: Date.now(), name: n, number: num, photo, initials: initialsOf(n) }); setAdding(false); }} />
    </>
  );
}

function NewContact({ open, onClose, onSave }: { open: boolean; onClose: () => void; onSave: (n: string, num: string, photo?: string) => void }) {
  const [n, setN] = useState('');
  const [num, setNum] = useState('');
  const [photo, setPhoto] = useState<string | undefined>();
  const [pick, setPick] = useState(false);
  useEffect(() => { if (open) { setN(''); setNum(''); setPhoto(undefined); } }, [open]);
  return (
    <>
    <Sheet open={open && !pick} title="Ny kontakt" onClose={onClose}>
      <button aria-label="Legg til bilde" className="avatar" onClick={() => setPick(true)} style={{ width: 64, height: 64, background: bgOf(photo) }}>{!photo && <Icon i={I.faCamera} size={20} color="var(--ts)" />}</button>
      <div style={{ width: '100%' }}><div className="field-label">Navn</div><input className="field" placeholder="Skriv navn" value={n} onChange={(e) => setN(e.target.value)} /></div>
      <div style={{ width: '100%' }}><div className="field-label">Telefonnummer</div><input className="field" placeholder="412 34 567" value={num} onChange={(e) => setNum(e.target.value)} /></div>
      <Spacer h={4} />
      <button className="btn primary" style={{ opacity: n && num ? 1 : 0.4 }} onClick={() => n && num && onSave(n, num, photo)}>Lagre kontakt</button>
      <button className="btn secondary" onClick={onClose}>Avbryt</button>
    </Sheet>
    <PhotoPicker open={open && pick} title="Bilde av kontakten" onClose={() => setPick(false)} onPick={setPhoto} onRemove={photo ? () => setPhoto(undefined) : undefined} />
    </>
  );
}

function ContactPage({ c, onBack, onDelete, onUpdate }: { c: Contact; onBack: () => void; onDelete: () => void; onUpdate: (p: Partial<Contact>) => void }) {
  const [more, setMore] = useState(false);
  const [share, setShare] = useState(false);
  const [editing, setEditing] = useState(false);
  const { showToast, open, ask } = useStore();
  const later = (fn: () => void) => { setMore(false); setTimeout(fn, 220); };
  const block = () => ask('Blokkere nummeret?', () => { onUpdate({ blocked: true }); showToast('Nummeret er blokkert'); }, 'Blokker', `${c.name} · ${c.number}`);
  const unblock = () => { onUpdate({ blocked: false }); showToast('Blokkeringen er opphevet'); };
  const acts: [typeof I.faPhone, string, () => void][] = [
    [I.faPhone, 'Ring', () => startCall([c.name], [digits(c.number)])],
    [I.faComment, 'Melding', () => { useStore.setState({ msgIntent: { to: c.name, number: digits(c.number) } }); open('meldinger'); }],
    [I.faPaperPlane, 'Send', () => setShare(true)],
    [I.faEllipsis, 'Mer', () => setMore(true)],
  ];
  return (
    <div className="page">
      <Spacer h={50} />
      <SubTop title={c.name} sub={formatNumber(c.number)} onBack={onBack} avatar={<Avatar initials={c.initials} photo={c.photo} size={36} />} />
      <div className="scroll col" style={{ alignItems: 'center', paddingTop: 26 }}>
        <Avatar initials={c.initials} photo={c.photo} size={88} />
        <div className="row gap8" style={{ fontSize: 22, fontWeight: 600, margin: '12px 0 18px' }}>{c.name}{c.fav && <Icon i={I.faStar} size={14} color="var(--warning)" />}</div>
        {c.blocked && (
          <div className="row gap10" style={{ alignSelf: 'stretch', padding: '12px 14px', borderRadius: 12, marginBottom: 16, background: 'rgba(232,25,75,.12)' }}>
            <Icon i={I.faBan} size={15} color="var(--danger-text)" />
            <div className="col fill"><span className="t-btn" style={{ fontSize: 14 }}>Nummeret er blokkert</span><span className="t-small">Du får ikke anrop eller meldinger fra {c.name}</span></div>
            <button className="chip on" style={{ fontWeight: 600 }} onClick={unblock}>Opphev</button>
          </div>
        )}
        <div className="row gap8">
          {acts.map(([ic, l, fn]) => (
            <button key={l} className="col center gap6" onClick={fn} style={{ width: 62 }}>
              <span className="center press" style={{ width: 58, height: 52, borderRadius: 12, background: 'var(--card)', fontSize: 19 }}><Icon i={ic} /></span>
              <span style={{ fontSize: 12 }}>{l}</span>
            </button>
          ))}
        </div>
        <div style={{ alignSelf: 'stretch', marginTop: 24 }} className="col gap8">
          <span className="t-label">Telefonnummer</span>
          <button className="card col center press" style={{ height: 64 }} onClick={() => { navigator.clipboard?.writeText(formatNumber(c.number)).catch(() => {}); showToast('Nummer kopiert'); }}>
            <span style={{ fontSize: 18, fontWeight: 600 }}>{formatNumber(c.number)}</span>
            <span style={{ fontSize: 11, color: 'var(--tm)' }}>Trykk for å kopiere</span>
          </button>
          {c.note && (<><span className="t-label" style={{ marginTop: 8 }}>Notat</span><div className="card t-body sec" style={{ padding: '16px 14px' }}>{c.note}</div></>)}
        </div>
      </div>
      <Sheet open={more} title={c.name} onClose={() => setMore(false)}>
        <SheetRow icon={I.faPen} title="Rediger kontakt" sub="Endre navn og nummer" onClick={() => later(() => setEditing(true))} />
        <SheetRow icon={I.faStar} title={c.fav ? 'Fjern fra favoritter' : 'Legg til i favoritter'} sub="Vises øverst i kontakter" onClick={() => { setMore(false); onUpdate({ fav: !c.fav }); showToast(c.fav ? 'Fjernet fra favoritter' : 'Lagt til i favoritter'); }} />
        <SheetRow icon={I.faPaperPlane} title="Del kontakt" sub="Send kontaktkortet i en melding" onClick={() => { setMore(false); setTimeout(() => setShare(true), 220); }} />
        {c.blocked
          ? <SheetRow icon={I.faBan} title="Opphev blokkering" sub="Tillat anrop og meldinger igjen" onClick={() => { setMore(false); unblock(); }} />
          : <SheetRow icon={I.faBan} title="Blokker nummer" sub="Stopp anrop og meldinger fra nummeret" danger onClick={() => { setMore(false); block(); }} />}
        <SheetRow icon={I.faTrash} title="Slett kontakt" sub="Fjernes fra kontaktlisten" danger onClick={() => { setMore(false); onDelete(); }} />
      </Sheet>
      <ShareSheet open={share} what="Kontakten" payload={{ kind: 'contact', name: c.name, number: digits(c.number) }} onClose={() => setShare(false)} />
      <EditContact c={c} open={editing} onClose={() => setEditing(false)} onSave={(p) => { onUpdate(p); setEditing(false); showToast('Kontakten er lagret'); }} />
    </div>
  );
}

function EditContact({ c, open, onClose, onSave }: { c: Contact; open: boolean; onClose: () => void; onSave: (p: Partial<Contact>) => void }) {
  const [n, setN] = useState(c.name);
  const [num, setNum] = useState(c.number);
  useEffect(() => { if (open) { setN(c.name); setNum(c.number); } }, [open, c.name, c.number]);
  const ok = n.trim() && num.trim();
  return (
    <Sheet open={open} title="Rediger kontakt" onClose={onClose}>
      <Avatar initials={(n.trim() || '?').split(' ').map((w) => w[0]).join('').slice(0, 2).toUpperCase()} photo={c.photo} size={64} />
      <div style={{ width: '100%' }}><div className="field-label">Navn</div><input className="field" value={n} onChange={(e) => setN(e.target.value)} /></div>
      <div style={{ width: '100%' }}><div className="field-label">Telefonnummer</div><input className="field" value={num} onChange={(e) => setNum(e.target.value)} /></div>
      <Spacer h={4} />
      <button className="btn primary" style={{ opacity: ok ? 1 : 0.4 }} onClick={() => ok && onSave({ name: n.trim(), number: num.trim(), initials: n.trim().split(' ').map((w) => w[0]).join('').slice(0, 2).toUpperCase() })}>Lagre</button>
      <button className="btn secondary" onClick={onClose}>Avbryt</button>
    </Sheet>
  );
}

/* ---------- anrop ---------- */
type CallRow = { name: string; kind: 'inn' | 'ut' | 'tapt'; detail: string; when: string; numbers: string[] };
function Calls() {
  const [q, setQ] = useState('');
  const live = useStore((s) => s.live);
  const delay = useLoading();
  const contacts = useStore((s) => s.contacts);
  // I nettleseren: testnumrene er kontaktens nummer, ellers et ukjent nummer (så «Lagre kontakt» kan prøves).
  const [rows, setRows] = useState<CallRow[] | null>(live ? null : seedCalls.map((c) => ({ ...c, numbers: [digits(contacts.find((x) => x.name === c.name)?.number ?? '41239876')] })));
  const [open, setOpen] = useState<CallRow | null>(null);
  const [saving, setSaving] = useState<string | null>(null);
  useEffect(() => {
    if (!live) return;
    fetchNui<{ name: string; kind: CallRow['kind']; duration: number; ts: number; numbers: string[] }[]>('getCalls').then((r) => setRows((r || []).map((c) => ({
      name: c.name, kind: c.kind, numbers: c.numbers, when: ago(c.ts),
      detail: c.duration > 0 ? mss(c.duration) : c.kind === 'ut' ? 'Ingen svar' : '',
    }))));
  }, [live]);
  const loading = delay || rows === null;
  const calls = rows ?? [];
  return (
    <>
      <div className="t-xl" style={{ padding: '0 16px 12px' }}>Anrop</div>
      <div style={{ padding: '0 16px 12px' }}><Search placeholder="Søk i anrop" value={q} onChange={setQ} /></div>
      <div className="scroll col gap6">
        {loading && <SkeletonList rows={6} height={58} avatar={false} />}
        {!loading && calls.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 30 }}>Ingen anrop ennå</div>}
        {!loading && calls.filter((c) => c.name.toLowerCase().includes(q.toLowerCase())).map((c, i) => (
          // Et trykk åpner anropet (ring, melding, lagre). Telefonknappen til høyre ringer med en gang.
          <div key={i} role="button" className="list-card" onClick={() => setOpen(c)} style={{ cursor: 'pointer' }}>
            <span style={{ width: 22, textAlign: 'center', color: c.kind === 'tapt' ? 'var(--danger-text)' : 'var(--ts)' }}>
              <Icon i={c.kind === 'tapt' ? I.faPhoneSlash : c.kind === 'ut' ? I.faArrowUp : I.faArrowDown} size={13} />
            </span>
            <div className="col fill">
              <span className="t-name ellip" style={{ color: c.kind === 'tapt' ? 'var(--danger-text)' : undefined }}>{c.name}</span>
              <span className="t-small">{c.kind === 'tapt' ? 'Tapt' : c.kind === 'ut' ? 'Utgående' : 'Innkommende'}{c.detail && ` · ${c.detail}`}</span>
            </div>
            <span className="t-small muted">{c.when}</span>
            {c.numbers.length > 0 && (
              <button aria-label="Ring" className="center" onClick={(e) => { e.stopPropagation(); startCall(c.name.split(', '), c.numbers); }}
                style={{ width: 32, height: 32, borderRadius: 16, background: 'var(--raised)', color: 'var(--success)', flex: 'none' }}><Icon i={I.faPhone} size={12} /></button>
            )}
          </div>
        ))}
      </div>
      <CallDetail row={open} contacts={contacts} onClose={() => setOpen(null)} onSave={(n) => { setOpen(null); setTimeout(() => setSaving(n), 220); }} />
      <SaveContactSheet open={!!saving} number={saving ?? ''} onClose={() => setSaving(null)}
        onSaved={(name) => setRows((list) => list && list.map((r) => (r.numbers.length === 1 && r.numbers[0] === saving ? { ...r, name } : r)))} />
    </>
  );
}

/** Ett anrop i lista: ring tilbake, send melding, lagre nummeret eller blokker det. */
function CallDetail({ row, contacts, onClose, onSave }: { row: CallRow | null; contacts: Contact[]; onClose: () => void; onSave: (number: string) => void }) {
  const { open, showToast, live } = useStore();
  const single = row && row.numbers.length === 1 ? row.numbers[0] : undefined;
  const known = single ? contacts.find((c) => digits(c.number) === single) : undefined;
  const plain = canSave(single);
  const kind = row ? (row.kind === 'tapt' ? 'Tapt anrop' : row.kind === 'ut' ? 'Utgående' : 'Innkommende') : '';
  return (
    <Sheet open={!!row} title={row?.name ?? ''} onClose={onClose}>
      <div className="t-small" style={{ marginTop: -6 }}>{kind}{row?.detail ? ` · ${row.detail}` : ''} · {row?.when}{single && plain && !known ? ` · ${formatNumber(single)}` : ''}</div>
      {row && row.numbers.length > 0 && <SheetRow icon={I.faPhone} title="Ring" onClick={() => { onClose(); startCall(row.name.split(', '), row.numbers); }} />}
      {single && plain && <SheetRow icon={I.faComment} title="Send melding" onClick={() => { onClose(); useStore.setState({ msgIntent: { to: known?.name ?? formatNumber(single), number: single } }); open('meldinger'); }} />}
      {single && plain && !known && <SheetRow icon={I.faUserPlus} title="Lagre kontakt" sub="Legg nummeret til i kontaktene dine" onClick={() => onSave(single)} />}
      {single && plain && !known && (
        <SheetRow icon={I.faBan} title="Blokker nummer" sub="Stopp anrop og meldinger fra nummeret" danger onClick={() => {
          onClose();
          (live ? fetchNui<boolean>('block', { number: single, on: true }) : Promise.resolve(true)).then((ok) => showToast(ok ? 'Nummeret er blokkert' : 'Kunne ikke blokkere'));
        }} />
      )}
      {row && row.numbers.length === 0 && <div className="t-small" style={{ padding: '6px 0' }}>Skjult nummer kan ikke ringes tilbake</div>}
    </Sheet>
  );
}

/* ---------- tastatur ---------- */
function Dialer() {
  const [num, setNum] = useState('');
  const tone = (d: string) => { const s = useStore.getState(); if (!s.silent) dtmf(d, Math.max(0.25, s.volume.media)); };
  const press = (d: string) => { tone(d); setNum((n) => (n + d).slice(0, 8)); };
  const keys = [['1', ''], ['2', 'ABC'], ['3', 'DEF'], ['4', 'GHI'], ['5', 'JKL'], ['6', 'MNO'], ['7', 'PQRS'], ['8', 'TUV'], ['9', 'WXYZ'], ['*', ''], ['0', '+'], ['#', '']];
  const contacts = useStore((s) => s.contacts);
  const emergency = EMERGENCY[num];
  const match = emergency ? undefined : contacts.find((c) => num.length >= 3 && digits(c.number).startsWith(num));
  const pretty = num.replace(/^(\d{3})(\d{0,2})(\d{0,3}).*/, (_, a, b, c) => [a, b, c].filter(Boolean).join(' ')) || num;
  useEffect(() => {
    const k = (e: KeyboardEvent) => { if (/^[0-9*#]$/.test(e.key)) press(e.key); if (e.key === 'Backspace') setNum((n) => n.slice(0, -1)); };
    window.addEventListener('keydown', k); return () => window.removeEventListener('keydown', k);
  }, []);
  return (
    <div className="col fill" style={{ alignItems: 'center' }}>
      <div style={{ height: 110, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'flex-end' }}>
        <span style={{ fontSize: 34, fontWeight: 600 }}>{pretty || ' '}</span>
        <span style={{ fontSize: 12, fontWeight: 500, height: 18 }}>
          {emergency ? <span style={{ color: 'var(--danger-text)' }}>{emergency.label} · {emergency.who}</span>
            : match && <><span style={{ color: 'var(--app)' }}>{match.name}</span><span className="sec"> · Mobil</span></>}
        </span>
      </div>
      <div className="fill" />
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,70px)', gap: '12px 26px' }}>
        {keys.map(([d, l]) => (
          <motion.button key={d} whileTap={{ scale: 0.9 }} className="col center" onClick={() => press(d)} onContextMenu={(e) => { e.preventDefault(); setNum((n) => n.slice(0, -1)); }}
            style={{ width: 70, height: 70, borderRadius: 35, background: 'var(--card)' }}>
            <span style={{ fontSize: 26, fontWeight: 500, lineHeight: 1.1 }}>{d}</span>
            {l && <span style={{ fontSize: 9, color: 'var(--ts)' }}>{l}</span>}
          </motion.button>
        ))}
      </div>
      <motion.button whileTap={{ scale: 0.92 }} className="center" style={{ width: 70, height: 70, borderRadius: 35, background: 'var(--success)', color: '#fff', margin: '16px 0 18px' }}
        onClick={() => num && startCall([emergency?.label ?? match?.name ?? pretty], [num])}>
        <Icon i={I.faPhone} size={24} />
      </motion.button>
    </div>
  );
}

/* ---------- talepost ---------- */
type Vm = { id: number; name: string; initials: string; when: string; length: string; isNew: boolean; levels: number[]; number: string; audio?: string };
const fakeLevels = (seed: number) => Array.from({ length: 34 }, (_, i) => 6 + Math.round(Math.abs(Math.sin(seed * 7.1 + i * 1.3)) * 18));
function Voicemail() {
  const live = useStore((s) => s.live);
  const [playing, setPlaying] = useState<number | null>(live ? null : 0);
  const [pos, setPos] = useState(0);
  const [list, setList] = useState<Vm[]>(live ? [] : seedVoicemails.map((v, i) => ({ ...v, id: i + 1, number: '' })));
  const ask = useStore((s) => s.ask);
  useEffect(() => {
    if (!live) return;
    fetchNui<{ id: number; name: string; from_number: string; duration: number; is_new: number; ts: number; audio?: string; levels?: number[] }[]>('getVoicemail').then((r) => setList((r || []).map((v) => ({
      id: v.id, name: v.name, initials: initialsOf(v.name), when: ago(v.ts), length: mss(v.duration), isNew: v.is_new === 1, number: v.from_number, audio: v.audio,
      levels: v.levels?.length ? v.levels.map((l) => 6 + Math.round(l * 18)) : fakeLevels(v.id),
    }))));
  }, [live]);
  // Ekte lydfil i spillet: posisjonen følger lyden. I nettleseren (og uten fil): en jevn klokke.
  const audio = useRef<HTMLAudioElement | null>(null);
  useEffect(() => {
    audio.current?.pause();
    audio.current = null;
    if (playing === null) return;
    const src = list[playing]?.audio;
    if (src) {
      const a = new Audio(src);
      a.volume = Math.max(0.3, useStore.getState().volume.media);
      a.ontimeupdate = () => setPos(a.currentTime);
      a.onended = () => { setPos(0); setPlaying(null); };
      a.play().catch(() => useStore.getState().showToast('Kunne ikke spille av beskjeden'));
      audio.current = a;
      return () => { a.pause(); };
    }
    const [m, sec] = (list[playing]?.length ?? '0:00').split(':').map(Number);
    const total = m * 60 + sec || 1;
    let raf = 0;
    let last = performance.now();
    const step = (now: number) => {
      setPos((p) => { const n = p + (now - last) / 1000; return n >= total ? total : n; });
      last = now;
      raf = requestAnimationFrame(step);
    };
    raf = requestAnimationFrame(step);
    return () => cancelAnimationFrame(raf);
  }, [playing]); // eslint-disable-line react-hooks/exhaustive-deps
  return (
    <>
      <div className="t-xl" style={{ padding: '0 16px 4px' }}>Talepost</div>
      <div className="t-label" style={{ padding: '0 18px 14px' }}>{list.filter((v) => v.isNew).length} nye beskjeder</div>
      <div className="scroll col gap6">
        {list.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 30 }}>Ingen beskjeder</div>}
        {list.map((v, idx) => {
          const open = playing === idx;
          const [vm, vs] = v.length.split(':').map(Number);
          const total = vm * 60 + vs || 1;
          return (
            <div key={v.id} className="card col gap10" style={{ padding: '12px 14px' }}>
              <div className="row gap12">
                {v.isNew && <span style={{ width: 8, height: 8, borderRadius: 4, background: 'var(--app)' }} />}
                <Avatar initials={v.initials} />
                <div className="col fill"><span className="t-name">{v.name}</span><span className="t-small">{v.when} · {v.length}</span></div>
                <button className="center" onClick={() => { setPlaying(open ? null : idx); setPos(0); setList(list.map((x, i) => i === idx ? { ...x, isNew: false } : x)); if (live && v.isNew) fetchNui('voicemailAction', { id: v.id, action: 'heard' }); }}
                  style={{ width: 34, height: 34, borderRadius: 17, background: open ? 'var(--app)' : 'var(--raised)', color: open ? 'var(--app-on)' : 'var(--tp)' }}>
                  <Icon i={open ? I.faPause : I.faPlay} size={12} />
                </button>
              </div>
              {open && (
                <>
                  <div style={{ position: 'relative', height: 26, alignSelf: 'flex-start' }}>
                    <div className="row" style={{ gap: 3, height: 26 }}>
                      {v.levels.map((h, i) => <span key={i} style={{ width: 3, height: h, borderRadius: 2, background: 'var(--raised)' }} />)}
                    </div>
                    <div className="row" style={{ gap: 3, height: 26, position: 'absolute', inset: 0, clipPath: `inset(0 ${100 - (pos / total) * 100}% 0 0)` }}>
                      {v.levels.map((h, i) => <span key={i} style={{ width: 3, height: h, borderRadius: 2, background: 'var(--app)' }} />)}
                    </div>
                  </div>
                  <div className="row t-small" style={{ justifyContent: 'space-between' }}><span>{mss(Math.floor(pos))}</span><span>{v.length}</span></div>
                  <div className="row gap8">
                    <button className="row gap6 chip on" onClick={() => startCall([v.name], v.number ? [v.number] : undefined)}><Icon i={I.faPhone} size={11} />Ring tilbake</button>
                    <button className="row gap6 chip on danger" onClick={() => ask('Slette beskjeden?', () => { setList((l) => l.filter((_, i) => i !== idx)); setPlaying(null); if (live) fetchNui('voicemailAction', { id: v.id, action: 'delete' }); }, 'Slett', v.name)}><Icon i={I.faTrash} size={11} />Slett</button>
                  </div>
                </>
              )}
            </div>
          );
        })}
      </div>
    </>
  );
}

/* ---------- legg igjen talepost ---------- */
// Etter et ubesvart eller avvist anrop: hilsenen spilles, så tas beskjeden opp (høyst 60 s).
function VoicemailCall() {
  const { call, live, showToast, endCall } = useStore();
  const [phase, setPhase] = useState<'hilsen' | 'opptak' | 'sender'>('hilsen');
  const [secs, setSecs] = useState(0);
  const [level, setLevel] = useState(0);
  const rec = useRef<Recording | null>(null);
  useEffect(() => {
    let gone = false;
    (async () => {
      const ok = await playGreeting(call.vmNumber ?? '');
      if (!ok || gone) return;
      if (!live) { setPhase('opptak'); return; }
      const r = await record((s, l) => { setSecs(s); setLevel(l); });
      if (gone) { r?.cancel(); return; }
      if (!r) { showToast('Fikk ikke tilgang til mikrofonen'); endCall(); return; }
      rec.current = r;
      setPhase('opptak');
      const res = await r.done;
      if (!res || gone) return;
      setPhase('sender');
      const sent = await sendVoicemail(res.blob, res.seconds, res.levels);
      showToast(sent ? 'Beskjeden er sendt' : 'Kunne ikke sende beskjeden');
      endCall();
    })();
    return () => { gone = true; cancelGreeting(); rec.current?.cancel(); };
  }, []); // eslint-disable-line react-hooks/exhaustive-deps
  const name = call.names[0] ?? formatNumber(call.vmNumber ?? '');
  const initials = name.split(' ').map((w) => w[0]).join('').slice(0, 2).toUpperCase();
  const send = () => { if (!live) { showToast('Beskjeden er sendt'); endCall(); return; } rec.current?.stop(); };
  return (
    <div className="page col" style={{ alignItems: 'center' }}>
      <div style={{ height: 210 }} />
      <Avatar initials={initials} size={92} />
      <div style={{ fontSize: 26, fontWeight: 700, marginTop: 14, textAlign: 'center', padding: '0 20px' }}>{name}</div>
      <div className="t-body sec" style={{ marginTop: 4 }}>Talepost</div>
      <div style={{ color: 'var(--app)', fontWeight: 600, marginTop: 10 }}>
        {phase === 'hilsen' ? 'Hører hilsenen …' : phase === 'sender' ? 'Sender …' : `Tar opp · ${Math.floor(secs)} / 60 s`}
      </div>
      {phase === 'opptak' && (
        <div className="row" style={{ gap: 4, height: 40, marginTop: 18 }}>
          {Array.from({ length: 9 }, (_, i) => <span key={i} style={{ width: 4, borderRadius: 2, background: 'var(--app)', height: 6 + Math.round(level * 34 * (1 - Math.abs(i - 4) / 6)) }} />)}
        </div>
      )}
      <div className="fill" />
      {/* Som på en ekte telefon: legger du på mens du snakker, er beskjeden lagt igjen. Slett angrer. */}
      <div className="row" style={{ gap: 96, marginBottom: 60 }}>
        {phase === 'opptak' && (
          <button className="col center gap8" onClick={endCall}>
            <span className="center" style={{ width: 66, height: 66, borderRadius: 33, background: 'var(--raised)', color: 'var(--tp)' }}><Icon i={I.faTrash} size={22} /></span>
            <span style={{ fontSize: 12, fontWeight: 500 }}>Slett</span>
          </button>
        )}
        <button className="col center gap8" disabled={phase === 'sender'} onClick={phase === 'opptak' ? send : endCall}>
          <span className="center" style={{ width: 66, height: 66, borderRadius: 33, background: 'var(--danger)', color: '#fff' }}><Icon i={I.faPhoneSlash} size={24} /></span>
          <span style={{ fontSize: 12, fontWeight: 500 }}>Legg på</span>
        </button>
      </div>
    </div>
  );
}

/* ---------- samtale ---------- */
export function CallOverlay() {
  const { call, set, contacts, callControl, addToCall } = useStore();
  if (call.status === 'voicemail') return <VoicemailCall />;
  return <ActiveCall call={call} set={set} contacts={contacts} callControl={callControl} addToCall={addToCall} />;
}

function ActiveCall({ call, set, contacts, callControl, addToCall }: Pick<ReturnType<typeof useStore.getState>, 'call' | 'set' | 'contacts' | 'callControl' | 'addToCall'>) {
  const [secs, setSecs] = useState(0);
  const [adding, setAdding] = useState(false);
  useEffect(() => { const i = setInterval(() => setSecs(Math.floor((Date.now() - call.started) / 1000)), 500); return () => clearInterval(i); }, [call.started]);
  const end = () => useStore.getState().endCall();
  const group = call.names.length > 1;
  const incoming = call.status === 'incoming';
  // Nødsamtale: nummeret i ringen (112), ikke «N1».
  const initials = (n: string) => (n.startsWith('Nødsamtale') ? n.split(' ')[1] ?? 'SOS' : n.split(' ').map((w) => w[0]).join('').slice(0, 2).toUpperCase());
  const mmss = `${String(Math.floor(secs / 60)).padStart(2, '0')}:${String(secs % 60).padStart(2, '0')}`;
  // Bedrifter ringes som "job:navn" - det skal ikke vises, bare navnet over.
  const subline = (n: string) => (n.startsWith('job:') ? '' : formatNumber(n));
  const ctrl: [typeof I.faPhone, string, boolean, () => void][] = [
    [call.muted ? I.faMicrophoneSlash : I.faMicrophone, 'Demp', call.muted, () => callControl('mute', !call.muted)],
    [I.faVolumeHigh, 'Høyttaler', call.speaker, () => callControl('speaker', !call.speaker)],
    [I.faPause, 'Vent', call.held, () => callControl('hold', !call.held)],
    [I.faUserPlus, 'Legg til', false, () => setAdding(true)],
    [I.faChevronDown, 'Skjul', false, () => set({ call: { ...call, minimized: true } })],
  ];
  return (
    <div className="page col" style={{ alignItems: 'center' }}>
      <div style={{ height: 210 }} />
      {incoming && <span className="t-small" style={{ marginBottom: 16, marginTop: -30 }}>Innkommende anrop</span>}
      {group ? (
        <div className="row" style={{ height: 92 }}>
          {call.names.slice(0, 3).map((n, i) => (
            <div key={n} style={{ marginLeft: i ? -34 : 0, zIndex: i === 1 ? 2 : 1, borderRadius: '50%', boxShadow: '0 0 0 5px var(--bg-app)' }}><Avatar initials={initials(n)} size={92} /></div>
          ))}
          {call.names.length > 3 && <div style={{ marginLeft: -34, borderRadius: '50%', boxShadow: '0 0 0 5px var(--bg-app)' }}><Avatar initials={`+${call.names.length - 3}`} size={92} /></div>}
        </div>
      ) : <Avatar initials={initials(call.names[0] ?? '?')} size={92} />}
      <div style={{ fontSize: group ? 18 : 26, fontWeight: 700, marginTop: 14, textAlign: 'center', padding: '0 20px' }}>
        {group ? call.names.slice(0, -1).join(', ') + ' og ' + call.names[call.names.length - 1] : call.names[0]}
      </div>
      <div className="t-body sec" style={{ marginTop: 4 }}>{group ? `Gruppesamtale · ${call.names.length} personer` : subline(contacts.find((c) => c.name === call.names[0])?.number ?? call.numbers?.[0] ?? '')}</div>
      {!incoming && <div style={{ color: 'var(--app)', fontWeight: 600, marginTop: 10 }}>{call.status === 'outgoing' ? 'Ringer …' : mmss}</div>}
      <div className="fill" />
      {incoming ? (
        <>
          <div className="row" style={{ gap: 96, marginBottom: 60 }}>
            {[['Avvis', I.faPhoneSlash, 'var(--danger)', end], ['Svar', I.faPhone, 'var(--success)', () => useStore.getState().answer()]].map(([l, ic, bg, fn]) => (
              <button key={l as string} className="col center gap8" onClick={fn as () => void}>
                <span className="center" style={{ width: 66, height: 66, borderRadius: 33, background: bg as string, color: '#fff' }}><Icon i={ic as typeof I.faPhone} size={24} /></span>
                <span style={{ fontSize: 12, fontWeight: 500 }}>{l as string}</span>
              </button>
            ))}
          </div>
        </>
      ) : (
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 96px)', rowGap: 20, marginBottom: 46 }}>
          {ctrl.map(([ic, l, on, fn]) => (
            <button key={l} className="col center gap8" onClick={fn}>
              <span className="center" style={{ width: 62, height: 62, borderRadius: 31, background: on ? 'var(--tp)' : 'var(--raised)', color: on ? 'var(--bg-app)' : 'var(--tp)' }}><Icon i={ic} size={22} /></span>
              <span style={{ fontSize: 12, fontWeight: 500 }}>{l}</span>
            </button>
          ))}
          <button className="col center gap8" onClick={end}>
            <span className="center" style={{ width: 62, height: 62, borderRadius: 31, background: 'var(--danger)', color: '#fff' }}><Icon i={I.faPhoneSlash} size={22} /></span>
            <span style={{ fontSize: 12, fontWeight: 500 }}>Avslutt</span>
          </button>
        </div>
      )}
      <ContactPicker open={adding} title="Legg til i samtalen" onClose={() => setAdding(false)}
        exclude={contacts.filter((c) => call.names.includes(c.name)).map((c) => digits(c.number))}
        onPick={(c) => { addToCall(c.name, c.number); setAdding(false); }} />
    </div>
  );
}
