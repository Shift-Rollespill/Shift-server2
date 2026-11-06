import { motion } from 'framer-motion';
import { useEffect, useRef, useState } from 'react';
import { threads as seed, type Contact, type Msg, type Thread } from '../data';
import { fetchNui, isBrowser, onNui } from '../nui';
import * as I from '../icons';
import { useStore } from '../store';
import { formatNumber } from '../bridge';
import { Avatar, Icon, PageTitle, Search, Sheet, SheetRow, SkeletonList, Spacer, SubTop, useLoading } from '../ui';
import { CameraSheet, PhotoPicker } from '../ui/camera';
import { SaveContactSheet, canSave } from '../ui/contact';

const initialsOf = (n: string) => n.split(' ').map((w) => w[0] ?? '').join('').slice(0, 2).toUpperCase();
const digits = (n: string) => n.replace(/\D/g, '');
const nice = (n: string) => (/^\d+$/.test(n) ? formatNumber(n) : n);
const ago = (ts: number) => {
  const d = new Date(ts * 1000);
  const now = new Date();
  if (d.toDateString() === now.toDateString()) return d.toLocaleTimeString('nb-NO', { hour: '2-digit', minute: '2-digit' });
  const y = new Date(now); y.setDate(now.getDate() - 1);
  return d.toDateString() === y.toDateString() ? 'I går' : d.toLocaleDateString('nb-NO', { day: 'numeric', month: 'short' });
};

// Slik serveren sender en melding (sett fra den som ser den).
type ServerMsg = { id: number; sender: string; mine: boolean; fromName?: string; kind: string; text?: string; photo?: string; location?: { label: string; x: number; y: number }; ad?: Msg['ad']; contact?: Msg['contact']; ts: number };
type ServerThread = { id: number; group: boolean; ts: number; unread: number; members: { number: string; name: string }[]; title: string; last?: ServerMsg };

const toMsg = (m: ServerMsg): Msg => ({
  id: m.id, from: m.mine ? 'me' : nice(m.fromName ?? m.sender), text: m.text ?? undefined, photo: m.photo ?? undefined,
  location: m.location?.label, loc: m.location ? { x: m.location.x, y: m.location.y } : undefined, ad: m.ad ?? undefined, contact: m.contact ?? undefined, time: ago(m.ts),
});
const toThread = (t: ServerThread): Thread => {
  const title = nice(t.title);
  return {
    id: t.id, title, initials: t.group ? 'G' : initialsOf(title), group: t.group, members: t.members.length + 1,
    memberList: t.members.map((m) => ({ ...m, name: nice(m.name) })), unread: t.unread, time: ago(t.ts), messages: t.last ? [toMsg(t.last)] : [],
  };
};

let tmpId = -1;

export default function Meldinger() {
  const { live, contacts, loadContacts, showToast } = useStore();
  const [threads, setThreads] = useState<Thread[]>(live ? [] : seed);
  const [fetched, setFetched] = useState(!live);
  const [openId, setOpenId] = useState<number | null>(null);
  const [composing, setComposing] = useState(false);
  const [typing, setTyping] = useState<string | null>(null);
  const [draft, setDraft] = useState('');
  const [q, setQ] = useState('');
  const delay = useLoading();
  const loading = delay || !fetched;
  const t = threads.find((x) => x.id === openId);
  const openRef = useRef<number | null>(null);
  openRef.current = openId;

  const load = () => fetchNui<ServerThread[]>('getThreads').then((r) => { setThreads((r || []).map(toThread)); setFetched(true); });

  // Fra Torget eller en kontakt: åpne (eller lag) samtalen, og legg ved annonsen hvis det er en.
  const takeIntent = (list: Thread[]) => {
    const intent = useStore.getState().msgIntent;
    if (!intent) return list;
    useStore.setState({ msgIntent: null });
    if (live && !intent.number) { showToast('Fant ikke nummeret'); return list; }
    const found = list.find((x) => !x.group && (live ? x.memberList?.[0]?.number === intent.number : x.title === intent.to));
    const th: Thread = found ?? { id: tmpId--, title: intent.to, initials: initialsOf(intent.to), unread: 0, time: 'nå', messages: [], draftTo: intent.number ? [intent.number] : undefined, memberList: intent.number ? [{ number: intent.number, name: intent.to }] : [] };
    setOpenId(th.id);
    if (intent.ad) {
      setDraft('Hei! Er den fortsatt til salgs?');
      setTimeout(() => send(th, { ad: intent.ad }), 0);
    }
    return found ? list : [th, ...list];
  };

  useEffect(() => {
    if (!live) {
      const next = takeIntent(seed);
      if (next !== seed) setThreads(next);
      return;
    }
    loadContacts();
    fetchNui<ServerThread[]>('getThreads').then((r) => { setThreads(takeIntent((r || []).map(toThread))); setFetched(true); });
    // Meldinger og «skriver …» kommer fra serveren mens appen er åpen.
    const offMsg = onNui('message', (d: { threadId: number; message: ServerMsg }) => {
      setThreads((list) => {
        const th = list.find((x) => x.id === d.threadId);
        if (!th) { load(); return list; }
        const open = openRef.current === d.threadId;
        if (open) fetchNui('markRead', { id: d.threadId });
        const next = { ...th, time: 'nå', unread: open ? 0 : th.unread + 1, messages: [...th.messages, toMsg(d.message)] };
        return [next, ...list.filter((x) => x.id !== d.threadId)];
      });
      setTyping(null);
    });
    let typingTimer: number | undefined;
    const offTyping = onNui('typing', (d: { threadId: number; name: string }) => {
      if (openRef.current !== d.threadId) return;
      setTyping(nice(d.name));
      window.clearTimeout(typingTimer);
      typingTimer = window.setTimeout(() => setTyping(null), 4000);
    });
    return () => { offMsg(); offTyping(); window.clearTimeout(typingTimer); };
  }, []); // eslint-disable-line react-hooks/exhaustive-deps

  const openThread = (th: Thread) => {
    setOpenId(th.id);
    setThreads((list) => list.map((y) => (y.id === th.id ? { ...y, unread: 0 } : y)));
    if (!live || th.id < 0) return;
    fetchNui<{ messages: ServerMsg[]; readUpTo: number } | false>('getThread', { id: th.id }).then((r) => {
      if (r) setThreads((list) => list.map((y) => (y.id === th.id ? { ...y, messages: r.messages.map(toMsg), readUpTo: r.readUpTo } : y)));
    });
  };

  const replace = (id: number, fn: (x: Thread) => Thread) => setThreads((list) => list.map((x) => (x.id === id ? fn(x) : x)));

  const send = (th: Thread, m: Omit<Msg, 'from'>) => {
    const local = tmpId--;
    replace(th.id, (x) => ({ ...x, time: 'nå', messages: [...x.messages, { ...m, id: local, from: 'me', location: m.location }] }));
    if (!live) {
      // Bare i nettleseren: den andre skriver og svarer, så skrive-boblen kan testes.
      if (!isBrowser) return;
      const who = th.group ? 'Jonas H.' : th.title;
      setTimeout(() => setTyping(who), 700);
      setTimeout(() => { setTyping(null); replace(th.id, (x) => ({ ...x, messages: [...x.messages, { from: who, text: 'Ok, ses der' }] })); }, 2600);
      return;
    }
    const kind = m.ad ? 'ad' : m.photo ? 'photo' : m.location ? 'location' : 'text';
    const target = th.id > 0 ? { threadId: th.id } : { to: th.draftTo ?? [] };
    fetchNui<{ threadId: number; message: ServerMsg } | false>('sendMessage', { ...target, kind, text: m.text, photo: m.photo, ad: m.ad }).then((r) => {
      if (!r) { showToast('Meldingen ble ikke sendt'); replace(th.id, (x) => ({ ...x, messages: x.messages.filter((y) => y.id !== local) })); return; }
      setThreads((list) => {
        // Ny samtale: den midlertidige får id-en fra serveren. Finnes den allerede (1:1), slås de sammen.
        const existing = th.id < 0 ? list.find((x) => x.id === r.threadId) : undefined;
        return list
          .filter((x) => !(existing && x.id === th.id))
          .map((x) => {
            if (x.id !== (existing ? r.threadId : th.id)) return x;
            const msgs = (existing ? [...x.messages] : x.messages.filter((y) => y.id !== local));
            return { ...x, id: r.threadId, draftTo: undefined, messages: [...msgs, toMsg(r.message)] };
          });
      });
      if (th.id < 0 && openRef.current === th.id) setOpenId(r.threadId);
    });
  };

  // Gruppe: de nye legges til. 1:1: en ny gruppe lages (den private samtalen blir som den var, og de
  // nye ser ikke det dere har skrevet før).
  const addPeople = async (th: Thread, picked: Contact[]) => {
    const names = picked.map((c) => c.name);
    const added = picked.map((c) => ({ number: digits(c.number), name: c.name }));
    if (th.group || !live || th.id < 0) {
      replace(th.id, (x) => ({
        ...x, group: true, initials: 'G', members: (x.members ?? 2) + picked.length,
        title: x.group ? x.title : [x.title, ...names].join(', '),
        memberList: [...(x.memberList ?? []), ...added],
        draftTo: x.draftTo ? [...x.draftTo, ...added.map((a) => a.number)] : undefined,
      }));
      if (live && th.id > 0) fetchNui('addToThread', { id: th.id, numbers: added.map((a) => a.number) });
      return;
    }
    const r = await fetchNui<{ threadId: number; new?: boolean } | false>('addToThread', { id: th.id, numbers: added.map((a) => a.number) });
    if (!r) return showToast('Kunne ikke legge til personer');
    const memberList = [...(th.memberList ?? []), ...added];
    setThreads((list) => [{
      id: r.threadId, title: [th.title, ...names].join(', '), initials: 'G', group: true, members: memberList.length + 1,
      unread: 0, time: 'nå', messages: [], memberList,
    }, ...list.filter((x) => x.id !== r.threadId)]);
    setOpenId(r.threadId);
    showToast('Ny gruppe laget');
  };

  if (composing) return <NewMessage contacts={contacts} onBack={() => setComposing(false)} onStart={(picked) => {
    setComposing(false);
    const numbers = picked.map((c) => digits(c.number));
    const existing = picked.length === 1 && threads.find((x) => !x.group && (live ? x.memberList?.[0]?.number === numbers[0] : x.title === picked[0].name));
    if (existing) return openThread(existing);
    const id = tmpId--;
    setThreads([{
      id, title: picked.map((c) => c.name).join(', '), initials: picked.length > 1 ? 'G' : initialsOf(picked[0].name), group: picked.length > 1,
      members: picked.length + 1, unread: 0, time: 'nå', messages: [], draftTo: numbers, memberList: picked.map((c, i) => ({ number: numbers[i], name: c.name })),
    }, ...threads]);
    setOpenId(id);
  }} />;
  if (t) return <ThreadView t={t} typing={typing} draft={draft} contacts={contacts} onBack={() => { setOpenId(null); setDraft(''); setTyping(null); }} onSend={(m) => send(t, m)} onAdd={(picked) => addPeople(t, picked)}
    onRename={(name) => replace(t.id, (x) => ({ ...x, title: name, initials: initialsOf(name), memberList: x.memberList?.map((m, i) => (i === 0 ? { ...m, name } : m)) }))} />;
  return (
    <div className="page">
      <div className="pad-top" />
      <PageTitle title="Meldinger" count={`${threads.length} samtaler`} onPlus={() => setComposing(true)} />
      <div style={{ padding: '0 16px 12px' }}><Search placeholder="Søk i meldinger" value={q} onChange={setQ} /></div>
      <div className="scroll col gap6" style={{ paddingBottom: 30 }}>
        {loading && <SkeletonList rows={6} />}
        {!loading && threads.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 30 }}>Ingen samtaler ennå</div>}
        {!loading && threads.filter((x) => x.title.toLowerCase().includes(q.toLowerCase())).map((x) => {
          const last = x.messages[x.messages.length - 1];
          const preview = !last ? 'Ny samtale' : last.contact ? `Kontakt: ${last.contact.name}` : last.ad ? `Annonse: ${last.ad.title}` : last.image || last.photo ? 'Bilde' : last.location ? 'Delte en posisjon' : (last.from === 'me' ? 'Du: ' : x.group ? `${last.from.split(' ')[0]}: ` : '') + last.text;
          return (
            <button key={x.id} className="list-card" onClick={() => openThread(x)}>
              {x.group ? <div className="avatar"><Icon i={I.faUsers} size={15} /></div> : <Avatar initials={x.initials} photo={contacts.find((c) => c.name === x.title)?.photo} />}
              <div className="col fill">
                <span className="t-name ellip">{x.title}{x.group ? ` (${x.members})` : ''}</span>
                <span className="t-small ellip" style={{ color: x.unread ? 'var(--tp)' : undefined }}>{preview}</span>
              </div>
              <div className="col gap6" style={{ alignItems: 'flex-end' }}>
                <span className="t-small" style={{ color: x.unread ? 'var(--acc)' : 'var(--tm)' }}>{x.time}</span>
                {x.unread > 0 && <span className="badge">{x.unread}</span>}
              </div>
            </button>
          );
        })}
      </div>
    </div>
  );
}

// Delt kontaktkort: mottakeren lagrer det med ett trykk (eller ser at det alt er lagret).
function ContactCard({ c, mine }: { c: { name: string; number: string }; mine: boolean }) {
  const { contacts, live, showToast } = useStore();
  const saved = contacts.some((x) => digits(x.number) === c.number);
  const save = async () => {
    if (live) {
      const id = await fetchNui<number | false>('saveContact', { name: c.name, number: c.number });
      if (!id) return showToast('Kunne ikke lagre kontakten');
      useStore.setState({ contacts: [...useStore.getState().contacts, { id, name: c.name, number: c.number, initials: initialsOf(c.name) }] });
    } else {
      useStore.setState({ contacts: [...contacts, { id: Date.now(), name: c.name, number: c.number, initials: initialsOf(c.name) }] });
    }
    showToast(`${c.name} er lagret`);
  };
  return (
    <div className="col gap8" style={{ width: 230, padding: '12px 14px', borderRadius: 16, background: 'var(--card)' }}>
      <div className="row gap10">
        <Avatar initials={initialsOf(c.name)} size={36} />
        <div className="col fill" style={{ minWidth: 0 }}><span className="t-btn ellip" style={{ fontSize: 14 }}>{c.name}</span><span className="t-small">{formatNumber(c.number)}</span></div>
      </div>
      {!mine && (saved
        ? <span className="t-small muted">Lagret i kontakter</span>
        : <button className="chip on" style={{ alignSelf: 'flex-start', fontWeight: 600 }} onClick={save}>Lagre kontakt</button>)}
    </div>
  );
}

const TypingBubble = () => (
  <motion.div initial={{ opacity: 0, y: 6 }} animate={{ opacity: 1, y: 0 }} className="row" style={{ gap: 5, alignSelf: 'flex-start', padding: '14px 16px', borderRadius: 18, borderBottomLeftRadius: 4, background: 'var(--card)' }}>
    {[0, 1, 2].map((i) => (
      <motion.span key={i} animate={{ opacity: [0.35, 1, 0.35], y: [0, -2, 0] }} transition={{ duration: 1, repeat: Infinity, delay: i * 0.18 }}
        style={{ width: 8, height: 8, borderRadius: 4, background: 'var(--ts)' }} />
    ))}
  </motion.div>
);

function ThreadView({ t, typing, draft, contacts, onBack, onSend, onAdd, onRename }: { t: Thread; typing: string | null; draft: string; contacts: Contact[]; onBack: () => void; onSend: (m: Omit<Msg, 'from'>) => void; onAdd: (picked: Contact[]) => void; onRename: (name: string) => void }) {
  const [saving, setSaving] = useState(false);
  const [text, setText] = useState(draft);
  const [attach, setAttach] = useState(false);
  const [camera, setCamera] = useState(false);
  const [picking, setPicking] = useState(false);
  const [adding, setAdding] = useState(false);
  const [picked, setPicked] = useState<number[]>([]);
  const [q, setQ] = useState('');
  const end = useRef<HTMLDivElement>(null);
  const lastTyping = useRef(0);
  const { startCall, showToast, live } = useStore();
  useEffect(() => { end.current?.scrollIntoView({ behavior: 'smooth' }); }, [t.messages.length, typing]);
  const send = () => { if (text.trim()) { onSend({ text: text.trim() }); setText(''); } };
  const onType = (v: string) => {
    setText(v);
    if (live && t.id > 0 && v && Date.now() - lastTyping.current > 3000) { lastTyping.current = Date.now(); fetchNui('typing', { id: t.id }); }
  };
  const memberNumbers = (t.memberList ?? []).map((m) => m.number);
  const memberNames = live ? (t.memberList ?? []).map((m) => m.name) : (t.group ? ['Amir K.', 'Jonas H.', 'Mia Berg', 'Emma V.'] : [t.title]);
  const inThread = (c: Contact) => (live ? memberNumbers.includes(digits(c.number)) : (t.group ? t.title.split(', ') : [t.title]).includes(c.name));
  const candidates = contacts.filter((c) => !inThread(c) && c.name.toLowerCase().includes(q.toLowerCase()));
  const solo = !t.group ? contacts.find((c) => (live ? digits(c.number) === memberNumbers[0] : c.name === t.title)) : undefined;
  const lastMine = [...t.messages].reverse().find((m) => m.from === 'me');
  const read = !live || (lastMine?.id !== undefined && lastMine.id > 0 && (t.readUpTo ?? 0) >= lastMine.id);
  return (
    <div className="page">
      <Spacer h={50} />
      <SubTop title={t.title} sub={t.group ? `${t.members} medlemmer` : formatNumber(solo?.number ?? memberNumbers[0] ?? '')}
        onBack={onBack}
        avatar={t.group ? <div className="avatar" style={{ width: 36, height: 36 }}><Icon i={I.faUsers} size={13} /></div> : <Avatar initials={t.initials} size={36} photo={solo?.photo} />}
        right={
          <div className="row gap8">
            <button aria-label="Legg til personer" className="back" onClick={() => { setPicked([]); setQ(''); setAdding(true); }}><Icon i={I.faUserPlus} /></button>
            <button aria-label="Ring" className="back" onClick={() => startCall(memberNames, live ? memberNumbers : undefined)}><Icon i={I.faPhone} /></button>
          </div>
        } />
      {/* Ukjent nummer i en 1:1-samtale: lagre det rett herfra. */}
      {!t.group && !solo && canSave(memberNumbers[0]) && (
        <div className="row gap10" style={{ margin: '8px 16px 0', padding: '10px 14px', borderRadius: 12, background: 'var(--card)', flex: 'none' }}>
          <Icon i={I.faUserPlus} size={14} color="var(--ts)" />
          <span className="t-small fill">Ikke i kontaktene dine</span>
          <button className="chip on" style={{ fontWeight: 600 }} onClick={() => setSaving(true)}>Lagre</button>
        </div>
      )}
      <div className="scroll col gap8" style={{ paddingTop: 12 }}>
        {t.messages[0]?.time && <span className="t-small muted" style={{ alignSelf: 'center' }}>{t.messages[0].time}</span>}
        {t.messages.map((m, i) => {
          const mine = m.from === 'me';
          return (
            <div key={m.id ?? i} className="row" style={{ justifyContent: mine ? 'flex-end' : 'flex-start' }}>
              {m.contact ? (
                <ContactCard c={m.contact} mine={mine} />
              ) : m.ad ? (
                <div className="col" style={{ width: 230, borderRadius: 16, overflow: 'hidden', background: 'var(--card)' }}>
                  <div className="center" style={{ height: 120, background: 'var(--raised)', color: 'var(--tm)' }}><Icon i={I.faCarSide} size={34} /></div>
                  <div className="col" style={{ padding: '10px 12px' }}>
                    <span style={{ fontSize: 15, fontWeight: 700, color: '#f07a2e' }}>{m.ad.price}</span>
                    <span className="t-body">{m.ad.title}</span>
                    <span className="t-small muted">{m.ad.place}</span>
                  </div>
                </div>
              ) : m.image || m.photo ? (
                <div style={{ width: 200, height: 130, borderRadius: 16, borderBottomLeftRadius: mine ? 16 : 4, borderBottomRightRadius: mine ? 4 : 16, background: m.photo && !m.photo.startsWith('http') ? m.photo : m.photo ? `url(${m.photo}) center/cover` : 'linear-gradient(180deg,#ff9e5e,#2b2560)' }} />
              ) : m.location ? (
                <div className="row gap10" role="button" onClick={() => { fetchNui('setWaypoint', m.loc ?? {}); showToast('GPS satt'); }} style={{ background: 'var(--card)', borderRadius: 16, borderBottomLeftRadius: mine ? 16 : 4, borderBottomRightRadius: mine ? 4 : 16, padding: '10px 12px', cursor: 'pointer' }}>
                  <div className="avatar" style={{ width: 32, height: 32 }}><Icon i={I.faLocationDot} size={14} color="var(--acc)" /></div>
                  <div className="col"><span className="t-btn" style={{ fontSize: 14 }}>{m.location}</span><span className="t-small">Delt posisjon</span></div>
                </div>
              ) : (
                <div className="col gap4" style={{ maxWidth: 260, padding: '9px 14px', borderRadius: 16, borderBottomRightRadius: mine ? 4 : 16, borderBottomLeftRadius: mine ? 16 : 4, background: mine ? 'var(--acc)' : 'var(--card)', color: mine ? 'var(--on)' : 'var(--tp)' }}>
                  {t.group && !mine && <span style={{ fontSize: 12, fontWeight: 500, color: 'var(--acc)' }}>{m.from}</span>}
                  <span className="t-body">{m.text}</span>
                </div>
              )}
            </div>
          );
        })}
        {typing && <TypingBubble />}
        {!typing && t.messages[t.messages.length - 1]?.from === 'me' && (
          <span className="row gap4 t-small muted" style={{ alignSelf: 'flex-end' }}>
            {read ? <><Icon i={I.faCheckDouble} size={11} color="var(--acc)" />Lest</> : <><Icon i={I.faCheck} size={11} />Levert</>}
          </span>
        )}
        <div ref={end} />
      </div>
      <div className="row gap8" style={{ padding: '8px 16px 44px' }}>
        <button aria-label="Vedlegg" className="center" onClick={() => setAttach(true)} style={{ width: 40, height: 40, borderRadius: 20, background: 'var(--card)' }}><Icon i={I.faPlus} size={15} /></button>
        <input className="field fill" style={{ height: 40, background: 'var(--card)', border: 'none' }} placeholder="Skriv en melding" value={text} onChange={(e) => onType(e.target.value)} onKeyDown={(e) => e.key === 'Enter' && send()} />
        <button aria-label="Send" className="center" onClick={send} style={{ width: 40, height: 40, borderRadius: 20, background: 'var(--acc)', color: 'var(--on)' }}><Icon i={I.faPaperPlane} size={15} /></button>
      </div>
      <Sheet open={attach} title="Legg ved" onClose={() => setAttach(false)}>
        <SheetRow icon={I.faImage} title="Bilde" onClick={() => { setAttach(false); setTimeout(() => setPicking(true), 200); }} />
        <SheetRow icon={I.faCamera} title="Ta bilde" onClick={() => { setAttach(false); setTimeout(() => setCamera(true), 200); }} />
        <SheetRow icon={I.faLocationDot} title="Del posisjon" onClick={() => { onSend({ location: live ? 'Min posisjon' : 'Karl Johans gate' }); setAttach(false); }} />
      </Sheet>
      <Sheet open={adding} title="Legg til personer" onClose={() => setAdding(false)}>
        <div style={{ width: '100%' }}><Search placeholder="Søk i kontakter" value={q} onChange={setQ} /></div>
        {candidates.slice(0, 5).map((c) => {
          const on = picked.includes(c.id);
          return (
            <button key={c.id} className="sheet-row" onClick={() => setPicked((p) => (p.includes(c.id) ? p.filter((x) => x !== c.id) : [...p, c.id]))}>
              <Avatar initials={c.initials} photo={c.photo} size={36} />
              <div className="col fill"><span className="t-btn">{c.name}</span><span className="t-small">{formatNumber(c.number)}</span></div>
              <span className="center" style={{ width: 24, height: 24, borderRadius: 12, background: on ? 'var(--acc)' : 'transparent', boxShadow: on ? 'none' : 'inset 0 0 0 1.5px var(--tm)', color: 'var(--on)' }}>{on && <Icon i={I.faCheck} size={11} />}</span>
            </button>
          );
        })}
        <button className="btn primary" style={{ opacity: picked.length ? 1 : 0.4 }} onClick={() => { if (!picked.length) return; onAdd(contacts.filter((c) => picked.includes(c.id))); setAdding(false); }}>
          {picked.length ? `Legg til ${picked.length}` : 'Legg til'}
        </button>
      </Sheet>
      <SaveContactSheet open={saving} number={memberNumbers[0] ?? ''} onClose={() => setSaving(false)} onSaved={onRename} />
      <CameraSheet open={camera} onClose={() => setCamera(false)} onShot={(photo) => onSend({ photo })} />
      <PhotoPicker open={picking} title="Send bilde" onClose={() => setPicking(false)} onPick={(photo) => onSend({ photo })} />
    </div>
  );
}

function NewMessage({ contacts, onBack, onStart }: { contacts: Contact[]; onBack: () => void; onStart: (picked: Contact[]) => void }) {
  const [picked, setPicked] = useState<Contact[]>([]);
  const [q, setQ] = useState('');
  const typedNumber = digits(q);
  // Et nummer som ikke er lagret kan også brukes: skriv det inn og trykk på det.
  const adHoc: Contact | null = typedNumber.length >= 8 && !contacts.some((c) => digits(c.number) === typedNumber)
    ? { id: -Number(typedNumber), name: formatNumber(typedNumber), number: typedNumber, initials: '#' } : null;
  const pick = (c: Contact) => { setPicked([...picked, c]); setQ(''); };
  return (
    <div className="page">
      <Spacer h={50} />
      <div className="row" style={{ height: 48, padding: '0 18px', justifyContent: 'space-between' }}>
        <button className="sec" onClick={onBack}>Avbryt</button>
        <span className="t-btn">Ny melding</span>
        <button style={{ color: picked.length ? 'var(--acc)' : 'var(--tm)', fontWeight: 600 }} onClick={() => picked.length && onStart(picked)}>Start</button>
      </div>
      <div className="row gap8 card" style={{ margin: '8px 16px', minHeight: 46, padding: '6px 14px', flexWrap: 'wrap' }}>
        <span className="t-name sec">Til:</span>
        {picked.map((c) => (
          <button key={c.id} className="row gap6 chip on" style={{ padding: '4px 10px' }} onClick={() => setPicked(picked.filter((x) => x.id !== c.id))}>{c.name}<Icon i={I.faXmark} size={9} /></button>
        ))}
        <input className="fill" style={{ minWidth: 100, fontSize: 14 }} placeholder="Navn eller nummer" value={q} onChange={(e) => setQ(e.target.value)} />
      </div>
      <div className="t-label" style={{ padding: '8px 18px' }}>Forslag</div>
      <div className="scroll col gap6">
        {adHoc && (
          <button className="list-card" onClick={() => pick(adHoc)}>
            <Avatar initials="#" />
            <div className="col fill"><span className="t-name">{adHoc.name}</span><span className="t-small">Send til dette nummeret</span></div>
          </button>
        )}
        {contacts.filter((c) => !picked.some((p) => p.id === c.id) && (c.name.toLowerCase().includes(q.toLowerCase()) || (typedNumber && digits(c.number).includes(typedNumber)))).map((c) => (
          <button key={c.id} className="list-card" onClick={() => pick(c)}>
            <Avatar initials={c.initials} photo={c.photo} />
            <div className="col fill"><span className="t-name">{c.name}</span><span className="t-small">{formatNumber(c.number)}</span></div>
          </button>
        ))}
      </div>
    </div>
  );
}
