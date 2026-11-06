import { useCallback, useEffect, useMemo, useState } from 'react';
import { formatNumber } from '../bridge';
import { contacts, formatKr, invoices as seedInv, kr, me, transactions, type Tx } from '../data';
import * as I from '../icons';
import { fetchNui } from '../nui';
import { useStore } from '../store';
import { Avatar, Icon, Search, Sheet, SkeletonList, useLoading } from '../ui';

// Innsiden av appen følger banken til spilleren. Kun Fleeca er i bruk nå; Maze Bank kommer senere.
const BANKS = {
  fleeca: { name: 'FLEECA', brand: '#2F9E44', card: ['#1E7A3A', '#0E4220'], pos: '#4CC968' },
  maze: { name: 'MAZE BANK', brand: '#D3262E', card: ['#B81E25', '#5C0A0E'], pos: '#1E9E4A' },
} as const;
type Tab = 'hjem' | 'overfor' | 'faktura' | 'historikk' | 'profil';
type Inv = { id: number; from: string; nr: string; note: string; amount: number; fee: number; due: string; urgent: boolean; company: boolean };
type Sent = { id: number; to: string; amount: number; note: string; status: string };
type Recipient = { id: string; name: string; sub: string; initials: string; photo?: string };
type Result = { ok: boolean; msg?: string; fee?: number; balance?: number };
type Init = { name: string; balance: number; canCompany: boolean; jobLabel?: string; company?: { label: string; balance: number } };

// I spillet kommer alt fra telefonens egen bank (shift_telefon:bank*). Serveren finner selv ut hvem du er.
const bankCall = async <T,>(name: string, data: unknown = {}): Promise<T | null> => {
  try {
    const res = await fetchNui<T | false>(name, data);
    return res === false ? null : res;
  } catch {
    return null;
  }
};

const MONTHS = ['Januar', 'Februar', 'Mars', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Desember'];
const dayLabel = (d: Date) => {
  const today = new Date();
  const y = new Date(); y.setDate(today.getDate() - 1);
  if (d.toDateString() === today.toDateString()) return 'I dag';
  if (d.toDateString() === y.toDateString()) return 'I går';
  return d.toLocaleDateString('nb-NO', { day: 'numeric', month: 'long' });
};
const initialsOf = (n: string) => n.split(' ').map((w) => w[0] ?? '').join('').slice(0, 2).toUpperCase();

type ServerTx = { id: number; kind: string; amount: number; other?: string; desc?: string; ts: number };
const ICONS: Record<string, Tx['icon']> = { in: 'in', recv: 'in', out: 'out', send: 'out', card: 'card', invoice: 'invoice' };
const DESC: Record<string, string> = { recv: 'Overføring inn', send: 'Overføring ut', card: 'Kortbetaling', invoice: 'Faktura', in: 'Inn på konto', out: 'Ut fra konto' };
const toTx = (t: ServerTx): Tx => {
  const d = new Date(t.ts * 1000);
  return {
    name: t.other || (t.amount > 0 ? 'Innbetaling' : 'Betaling'),
    desc: t.desc || DESC[t.kind] || '',
    amount: t.amount,
    time: d.toLocaleTimeString('nb-NO', { hour: '2-digit', minute: '2-digit' }),
    day: dayLabel(d),
    month: MONTHS[d.getMonth()],
    icon: ICONS[t.kind] ?? (t.amount > 0 ? 'in' : 'out'),
  };
};

type ServerInv = { id: number; from: string; to: string; company: boolean; amount: number; fee: number; note: string; due: number; status: string };
const toInv = (v: ServerInv): Inv => {
  let due = 'Ingen forfallsdato';
  let urgent = false;
  if (v.due) {
    const days = Math.ceil((v.due * 1000 - Date.now()) / 86400000);
    due = days < 0 ? `Forfalt for ${-days} ${-days === 1 ? 'dag' : 'dager'} siden` : days === 0 ? 'Forfaller i dag' : days === 1 ? 'Forfaller i morgen' : `Forfaller om ${days} dager`;
    urgent = days <= 1;
  }
  return { id: v.id, from: v.from, nr: `Faktura #${v.id}`, note: v.note, amount: v.amount, fee: v.fee ?? 0, due, urgent, company: v.company };
};
const DEMO_SENT: Sent[] = [{ id: 7, to: 'Mia Berg', amount: 450, note: 'Pizza', status: 'paid' }, { id: 9, to: 'Jonas Haugen', amount: 1200, note: 'Billett', status: 'pending' }];

export default function Mobilbank() {
  const bank = BANKS.fleeca;
  const { live, showToast } = useStore();
  const demoLoading = useLoading(500);
  const [loaded, setLoaded] = useState(!live);
  const [tab, setTab] = useState<Tab>('hjem');
  const [init, setInit] = useState<Init>({ name: me.name, balance: 48250, canCompany: true, jobLabel: 'Oslo Bilpleie' });
  const [txs, setTxs] = useState<Tx[]>(live ? [] : transactions);
  const [invs, setInvs] = useState<Inv[]>(live ? [] : seedInv.map((v, i) => ({ id: i + 1, fee: 0, company: i === 0, ...v })));
  const [sent, setSent] = useState<Sent[]>(live ? [] : DEMO_SENT);

  const reload = useCallback(async () => {
    if (!live) return;
    const [i, txRows, invRows] = await Promise.all([
      bankCall<Init>('bankInit'),
      bankCall<ServerTx[]>('bankTx'),
      bankCall<{ received: ServerInv[]; sent: ServerInv[] }>('bankInvoices'),
    ]);
    if (i) setInit(i);
    setTxs((txRows ?? []).map(toTx));
    setInvs((invRows?.received ?? []).map(toInv));
    setSent((invRows?.sent ?? []).map((v) => ({ id: v.id, to: v.to, amount: v.amount, note: v.note, status: v.status })));
    setLoaded(true);
  }, [live]);
  useEffect(() => { reload(); }, [reload]);
  const setBalance = (fn: (b: number) => number) => setInit((v) => ({ ...v, balance: fn(v.balance) }));
  const month = MONTHS[new Date().getMonth()];

  const send = async (to: Recipient, amount: number, msg: string): Promise<Result> => {
    if (!live) {
      setBalance((b) => b - amount);
      setTxs((list) => [{ name: to.name, desc: msg || 'Overføring ut', amount: -amount, time: 'nå', day: 'I dag', month, icon: 'out' }, ...list]);
      return { ok: true };
    }
    const res = await bankCall<Result>('bankSend', { to: to.id, amount, msg });
    if (res?.ok) reload();
    return res ?? { ok: false, msg: 'Banken svarer ikke' };
  };

  const pay = async (id: number): Promise<boolean> => {
    const inv = invs.find((v) => v.id === id);
    if (!inv) return false;
    if (!live) {
      setBalance((b) => b - inv.amount - inv.fee);
      setTxs((list) => [{ name: inv.from, desc: inv.nr, amount: -inv.amount - inv.fee, time: 'nå', day: 'I dag', month, icon: 'invoice' }, ...list]);
      setInvs((list) => list.filter((v) => v.id !== id));
      return true;
    }
    const res = await bankCall<Result>('bankPay', { id });
    if (!res?.ok) { showToast(res?.msg ?? 'Kunne ikke betale fakturaen'); return false; }
    if (res.fee) showToast(`Betalt med ${kr(res.fee)} i forsinkelsesgebyr`);
    setInvs((list) => list.filter((v) => v.id !== id));
    reload();
    return true;
  };

  const decline = async (id: number) => {
    if (live) {
      const res = await bankCall<Result>('bankDecline', { id });
      if (!res?.ok) { showToast(res?.msg ?? 'Kunne ikke avvise'); return; }
    }
    setInvs((list) => list.filter((v) => v.id !== id));
    showToast('Forespørselen er avvist');
  };

  const createInvoice = async (d: { to: Recipient; amount: number; desc: string; company: boolean; days: number }): Promise<Result> => {
    if (!live) {
      setSent((list) => [{ id: Date.now(), to: d.to.name, amount: d.amount, note: d.desc, status: 'pending' }, ...list]);
      return { ok: true };
    }
    const res = await bankCall<Result>('bankInvoice', { to: d.to.id, amount: d.amount, desc: d.desc, company: d.company, days: d.days });
    if (res?.ok) reload();
    return res ?? { ok: false, msg: 'Banken svarer ikke' };
  };

  const cancel = async (id: number) => {
    if (live) {
      const res = await bankCall<Result>('bankCancel', { id });
      if (!res?.ok) { showToast(res?.msg ?? 'Kunne ikke trekke tilbake'); return; }
    }
    setSent((list) => list.map((v) => (v.id === id ? { ...v, status: 'cancelled' } : v)));
  };

  const loading = live ? !loaded : demoLoading;
  return (
    <div className="page" style={{ ['--app' as string]: bank.brand, ['--app-on' as string]: '#fff' }}>
      <div className="row" style={{ flex: 'none', height: 112, background: bank.brand, alignItems: 'flex-end', padding: '0 16px 16px' }}>
        <span className="row gap8" style={{ background: '#fff', color: bank.brand, borderRadius: 18, padding: '7px 14px', fontWeight: 800, fontStyle: 'italic', fontSize: 15 }}>
          <Icon i={I.faBuildingColumns} size={13} />{bank.name}
        </span>
      </div>
      <div className="scroll" style={{ paddingTop: 18 }}>
        {loading ? <SkeletonList rows={5} /> : <>
          {tab === 'hjem' && <HomeTab bank={bank} name={init.name} balance={init.balance} txs={txs} go={setTab} unpaid={invs.length} />}
          {tab === 'overfor' && <Transfer balance={init.balance} onSend={send} />}
          {tab === 'faktura' && <Invoices invs={invs} sent={sent} init={init} onPay={pay} onDecline={decline} onCreate={createInvoice} onCancel={cancel} />}
          {tab === 'historikk' && <History txs={txs} pos={bank.pos} />}
          {tab === 'profil' && <ProfileTab name={init.name} company={init.company ?? null} />}
        </>}
      </div>
      <div className="row" style={{ height: 64, borderTop: '1px solid var(--line)', justifyContent: 'center', gap: 22, marginBottom: 28, flex: 'none' }}>
        {([['hjem', I.faHouse], ['overfor', I.faArrowRightArrowLeft], ['faktura', I.faReceipt], ['historikk', I.faClockRotateLeft], ['profil', I.faUser]] as const).map(([k, ic]) => (
          <button key={k} onClick={() => setTab(k)} className="center" style={{ width: 40, height: 40, borderRadius: 20, background: tab === k ? bank.brand : 'transparent', color: tab === k ? '#fff' : 'var(--tm)' }}><Icon i={ic} size={17} /></button>
        ))}
      </div>
    </div>
  );
}

// Fire siffer på kortet som følger personen (samme hver gang), ikke et ekte kortnummer.
const cardDigits = (name: string) => String([...name].reduce((a, c) => (a * 31 + c.charCodeAt(0)) % 10000, 7)).padStart(4, '0');

function HomeTab({ bank, name, balance, txs, go, unpaid }: { bank: (typeof BANKS)['fleeca']; name: string; balance: number; txs: Tx[]; go: (t: Tab) => void; unpaid: number }) {
  return (
    <>
      <div style={{ position: 'relative', height: 200, borderRadius: 18, overflow: 'hidden', color: '#fff', padding: 20, background: `linear-gradient(135deg, ${bank.card[0]}, ${bank.card[1]})`, boxShadow: '0 10px 24px -6px rgba(0,0,0,.35)' }}>
        <div style={{ position: 'absolute', width: 420, height: 260, left: 90, top: -40, borderRadius: '50%', border: '26px solid rgba(255,255,255,.10)' }} />
        <div style={{ position: 'absolute', width: 420, height: 260, left: 130, top: -10, borderRadius: '50%', border: '14px solid rgba(255,255,255,.06)' }} />
        <div className="row" style={{ position: 'relative', justifyContent: 'space-between' }}>
          <span className="row gap6" style={{ fontWeight: 800, fontStyle: 'italic', fontSize: 14 }}><Icon i={I.faBuildingColumns} size={13} />{bank.name}</span>
          <span style={{ width: 40, height: 30, borderRadius: 6, background: 'linear-gradient(135deg,#f2f2f2,#c0c2c6)' }} />
        </div>
        <div style={{ position: 'relative', fontSize: 12, opacity: 0.75, marginTop: 14 }}>Saldo</div>
        <div style={{ position: 'relative', fontSize: 28, fontWeight: 700 }}>{kr(balance)}</div>
        <div style={{ position: 'relative', fontSize: 15, fontWeight: 600, letterSpacing: 1, marginTop: 10 }}>****&nbsp;&nbsp;&nbsp;****&nbsp;&nbsp;&nbsp;****&nbsp;&nbsp;&nbsp;{cardDigits(name)}</div>
        <div className="row" style={{ position: 'relative', justifyContent: 'space-between', alignItems: 'flex-end', marginTop: 4 }}>
          <div className="col"><span style={{ fontSize: 10, opacity: 0.75 }}>UTLØPER 08/29</span><span style={{ fontSize: 14, fontWeight: 500 }}>{name}</span></div>
          <span style={{ fontWeight: 700, opacity: 0.9 }}>DEBIT</span>
        </div>
      </div>
      <div className="row gap8" style={{ marginTop: 14 }}>
        {([['Overfør', I.faArrowRightArrowLeft, 'overfor'], ['Fakturaer', I.faFileInvoice, 'faktura'], ['Historikk', I.faClockRotateLeft, 'historikk']] as const).map(([l, ic, t]) => (
          <button key={l} onClick={() => go(t)} className="col center gap6 card" style={{ flex: 1, height: 70, position: 'relative', fontSize: 11, fontWeight: 500 }}>
            <Icon i={ic} size={18} color="var(--app)" />{l}
            {l === 'Fakturaer' && unpaid > 0 && <span className="badge" style={{ position: 'absolute', top: 6, right: 8, background: 'var(--danger)', color: '#fff' }}>{unpaid}</span>}
          </button>
        ))}
      </div>
      <div className="row" style={{ justifyContent: 'space-between', margin: '20px 2px 10px' }}>
        <span style={{ fontSize: 17, fontWeight: 600 }}>Siste transaksjoner</span>
        <button style={{ color: 'var(--app)', fontSize: 13, fontWeight: 600 }} onClick={() => go('historikk')}>Se alle</button>
      </div>
      <div className="col gap6">{txs.slice(0, 3).map((t, i) => <TxRow key={i} t={t} pos={bank.pos} />)}</div>
      {txs.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 10 }}>Ingen transaksjoner ennå</div>}
    </>
  );
}

const TxRow = ({ t, pos }: { t: Tx; pos: string }) => (
  <div className="list-card" style={{ padding: '10px 12px', borderRadius: 10 }}>
    <div className="icon-box" style={{ width: 38, height: 38 }}><Icon i={{ in: I.faArrowDown, out: I.faArrowUp, card: I.faCreditCard, invoice: I.faReceipt }[t.icon]} /></div>
    <div className="col fill" style={{ minWidth: 0 }}><span className="t-btn ellip" style={{ fontSize: 14 }}>{t.name}</span><span className="t-small ellip">{t.desc}</span></div>
    <div className="col" style={{ alignItems: 'flex-end' }}><span className="t-btn" style={{ fontSize: 14, color: t.amount > 0 ? pos : undefined }}>{formatKr(t.amount)}</span><span className="t-small muted" style={{ fontSize: 11 }}>{t.time}</span></div>
  </div>
);

/** Velg mottaker: søk i banken på navn eller telefonnummer (minst to tegn). */
function RecipientSheet({ open, onClose, onPick }: { open: boolean; onClose: () => void; onPick: (r: Recipient) => void }) {
  const live = useStore((s) => s.live);
  const demo: Recipient[] = useMemo(() => contacts.slice(0, 6).map((c) => ({ id: String(c.id), name: c.name, sub: c.number, initials: c.initials, photo: c.photo })), []);
  const [q, setQ] = useState('');
  const [found, setFound] = useState<Recipient[]>([]);
  useEffect(() => {
    if (!live) { setFound(demo.filter((r) => r.name.toLowerCase().includes(q.toLowerCase()))); return; }
    if (q.trim().length < 2) { setFound([]); return; }
    const t = setTimeout(async () => {
      const rows = await bankCall<{ id: string; name: string; phone: string }[]>('bankSearch', { query: q.trim() });
      setFound((rows ?? []).map((r) => ({ id: r.id, name: r.name, sub: r.phone ? formatNumber(r.phone) : 'Kunde i banken', initials: initialsOf(r.name) })));
    }, 300);
    return () => clearTimeout(t);
  }, [q, live, demo]);
  return (
    <Sheet open={open} title="Velg mottaker" onClose={onClose}>
      <div style={{ width: '100%' }}><Search placeholder="Navn eller telefonnummer" value={q} onChange={setQ} /></div>
      {found.map((c) => (
        <button key={c.id} className="sheet-row" onClick={() => { onPick(c); setQ(''); }}>
          <Avatar initials={c.initials} photo={c.photo} size={32} /><div className="col fill"><span className="t-btn">{c.name}</span><span className="t-small">{c.sub}</span></div>
        </button>
      ))}
      {live && q.trim().length >= 2 && found.length === 0 && <div className="t-small" style={{ padding: '10px 0' }}>Fant ingen</div>}
    </Sheet>
  );
}

const ToCard = ({ to, onClick }: { to: Recipient | null; onClick: () => void }) => (
  <button className="card row gap10" style={{ padding: '12px 14px', textAlign: 'left' }} onClick={onClick}>
    <div className="col fill">
      <span className="t-small">Til</span>
      {to ? (
        <span className="row gap10" style={{ marginTop: 4 }}><Avatar initials={to.initials} photo={to.photo} size={32} /><span className="col"><span className="t-btn">{to.name}</span><span className="t-small">{to.sub}</span></span></span>
      ) : <span className="t-btn" style={{ marginTop: 4, color: 'var(--ts)' }}>Velg mottaker</span>}
    </div>
    <Icon i={I.faChevronDown} size={11} color="var(--tm)" />
  </button>
);

const AmountInput = ({ amount, setAmount }: { amount: string; setAmount: (v: string) => void }) => {
  const n = parseInt(amount || '0');
  return (
    <>
      <div className="row center" style={{ marginTop: 12, gap: 6 }}>
        <input inputMode="numeric" placeholder="0" value={amount} onChange={(e) => setAmount(e.target.value.replace(/\D/g, '').slice(0, 7))}
          style={{ fontSize: 44, fontWeight: 700, textAlign: 'center', width: `${Math.max(1, amount.length) * 30 + 10}px`, caretColor: 'var(--app)' }} />
      </div>
      <div className="row center gap8">
        {[100, 500, 1000, 5000].map((v) => <button key={v} className={`chip white${n === v ? ' on' : ''}`} onClick={() => setAmount(String(v))}>{kr(v)}</button>)}
      </div>
    </>
  );
};

function Transfer({ balance, onSend }: { balance: number; onSend: (to: Recipient, amount: number, msg: string) => Promise<Result> }) {
  const live = useStore((s) => s.live);
  const [to, setTo] = useState<Recipient | null>(live ? null : { id: '6', name: contacts[5]?.name ?? 'Mia Berg', sub: contacts[5]?.number ?? '', initials: contacts[5]?.initials ?? 'MB' });
  const [amount, setAmount] = useState('500');
  const [msg, setMsg] = useState('');
  const [pick, setPick] = useState(false);
  const [done, setDone] = useState<null | { amount: number; to: string; msg: string; fee: number; balance?: number }>(null);
  const [sending, setSending] = useState<null | { amount: number; to: string }>(null);
  const n = parseInt(amount || '0');

  const submit = async () => {
    if (!to || !(n > 0 && n <= balance) || sending) return;
    setSending({ amount: n, to: to.name });
    const [res] = await Promise.all([onSend(to, n, msg), new Promise((r) => setTimeout(r, 900))]);
    setSending(null);
    if (res.ok) setDone({ amount: n, to: to.name, msg, fee: res.fee ?? 0, balance: res.balance });
    else useStore.getState().showToast(res.msg ?? 'Overføringen feilet');
  };

  if (sending) return (
    <div className="col" style={{ alignItems: 'center', paddingTop: 150 }}>
      <div className="bank-spin" />
      <div style={{ fontSize: 22, fontWeight: 700, marginTop: 28 }}>Overfører {kr(sending.amount)}</div>
      <div className="t-body sec" style={{ marginTop: 4 }}>Til {sending.to}</div>
    </div>
  );
  if (done) return (
    <div className="col" style={{ alignItems: 'center', paddingTop: 70 }}>
      <div className="center" style={{ width: 84, height: 84, borderRadius: 42, background: 'rgba(47,158,68,.18)', color: '#4cc968' }}><Icon i={I.faCheck} size={34} /></div>
      <div style={{ fontSize: 24, fontWeight: 700, marginTop: 20 }}>{kr(done.amount)} er overført</div>
      <div className="t-body sec" style={{ marginTop: 4 }}>Til {done.to} · i dag</div>
      <div className="card col" style={{ alignSelf: 'stretch', padding: '6px 14px', marginTop: 30 }}>
        {[['Fra', 'Brukskonto'], ['Til', done.to], ['Melding', done.msg || 'n/a'], ...(done.fee > 0 ? [['Gebyr', kr(done.fee)]] : []), ['Ny saldo', kr(done.balance ?? balance)]].map(([a, b]) => (
          <div key={a} className="row" style={{ justifyContent: 'space-between', padding: '10px 0' }}><span className="t-body sec" style={{ fontSize: 13 }}>{a}</span><span style={{ fontSize: 13, fontWeight: 500 }}>{b}</span></div>
        ))}
      </div>
      <button className="btn grey" style={{ marginTop: 40 }} onClick={() => { setDone(null); setMsg(''); }}>Ferdig</button>
    </div>
  );
  return (
    <div className="col gap10">
      <div style={{ fontSize: 24, fontWeight: 700, color: 'var(--tp)', marginBottom: 8 }}>Overfør</div>
      <div className="card" style={{ padding: '12px 14px' }}>
        <div className="t-small">Fra</div>
        <div className="row" style={{ justifyContent: 'space-between' }}><span className="t-btn">Brukskonto</span><span className="t-small">{kr(balance)}</span></div>
      </div>
      <ToCard to={to} onClick={() => setPick(true)} />
      <AmountInput amount={amount} setAmount={setAmount} />
      <input className="field" style={{ background: 'var(--card)', border: 'none', marginTop: 6 }} placeholder="Melding" value={msg} onChange={(e) => setMsg(e.target.value.slice(0, 120))} />
      <button className="btn primary" style={{ marginTop: 16, opacity: to && n > 0 && n <= balance ? 1 : 0.5 }} onClick={submit}>
        <Icon i={I.faPaperPlane} size={14} />Overfør {n > 0 ? kr(n) : ''}
      </button>
      <RecipientSheet open={pick} onClose={() => setPick(false)} onPick={(r) => { setTo(r); setPick(false); }} />
    </div>
  );
}

const STATUS: Record<string, [string, string]> = {
  pending: ['Venter', 'var(--warning)'], paid: ['Betalt', '#4cc968'], declined: ['Avvist', 'var(--danger-text)'], cancelled: ['Trukket', 'var(--tm)'],
};

function Invoices({ invs, sent, init, onPay, onDecline, onCreate, onCancel }: {
  invs: Inv[]; sent: Sent[]; init: Init; onPay: (id: number) => Promise<boolean>; onDecline: (id: number) => void;
  onCreate: (d: { to: Recipient; amount: number; desc: string; company: boolean; days: number }) => Promise<Result>; onCancel: (id: number) => void;
}) {
  const [mode, setMode] = useState<'pay' | 'send'>('pay');
  const sum = invs.reduce((a, b) => a + b.amount + b.fee, 0);
  const [busy, setBusy] = useState<number | 'alle' | null>(null);
  const payOne = async (id: number) => { setBusy(id); await onPay(id); setBusy(null); };
  const payAll = async () => {
    setBusy('alle');
    for (const v of [...invs]) { if (!(await onPay(v.id))) break; }
    setBusy(null);
  };
  return (
    <div className="col gap10">
      <div style={{ fontSize: 24, fontWeight: 700, color: 'var(--tp)', marginBottom: 8 }}>Fakturaer</div>
      <div className="row" style={{ background: 'var(--bg-bar)', borderRadius: 10, padding: 4, gap: 4 }}>
        {([['pay', 'Til betaling'], ['send', 'Send']] as const).map(([m, l]) => (
          <button key={m} onClick={() => setMode(m)} style={{ flex: 1, height: 32, borderRadius: 8, fontSize: 13, fontWeight: 600, background: mode === m ? 'var(--raised)' : 'transparent', color: mode === m ? 'var(--tp)' : 'var(--tm)' }}>{l}</button>
        ))}
      </div>
      {mode === 'send' ? <SendInvoice init={init} sent={sent} onCreate={onCreate} onCancel={onCancel} /> : <>
        <div className="card row" style={{ padding: '14px 16px', justifyContent: 'space-between' }}>
          <div className="col"><span className="t-small">Å betale</span><span style={{ fontSize: 24, fontWeight: 700 }}>{kr(sum)}</span></div>
          {invs.length > 1 && <button className="chip" disabled={busy !== null} style={{ background: 'var(--app)', color: '#fff', fontWeight: 600, padding: '9px 14px', borderRadius: 10, opacity: busy ? 0.6 : 1 }} onClick={payAll}>Betal alle</button>}
        </div>
        {invs.map((v) => (
          <div key={v.id} className="card col gap10" style={{ padding: 14 }}>
            <div className="row gap10">
              <div className="col fill" style={{ minWidth: 0 }}><span className="t-btn ellip">{v.from}</span><span className="t-small ellip">{v.nr}{v.note && ` · ${v.note}`}</span></div>
              <div className="col" style={{ alignItems: 'flex-end' }}><span style={{ fontWeight: 700 }}>{kr(v.amount + v.fee)}</span>{v.fee > 0 && <span className="t-small" style={{ color: 'var(--danger-text)' }}>+ {kr(v.fee)} gebyr</span>}</div>
            </div>
            <div className="row gap8">
              <span className="row gap6 fill" style={{ fontSize: 11, fontWeight: 500, padding: '4px 9px', borderRadius: 6, flex: 'none', color: v.urgent ? 'var(--danger-text)' : 'var(--warning)', background: v.urgent ? 'rgba(232,25,75,.16)' : 'rgba(245,165,36,.16)' }}><Icon i={I.faClockRotateLeft} size={10} />{v.due}</span>
              <span className="fill" />
              {!v.company && <button className="chip" disabled={busy !== null} style={{ fontWeight: 600, padding: '8px 14px', borderRadius: 10 }} onClick={() => onDecline(v.id)}>Avvis</button>}
              <button className="chip" disabled={busy !== null} style={{ background: 'var(--app)', color: '#fff', fontWeight: 600, padding: '8px 16px', borderRadius: 10, opacity: busy && busy !== v.id ? 0.6 : 1 }} onClick={() => payOne(v.id)}>{busy === v.id ? 'Betaler …' : 'Betal'}</button>
            </div>
          </div>
        ))}
        {invs.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 30 }}>Ingen ubetalte fakturaer</div>}
      </>}
    </div>
  );
}

function SendInvoice({ init, sent, onCreate, onCancel }: { init: Init; sent: Sent[]; onCreate: (d: { to: Recipient; amount: number; desc: string; company: boolean; days: number }) => Promise<Result>; onCancel: (id: number) => void }) {
  const [company, setCompany] = useState(false);
  const [to, setTo] = useState<Recipient | null>(null);
  const [amount, setAmount] = useState('');
  const [desc, setDesc] = useState('');
  const [days, setDays] = useState(0);
  const [pick, setPick] = useState(false);
  const [busy, setBusy] = useState(false);
  const n = parseInt(amount || '0');
  const ok = !!to && n > 0;
  const submit = async () => {
    if (!ok || busy || !to) return;
    setBusy(true);
    const res = await onCreate({ to, amount: n, desc, company, days });
    setBusy(false);
    if (!res.ok) { useStore.getState().showToast(res.msg ?? 'Kunne ikke sende fakturaen'); return; }
    useStore.getState().showToast(`Faktura på ${kr(n)} sendt til ${to.name}`);
    setTo(null); setAmount(''); setDesc(''); setDays(0);
  };
  return (
    <>
      {init.canCompany && init.jobLabel && (
        <div className="row gap8">
          {([[false, 'Fra meg'], [true, init.jobLabel]] as const).map(([c, l]) => <button key={String(c)} className={`chip white${company === c ? ' on' : ''}`} onClick={() => setCompany(c)}>{l}</button>)}
        </div>
      )}
      <ToCard to={to} onClick={() => setPick(true)} />
      <AmountInput amount={amount} setAmount={setAmount} />
      <input className="field" style={{ background: 'var(--card)', border: 'none', marginTop: 6 }} placeholder="Hva gjelder det" value={desc} onChange={(e) => setDesc(e.target.value.slice(0, 120))} />
      <div className="row gap8" style={{ alignItems: 'center' }}>
        <span className="t-small fill">Forfall</span>
        {([[0, 'Ingen'], [7, '7 dager'], [14, '14 dager']] as const).map(([d, l]) => <button key={d} className={`chip white${days === d ? ' on' : ''}`} onClick={() => setDays(d)}>{l}</button>)}
      </div>
      <button className="btn primary" style={{ marginTop: 8, opacity: ok && !busy ? 1 : 0.5 }} onClick={submit}>
        <Icon i={I.faFileInvoice} size={14} />{busy ? 'Sender …' : `Send faktura${n > 0 ? ` på ${kr(n)}` : ''}`}
      </button>
      {sent.length > 0 && <span className="t-label" style={{ marginTop: 14 }}>Sendt</span>}
      {sent.map((v) => (
        <div key={v.id} className="list-card" style={{ padding: '10px 12px', borderRadius: 10 }}>
          <div className="col fill" style={{ minWidth: 0 }}><span className="t-btn ellip" style={{ fontSize: 14 }}>{v.to}</span><span className="t-small ellip">Faktura #{v.id}{v.note && ` · ${v.note}`}</span></div>
          <div className="col" style={{ alignItems: 'flex-end', gap: 2 }}>
            <span className="t-btn" style={{ fontSize: 14 }}>{kr(v.amount)}</span>
            {v.status === 'pending'
              ? <button style={{ fontSize: 11, fontWeight: 600, color: 'var(--app)' }} onClick={() => onCancel(v.id)}>Trekk tilbake</button>
              : <span style={{ fontSize: 11, fontWeight: 600, color: (STATUS[v.status] ?? STATUS.pending)[1] }}>{(STATUS[v.status] ?? STATUS.pending)[0]}</span>}
          </div>
        </div>
      ))}
      <RecipientSheet open={pick} onClose={() => setPick(false)} onPick={(r) => { setTo(r); setPick(false); }} />
    </>
  );
}

function History({ txs, pos }: { txs: Tx[]; pos: string }) {
  const months = useMemo(() => [...new Set(txs.map((t) => t.month))], [txs]);
  const [month, setMonth] = useState(months[0] ?? MONTHS[new Date().getMonth()]);
  const [q, setQ] = useState('');
  const list = txs.filter((t) => t.month === month && (t.name + t.amount + t.desc).toLowerCase().includes(q.toLowerCase()));
  const inn = list.filter((t) => t.amount > 0).reduce((a, b) => a + b.amount, 0);
  const ut = list.filter((t) => t.amount < 0).reduce((a, b) => a + b.amount, 0);
  const days = useMemo(() => [...new Set(list.map((t) => t.day))], [list]);
  return (
    <div className="col gap10">
      <div style={{ fontSize: 24, fontWeight: 700, color: 'var(--tp)', marginBottom: 8 }}>Betalingshistorikk</div>
      <div className="search"><Icon i={I.faMagnifyingGlass} size={13} /><input placeholder="Søk etter navn eller beløp" value={q} onChange={(e) => setQ(e.target.value)} /></div>
      {months.length > 1 && (
        <div className="row gap6" style={{ overflowX: 'auto' }}>
          {months.map((m) => <button key={m} className={`chip white${month === m ? ' on' : ''}`} onClick={() => setMonth(m)}>{m}</button>)}
        </div>
      )}
      <div className="row gap8">
        <div className="card col fill" style={{ padding: '12px 14px' }}><span className="t-small">Inn i {month.toLowerCase()}</span><span style={{ fontSize: 17, fontWeight: 700, color: pos }}>{formatKr(inn)}</span></div>
        <div className="card col fill" style={{ padding: '12px 14px' }}><span className="t-small">Ut i {month.toLowerCase()}</span><span style={{ fontSize: 17, fontWeight: 700 }}>{formatKr(ut)}</span></div>
      </div>
      {days.map((d) => (
        <div key={d} className="col gap6"><span className="t-label">{d}</span>{list.filter((t) => t.day === d).map((t, i) => <TxRow key={i} t={t} pos={pos} />)}</div>
      ))}
      {list.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 20 }}>Ingen betalinger denne måneden</div>}
    </div>
  );
}

function ProfileTab({ name, company }: { name: string; company: { label: string; balance: number } | null }) {
  const { showToast, ask, live } = useStore();
  return (
    <div className="col gap10">
      <div style={{ fontSize: 24, fontWeight: 700, color: 'var(--tp)', marginBottom: 8 }}>Profil</div>
      <div className="group">
        {[['Navn', name], ['Kort', `**** ${cardDigits(name)}`], ...(company ? [['Bedrift', company.label], ['Bedriftskonto', kr(company.balance)]] : [])].map(([a, b]) => (
          <div key={a} className="group-row"><span className="fill t-name">{a}</span><span className="t-small">{b}</span></div>
        ))}
      </div>
      {!live && <button className="btn danger" onClick={() => ask('Sperre kortet?', () => showToast('Kortet er sperret'), 'Sperr', `**** ${cardDigits(name)}`)}>Sperr kortet</button>}
    </div>
  );
}
