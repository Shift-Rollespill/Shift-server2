import { useCallback, useEffect, useState } from 'react';
import { employees as seedEmployees, kr } from '../data';
import * as I from '../icons';
import { useStore } from '../store';
import { fetchNui, isBrowser } from '../nui';
import { startCall } from './telefon';
import { Avatar, Icon, NearbySheet, Search, Sheet, SheetRow, SkeletonList, Spacer, SubTop, nearName } from '../ui';

type View = 'oversikt' | 'ansatte' | 'lonn';
type Emp = { cid: string; name: string; grade: string; level: number; online: boolean; onduty: boolean; payment: number; number?: string; me?: boolean };
type Grade = { level: number; name: string; payment: number };
type FirmaData = {
  none?: boolean; job: string; label: string; grade: string; level: number; onduty: boolean; payment: number; boss: boolean;
  hoursWeek: number; payEvery?: number; balance?: number;
  colleagues: { name: string; grade: string; number?: string }[];
  employees?: Emp[]; grades?: Grade[]; payGrades: Grade[];
};
type Result = { ok: boolean; message?: string };

const initialsOf = (n: string) => n.split(' ').map((w) => w[0] ?? '').join('').slice(0, 2).toUpperCase();
const hours = (s: number) => `${Math.floor(s / 3600)} t ${Math.floor((s % 3600) / 60)} min`;

// Testdata i nettleseren, i samme form som serveren sender.
const DEMO_GRADES: Grade[] = [{ level: 0, name: 'Lærling', payment: 150 }, { level: 1, name: 'Mekaniker', payment: 250 }, { level: 2, name: 'Erfaren mekaniker', payment: 350 }, { level: 3, name: 'Verkstedleder', payment: 500 }];
const demo = (boss: boolean): FirmaData => ({
  job: 'mechanic', label: 'Oslo Bilpleie', grade: boss ? 'Verkstedleder' : 'Mekaniker', level: boss ? 3 : 1, onduty: true, payment: boss ? 500 : 250, boss,
  hoursWeek: 22 * 3600, payEvery: 10, balance: 248300,
  colleagues: seedEmployees.filter((e) => e.onDuty).map((e) => ({ name: e.name, grade: e.role, number: '41234567' })),
  employees: seedEmployees.map((e, i) => ({ cid: `CID${i}`, name: e.name, grade: e.role, level: DEMO_GRADES.find((g) => g.name === e.role)?.level ?? 1, online: e.onDuty, onduty: e.onDuty, payment: e.pay, number: '41234567' })),
  grades: DEMO_GRADES.slice(0, 3), payGrades: DEMO_GRADES,
});

export default function Firma() {
  const { live, showToast } = useStore();
  const [boss, setBoss] = useState(true);
  const [data, setData] = useState<FirmaData | null>(live ? null : demo(true));
  const [view, setView] = useState<View>('oversikt');
  const load = useCallback(async () => {
    if (!live) return setData(demo(boss));
    const res = await fetchNui<FirmaData | false>('getFirma');
    setData(res || { none: true } as FirmaData);
  }, [live, boss]);
  useEffect(() => { load(); }, [load]);

  const act = async (name: string, payload: unknown, okText: string) => {
    if (!live) { showToast(okText); return true; }
    const res = await fetchNui<Result>(name, payload);
    showToast(res?.message || (res?.ok ? okText : 'Det gikk ikke'));
    if (res?.ok) load();
    return !!res?.ok;
  };

  const back = () => setView('oversikt');
  if (!data) return <div className="page"><div className="pad-top" /><div className="scroll"><SkeletonList rows={4} /></div></div>;
  if (data.none) return (
    <div className="page">
      <div className="pad-top" />
      <div className="t-xl" style={{ padding: '0 16px' }}>Firma</div>
      <div className="fill center t-body sec" style={{ paddingBottom: 80 }}>Du er ikke ansatt i en bedrift</div>
    </div>
  );
  if (view === 'ansatte' && data.boss) return <Ansatte data={data} onBack={back} act={act} />;
  if (view === 'lonn' && data.boss) return <Lonn data={data} onBack={back} />;
  return (
    <div className="page">
      <div className="pad-top" />
      <div className="scroll col gap10">
        <div className="row" style={{ justifyContent: 'space-between' }}>
          <div className="t-xl">Firma</div>
          {isBrowser && <button className="chip" onClick={() => setBoss(!boss)}>{boss ? 'Sjefvisning' : 'Ansattvisning'}</button>}
        </div>
        <div className="list-card" style={{ height: 64, borderRadius: 10 }}>
          <div className="icon-box" style={{ width: 40, height: 40, borderRadius: 10 }}><Icon i={I.faBriefcase} size={16} /></div>
          <div className="col fill"><span className="t-name">{data.label}</span><span className="t-small">{data.boss ? `Du er ${data.grade.toLowerCase()} · sjef` : `Du er ${data.grade.toLowerCase()}`}</span></div>
        </div>
        <DutyCard onduty={data.onduty} onDuty={async () => {
          const on = live ? await fetchNui<boolean | null>('firmaDuty') : !data.onduty;
          if (on === null || on === undefined) return;
          // Sjefen står også i ansattlista; den oppdateres med det samme.
          setData({ ...data, onduty: on, employees: data.employees?.map((e) => (e.me ? { ...e, onduty: on } : e)) });
          showToast(on ? 'Du er på jobb' : 'Du er av vakt');
        }} />
        {data.boss ? <BossHome data={data} go={setView} /> : <EmployeeHome data={data} />}
      </div>
    </div>
  );
}

function BossHome({ data, go }: { data: FirmaData; go: (v: View) => void }) {
  const emps = data.employees ?? [];
  const pay = emps.filter((e) => e.onduty).reduce((a, b) => a + b.payment, 0);
  return (
    <>
      <div className="card col" style={{ padding: 16 }}>
        <span className="t-small">Bedriftskonto</span>
        <span style={{ fontSize: 28, fontWeight: 700 }}>{data.balance !== undefined && data.balance !== null ? kr(data.balance) : 'Ingen tilgang'}</span>
      </div>
      <div className="row gap8">
        <div className="card col fill" style={{ padding: '12px 14px' }}><span className="t-small">På jobb</span><span className="t-btn">{emps.filter((e) => e.onduty).length} av {emps.length}</span></div>
        <div className="card col fill" style={{ padding: '12px 14px' }}><span className="t-small">Lønn nå</span><span className="t-btn">{kr(pay)}{data.payEvery ? ` / ${data.payEvery} min` : ''}</span></div>
      </div>
      {([['ansatte', I.faUsers, 'Ansatte', `${emps.length} ansatte`], ['lonn', I.faSackDollar, 'Lønn', data.payEvery ? `Utbetales hvert ${data.payEvery}. minutt på jobb` : 'Per stilling']] as const).map(([k, ic, t, s]) => (
        <button key={k} className="list-card" style={{ borderRadius: 10 }} onClick={() => go(k)}>
          <Icon i={ic} size={15} />
          <div className="col fill"><span className="t-name">{t}</span><span className="t-small">{s}</span></div>
          <Icon i={I.faChevronRight} size={11} color="var(--tm)" />
        </button>
      ))}
    </>
  );
}

// Gå på / av vakt - for alle ansatte, også sjefen.
function DutyCard({ onduty, onDuty }: { onduty: boolean; onDuty: () => void }) {
  return (
    <div className="card col gap10" style={{ padding: 16 }}>
      <span className="row gap8" style={{ fontSize: 13, fontWeight: 500 }}><span style={{ width: 8, height: 8, borderRadius: 4, background: onduty ? 'var(--success)' : 'var(--tm)' }} />{onduty ? 'På jobb' : 'Ikke på jobb'}</span>
      <button className="btn primary" style={{ height: 46 }} onClick={onDuty}>
        <Icon i={I.faRightFromBracket} size={13} />{onduty ? 'Gå av vakt' : 'Gå på vakt'}
      </button>
    </div>
  );
}

function EmployeeHome({ data }: { data: FirmaData }) {
  return (
    <>
      <div className="row gap8">
        <div className="card col fill" style={{ padding: '12px 14px' }}><span className="t-small">På jobb denne uken</span><span className="t-btn">{hours(data.hoursWeek)}</span></div>
        <div className="card col fill" style={{ padding: '12px 14px' }}><span className="t-small">Lønn</span><span className="t-btn">{kr(data.payment)}{data.payEvery ? ` / ${data.payEvery} min` : ''}</span></div>
      </div>
      <span className="t-label" style={{ marginTop: 6 }}>Kolleger på jobb</span>
      {data.colleagues.map((e) => (
        <div key={e.name} className="list-card" style={{ borderRadius: 10 }}>
          <Avatar initials={initialsOf(e.name)} size={36} />
          <div className="col fill"><span className="t-name">{e.name}</span><span className="t-small">{e.grade}</span></div>
          {e.number && <button aria-label={`Ring ${e.name}`} className="center press" style={{ width: 34, height: 34, borderRadius: 17, background: 'var(--raised)', cursor: 'pointer' }} onClick={() => startCall([e.name], [e.number!])}><Icon i={I.faPhone} size={12} /></button>}
        </div>
      ))}
      {data.colleagues.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 10 }}>Ingen andre på jobb</div>}
    </>
  );
}

function Ansatte({ data, onBack, act }: { data: FirmaData; onBack: () => void; act: (name: string, payload: unknown, ok: string) => Promise<boolean> }) {
  const { ask } = useStore();
  const [q, setQ] = useState('');
  const [near, setNear] = useState(false);
  const [hire, setHire] = useState<{ id: number; name: string } | null>(null);
  const [manage, setManage] = useState<Emp | null>(null);
  const [regrade, setRegrade] = useState<Emp | null>(null);
  const grades = data.grades ?? [];
  const list = (data.employees ?? []).filter((e) => e.name.toLowerCase().includes(q.toLowerCase()));
  return (
    <div className="page">
      <Spacer h={50} />
      <SubTop title="Ansatte" sub={`${data.label} · ${data.employees?.length ?? 0} ansatte`} onBack={onBack} />
      <div style={{ padding: '14px 16px 10px' }}><Search placeholder="Søk i ansatte" value={q} onChange={setQ} /></div>
      <div className="scroll col gap6">
        {list.map((e) => (
          <button key={e.cid} className="list-card" style={{ borderRadius: 10, textAlign: 'left' }} onClick={() => !e.me && setManage(e)}>
            <Avatar initials={initialsOf(e.name)} />
            <div className="col fill" style={{ minWidth: 0 }}><span className="t-name ellip">{e.name}{e.me ? ' (deg)' : ''}</span><span className="t-small">{e.grade}</span></div>
            <span className="row gap6 t-small" style={{ color: e.onduty ? 'var(--tp)' : 'var(--tm)' }}><span style={{ width: 7, height: 7, borderRadius: 4, background: e.onduty ? 'var(--success)' : 'var(--tm)' }} />{e.onduty ? 'På jobb' : e.online ? 'Fri' : 'Borte'}</span>
          </button>
        ))}
        {list.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 20 }}>Ingen ansatte</div>}
      </div>
      {grades.length > 0 && <div style={{ padding: '8px 16px 44px' }}><button className="btn primary" onClick={() => setNear(true)}>Ansett ny</button></div>}
      <NearbySheet open={near} title="Ansett ny" action="Velg" onClose={() => setNear(false)} onPick={(p) => { setNear(false); setTimeout(() => setHire({ id: p.id, name: p.name ?? `${nearName(p)} (ID ${p.id})` }), 220); }} />
      <Sheet open={!!hire} title={`Velg rang for ${hire?.name ?? ''}`} onClose={() => setHire(null)}>
        {grades.map((g) => (
          <button key={g.level} className="sheet-row" onClick={() => { const h = hire; setHire(null); if (h) act('firmaHire', { id: h.id, grade: g.level }, `${h.name} er ansatt`); }}>
            <div className="icon-box"><span style={{ fontWeight: 700, fontSize: 13 }}>{g.level}</span></div>
            <div className="col fill"><span className="t-btn">{g.name}</span><span className="t-small">{kr(g.payment)} i lønn</span></div>
            <Icon i={I.faChevronRight} size={11} color="var(--tm)" />
          </button>
        ))}
      </Sheet>
      <Sheet open={!!manage} title={manage?.name ?? ''} onClose={() => setManage(null)}>
        {manage && <>
          <div className="t-small" style={{ marginTop: -4 }}>{manage.grade}</div>
          {manage.number && <SheetRow icon={I.faPhone} title="Ring" onClick={() => { const m = manage; setManage(null); startCall([m.name], [m.number!]); }} />}
          {grades.length > 0 && <SheetRow icon={I.faArrowUp} title="Endre rang" onClick={() => { const m = manage; setManage(null); setTimeout(() => setRegrade(m), 220); }} />}
          <SheetRow icon={I.faRightFromBracket} title="Si opp" danger onClick={() => { const m = manage; setManage(null); ask(`Si opp ${m.name}?`, () => act('firmaFire', { cid: m.cid }, `${m.name} er sagt opp`), 'Si opp'); }} />
        </>}
      </Sheet>
      <Sheet open={!!regrade} title={`Ny rang for ${regrade?.name ?? ''}`} onClose={() => setRegrade(null)}>
        {grades.map((g) => (
          <button key={g.level} className="sheet-row" onClick={() => { const r = regrade; setRegrade(null); if (r) act('firmaGrade', { cid: r.cid, grade: g.level }, `${r.name} er nå ${g.name.toLowerCase()}`); }}>
            <div className="icon-box"><span style={{ fontWeight: 700, fontSize: 13 }}>{g.level}</span></div>
            <div className="col fill"><span className="t-btn">{g.name}</span></div>
            {regrade?.level === g.level && <Icon i={I.faCheck} size={12} color="var(--acc)" />}
          </button>
        ))}
      </Sheet>
    </div>
  );
}

function Lonn({ data, onBack }: { data: FirmaData; onBack: () => void }) {
  const emps = data.employees ?? [];
  return (
    <div className="page">
      <Spacer h={50} />
      <SubTop title="Lønn" sub={data.payEvery ? `Utbetales hvert ${data.payEvery}. minutt på jobb` : 'Per stilling'} onBack={onBack} />
      <div className="scroll col gap6" style={{ paddingTop: 14 }}>
        <div className="card col" style={{ padding: '14px 16px', marginBottom: 6 }}><span className="t-small">Utbetales nå til de på jobb</span><span style={{ fontSize: 26, fontWeight: 700 }}>{kr(emps.filter((e) => e.onduty).reduce((a, b) => a + b.payment, 0))}</span></div>
        <span className="t-label">Stillinger</span>
        {data.payGrades.map((g) => (
          <div key={g.level} className="list-card" style={{ borderRadius: 10 }}>
            <div className="col fill"><span className="t-name">{g.name}</span><span className="t-small">{emps.filter((e) => e.level === g.level).length} ansatte</span></div>
            <span className="t-btn">{kr(g.payment)}</span>
          </div>
        ))}
      </div>
    </div>
  );
}
