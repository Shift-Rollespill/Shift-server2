import { useCallback, useEffect, useState, type CSSProperties, type ReactNode } from 'react';
import type { IconDefinition } from '@fortawesome/fontawesome-svg-core';
import * as I from '../icons';
import { fetchNui, isBrowser, onNui } from '../nui';
import { useStore } from '../store';
import { Icon, Sheet, SkeletonList, Spacer } from '../ui';
import { startCall } from './telefon';

// Design: Figma «iFruit – Telefon UI», side «V4 – Runde 3», raden «Berging – …».
const BG = '#141517', CARD = '#1f2124', TILE = '#2a2d31', TS = '#b4bac1', TM = '#7f858c', ACC = '#F4D03F', ON = '#141517', GREEN = '#3fbf6a', RED = '#ef5350';

type Row = { id: number; kind: 'politi' | 'kunde'; title: string; sub: string; ago: string; taken: boolean; mine: boolean };
type Active = { id: number; kind: 'politi' | 'kunde'; status: string; plate?: string; model?: string; rows: [string, string][]; number?: string; canCall: boolean };
type Hist = { kind: 'politi' | 'kunde'; customer: string; plate: string; place: string; reason: string; payout: number; at: string };
type Order = { id: number; status: 'open' | 'taken'; reason: string; created: string; accepted?: string; worker?: string; number?: string; eta?: number };
type Init = {
  role: 'berger' | 'kunde'; company: string; available: number; reasons: string[];
  onDuty?: boolean; jobs?: Row[]; active?: Active; history?: Hist[]; order?: Order;
};
type Nearby = { place: string; area: string; plate?: string; model?: string };
type Res = { ok?: boolean; error?: string } | boolean | null;

/* ---------- eksempeldata i nettleseren (trykk på tittelen for å bytte rolle) ---------- */
const REASONS = ['Motorstopp', 'Punktering', 'Kollisjon', 'Står fast', 'Tomt for drivstoff', 'Annet'];
const DEMO_KUNDE: Init = { role: 'kunde', company: 'Trygg Berging', available: 2, reasons: REASONS };
const DEMO_BERGER: Init = {
  role: 'berger', company: 'Trygg Berging', available: 2, reasons: REASONS, onDuty: true,
  jobs: [
    { id: 1, kind: 'politi', title: 'Politiet · KJ 48213', sub: 'Inntauing · Tøyengata, Grønland · 1,2 km', ago: '4 min', taken: false, mine: false },
    { id: 2, kind: 'kunde', title: 'Kollisjon · Vapid Dominator', sub: 'Kunde · Aker Brygge · 3,4 km', ago: '9 min', taken: false, mine: false },
    { id: 3, kind: 'kunde', title: 'Motorstopp · Bravado Buffalo', sub: 'Kunde · Majorstuen · 5,1 km', ago: '12 min', taken: false, mine: false },
    { id: 4, kind: 'politi', title: 'Politiet · EL 20931', sub: 'Tatt av Ola Nilsen', ago: '18 min', taken: true, mine: false },
  ],
  history: [
    { kind: 'politi', customer: 'Politiet', plate: 'DK 11873', place: 'Storgata, Sentrum', reason: 'Feilparkert', payout: 3000, at: '21.10 22:40' },
    { kind: 'kunde', customer: 'Mia Berg', plate: 'BR 55201', place: 'Bogstadveien, Majorstuen', reason: 'Punktering', payout: 0, at: '21.10 20:15' },
  ],
};
const DEMO_ACTIVE: Active = {
  id: 1, kind: 'politi', status: 'taken', plate: 'KJ 48213', model: 'Karin Sultan RS', canCall: false,
  rows: [['Sted', 'Tøyengata, Grønland'], ['Avstand', '1,2 km'], ['Årsak', 'Feilparkert på fortau'], ['Inntauing', '24 timer'], ['Gebyr for eier', '2500 kr'], ['Bestilt av', 'K. Larsen, politiet'], ['Betaling til firma', '3000 kr']],
};
const DEMO_NEAR: Nearby = { place: 'Thorvald Meyers gate', area: 'Grünerløkka', plate: 'KJ 48213', model: 'Karin Sultan RS' };

const kroner = (n: number) => `${Math.round(n).toLocaleString('nb-NO').replace(/,/g, ' ')} kr`;
const card: CSSProperties = { background: CARD, borderRadius: 18, padding: 16, flex: 'none' };

const call = async <T,>(action: string, data?: unknown, mock?: T) => fetchNui<T>('berging', { action, data }, mock);

const Tile = ({ i, color = TS, bg = TILE, size = 40 }: { i: IconDefinition; color?: string; bg?: string; size?: number }) => (
  <span className="center" style={{ width: size, height: size, borderRadius: 12, background: bg, flex: 'none' }}><Icon i={i} size={size * 0.42} color={color} /></span>
);

const Pill = ({ text, dot, onClick }: { text: string; dot?: string; onClick?: () => void }) => (
  <button className="row gap6" onClick={onClick} disabled={!onClick} style={{ padding: '6px 12px 6px 10px', borderRadius: 999, background: CARD, fontSize: 12, fontWeight: 500, color: TS, flex: 'none', cursor: onClick ? 'pointer' : 'default' }}>
    {dot && <span style={{ width: 8, height: 8, borderRadius: 4, background: dot }} />}{text}
  </button>
);

const Header = ({ title, right, onTitle }: { title: string; right?: ReactNode; onTitle?: () => void }) => (
  <div className="row" style={{ alignItems: 'center', flex: 'none', marginBottom: 14 }}>
    <span className="fill" onClick={onTitle} style={{ fontSize: 28, fontWeight: 700 }}>{title}</span>{right}
  </div>
);

const Btn = ({ children, kind = 'primary', onClick, disabled, style }: { children: ReactNode; kind?: 'primary' | 'secondary' | 'ghost'; onClick?: () => void; disabled?: boolean; style?: CSSProperties }) => (
  <button onClick={onClick} disabled={disabled} className="row center gap8" style={{
    height: 50, borderRadius: 14, fontSize: 15, fontWeight: 600, flex: 1,
    background: kind === 'primary' ? ACC : kind === 'secondary' ? CARD : 'transparent',
    color: kind === 'primary' ? ON : '#f2f3f5', opacity: disabled ? 0.4 : 1, ...style,
  }}>{children}</button>
);

export default function Berging() {
  const { live, showToast } = useStore();
  const [d, setD] = useState<Init | null>(live ? null : DEMO_KUNDE);
  const [busy, setBusy] = useState(false);

  const load = useCallback(() => {
    if (!live) return;
    call<Init | false>('init').then((r) => { if (r) setD(r); });
  }, [live]);

  useEffect(() => {
    load();
    const off = onNui('berging', load);
    const t = setInterval(load, 30000);
    return () => { off(); clearInterval(t); };
  }, [load]);

  // Kjører en handling. I nettleseren endres eksempeldataene lokalt.
  const run = async (action: string, data?: unknown, demo?: () => void) => {
    if (busy) return false;
    setBusy(true);
    const res = await call<Res>(action, data, true).catch(() => false as Res);
    setBusy(false);
    if (res && typeof res === 'object' && res.error) { showToast(res.error); return false; }
    if (!res) { showToast('Noe gikk galt'); return false; }
    if (isBrowser) demo?.(); else load();
    return true;
  };

  if (!d) return (
    <div className="page" style={{ background: BG, color: '#fff' }}>
      <div className="scroll col" style={{ paddingTop: 58 }}><Header title="Berging" /><SkeletonList rows={4} /></div>
    </div>
  );

  const swapDemo = isBrowser ? () => setD(d.role === 'kunde' ? DEMO_BERGER : DEMO_KUNDE) : undefined;
  return d.role === 'berger'
    ? <Berger d={d} setD={setD} run={run} onTitle={swapDemo} />
    : <Kunde d={d} setD={setD} run={run} busy={busy} onTitle={swapDemo} />;
}

type RunFn = (action: string, data?: unknown, demo?: () => void) => Promise<boolean>;

/* ---------- kunde ---------- */

function Kunde({ d, setD, run, busy, onTitle }: { d: Init; setD: (d: Init) => void; run: RunFn; busy: boolean; onTitle?: () => void }) {
  const live = useStore((s) => s.live);
  const [reason, setReason] = useState('');
  const [note, setNote] = useState('');
  const [near, setNear] = useState<Nearby | null>(live ? null : DEMO_NEAR);

  useEffect(() => { if (live && !d.order) call<Nearby | false>('nearby').then((r) => r && setNear(r)); }, [live, d.order]);

  if (d.order) return <Venter d={d} setD={setD} run={run} onTitle={onTitle} />;

  const none = d.available < 1;
  const submit = () => run('order', { reason, note }, () => setD({ ...d, order: { id: 9, status: 'open', reason, created: '22:09' } }));

  return (
    <div className="page" style={{ background: BG, color: '#fff' }}>
      <div className="scroll col" style={{ paddingTop: 58 }}>
        <Header title="Berging" onTitle={onTitle} right={<Pill text={none ? 'Ingen på vakt' : `${d.available} ${d.available === 1 ? 'berger' : 'bergere'} på vakt`} dot={none ? TM : GREEN} />} />
        <div className="row gap12" style={{ ...card, alignItems: 'center' }}>
          <Tile i={I.faLocationDot} />
          <div className="col fill" style={{ minWidth: 0 }}>
            <span className="ellip" style={{ fontSize: 14, fontWeight: 600 }}>{near?.place || 'Henter posisjon'}</span>
            <span className="ellip" style={{ fontSize: 12, color: TS }}>{near?.area ? `${near.area}, din posisjon` : 'Din posisjon'}</span>
          </div>
        </div>
        <span style={{ fontSize: 17, fontWeight: 600, margin: '18px 0 12px' }}>Hva har skjedd?</span>
        <div className="row" style={{ flexWrap: 'wrap', gap: 8, flex: 'none' }}>
          {d.reasons.map((r) => (
            <button key={r} onClick={() => setReason(r)} style={{ padding: '8px 14px', borderRadius: 999, fontSize: 13, fontWeight: reason === r ? 600 : 500, background: reason === r ? ACC : CARD, color: reason === r ? ON : TS }}>{r}</button>
          ))}
        </div>
        <input value={note} onChange={(e) => setNote(e.target.value.slice(0, 160))} placeholder="Kommentar til bergeren"
          style={{ marginTop: 14, height: 48, borderRadius: 14, background: CARD, padding: '0 16px', fontSize: 14, color: '#fff', flex: 'none' }} />
        {near?.plate && (
          <>
            <span style={{ fontSize: 17, fontWeight: 600, margin: '18px 0 12px' }}>Kjøretøy</span>
            <div className="row gap12" style={{ ...card, alignItems: 'center' }}>
              <Tile i={I.faCarSide} />
              <div className="col fill" style={{ minWidth: 0 }}>
                <span className="ellip" style={{ fontSize: 14, fontWeight: 600 }}>{near.model}</span>
                <span className="ellip" style={{ fontSize: 12, color: TS }}>{near.plate} · står ved deg</span>
              </div>
              <Icon i={I.faCheck} size={14} color={ACC} />
            </div>
          </>
        )}
      </div>
      <div style={{ padding: '10px 16px 44px', flex: 'none' }} className="row">
        <Btn onClick={submit} disabled={!reason || none || busy}><Icon i={I.faTruckPickup} size={15} />Bestill tauing</Btn>
      </div>
    </div>
  );
}

function Venter({ d, setD, run, onTitle }: { d: Init; setD: (d: Init) => void; run: RunFn; onTitle?: () => void }) {
  const ask = useStore((s) => s.ask);
  const o = d.order!;
  const taken = o.status === 'taken';
  const steps: [string, string | undefined, boolean][] = [['Bestilt', o.created, true], ['Godtatt av berger', o.accepted, taken], ['Bergeren er fremme', undefined, false]];
  return (
    <div className="page" style={{ background: BG, color: '#fff' }}>
      <div className="scroll col gap14" style={{ paddingTop: 58 }}>
        <Header title="Berging" onTitle={onTitle} />
        <div className="col gap14" style={{ ...card, padding: '20px 16px' }}>
          <div className="row gap12" style={{ alignItems: 'center' }}>
            <Tile i={I.faTruckPickup} color={ON} bg={ACC} size={48} />
            <div className="col fill" style={{ minWidth: 0 }}>
              <span style={{ fontSize: 20, fontWeight: 700 }}>{taken ? 'Berger på vei' : 'Venter på berger'}</span>
              <span className="ellip" style={{ fontSize: 12, color: TS }}>{taken ? `${o.worker} · ${d.company}` : `${o.reason} · ${d.company}`}</span>
            </div>
          </div>
          {taken && o.eta !== undefined && (
            <div className="row gap6" style={{ alignItems: 'center', fontSize: 13, fontWeight: 500, color: TS }}><Icon i={I.faClock} size={13} />Ca. {o.eta} min unna</div>
          )}
        </div>
        <div className="col" style={{ ...card, padding: '8px 16px' }}>
          {steps.map(([l, t, done]) => (
            <div key={l} className="row gap12" style={{ alignItems: 'center', padding: '10px 0' }}>
              <span className="center" style={{ width: 22, height: 22, borderRadius: 11, background: done ? ACC : TILE, flex: 'none' }}>{done && <Icon i={I.faCheck} size={11} color={ON} />}</span>
              <span className="fill" style={{ fontSize: 14, fontWeight: done ? 600 : 500, color: done ? '#f2f3f5' : TM }}>{l}</span>
              {t && <span style={{ fontSize: 12, color: TM }}>{t}</span>}
            </div>
          ))}
        </div>
        {taken && o.number && (
          <div className="row gap10" style={{ flex: 'none' }}>
            <Btn kind="secondary" onClick={() => startCall([o.worker ?? d.company], [o.number!])}><Icon i={I.faPhone} size={15} />Ring</Btn>
            <Btn kind="secondary" onClick={() => { useStore.setState({ msgIntent: { to: o.worker ?? d.company, number: o.number } }); useStore.getState().open('meldinger'); }}><Icon i={I.faComment} size={15} />Melding</Btn>
          </div>
        )}
      </div>
      <div style={{ padding: '10px 16px 44px', flex: 'none' }} className="row">
        <Btn kind="ghost" style={{ color: RED }} onClick={() => ask('Avlyse bestillingen?', () => run('cancel', undefined, () => setD({ ...d, order: undefined })), 'Avlys')}>Avlys bestilling</Btn>
      </div>
    </div>
  );
}

/* ---------- ansatt ---------- */

function Berger({ d, setD, run, onTitle }: { d: Init; setD: (d: Init) => void; run: RunFn; onTitle?: () => void }) {
  const ask = useStore((s) => s.ask);
  const [tab, setTab] = useState<'o' | 'a' | 'h'>(d.active ? 'a' : 'o');
  const [pick, setPick] = useState<Row | null>(null);
  const a = d.active;

  const toggleDuty = () => run('duty', undefined, () => setD({ ...d, onDuty: !d.onDuty }));
  const duty = <Pill text={d.onDuty ? 'På vakt' : 'Av vakt'} dot={d.onDuty ? GREEN : TM} onClick={toggleDuty} />;
  const accept = (r: Row) => run('accept', { id: r.id }, () => setD({ ...d, active: { ...DEMO_ACTIVE, id: r.id, kind: r.kind } })).then((ok) => { if (ok) setTab('a'); });

  return (
    <div className="page" style={{ background: BG, color: '#fff' }}>
      <div className="scroll col" style={{ paddingTop: 58 }}>
        {tab === 'o' && (
          <>
            <Header title="Oppdrag" onTitle={onTitle} right={duty} />
            {!d.onDuty ? (
              <div className="col center gap12" style={{ ...card, padding: '28px 16px' }}>
                <Tile i={I.faTruckPickup} size={48} />
                <span style={{ fontSize: 15, fontWeight: 600 }}>Du er ikke på vakt</span>
                <Btn onClick={toggleDuty} style={{ width: '100%', flex: 'none' }}>Gå på vakt</Btn>
              </div>
            ) : (
              <div className="col gap10">
                {(d.jobs ?? []).map((r) => (
                  <button key={r.id} className="row gap12" onClick={() => !r.taken && !r.mine && setPick(r)} disabled={r.taken}
                    style={{ ...card, padding: '12px 14px 12px 12px', alignItems: 'center', textAlign: 'left', opacity: r.taken ? 0.6 : 1, cursor: r.taken ? 'default' : 'pointer' }}>
                    <Tile i={r.kind === 'politi' ? I.faShieldHalved : I.faCarBurst} color={r.taken ? TM : TS} />
                    <div className="col fill" style={{ minWidth: 0 }}>
                      <span className="ellip" style={{ fontSize: 14, fontWeight: 600, color: r.taken ? TM : '#f2f3f5' }}>{r.title}</span>
                      <span className="ellip" style={{ fontSize: 12, color: r.taken ? TM : TS }}>{r.mine ? 'Ditt oppdrag' : r.sub}</span>
                    </div>
                    <span style={{ fontSize: 12, fontWeight: 500, color: TM }}>{r.ago}</span>
                  </button>
                ))}
                {(d.jobs ?? []).length === 0 && <span style={{ textAlign: 'center', color: TM, fontSize: 13, marginTop: 20 }}>Ingen oppdrag akkurat nå</span>}
              </div>
            )}
          </>
        )}
        {tab === 'a' && (
          <>
            <Header title="Aktivt" onTitle={onTitle} right={a ? <Pill text={a.kind === 'politi' ? 'Inntauing' : 'Kunde'} dot={ACC} /> : duty} />
            {!a ? (
              <span style={{ textAlign: 'center', color: TM, fontSize: 13, marginTop: 20 }}>Du har ikke noe oppdrag</span>
            ) : (
              <div className="col gap14">
                {a.plate && (
                  <div className="col gap4" style={{ ...card, padding: '18px 16px' }}>
                    <span style={{ fontSize: 26, fontWeight: 700 }}>{a.plate}</span>
                    {a.model && <span style={{ fontSize: 13, color: TS }}>{a.model}</span>}
                  </div>
                )}
                <div className="col" style={{ ...card, padding: '6px 16px' }}>
                  {a.rows.map(([l, v]) => (
                    <div key={l} className="row gap12" style={{ padding: '9px 0' }}>
                      <span className="fill" style={{ fontSize: 13, color: TS }}>{l}</span>
                      <span style={{ fontSize: 13, fontWeight: 600, textAlign: 'right', maxWidth: 200 }}>{v}</span>
                    </div>
                  ))}
                </div>
                <div className="row gap10" style={{ flex: 'none' }}>
                  <Btn onClick={() => run('waypoint', undefined, () => undefined).then((ok) => ok && useStore.getState().showToast('GPS satt'))}><Icon i={I.faLocationArrow} size={15} />Sett GPS</Btn>
                  {a.canCall && a.number && <Btn kind="secondary" onClick={() => startCall(['Kunde'], [a.number!])}><Icon i={I.faPhone} size={15} />Ring</Btn>}
                </div>
                {a.kind === 'kunde' && (
                  <Btn kind="secondary" style={{ flex: 'none' }} onClick={() => ask('Er tauingen ferdig?', () => run('finish', undefined, () => setD({ ...d, active: undefined })), 'Fullført')}>
                    <Icon i={I.faCheck} size={15} />Fullført
                  </Btn>
                )}
                <Btn kind="ghost" style={{ color: TM, flex: 'none' }} onClick={() => ask('Gi fra deg oppdraget?', () => run('release', undefined, () => setD({ ...d, active: undefined })), 'Gi fra meg')}>Gi fra meg oppdraget</Btn>
              </div>
            )}
          </>
        )}
        {tab === 'h' && (
          <>
            <Header title="Historikk" onTitle={onTitle} />
            <div className="col gap10">
              {(d.history ?? []).map((h, i) => (
                <div key={i} className="row gap12" style={{ ...card, padding: '12px 14px 12px 12px', alignItems: 'center' }}>
                  <Tile i={h.kind === 'politi' ? I.faShieldHalved : I.faCarBurst} />
                  <div className="col fill" style={{ minWidth: 0 }}>
                    <span className="ellip" style={{ fontSize: 14, fontWeight: 600 }}>{h.customer}{h.plate ? ` · ${h.plate}` : ''}</span>
                    <span className="ellip" style={{ fontSize: 12, color: TS }}>{h.reason} · {h.place}</span>
                  </div>
                  <div className="col" style={{ alignItems: 'flex-end' }}>
                    <span style={{ fontSize: 12, color: TM }}>{h.at}</span>
                    {h.payout > 0 && <span style={{ fontSize: 13, fontWeight: 600 }}>{kroner(h.payout)}</span>}
                  </div>
                </div>
              ))}
              {(d.history ?? []).length === 0 && <span style={{ textAlign: 'center', color: TM, fontSize: 13, marginTop: 20 }}>Ingen fullførte oppdrag ennå</span>}
            </div>
          </>
        )}
        <Spacer h={12} />
      </div>
      <div className="row" style={{ height: 60, borderTop: '1px solid rgba(255,255,255,.07)', justifyContent: 'space-around', marginBottom: 28, flex: 'none' }}>
        {([['o', I.faTruckPickup, 'Oppdrag'], ['a', I.faRoute, 'Aktivt'], ['h', I.faClockRotateLeft, 'Historikk']] as const).map(([k, ic, l]) => (
          <button key={k} className="col center gap4" onClick={() => setTab(k)} style={{ color: tab === k ? ACC : TM, fontSize: 11, fontWeight: 500, width: 90 }}><Icon i={ic} size={18} />{l}</button>
        ))}
      </div>
      <Sheet open={!!pick} title={pick?.title ?? ''} onClose={() => setPick(null)}>
        {pick && (
          <div className="col gap14" style={{ paddingBottom: 6 }}>
            <span style={{ fontSize: 13, color: TS }}>{pick.sub}</span>
            <Btn style={{ flex: 'none' }} onClick={() => { const r = pick; setPick(null); accept(r); }}>Godta oppdrag</Btn>
          </div>
        )}
      </Sheet>
    </div>
  );
}
