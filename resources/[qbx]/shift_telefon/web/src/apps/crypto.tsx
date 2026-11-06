import { useEffect, useMemo, useState, type CSSProperties } from 'react';
import * as I from '../icons';
import { fetchNui } from '../nui';
import { useStore } from '../store';
import { Icon, NearbySheet, Search, Sheet, SkeletonList, Spacer, nearName } from '../ui';

const BG = '#141517', CARD = '#1f2124', RAISED = '#2b2e33', TS = '#b4bac1', TM = '#7f858c', LIME = '#8bc53f', RED = '#ff5a6e';

type Stock = { sym: string; name: string; color: string; price: number; change: number; spark: number[]; status: 'ok' | 'fare' | 'konkurs'; own: boolean };
type Kind = 'buy' | 'sell' | 'send' | 'recv' | 'konkurs';
type Tx = { id: number; kind: Kind; sym: string; name: string; qty: number; amount: number; other?: string; ts: number };
type Market = { stocks: Stock[]; index: { value: number; change: number; spark: number[] }; hold: Record<string, number>; avg: Record<string, number>; bank: number; txs: Tx[]; maxTrade?: number; fee?: number; maxPosition?: number };
type Person = { id: number; name: string };
type Res = { ok?: boolean; error?: string; state?: Market; to?: string } | false;

const kr = (n: number) => `${Math.round(n).toLocaleString('nb-NO').replace(/,/g, ' ')} kr`;
const qtyFmt = (q: number) => (q < 10 ? q.toLocaleString('nb-NO', { maximumFractionDigits: 4 }) : Math.round(q).toLocaleString('nb-NO'));
const pct = (c: number) => `${c > 0 ? '+ ' : c < 0 ? '− ' : ''}${Math.abs(c).toLocaleString('nb-NO', { minimumFractionDigits: 1, maximumFractionDigits: 1 })} %`;
const MONTHS = ['januar', 'februar', 'mars', 'april', 'mai', 'juni', 'juli', 'august', 'september', 'oktober', 'november', 'desember'];
const dayOf = (ts: number) => {
  const d = new Date(ts * 1000), now = new Date();
  const days = Math.round((new Date(now.toDateString()).getTime() - new Date(d.toDateString()).getTime()) / 864e5);
  return days === 0 ? 'I dag' : days === 1 ? 'I går' : `${d.getDate()}. ${MONTHS[d.getMonth()]}`;
};
const timeOf = (ts: number) => new Date(ts * 1000).toLocaleTimeString('nb-NO', { hour: '2-digit', minute: '2-digit' });

/* ---------- eksempeldata i nettleseren ---------- */
const walk = (price: number, change: number, n: number, seed: number) => {
  let x = seed * 9301 + Math.round(price) * 49297;
  const rnd = () => ((x = (x * 9301 + 49297) % 233280) / 233280);
  const pts = [price];
  for (let i = 1; i < n; i++) pts.unshift(pts[0] * (1 - (change / 100) / n + (rnd() - 0.5) * 0.035));
  return pts;
};
const demoStock = (sym: string, name: string, color: string, price: number, change: number, status: Stock['status'] = 'ok', own = false): Stock =>
  ({ sym, name, color, price, change, spark: walk(price, change, 12, 1), status, own });
const DEMO = (): Market => {
  const now = Math.floor(Date.now() / 1000);
  return {
    stocks: [
      demoStock('FRC', 'Fruitcoin', LIME, 30012, 3.2),
      demoStock('ABS', 'Auto bodyshop', '#9aa1a9', 168, -2.4),
      demoStock('DYN', 'Dynasty 8', '#3fae7a', 82, 0.6),
      demoStock('KEB', 'Amir Kebab', '#f5b83d', 57, -5.8, 'fare'),
      demoStock('PDM', 'PDM', '#3d7dd8', 7734, 1.1),
      demoStock('PIZ', 'Pizzathis', '#e8553e', 116, 0.3, 'ok', true),
    ],
    index: { value: 1034.6, change: 1.2, spark: walk(1034.6, 1.2, 12, 3) },
    hold: { FRC: 0.42, PDM: 1.2, ABS: 25 },
    avg: { FRC: 28500, PDM: 7100, ABS: 172.4 },
    bank: 48250,
    txs: [
      { id: 4, kind: 'sell', sym: 'KEB', name: 'Amir Kebab', qty: 40, amount: 2280, ts: now - 3600 },
      { id: 3, kind: 'send', sym: 'PDM', name: 'PDM', qty: 0.3, amount: 2320, other: 'Mia Berg', ts: now - 90000 },
      { id: 2, kind: 'buy', sym: 'ABS', name: 'Auto bodyshop', qty: 25, amount: 4310, ts: now - 95000 },
      { id: 1, kind: 'buy', sym: 'PDM', name: 'PDM', qty: 1.5, amount: 10650, ts: now - 4 * 86400 },
    ],
  };
};

const path = (pts: number[], w: number, h: number, pad = 4) => {
  const p = pts.length > 1 ? pts : [pts[0] ?? 0, pts[0] ?? 0];
  const min = Math.min(...p), max = Math.max(...p);
  return p.map((v, i) => `${i ? 'L' : 'M'}${((i / (p.length - 1)) * w).toFixed(1)} ${(pad + (1 - (v - min) / (max - min || 1)) * (h - pad * 2)).toFixed(1)}`).join(' ');
};
const Spark = ({ s }: { s: Stock }) => (
  <svg width={56} height={22}><path d={path(s.spark, 56, 22, 3)} fill="none" stroke={s.change >= 0 ? LIME : RED} strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" /></svg>
);
const Ticker = ({ s, size = 40 }: { s: Stock; size?: number }) => (
  <span className="center" style={{ width: size, height: size, borderRadius: size * 0.3, background: s.color, color: BG, fontSize: s.sym.length > 3 ? size * 0.27 : size * 0.32, fontWeight: 700, flex: 'none' }}>{s.sym}</span>
);
const Chips = ({ items, value, onChange }: { items: string[]; value: string; onChange: (v: string) => void }) => (
  <div className="row gap6">
    {items.map((l) => <button key={l} onClick={() => onChange(l)} style={{ padding: '7px 14px', borderRadius: 16, fontSize: 12, fontWeight: 600, background: value === l ? '#fff' : CARD, color: value === l ? BG : '#fff' }}>{l}</button>)}
  </div>
);
const Sub = ({ s, text }: { s: Stock; text: string }) => (
  <span style={{ fontSize: 12, color: s.status === 'fare' ? RED : TS }}>{s.status === 'fare' ? `${text} · Konkursfare` : text}</span>
);
const row: CSSProperties = { display: 'flex', alignItems: 'center', gap: 12, padding: '10px 12px' };

type TradeState = { s: Stock; side: 'buy' | 'sell' | 'send'; to?: Person };

export default function Crypto() {
  const { showToast, live } = useStore();
  const [m, setM] = useState<Market | null>(live ? null : DEMO);
  const [tab, setTab] = useState<'l' | 'm' | 'h'>('l');
  const [detail, setDetail] = useState<string | null>(null);
  const [trade, setTrade] = useState<TradeState | null>(null);
  const [pick, setPick] = useState<null | 'sell' | 'send'>(null);
  const [sendStock, setSendStock] = useState<Stock | null>(null);

  // Kursene endres hvert tiende minutt på serveren. Hentes når appen åpnes og hvert minutt mens den er åpen.
  useEffect(() => {
    if (!live) return;
    const load = () => fetchNui<Market | false>('cryptoMarket').then((r) => { if (r) setM(r); });
    load();
    const t = setInterval(load, 60000);
    return () => clearInterval(t);
  }, [live]);

  if (!m) return (
    <div className="page" style={{ background: BG, color: '#fff' }}>
      <div className="scroll col gap10" style={{ paddingTop: 58 }}><span style={{ fontSize: 28, fontWeight: 700 }}>Crypto</span><SkeletonList rows={5} /></div>
    </div>
  );

  const bySym = (sym: string) => m.stocks.find((s) => s.sym === sym);
  const held = (sym: string) => m.hold[sym] ?? 0;
  const mine = m.stocks.filter((s) => held(s.sym) > 0);
  const total = mine.reduce((a, s) => a + held(s.sym) * s.price, 0);
  const today = mine.reduce((a, s) => a + held(s.sym) * s.price * (s.change / (100 + s.change)), 0);

  // I nettleseren: regnes ut lokalt. I spillet: serveren gjør handelen og sender tilbake hele markedet.
  const demoApply = (t: TradeState, amount: number) => {
    const qty = amount / t.s.price;
    const sign = t.side === 'buy' ? 1 : -1;
    setM({
      ...m,
      hold: { ...m.hold, [t.s.sym]: Math.max(0, held(t.s.sym) + sign * qty) },
      avg: t.side === 'buy' ? { ...m.avg, [t.s.sym]: ((m.avg[t.s.sym] ?? 0) * held(t.s.sym) + amount) / (held(t.s.sym) + qty) } : m.avg,
      bank: m.bank + (t.side === 'buy' ? -amount : t.side === 'sell' ? amount : 0),
      txs: [{ id: Date.now(), kind: t.side, sym: t.s.sym, name: t.s.name, qty, amount, other: t.to?.name, ts: Math.floor(Date.now() / 1000) }, ...m.txs],
    });
  };
  const done = (t: TradeState, amount: number, res: Res) => {
    if (live) {
      if (!res || !res.ok) { showToast(res && res.error ? res.error : 'Noe gikk galt'); return false; }
      if (res.state) setM(res.state);
    } else demoApply(t, amount);
    showToast(t.side === 'buy' ? `Kjøpt ${t.s.name} for ${kr(amount)}` : t.side === 'sell' ? `Solgt ${t.s.name} for ${kr(amount)}` : `${t.s.name} sendt til ${t.to?.name}`);
    setTrade(null);
    return true;
  };
  const run = async (t: TradeState, amount: number) => {
    const wait = new Promise((r) => setTimeout(r, 900));
    const res: Res = !live ? { ok: true }
      : t.side === 'send' ? await fetchNui<Res>('cryptoSend', { sym: t.s.sym, amount, target: t.to?.id })
      : await fetchNui<Res>('cryptoTrade', { sym: t.s.sym, side: t.side, amount });
    await wait;
    return done(t, amount, res);
  };

  const ds = detail ? bySym(detail) : undefined;
  if (trade) return <Trade t={trade} bank={m.bank} owned={held(trade.s.sym) * trade.s.price} limits={m} onBack={() => setTrade(null)} onDone={(a) => run(trade, a)} />;
  if (ds) return <Detail s={ds} owned={held(ds.sym)} avg={m.avg[ds.sym] ?? ds.price} onBack={() => setDetail(null)} onTrade={(side) => setTrade({ s: ds, side })} />;

  return (
    <div className="page" style={{ background: BG, color: '#fff' }}>
      <div className="scroll col gap10" style={{ paddingTop: 58, paddingBottom: 20 }}>
        {tab === 'l' && (
          <>
            <span style={{ fontSize: 28, fontWeight: 700 }}>Crypto</span>
            <div className="col gap4" style={{ borderRadius: 18, padding: 18, background: 'linear-gradient(90deg,#9ad34a,#4e8418)', color: '#0e1607', flex: 'none' }}>
              <span style={{ fontSize: 13, fontWeight: 500 }}>Portefølje</span>
              <span style={{ fontSize: 34, fontWeight: 700 }}>{kr(total)}</span>
              <span className="row gap6" style={{ fontSize: 13, fontWeight: 600 }}><Icon i={today >= 0 ? I.faArrowUp : I.faArrowDown} size={10} />{kr(Math.abs(today))}  ·  {pct((today / (total - today || 1)) * 100)} i dag</span>
              <div className="row gap10" style={{ paddingTop: 12 }}>
                {([['Kjøp', I.faPlus, () => setTab('m')], ['Selg', I.faArrowDown, () => setPick('sell')], ['Send', I.faPaperPlane, () => setPick('send')]] as const).map(([l, ic, fn]) => (
                  <button key={l} className="row center gap6 fill" onClick={fn} style={{ height: 40, borderRadius: 12, background: 'rgba(14,22,7,.88)', color: '#fff', fontSize: 13, fontWeight: 600 }}><Icon i={ic} size={12} color={LIME} />{l}</button>
                ))}
              </div>
            </div>
            <span style={{ fontSize: 17, fontWeight: 600, marginTop: 10 }}>Mine aksjer</span>
            {mine.map((s) => (
              <button key={s.sym} onClick={() => setDetail(s.sym)} style={{ ...row, background: CARD, borderRadius: 14, textAlign: 'left', flex: 'none' }}>
                <Ticker s={s} />
                <div className="col fill"><span style={{ fontSize: 14, fontWeight: 600 }}>{s.name}</span><Sub s={s} text={`${qtyFmt(held(s.sym))} stk · ${s.sym}`} /></div>
                <Spark s={s} />
                <div className="col" style={{ alignItems: 'flex-end' }}><span style={{ fontSize: 14, fontWeight: 600 }}>{kr(held(s.sym) * s.price)}</span><span style={{ fontSize: 12, fontWeight: 500, color: s.change >= 0 ? LIME : RED }}>{pct(s.change)}</span></div>
              </button>
            ))}
            {mine.length === 0 && <span style={{ textAlign: 'center', color: TM, fontSize: 13, marginTop: 20 }}>Du eier ingen aksjer ennå</span>}
          </>
        )}
        {tab === 'm' && <MarketView m={m} onOpen={(s) => setDetail(s.sym)} />}
        {tab === 'h' && <History txs={m.txs} />}
      </div>
      <div className="row" style={{ height: 60, borderTop: '1px solid rgba(255,255,255,.07)', justifyContent: 'space-around', marginBottom: 28, flex: 'none' }}>
        {([['l', I.faWallet, 'Lommebok'], ['m', I.faArrowTrendUp, 'Marked'], ['h', I.faClockRotateLeft, 'Historikk']] as const).map(([k, ic, l]) => (
          <button key={k} className="col center gap4" onClick={() => setTab(k)} style={{ color: tab === k ? LIME : TM, fontSize: 11, fontWeight: 500, width: 90 }}><Icon i={ic} size={18} />{l}</button>
        ))}
      </div>
      <Sheet open={!!pick} title={pick === 'send' ? 'Send aksjer' : 'Selg aksjer'} onClose={() => setPick(null)}>
        {mine.map((s) => (
          <button key={s.sym} className="sheet-row" onClick={() => { const p = pick; setPick(null); if (p === 'sell') setTrade({ s, side: 'sell' }); else setTimeout(() => setSendStock(s), 220); }}>
            <Ticker s={s} size={34} />
            <div className="col fill"><span className="t-btn">{s.name}</span><span className="t-small">{qtyFmt(held(s.sym))} stk · {kr(held(s.sym) * s.price)}</span></div>
          </button>
        ))}
        {mine.length === 0 && <span className="t-small" style={{ padding: '10px 0' }}>Du eier ingen aksjer ennå</span>}
      </Sheet>
      <NearbySheet open={!!sendStock} title={`Send ${sendStock?.name ?? ''}`} action="Velg" onClose={() => setSendStock(null)} onPick={(p) => {
        if (!sendStock) return;
        setTrade({ s: sendStock, side: 'send', to: { id: p.id, name: nearName(p) } });
        setSendStock(null);
      }} />
    </div>
  );
}

function MarketView({ m, onOpen }: { m: Market; onOpen: (s: Stock) => void }) {
  const [q, setQ] = useState('');
  const [f, setF] = useState('Alle');
  const list = m.stocks.filter((s) => (s.name + s.sym).toLowerCase().includes(q.toLowerCase()) && (f === 'Alle' || (f === 'Stiger' && s.change > 0) || (f === 'Faller' && s.change < 0) || (f === 'Mine' && (m.hold[s.sym] ?? 0) > 0)));
  const up = m.index.change >= 0;
  return (
    <>
      <span style={{ fontSize: 28, fontWeight: 700 }}>Marked</span>
      <div className="crypto-search"><Search placeholder="Søk etter aksje" value={q} onChange={setQ} /></div>
      <div className="row gap12" style={{ background: CARD, borderRadius: 16, padding: '12px 14px', flex: 'none' }}>
        <div className="col fill"><span style={{ fontSize: 12, fontWeight: 600, color: TS }}>BAWSAQ</span><span style={{ fontSize: 22, fontWeight: 700 }}>{m.index.value.toLocaleString('nb-NO', { minimumFractionDigits: 1, maximumFractionDigits: 1 })}</span></div>
        <svg width={80} height={30}><path d={path(m.index.spark, 80, 30, 3)} fill="none" stroke={up ? LIME : RED} strokeWidth={2} strokeLinecap="round" /></svg>
        <span className="row gap4" style={{ padding: '5px 10px', borderRadius: 10, background: up ? 'rgba(139,197,63,.16)' : 'rgba(255,90,110,.16)', color: up ? LIME : RED, fontSize: 12, fontWeight: 600 }}><Icon i={up ? I.faArrowUp : I.faArrowDown} size={9} />{Math.abs(m.index.change).toLocaleString('nb-NO', { minimumFractionDigits: 1, maximumFractionDigits: 1 })} %</span>
      </div>
      <Chips items={['Alle', 'Stiger', 'Faller', 'Mine']} value={f} onChange={setF} />
      <div className="col" style={{ background: CARD, borderRadius: 16, overflow: 'hidden', flex: 'none' }}>
        {list.map((s, i) => (
          <button key={s.sym} onClick={() => onOpen(s)} style={{ ...row, textAlign: 'left', borderTop: i ? '1px solid rgba(255,255,255,.06)' : 'none' }}>
            <Ticker s={s} size={36} />
            <div className="col fill"><span style={{ fontSize: 14, fontWeight: 600 }}>{s.name}</span><Sub s={s} text={s.sym} /></div>
            <Spark s={s} />
            <div className="col" style={{ alignItems: 'flex-end' }}><span style={{ fontSize: 14, fontWeight: 600 }}>{kr(s.price)}</span><span style={{ fontSize: 12, fontWeight: 500, color: s.change >= 0 ? LIME : RED }}>{pct(s.change)}</span></div>
          </button>
        ))}
        {list.length === 0 && <span style={{ padding: 20, textAlign: 'center', color: TM, fontSize: 13 }}>Ingen treff</span>}
      </div>
    </>
  );
}

const TX_ICON = { buy: I.faArrowDown, sell: I.faArrowUp, send: I.faPaperPlane, recv: I.faCoins, konkurs: I.faBan };

function History({ txs }: { txs: Tx[] }) {
  const [f, setF] = useState('Alle');
  const list = txs.filter((t) => f === 'Alle' || (f === 'Kjøp' && t.kind === 'buy') || (f === 'Salg' && t.kind === 'sell') || (f === 'Sendt' && (t.kind === 'send' || t.kind === 'recv')));
  const days = [...new Set(list.map((t) => dayOf(t.ts)))];
  const title = (t: Tx) => ({ buy: `Kjøpt ${t.name}`, sell: `Solgt ${t.name}`, send: `Sendt til ${t.other ?? ''}`, recv: `Fra ${t.other ?? ''}`, konkurs: `${t.name} gikk konkurs` })[t.kind];
  const sum = (t: Tx) => (t.kind === 'buy' || t.kind === 'konkurs' ? '− ' : t.kind === 'sell' ? '+ ' : '') + kr(t.amount);
  const tone = (t: Tx) => (t.kind === 'sell' ? LIME : t.kind === 'konkurs' ? RED : '#fff');
  return (
    <>
      <span style={{ fontSize: 28, fontWeight: 700 }}>Historikk</span>
      <Chips items={['Alle', 'Kjøp', 'Salg', 'Sendt']} value={f} onChange={setF} />
      {days.map((d) => (
        <div key={d} className="col gap8" style={{ flex: 'none' }}>
          <span style={{ fontSize: 11, fontWeight: 600, color: TM, marginTop: 6 }}>{d.toUpperCase()}</span>
          <div className="col" style={{ background: CARD, borderRadius: 16, overflow: 'hidden' }}>
            {list.filter((t) => dayOf(t.ts) === d).map((t, i) => (
              <div key={t.id} style={{ ...row, padding: '11px 12px', borderTop: i ? '1px solid rgba(255,255,255,.06)' : 'none' }}>
                <span className="center" style={{ width: 36, height: 36, borderRadius: 18, background: RAISED, color: tone(t), flex: 'none' }}><Icon i={TX_ICON[t.kind]} size={13} /></span>
                <div className="col fill">
                  <span style={{ fontSize: 14, fontWeight: 600 }}>{title(t)}</span>
                  <span style={{ fontSize: 12, color: TS }}>{qtyFmt(t.qty)} stk{t.kind === 'send' || t.kind === 'recv' ? ` ${t.name}` : ''} · {timeOf(t.ts)}</span>
                </div>
                <span style={{ fontSize: 14, fontWeight: 600, color: tone(t) }}>{sum(t)}</span>
              </div>
            ))}
          </div>
        </div>
      ))}
      {list.length === 0 && <span style={{ textAlign: 'center', color: TM, fontSize: 13, marginTop: 20 }}>Ingen handler</span>}
    </>
  );
}

const RANGES: [string, number][] = [['1T', 12], ['1D', 24], ['1U', 28], ['1M', 30], ['1Å', 36], ['Alt', 40]];

function Detail({ s, owned, avg, onBack, onTrade }: { s: Stock; owned: number; avg: number; onBack: () => void; onTrade: (side: 'buy' | 'sell') => void }) {
  const live = useStore((st) => st.live);
  const [range, setRange] = useState('1D');
  const n = RANGES.find((r) => r[0] === range)![1];
  const demo = useMemo(() => walk(s.price, s.change, n, n), [s.price, s.change, n]);
  const [pts, setPts] = useState<number[] | null>(live ? null : demo);
  useEffect(() => {
    if (!live) { setPts(demo); return; }
    let on = true;
    fetchNui<number[] | false>('cryptoSeries', { sym: s.sym, range }).then((r) => { if (on) setPts(r && r.length ? r : [s.price, s.price]); });
    return () => { on = false; };
  }, [live, s.sym, s.price, range, demo]);
  const line = path(pts ?? [s.price, s.price], 376, 200, 14);
  const gain = owned * (s.price - avg);
  const up = pts && pts.length > 1 ? pts[pts.length - 1] >= pts[0] : s.change >= 0;
  return (
    <div className="page" style={{ background: BG, color: '#fff' }}>
      <Spacer h={56} />
      <div className="row gap10" style={{ padding: '0 16px', flex: 'none' }}>
        <button aria-label="Tilbake" className="center" onClick={onBack} style={{ width: 36, height: 36, borderRadius: 18, background: CARD }}><Icon i={I.faChevronLeft} size={14} /></button>
        <Ticker s={s} size={32} /><span className="fill" style={{ fontSize: 16, fontWeight: 600 }}>{s.name}</span>
        {s.status === 'fare' && <span style={{ padding: '5px 10px', borderRadius: 10, background: 'rgba(255,90,110,.16)', color: RED, fontSize: 12, fontWeight: 600 }}>Konkursfare</span>}
      </div>
      <div className="col" style={{ padding: '14px 16px 0', flex: 'none' }}>
        <span style={{ fontSize: 34, fontWeight: 700 }}>{kr(s.price)}</span>
        <span className="row gap6" style={{ fontSize: 13, fontWeight: 600, color: s.change >= 0 ? LIME : RED }}><Icon i={s.change >= 0 ? I.faArrowUp : I.faArrowDown} size={10} />{kr(Math.abs(s.price * (s.change / (100 + s.change))))}  ·  {pct(s.change)} i dag</span>
      </div>
      <svg width={376} height={220} style={{ flex: 'none', marginTop: 10, opacity: pts ? 1 : 0.3, transition: 'opacity .2s' }}>
        <defs><linearGradient id={`g${s.sym}`} x1="0" y1="0" x2="0" y2="1"><stop offset="0" stopColor={up ? LIME : RED} stopOpacity={0.35} /><stop offset="1" stopColor={up ? LIME : RED} stopOpacity={0} /></linearGradient></defs>
        <path d={`${line} L376 220 L0 220 Z`} fill={`url(#g${s.sym})`} />
        <path d={line} fill="none" stroke={up ? LIME : RED} strokeWidth={2.5} strokeLinejoin="round" strokeLinecap="round" />
      </svg>
      <div className="row gap6" style={{ padding: '14px 16px', flex: 'none' }}>
        {RANGES.map(([l]) => <button key={l} onClick={() => setRange(l)} style={{ width: 52, height: 32, borderRadius: 10, fontSize: 13, fontWeight: 600, background: range === l ? RAISED : 'transparent', color: range === l ? '#fff' : TM }}>{l}</button>)}
      </div>
      <div className="col gap12" style={{ margin: '0 16px', padding: 16, borderRadius: 18, background: CARD, flex: 'none' }}>
        {([['Du eier', `${qtyFmt(owned)} stk`], ['Verdi', kr(owned * s.price)], ['Snittpris', kr(owned ? avg : s.price)], ['Avkastning', `${gain >= 0 ? '+ ' : '− '}${kr(Math.abs(gain))}`]] as const).map(([a, b]) => (
          <div key={a} className="row"><span className="fill" style={{ fontSize: 13, color: TS }}>{a}</span><span style={{ fontSize: 13, fontWeight: 600, color: a === 'Avkastning' ? (gain >= 0 ? LIME : RED) : '#fff' }}>{b}</span></div>
        ))}
      </div>
      <div className="fill" />
      <div className="row gap10" style={{ padding: '0 16px 44px', flex: 'none' }}>
        <button className="fill" disabled={!owned} onClick={() => onTrade('sell')} style={{ height: 50, borderRadius: 14, background: RAISED, fontSize: 15, fontWeight: 600, opacity: owned ? 1 : 0.4 }}>Selg</button>
        <button className="fill" disabled={s.own} onClick={() => onTrade('buy')} style={{ height: 50, borderRadius: 14, background: s.own ? RAISED : LIME, color: s.own ? TM : '#0e1607', fontSize: 15, fontWeight: 600 }}>{s.own ? 'Eget firma' : 'Kjøp'}</button>
      </div>
    </div>
  );
}

function Trade({ t, bank, owned, limits, onBack, onDone }: { t: TradeState; bank: number; owned: number; limits: Pick<Market, 'maxTrade' | 'fee' | 'maxPosition'>; onBack: () => void; onDone: (amount: number) => Promise<boolean> }) {
  const { s, side } = t;
  const [amount, setAmount] = useState('');
  const [busy, setBusy] = useState(false);
  const n = parseInt(amount || '0');
  // «Maks» skal aldri foreslå noe serveren sier nei til: grensen per handel og hvor mye du kan eie i én aksje.
  const room = side === 'buy' && limits.maxPosition ? Math.max(0, Math.floor(limits.maxPosition - owned)) : Infinity;
  const max = Math.min(side === 'buy' ? bank : Math.floor(owned), limits.maxTrade ?? Infinity, room);
  const fee = side === 'send' ? 0 : Math.ceil(n * (limits.fee ?? 0) / 100);
  const ok = n > 0 && n <= max;
  const why = n <= max ? '' : n > (limits.maxTrade ?? Infinity) ? `Høyst ${kr(limits.maxTrade ?? 0)} per handel`
    : side === 'buy' && n > room ? `Du kan eie for høyst ${kr(limits.maxPosition ?? 0)}` : side === 'buy' ? 'Ikke nok penger' : 'Du eier ikke så mye';
  const verb = side === 'buy' ? 'Kjøp' : side === 'sell' ? 'Selg' : 'Send';
  const press = (k: string) => setAmount((a) => (k === 'del' ? a.slice(0, -1) : (a + k).replace(/^0+/, '').slice(0, 7)));
  const submit = async () => {
    if (!ok || busy) return;
    setBusy(true);
    const res = await onDone(n).catch(() => false);
    if (!res) setBusy(false);
  };
  if (busy) return (
    <div className="page center" style={{ background: BG, color: '#fff', flexDirection: 'column' }}>
      <div className="bank-spin" style={{ ['--app' as string]: LIME, borderColor: RAISED, borderTopColor: LIME }} />
      <span style={{ fontSize: 22, fontWeight: 700, marginTop: 28 }}>{side === 'buy' ? 'Kjøper' : side === 'sell' ? 'Selger' : 'Sender'} {s.name}</span>
      <span style={{ fontSize: 14, color: TS, marginTop: 4 }}>{kr(n)}</span>
    </div>
  );
  return (
    <div className="page" style={{ background: BG, color: '#fff' }}>
      <Spacer h={56} />
      <div className="row gap10" style={{ padding: '0 16px', flex: 'none' }}>
        <button aria-label="Tilbake" className="center" onClick={onBack} style={{ width: 36, height: 36, borderRadius: 18, background: CARD }}><Icon i={I.faChevronLeft} size={14} /></button>
        <span style={{ fontSize: 16, fontWeight: 600 }}>{verb} {s.name}</span>
      </div>
      <span style={{ textAlign: 'center', fontSize: 48, fontWeight: 700, marginTop: 38, color: n ? '#fff' : TM }}>{kr(n)}</span>
      <span style={{ textAlign: 'center', fontSize: 14, fontWeight: 500, color: TS }}>≈ {qtyFmt((side === 'buy' ? n - fee : n) / s.price)} stk {s.sym}{fee > 0 ? ` · kurtasje ${kr(fee)}` : ''}</span>
      <div className="row center gap8" style={{ marginTop: 18 }}>
        {[500, 1000, 2500].map((v) => <button key={v} onClick={() => setAmount(String(v))} style={{ padding: '7px 12px', borderRadius: 16, fontSize: 12, fontWeight: 600, background: n === v ? '#fff' : CARD, color: n === v ? BG : '#fff' }}>{kr(v)}</button>)}
        <button onClick={() => setAmount(String(max))} style={{ padding: '7px 12px', borderRadius: 16, fontSize: 12, fontWeight: 600, background: n === max && max > 0 ? '#fff' : CARD, color: n === max && max > 0 ? BG : '#fff' }}>Maks</button>
      </div>
      <div className="row gap12" style={{ margin: '18px 16px 0', padding: '12px 14px', borderRadius: 14, background: CARD }}>
        {side === 'send' ? (
          <>
            <span className="center" style={{ width: 36, height: 36, borderRadius: 18, background: RAISED }}><Icon i={I.faUser} size={14} /></span>
            <div className="col fill"><span style={{ fontSize: 12, color: TS }}>Til</span><span style={{ fontSize: 14, fontWeight: 600 }}>{t.to?.name}</span></div>
          </>
        ) : (
          <>
            <span className="center" style={{ width: 36, height: 36, borderRadius: 10, background: 'linear-gradient(135deg,#2f6fe4,#173b8f)' }}><Icon i={I.faBuildingColumns} size={15} /></span>
            <div className="col fill"><span style={{ fontSize: 12, color: TS }}>{side === 'buy' ? 'Fra Mobilbank' : 'Til Mobilbank'}</span><span style={{ fontSize: 14, fontWeight: 600 }}>Brukskonto · {kr(bank)}</span></div>
          </>
        )}
      </div>
      <div className="fill" />
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', padding: '0 30px', rowGap: 4 }}>
        {['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'del'].map((k, i) => k === '' ? <span key={i} /> : (
          <button key={i} onClick={() => press(k)} className="center" style={{ height: 62, fontSize: 26, fontWeight: 500 }}>{k === 'del' ? <Icon i={I.faDeleteLeft} size={22} /> : k}</button>
        ))}
      </div>
      <div style={{ padding: '10px 16px 44px' }}>
        <button onClick={submit} style={{ width: '100%', height: 52, borderRadius: 14, background: LIME, color: '#0e1607', fontSize: 15, fontWeight: 600, opacity: ok ? 1 : 0.4 }}>
          {why || `${verb} for ${kr(n)}`}
        </button>
      </div>
    </div>
  );
}
