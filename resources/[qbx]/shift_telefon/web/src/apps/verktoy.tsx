import { useEffect, useMemo, useRef, useState, type CSSProperties, type ReactNode } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { createPortal } from 'react-dom';
import { events as seedEvents, notes as seedNotes } from '../data';
import * as I from '../icons';
import { fetchNui, onNui } from '../nui';
import { useStore } from '../store';
import { bgOf, Icon, PageTitle, Picker, Search, ShareSheet, Sheet, SheetRow, SkeletonList, Spacer, useLoading } from '../ui';
import { CameraSheet, Finder, Grid, Spinner, useCamera } from '../ui/camera';


const greys = ['#3a3e44', '#30343a', '#444950', '#2b2e33', '#3f434a', '#353940'];

// «14:02» i dag, «I går», ellers dato.
const whenOf = (ts: number) => {
  const d = new Date(ts * 1000);
  const today = new Date();
  const yesterday = new Date(); yesterday.setDate(today.getDate() - 1);
  if (d.toDateString() === today.toDateString()) return d.toLocaleTimeString('nb-NO', { hour: '2-digit', minute: '2-digit' });
  if (d.toDateString() === yesterday.toDateString()) return 'I går';
  return d.toLocaleDateString('nb-NO', { day: 'numeric', month: 'short' });
};

/* ---------- Notater ---------- */
type Note = { id: number; title: string; body: string; when: string; folder: string; pinned?: boolean; checklist?: [string, boolean][] | null; images?: string[] | null };
type ServerNote = Omit<Note, 'when'> & { ts: number };
export function Notater() {
  const { ask, photos, live, showToast } = useStore();
  const [notes, setNotes] = useState<Note[]>(() => live ? [] : seedNotes as Note[]);
  const [loaded, setLoaded] = useState(!live);
  const [folder, setFolder] = useState('Alle');
  const [q, setQ] = useState('');
  const [edit, setEdit] = useState<Note | null>(null);
  const [imgSheet, setImgSheet] = useState(false);
  const [share, setShare] = useState(false);
  const [cam, setCam] = useState(false);
  useEffect(() => {
    if (!live) return;
    fetchNui<ServerNote[] | false>('getNotes').then((res) => {
      if (res) setNotes(res.map((n) => ({ ...n, when: whenOf(n.ts) })));
      setLoaded(true);
    });
  }, [live]);
  if (edit) {
    const save = (n: Note) => {
      if (!n.title && !n.body && !n.checklist?.length && !n.images?.length) return;
      setNotes((list) => list.some((x) => x.id === n.id) ? list.map((x) => x.id === n.id ? n : x) : [n, ...list]);
      if (!live) return;
      fetchNui<number | false>('saveNote', { ...n, id: n.id > 0 ? n.id : undefined }).then((id) => {
        if (!id) return showToast('Kunne ikke lagre notatet');
        if (id !== n.id) setNotes((list) => list.map((x) => x.id === n.id ? { ...x, id } : x));
      });
    };
    const remove = () => {
      setNotes(notes.filter((x) => x.id !== edit.id));
      if (live && edit.id > 0) fetchNui('deleteNote', { id: edit.id });
      setEdit(null);
    };
    const addImg = (bg: string) => { setEdit({ ...edit, images: [...(edit.images ?? []), bg] }); setImgSheet(false); };
    const choices = live ? photos.map((p) => p.src) : [...photos.map((p) => p.src), ...greys];
    return (
      <div className="page">
        <Spacer h={50} />
        <div className="row" style={{ height: 48, padding: '0 18px', justifyContent: 'space-between', flex: 'none' }}>
          <button className="row gap6 sec" onClick={() => { save(edit); setEdit(null); }}><Icon i={I.faChevronLeft} size={12} />Notater</button>
          <button style={{ color: 'var(--acc)', fontWeight: 600 }} onClick={() => { save(edit); setEdit(null); }}>Ferdig</button>
        </div>
        <div className="scroll col gap10">
          <input style={{ fontSize: 24, fontWeight: 700 }} value={edit.title} placeholder="Tittel" onChange={(e) => setEdit({ ...edit, title: e.target.value })} />
          <span className="t-small muted">{edit.when}</span>
          {edit.checklist?.map(([t, d], i) => (
            <div key={i} className="row gap12">
              <button className="center" onClick={() => setEdit({ ...edit, checklist: edit.checklist!.map((c, k) => k === i ? [c[0], !c[1]] : c) })}
                style={{ width: 20, height: 20, borderRadius: 6, flex: 'none', background: d ? 'var(--tp)' : 'transparent', boxShadow: d ? 'none' : 'inset 0 0 0 1.5px var(--tm)', color: 'var(--bg-app)' }}>
                {d && <Icon i={I.faCheck} size={10} />}
              </button>
              <input className="fill" value={t} placeholder="Punkt" onChange={(e) => setEdit({ ...edit, checklist: edit.checklist!.map((c, k) => k === i ? [e.target.value, c[1]] : c) })}
                style={{ fontSize: 15, color: d ? 'var(--tm)' : 'var(--tp)', textDecoration: d ? 'line-through' : 'none' }} />
            </div>
          ))}
          {edit.images?.map((bg, i) => (
            <div key={i} style={{ position: 'relative', height: 180, flex: 'none', borderRadius: 10, background: bgOf(bg) }}>
              <button aria-label="Fjern bilde" className="center" onClick={() => setEdit({ ...edit, images: edit.images!.filter((_, k) => k !== i) })}
                style={{ position: 'absolute', top: 8, right: 8, width: 28, height: 28, borderRadius: 14, background: 'rgba(0,0,0,.55)', color: '#fff' }}><Icon i={I.faXmark} size={12} /></button>
            </div>
          ))}
          <textarea style={{ fontSize: 15, minHeight: 160, resize: 'none', color: 'var(--tp)' }} placeholder="Skriv her" value={edit.body} onChange={(e) => setEdit({ ...edit, body: e.target.value })} />
        </div>
        <div className="row" style={{ flex: 'none', height: 52, margin: '6px 16px 46px', borderRadius: 26, background: 'var(--card)', justifyContent: 'space-around' }}>
          <button aria-label="Sjekkliste" className="center tool-btn" onClick={() => setEdit({ ...edit, checklist: [...(edit.checklist ?? []), ['', false]] })}><Icon i={I.faCircleCheck} size={17} /></button>
          <button aria-label="Bilde" className="center tool-btn" onClick={() => setImgSheet(true)}><Icon i={I.faImage} size={17} /></button>
          <button aria-label="Del" className="center tool-btn" onClick={() => setShare(true)}><Icon i={I.faShareNodes} size={17} /></button>
          <button aria-label="Slett" className="center tool-btn" onClick={() => ask('Slette notatet?', remove)}><Icon i={I.faTrash} size={17} color="var(--danger-text)" /></button>
        </div>
        <Sheet open={imgSheet} title="Legg til bilde" onClose={() => setImgSheet(false)}>
          <SheetRow icon={I.faCamera} title="Ta bilde" onClick={() => { setImgSheet(false); setTimeout(() => setCam(true), 200); }} />
          {choices.length > 0 && <>
            <div className="t-label" style={{ alignSelf: 'flex-start', marginTop: 6 }}>Fra Bilder</div>
            <div data-noswipe style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: 4, width: '100%', maxHeight: 300, overflowY: 'auto' }}>
              {choices.map((bg, i) => <button key={i} aria-label="Velg bilde" onClick={() => addImg(bg)} style={{ aspectRatio: '1', borderRadius: 6, background: bgOf(bg) }} />)}
            </div>
          </>}
        </Sheet>
        <ShareSheet open={share} what="Notatet" payload={{ kind: 'note', title: edit.title || 'Notat', body: [edit.body, ...(edit.checklist ?? []).map(([t, d]) => `${d ? '[x]' : '[ ]'} ${t}`)].filter(Boolean).join(' · ') }} onClose={() => setShare(false)} />
        <CameraSheet open={cam} onClose={() => setCam(false)} onShot={addImg} />
      </div>
    );
  }
  const list = notes.filter((n) => (folder === 'Alle' || n.folder === folder) && (n.title + n.body).toLowerCase().includes(q.toLowerCase()));
  return (
    <div className="page">
      <div className="pad-top" />
      <PageTitle title="Notater" count={`${notes.length} notater`} onPlus={() => setEdit({ id: -Date.now(), title: '', body: '', when: 'Nå', folder: folder === 'Alle' ? 'Privat' : folder })} />
      <div className="col gap10" style={{ padding: '0 16px 12px' }}>
        <Search placeholder="Søk i notater" value={q} onChange={setQ} />
        <div className="row gap6">{['Alle', 'Jobb', 'Handleliste', 'Privat'].map((c) => <button key={c} className={`chip${folder === c ? ' on' : ''}`} onClick={() => setFolder(c)}>{c}</button>)}</div>
      </div>
      <div className="scroll col gap6">
        {!loaded ? <SkeletonList rows={4} avatar={false} /> : list.map((n) => (
          <button key={n.id} className="card col gap4" style={{ padding: '12px 14px', textAlign: 'left', borderRadius: 8 }} onClick={() => setEdit(n)}>
            <div className="row gap8"><span className="t-name fill ellip">{n.title || 'Nytt notat'}</span>{n.pinned && <Icon i={I.faBookmark} size={11} color="var(--acc)" />}<span className="t-small muted">{n.when}</span></div>
            <span className="t-small ellip">{n.checklist ? n.checklist.map((c) => c[0]).join(', ') : n.body}</span>
            {n.checklist && <span className="row gap6 t-small"><Icon i={I.faCircleCheck} size={11} />{n.checklist.filter((c) => c[1]).length} av {n.checklist.length} ferdig</span>}
          </button>
        ))}
        {loaded && list.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 40 }}>Ingen notater</div>}
      </div>
    </div>
  );
}

/* ---------- Kalender ---------- */
type Ev = { id: number; date: string; from: string; to: string; title: string; place: string; remind: string; color: string };
const iso = (d: Date) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
const longDate = (d: string) => new Date(d + 'T12:00').toLocaleDateString('nb-NO', { weekday: 'long', day: 'numeric', month: 'long' });
const TIMES = Array.from({ length: 96 }, (_, i) => `${String(Math.floor(i / 4)).padStart(2, '0')}:${String((i % 4) * 15).padStart(2, '0')}`);
const DATES = (from: Date) => Array.from({ length: 60 }, (_, i) => { const d = new Date(from); d.setDate(from.getDate() + i); return iso(d); });
const REMIND: [string, number][] = [['Ingen', -1], ['5 min før', 5], ['15 min før', 15], ['30 min før', 30], ['1 time før', 60], ['1 dag før', 1440]];
const remindMinutes = (label: string) => REMIND.find((r) => r[0] === label)?.[1] ?? -1;
const remindLabel = (min: number) => REMIND.find((r) => r[1] === min)?.[0] ?? 'Ingen';

export function Kalender() {
  const { ask, live, showToast } = useStore();
  const today = new Date();
  const [day, setDay] = useState(iso(today));
  const [events, setEvents] = useState<Ev[]>(() => live ? [] : seedEvents.map((e, i) => {
    const [from, to = ''] = e.time.split(' – ');
    return { id: i + 1, date: iso(today), from, to, title: e.title, place: e.place, remind: '15 min før', color: e.color };
  }));
  const [form, setForm] = useState<Ev | null>(null);
  const [detail, setDetail] = useState<Ev | null>(null);
  useEffect(() => {
    if (!live) return;
    fetchNui<(Omit<Ev, 'remind'> & { remind: number })[] | false>('getEvents').then((res) => {
      if (res) setEvents(res.map((e) => ({ ...e, remind: remindLabel(e.remind) })));
    });
  }, [live]);
  const monday = new Date(today); monday.setDate(today.getDate() - ((today.getDay() + 6) % 7));
  const week = Array.from({ length: 7 }, (_, i) => { const d = new Date(monday); d.setDate(monday.getDate() + i); return d; });
  const dayList = events.filter((e) => e.date === day).sort((a, b) => a.from.localeCompare(b.from));

  if (form) {
    const f = form;
    const up = (p: Partial<Ev>) => setForm({ ...f, ...p });
    const saveEv = async () => {
      if (!f.title.trim()) return;
      let id = f.id || Date.now();
      if (live) {
        // Påminnelsen regnes ut her, i spillerens egen tid.
        const min = remindMinutes(f.remind);
        const remindAt = min >= 0 ? Math.floor(new Date(`${f.date}T${f.from}:00`).getTime() / 1000) - min * 60 : undefined;
        const saved = await fetchNui<number | false>('saveEvent', { ...f, id: f.id || undefined, remind: min, remindAt });
        if (!saved) return showToast('Kunne ikke lagre avtalen');
        id = saved;
      }
      setEvents(f.id ? events.map((e) => e.id === f.id ? f : e) : [...events, { ...f, id }]);
      setDay(f.date); setForm(null);
    };
    const row = (label: string, input: ReactNode) => <div className="group-row" style={{ padding: '9px 0' }}><span className="fill t-body">{label}</span>{input}</div>;
    const dateLabel = (d: string) => new Date(d + 'T12:00').toLocaleDateString('nb-NO', { weekday: 'short', day: 'numeric', month: 'short' });
    return (
      <div className="page">
        <Spacer h={50} />
        <div className="row" style={{ height: 48, padding: '0 18px', justifyContent: 'space-between', flex: 'none' }}>
          <button className="sec" onClick={() => setForm(null)}>Avbryt</button><span className="t-btn">{f.id ? 'Endre avtale' : 'Ny avtale'}</span>
          <button style={{ color: 'var(--acc)', fontWeight: 600, opacity: f.title.trim() ? 1 : 0.4 }} onClick={saveEv}>{f.id ? 'Lagre' : 'Legg til'}</button>
        </div>
        <div className="scroll col gap12" style={{ paddingTop: 10 }}>
          <div><div className="field-label">Tittel</div><input className="field" placeholder="Hva skal skje?" value={f.title} onChange={(e) => up({ title: e.target.value })} /></div>
          <div><div className="field-label">Sted</div><input className="field" placeholder="Hvor?" value={f.place} onChange={(e) => up({ place: e.target.value })} /></div>
          <div className="group">
            {row('Dato', <Picker title="Dato" value={f.date} onChange={(v) => up({ date: v })}
              options={[...new Set([f.date, ...DATES(today)])].sort().map((d) => ({ value: d, label: dateLabel(d) }))} />)}
            {row('Fra', <Picker title="Fra" columns={4} value={f.from}
              onChange={(v) => up({ from: v, to: f.to && f.to <= v ? TIMES[Math.min(95, TIMES.indexOf(v) + 4)] : f.to })}
              options={[...new Set([f.from, ...TIMES])].sort().map((t) => ({ value: t, label: t }))} />)}
            {row('Til', <Picker title="Til" columns={4} value={f.to} onChange={(v) => up({ to: v })}
              options={[{ value: '', label: 'Ingen' }, ...TIMES.filter((t) => t > f.from).map((t) => ({ value: t, label: t }))]} />)}
            {row('Påminnelse', <Picker title="Påminnelse" value={f.remind} onChange={(v) => up({ remind: v })}
              options={REMIND.map(([r]) => ({ value: r, label: r }))} />)}
          </div>
        </div>
      </div>
    );
  }

  const remove = (d: Ev) => {
    setEvents((ev) => ev.filter((x) => x.id !== d.id));
    if (live) fetchNui('deleteEvent', { id: d.id });
  };
  return (
    <div className="page">
      <div className="pad-top" />
      <PageTitle title="Kalender" count={today.toLocaleDateString('nb-NO', { month: 'long', year: 'numeric' })}
        onPlus={() => setForm({ id: 0, date: day, from: '20:00', to: '22:00', title: '', place: '', remind: '15 min før', color: 'var(--acc)' })} />
      <div className="row gap6" style={{ padding: '0 16px 16px' }}>
        {week.map((d) => {
          const on = iso(d) === day;
          const has = events.some((e) => e.date === iso(d));
          return (
            <button key={iso(d)} className="col center gap4" onClick={() => setDay(iso(d))} style={{ width: 44, height: 62, borderRadius: 8, background: on ? 'var(--acc)' : 'var(--card)', color: on ? 'var(--on)' : 'var(--tp)' }}>
              <span style={{ fontSize: 11, opacity: 0.8 }}>{d.toLocaleDateString('nb-NO', { weekday: 'short' }).slice(0, 3)}</span>
              <span className="t-btn">{d.getDate()}</span>
              <span style={{ width: 4, height: 4, borderRadius: 2, background: has ? 'currentColor' : 'transparent' }} />
            </button>
          );
        })}
      </div>
      <div className="t-label" style={{ padding: '0 18px 8px' }}>{day === iso(today) ? 'I dag' : longDate(day)}</div>
      {dayList.length === 0 ? (
        <div className="fill center t-body sec" style={{ paddingBottom: 70 }}>Ingen hendelser</div>
      ) : (
        <div className="scroll col gap6">
          {dayList.map((e) => (
            <button key={e.id} className="row card" style={{ overflow: 'hidden', borderRadius: 8, textAlign: 'left', flex: 'none' }} onClick={() => setDetail(e)}>
              <span style={{ width: 4, alignSelf: 'stretch', background: e.color }} />
              <div className="col" style={{ padding: '11px 14px' }}><span className="t-name">{e.title}</span><span className="t-small">{e.from}{e.to && ` – ${e.to}`}{e.place && ` · ${e.place}`}</span></div>
            </button>
          ))}
        </div>
      )}
      <Sheet open={!!detail} title={detail?.title ?? ''} onClose={() => setDetail(null)}>
        {detail && <>
          <div className="t-small" style={{ marginTop: -4, marginBottom: 4 }}>{longDate(detail.date)} · {detail.from}{detail.to && ` – ${detail.to}`}{detail.place && ` · ${detail.place}`}</div>
          <SheetRow icon={I.faPen} title="Endre" onClick={() => { const d = detail; setDetail(null); setForm(d); }} />
          <SheetRow icon={I.faTrash} title="Slett avtalen" danger onClick={() => { const d = detail; setDetail(null); ask('Slette avtalen?', () => remove(d), 'Slett', d.title); }} />
        </>}
      </Sheet>
    </div>
  );
}

/* ---------- Bilder ---------- */
// I visningen skal hele bildet synes, ikke klippes.
const fullBg = (src: string) => (/^https?:/.test(src) ? `url("${src}") center/contain no-repeat` : src);

export function Bilder() {
  const { photos, set, ask, live, photosLoaded, loadPhotos } = useStore();
  const [f, setF] = useState('Alle');
  const [view, setView] = useState<number | null>(null);
  const [share, setShare] = useState(false);
  const fake = useLoading(400);
  const loading = live ? !photosLoaded : fake;
  useEffect(() => { if (live) loadPhotos(); }, [live, loadPhotos]);
  const shown = useMemo(() => photos.filter((p) => f !== 'Favoritter' || p.fav), [photos, f]);
  const cur = photos.find((p) => p.id === view);

  if (cur) {
    const toggleFav = () => {
      set({ photos: photos.map((p) => p.id === cur.id ? { ...p, fav: !p.fav } : p) });
      if (live) fetchNui('photoFav', { id: cur.id, fav: !cur.fav });
    };
    const del = () => ask('Slette bildet?', () => {
      set({ photos: useStore.getState().photos.filter((p) => p.id !== cur.id) });
      if (live) fetchNui('photoDelete', { id: cur.id });
      setView(null);
    });
    const d = new Date(cur.ts * 1000);
    const day = whenOf(cur.ts).includes(':') ? 'I dag' : whenOf(cur.ts);
    return (
      <div className="page" style={{ background: '#000', color: '#fff' }}>
        <Spacer h={50} />
        <div className="row" style={{ height: 48, padding: '0 18px', flex: 'none' }}>
          <button aria-label="Tilbake" onClick={() => setView(null)} style={{ width: 30 }}><Icon i={I.faChevronLeft} size={15} /></button>
          <div className="col center fill"><span className="t-btn" style={{ fontSize: 14 }}>{day}</span><span style={{ fontSize: 11, color: '#b4bac1' }}>{d.toLocaleTimeString('nb-NO', { hour: '2-digit', minute: '2-digit' })}{cur.place && ` · ${cur.place}`}</span></div>
          <span style={{ width: 30 }} />
        </div>
        <div className="fill center"><motion.div key={cur.id} initial={{ opacity: 0, scale: 0.96 }} animate={{ opacity: 1, scale: 1 }} style={{ width: '100%', height: 470, background: fullBg(cur.src) }} /></div>
        <div className="row" style={{ flex: 'none', height: 56, margin: '0 16px 46px', justifyContent: 'space-around' }}>
          <button aria-label="Del" className="center tool-btn" onClick={() => setShare(true)}><Icon i={I.faShareNodes} size={19} /></button>
          <motion.button aria-label="Favoritt" className="center tool-btn" whileTap={{ scale: 0.8 }} onClick={toggleFav}>
            <Icon i={cur.fav ? I.faHeart : I.farHeart} size={19} color={cur.fav ? 'var(--danger)' : undefined} />
          </motion.button>
          <button aria-label="Slett" className="center tool-btn" onClick={del}><Icon i={I.faTrash} size={19} /></button>
        </div>
        <ShareSheet open={share} what="Bildet" payload={{ kind: 'photo', photo: cur.src }} onClose={() => setShare(false)} />
      </div>
    );
  }

  return (
    <div className="page">
      <div className="pad-top" />
      <PageTitle title="Bilder" count={`${photos.length} bilder`} />
      <div className="row gap6" style={{ padding: '0 16px 12px' }}>{['Alle', 'Favoritter'].map((c) => <button key={c} className={`chip${f === c ? ' on' : ''}`} onClick={() => setF(c)}>{c}</button>)}</div>
      <div className="scroll" style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: 4, alignContent: 'start' }}>
        {loading
          ? Array.from({ length: 12 }, (_, i) => <div key={i} className="skel" style={{ aspectRatio: '1', borderRadius: 4 }} />)
          : shown.map((p) => (
            <button key={p.id} aria-label="Åpne bilde" onClick={() => setView(p.id)} style={{ aspectRatio: '1', borderRadius: 4, background: bgOf(p.src), position: 'relative' }}>
              {p.fav && <Icon i={I.faHeart} size={10} color="#fff" style={{ position: 'absolute', left: 6, bottom: 6 }} />}
            </button>
          ))}
      </div>
      {!loading && shown.length === 0 && <div className="t-small" style={{ position: 'absolute', top: 300, left: 0, right: 0, textAlign: 'center' }}>{f === 'Favoritter' ? 'Ingen favoritter' : 'Ingen bilder'}</div>}
    </div>
  );
}

/* ---------- Kamera ---------- */
const FILTERS: [string, string][] = [['Ingen', 'none'], ['S/H', 'grayscale(1)'], ['Varm', 'sepia(.35) saturate(1.3)'], ['Kald', 'hue-rotate(18deg) saturate(.8)']];
const RATIOS: [string, number][] = [['4:5', 470], ['1:1', 376], ['16:9', 211]];
// Taster som vises nederst i fullskjerm. Lua sender navnene spilleren faktisk har valgt (cameraKeys).
type KeyNames = { shoot: string; flip: string; flash: string; rollLeft: string; rollRight: string; cursor: string; hide: string };
const KEY_DEFAULTS: KeyNames = { shoot: 'ENTER', flip: '↑', flash: 'E', rollLeft: 'Z', rollRight: 'C', cursor: 'ALT', hide: 'H' };

// Skjermens format i fullskjerm (bildet blir like bredt som skjermen).
const screenRatio = () => window.innerWidth / Math.max(1, window.innerHeight);
const ratioName = (r: number) => ([['16:9', 16 / 9], ['16:10', 1.6], ['21:9', 64 / 27], ['32:9', 32 / 9], ['4:3', 4 / 3], ['5:4', 1.25]] as [string, number][])
  .reduce((a, b) => (Math.abs(b[1] - r) < Math.abs(a[1] - r) ? b : a))[0];
// Én enhet = 1 px på en 1080p-skjerm, så fullskjermen ser lik ut på alle oppløsninger.
const useUnit = () => {
  const [u, setU] = useState(() => window.innerHeight / 1080);
  useEffect(() => {
    const fit = () => setU(window.innerHeight / 1080);
    window.addEventListener('resize', fit);
    return () => window.removeEventListener('resize', fit);
  }, []);
  return u;
};

export function Kamera() {
  const { photos, open, savePhoto, uploads, landscape, set } = useStore();
  const [flash, setFlash] = useState(false);
  const [grid, setGrid] = useState(true);
  const [bolt, setBolt] = useState(false);
  const [filter, setFilter] = useState(0);
  const [ratio, setRatio] = useState(0);
  const [hideUi, setHideUi] = useState(false);
  const [focusPing, setFocusPing] = useState(0);
  const [keys, setKeys] = useState<KeyNames>(KEY_DEFAULTS);
  const boltRef = useRef(bolt);
  boltRef.current = bolt;
  const shoot = async () => {
    const blob = await capture(boltRef.current);
    setFlash(true); setTimeout(() => setFlash(false), 160);
    savePhoto(blob);
  };
  const L = landscape;
  const aspect = L ? screenRatio() : 376 / RATIOS[ratio][1];
  const { canvasRef, live, capture } = useCamera(aspect, filter, (k) => {
    if (k === 'shoot') shoot();
    else if (k === 'flash') setBolt((b) => !b);
    else if (k === 'next' && !useStore.getState().landscape) setRatio((r) => (r + 1) % RATIOS.length);
    else if (k === 'prev' && !useStore.getState().landscape) setRatio((r) => (r + RATIOS.length - 1) % RATIOS.length);
    else if (k === 'hide') setHideUi((h) => !h);
    else if (k === 'focus') setFocusPing((n) => n + 1);
  }, L, L && filter === 0);
  useEffect(() => onNui('cameraKeys', (k: Partial<KeyNames>) => setKeys({ ...KEY_DEFAULTS, ...k })), []);
  useEffect(() => { if (!L) setHideUi(false); }, [L]);
  // Når kameraet lukkes, står telefonen oppreist igjen.
  useEffect(() => () => { if (useStore.getState().landscape) set({ landscape: false }); }, [set]);
  const last = photos[0];
  const finderH = RATIOS[ratio][1];

  // Liggende: telefonen skjules og kameraet tar hele skjermen. Spillet vises rett bak knappene; lerretet
  // (som tar selve bildet) synes bare når et filter er på.
  if (L) return (
    <div className="page" style={{ background: '#000' }}>
      {createPortal(
        <FullCamera canvasRef={canvasRef} live={live} filter={filter} grid={grid} bolt={bolt} flash={flash} hidden={hideUi} keys={keys} focusPing={focusPing}
          last={last?.src} uploads={uploads} onShoot={shoot} onBolt={() => setBolt(!bolt)} onFilter={() => setFilter((f) => (f + 1) % FILTERS.length)}
          onGrid={() => setGrid(!grid)} onPortrait={() => set({ landscape: false })} onGallery={() => { set({ landscape: false }); open('bilder'); }} />,
        document.body,
      )}
    </div>
  );

  return (
    <div className="page" style={{ background: '#000', color: '#fff' }}>
      <div className="row" style={{ position: 'absolute', top: 64, left: '50%', transform: 'translateX(-50%)', gap: 4, padding: 5, borderRadius: 24, background: 'rgba(28,30,33,.92)', zIndex: 3 }}>
        {([['Blits', I.faBolt, bolt, () => setBolt(!bolt)], ['Filter', I.faF, filter > 0, () => setFilter((f) => (f + 1) % FILTERS.length)], ['Rutenett', I.faTableCells, grid, () => setGrid(!grid)], ['Liggende', I.faMobileScreen, false, () => set({ landscape: true })]] as const).map(([l, ic, on, fn]) => (
          <button key={l} aria-label={l} className="center" onClick={fn} style={{ width: 36, height: 36, borderRadius: 18, background: on ? '#00b4c8' : 'transparent', color: on ? '#031417' : 'rgba(255,255,255,.75)' }}>
            <Icon i={ic} size={14} style={l === 'Liggende' ? { transform: 'rotate(90deg)' } : undefined} />
          </button>
        ))}
        <button aria-label="Format" className="center" onClick={() => setRatio((r) => (r + 1) % RATIOS.length)} style={{ width: 40, height: 36, fontSize: 11, fontWeight: 600, color: 'rgba(255,255,255,.85)' }}>{RATIOS[ratio][0]}</button>
      </div>
      {filter > 0 && <div style={{ position: 'absolute', top: 112, left: 0, right: 0, textAlign: 'center', fontSize: 12, fontWeight: 600, color: '#00b4c8', zIndex: 3 }}>{FILTERS[filter][0]}</div>}
      <div style={{ position: 'absolute', top: 150 + (470 - finderH) / 2, left: 0, right: 0, height: finderH, overflow: 'hidden', transition: 'height .25s, top .25s' }}>
        <Finder live={live} canvasRef={canvasRef} cssFilter={FILTERS[filter][1]} />
        {grid && <Grid />}
        <AnimatePresence>{flash && <motion.div initial={{ opacity: 1 }} animate={{ opacity: 0 }} exit={{ opacity: 0 }} style={{ position: 'absolute', inset: 0, background: '#fff' }} />}</AnimatePresence>
      </div>
      <div className="row" style={{ position: 'absolute', bottom: 0, left: 0, right: 0, height: 198, background: '#141517', justifyContent: 'center', gap: 46, paddingBottom: 40 }}>
        <button className="center" aria-label="Bilder" onClick={() => open('bilder')} style={{ width: 42, height: 42, borderRadius: 21, background: bgOf(last?.src) ?? '#2d3035' }}>
          {uploads > 0 ? <Spinner size={16} /> : !last && <Icon i={I.faImage} size={15} />}
        </button>
        <motion.button aria-label="Ta bilde" whileTap={{ scale: 0.9 }} onClick={shoot} style={{ width: 68, height: 68, borderRadius: 34, background: '#fff' }} />
        <button className="center" aria-label="Snu kamera" style={{ width: 42, height: 42, borderRadius: 21, background: '#2d3035' }} onClick={() => fetchNui('cameraFlip')}><Icon i={I.faRotate} size={15} /></button>
      </div>
    </div>
  );
}

// Mus med venstre eller høyre knapp, eller hjulet, markert.
const Mouse = ({ part, u }: { part: 'left' | 'right' | 'wheel'; u: number }) => (
  <svg width={15 * u} height={21 * u} viewBox="0 0 15 21" style={{ flex: 'none' }}>
    <rect x="1" y="1" width="13" height="19" rx="6.5" fill="none" stroke="#fff" strokeWidth="1.6" />
    {part === 'left' && <path d="M7.5 1.8 V9 H1.8 V7.5 A5.7 5.7 0 0 1 7.5 1.8 Z" fill="#fff" />}
    {part === 'right' && <path d="M7.5 1.8 V9 H13.2 V7.5 A5.7 5.7 0 0 0 7.5 1.8 Z" fill="#fff" />}
    {part !== 'wheel' && <line x1="7.5" y1="1.5" x2="7.5" y2="9" stroke="#fff" strokeWidth="1.2" />}
    {part !== 'wheel' && <line x1="1.5" y1="9" x2="13.5" y2="9" stroke="#fff" strokeWidth="1.2" />}
    {part === 'wheel' && <rect x="6" y="4" width="3" height="6" rx="1.5" fill="#fff" />}
  </svg>
);

function FullCamera(p: {
  canvasRef: React.RefObject<HTMLCanvasElement>; live: boolean; filter: number; grid: boolean; bolt: boolean; flash: boolean; hidden: boolean;
  keys: KeyNames; focusPing: number; last?: string; uploads: number;
  onShoot: () => void; onBolt: () => void; onFilter: () => void; onGrid: () => void; onPortrait: () => void; onGallery: () => void;
}) {
  const u = useUnit();
  const [ratio, setRatio] = useState(screenRatio);
  useEffect(() => { const fit = () => setRatio(screenRatio()); window.addEventListener('resize', fit); return () => window.removeEventListener('resize', fit); }, []);
  const shadow = '0 1px 2px rgba(0,0,0,.55), 0 0 6px rgba(0,0,0,.25)';
  const cap = (t: string) => (
    <span key={t} className="center" style={{ minWidth: 22 * u, height: 22 * u, padding: `0 ${6 * u}px`, borderRadius: 4 * u, background: '#fff', color: '#15171a', fontSize: 12 * u, fontWeight: 800, fontStyle: 'normal', flex: 'none' }}>{t}</span>
  );
  const hints: [React.ReactNode, string][] = [
    [<Mouse part="left" u={u} />, 'Ta bilde'],
    [<Mouse part="right" u={u} />, 'Fokus'],
    [<Mouse part="wheel" u={u} />, 'Zoom'],
    [cap(p.keys.flip), 'Snu'],
    [cap(p.keys.flash), 'Blits'],
    [<>{cap(p.keys.rollLeft)}<span style={{ margin: `0 ${3 * u}px` }}>+</span>{cap(p.keys.rollRight)}</>, 'Vipp'],
    [cap(p.keys.cursor), 'Peker'],
    [cap(p.keys.hide), 'Skjul'],
    [cap('ESC'), 'Tilbake'],
  ];
  const tool = (label: string, on: boolean, fn: () => void, child: React.ReactNode) => (
    <button key={label} aria-label={label} className="center" onClick={fn}
      style={{ width: 38 * u, height: 38 * u, borderRadius: 19 * u, background: on ? '#00b4c8' : 'transparent', color: on ? '#031417' : 'rgba(255,255,255,.85)', pointerEvents: 'auto' }}>{child}</button>
  );
  return (
    <div style={{ position: 'fixed', inset: 0, zIndex: 1000, color: '#fff', pointerEvents: 'none', fontFamily: 'inherit' }}>
      <div style={{ position: 'absolute', inset: 0, opacity: p.live ? (p.filter > 0 ? 1 : 0) : 1 }}>
        <Finder live={p.live} canvasRef={p.canvasRef} cssFilter={FILTERS[p.filter][1]} />
      </div>
      <AnimatePresence>{p.flash && <motion.div initial={{ opacity: 1 }} animate={{ opacity: 0 }} exit={{ opacity: 0 }} style={{ position: 'absolute', inset: 0, background: '#fff' }} />}</AnimatePresence>
      {!p.hidden && <>
        {p.grid && <Grid />}
        <AnimatePresence>
          {p.focusPing > 0 && (
            <motion.div key={p.focusPing} initial={{ opacity: 1, scale: 1.25 }} animate={{ opacity: [1, 1, 0], scale: 1 }} transition={{ duration: 0.9, times: [0, 0.6, 1] }}
              style={{ position: 'absolute', left: '50%', top: '50%', width: 64 * u, height: 64 * u, marginLeft: -32 * u, marginTop: -32 * u, border: `${1.5 * u}px solid #00b4c8`, borderRadius: 6 * u }} />
          )}
        </AnimatePresence>
        {p.filter > 0 && <div style={{ position: 'absolute', top: 30 * u, left: 0, right: 0, textAlign: 'center', fontSize: 14 * u, fontWeight: 700, color: '#00b4c8', textShadow: shadow }}>{FILTERS[p.filter][0]}</div>}
        <div className="col" style={{ position: 'absolute', left: 26 * u, top: '50%', transform: 'translateY(-50%)', gap: 4 * u, padding: 5 * u, borderRadius: 24 * u, background: 'rgba(22,24,27,.62)', alignItems: 'center' }}>
          {tool('Blits', p.bolt, p.onBolt, <Icon i={I.faBolt} size={14 * u} />)}
          {tool('Filter', p.filter > 0, p.onFilter, <Icon i={I.faF} size={13 * u} />)}
          {tool('Rutenett', p.grid, p.onGrid, <Icon i={I.faTableCells} size={14 * u} />)}
          {tool('Stående', false, p.onPortrait, <Icon i={I.faMobileScreen} size={15 * u} />)}
          <span style={{ height: 30 * u, display: 'flex', alignItems: 'center', fontSize: 11 * u, fontWeight: 700, color: 'rgba(255,255,255,.85)' }}>{ratioName(ratio)}</span>
        </div>
        <div className="col" style={{ position: 'absolute', right: 40 * u, top: '50%', transform: 'translateY(-50%)', gap: 30 * u, alignItems: 'center' }}>
          <button aria-label="Snu kamera" className="center" onClick={() => fetchNui('cameraFlip')} style={{ width: 40 * u, height: 40 * u, color: '#fff', pointerEvents: 'auto', filter: 'drop-shadow(0 1px 2px rgba(0,0,0,.5))' }}><Icon i={I.faRotate} size={22 * u} /></button>
          <motion.button aria-label="Ta bilde" whileTap={{ scale: 0.9 }} onClick={p.onShoot} style={{ width: 60 * u, height: 60 * u, borderRadius: 30 * u, background: '#fff', boxShadow: '0 2px 10px rgba(0,0,0,.35)', pointerEvents: 'auto' }} />
          <button aria-label="Bilder" className="center" onClick={p.onGallery}
            style={{ width: 36 * u, height: 36 * u, borderRadius: 8 * u, background: p.last ? bgOf(p.last) : 'transparent', border: p.last ? `${1.5 * u}px solid rgba(255,255,255,.85)` : 'none', color: '#fff', pointerEvents: 'auto', filter: p.last ? undefined : 'drop-shadow(0 1px 2px rgba(0,0,0,.5))' }}>
            {p.uploads > 0 ? <Spinner size={16 * u} /> : !p.last && <Icon i={I.faImages} size={20 * u} />}
          </button>
        </div>
        <div className="row" style={{ position: 'absolute', right: 40 * u, bottom: 30 * u, alignItems: 'center', gap: 0, fontSize: 15 * u, fontWeight: 800, fontStyle: 'italic', textTransform: 'uppercase', letterSpacing: '.02em', textShadow: shadow, whiteSpace: 'nowrap' }}>
          {hints.map(([key, label], i) => (
            <span key={label} className="row" style={{ alignItems: 'center' }}>
              {i > 0 && <span style={{ margin: `0 ${14 * u}px`, color: 'rgba(255,255,255,.45)', fontStyle: 'normal' }}>/</span>}
              <span className="row" style={{ alignItems: 'center', gap: 7 * u }}>{key}<span>{label}</span></span>
            </span>
          ))}
        </div>
      </>}
    </div>
  );
}
