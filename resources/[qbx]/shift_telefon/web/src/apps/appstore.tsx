import { useState } from 'react';
import { motion } from 'framer-motion';
import * as I from '../icons';
import { useStore } from '../store';
import { Icon, SkeletonList, Spacer, useLoading } from '../ui';
import { Tile } from '../ui/shell';
import { APPS, usable } from './meta';

const ALL = ['mobilbank', 'lifeinvader', 'torget', 'garasje', 'eiendom', 'firma', 'stack', 'crypto'];

export default function AppStore() {
  const { installed, set, open, live } = useStore();
  const STORE = ALL.filter((id) => usable(id, live));
  const [tab, setTab] = useState<'u' | 'i'>('u');
  const [loading, setLoading] = useState<string | null>(null);
  const [detail, setDetail] = useState<string | null>(null);
  const listLoading = useLoading();
  const install = (id: string) => {
    setLoading(id);
    setTimeout(() => { set({ installed: [...useStore.getState().installed, id] }); setLoading(null); }, 1400);
  };
  const explore = STORE.filter((id) => !installed.includes(id));
  const mine = [...STORE.filter((id) => installed.includes(id)), ...Object.keys(APPS).filter((id) => APPS[id].system && usable(id, live))];
  const Action = ({ id }: { id: string }) => APPS[id].system ? (
    <span className="t-small" style={{ border: '1px solid var(--line)', padding: '4px 10px', borderRadius: 8 }}>System</span>
  ) : installed.includes(id) ? (
    <button className="chip on" style={{ fontWeight: 600 }} onClick={(e) => { e.stopPropagation(); open(id); }}>Åpne</button>
  ) : loading === id ? (
    <motion.span animate={{ rotate: 360 }} transition={{ repeat: Infinity, duration: 0.9, ease: 'linear' }} className="center" style={{ width: 36, height: 36, borderRadius: 18, background: 'var(--raised)', color: 'var(--acc)' }}><Icon i={I.faCircleNotch} size={16} /></motion.span>
  ) : (
    <button className="center" onClick={(e) => { e.stopPropagation(); install(id); }} style={{ width: 36, height: 36, borderRadius: 18, background: 'var(--raised)' }}><Icon i={I.faCloudArrowDown} size={15} /></button>
  );

  if (detail) {
    const a = APPS[detail];
    return (
      <div className="page">
        <Spacer h={58} />
        <button className="row gap8" style={{ color: 'var(--acc)', padding: '0 16px', fontSize: 15, fontWeight: 500 }} onClick={() => setDetail(null)}><Icon i={I.faChevronLeft} size={13} />App Store</button>
        <div className="scroll" style={{ paddingTop: 16 }}>
          <div className="row gap16">
            <Tile id={detail} size={96} />
            <div className="col gap4">
              <span style={{ fontSize: 24, fontWeight: 700 }}>{a.name}</span>
              <span className="t-small">Gratis</span>
              <div className="row gap8" style={{ marginTop: 6 }}>{installed.includes(detail) ? <><button className="chip on" style={{ fontWeight: 600 }} onClick={() => open(detail)}>Åpne</button><button className="chip" style={{ color: 'var(--danger-text)', fontWeight: 600 }} onClick={() => useStore.getState().ask(`Fjerne ${a.name}?`, () => { set({ installed: useStore.getState().installed.filter((x) => x !== detail) }); setDetail(null); }, 'Fjern')}>Fjern</button></> : <button className="chip" style={{ background: 'var(--tp)', color: 'var(--bg-app)', fontWeight: 600, padding: '8px 20px', borderRadius: 16 }} onClick={() => install(detail)}>{loading === detail ? 'Laster ned …' : 'Last ned'}</button>}</div>
            </div>
          </div>
          <div className="row gap10" style={{ margin: '22px 0 18px', overflowX: 'auto' }}>
            <div style={{ flex: 'none', width: 150, height: 300, borderRadius: 16, overflow: 'hidden', position: 'relative', background: a.colors ? `linear-gradient(180deg, ${a.colors[1]}, #0e0f11)` : 'linear-gradient(180deg,#3a3e44,#0e0f11)' }}>
              <div style={{ fontWeight: 800, fontSize: 15, textAlign: 'center', marginTop: 16, color: '#fff' }}>Hele byen<br />på ett sted</div>
              <div style={{ position: 'absolute', left: 30, top: 90, width: 100, height: 206, borderRadius: 20, background: '#1a1c1f', transform: 'rotate(-12deg)', boxShadow: '-8px 16px 24px rgba(0,0,0,.6), inset 0 0 0 1.5px rgba(255,255,255,.15)' }}>
                <div style={{ margin: 8, display: 'flex', flexDirection: 'column', gap: 6 }}>{[0, 1, 2, 3].map((i) => <span key={i} style={{ height: 34, borderRadius: 6, background: '#2d3035' }} />)}</div>
              </div>
            </div>
            {[0, 1].map((i) => (
              <div key={i} className="col gap8" style={{ flex: 'none', width: 150, height: 300, borderRadius: 16, background: 'var(--card)', padding: 12 }}>
                <span style={{ width: 60, height: 8, borderRadius: 4, background: 'var(--tp)' }} />
                {[0, 1, 2, 3, 4].map((k) => <span key={k} style={{ height: i ? 28 : 40, borderRadius: 6, background: 'var(--raised)' }} />)}
              </div>
            ))}
          </div>
          <div className="t-body sec">{a.desc}</div>
        </div>
      </div>
    );
  }

  return (
    <div className="page">
      <div className="pad-top" />
      <div className="t-xl" style={{ padding: '0 16px 12px' }}>App Store</div>
      <div className="row gap6" style={{ padding: '0 16px 12px' }}>
        {([['u', `Utforsk (${explore.length})`], ['i', `Installert (${mine.length})`]] as const).map(([k, l]) => (
          <button key={k} onClick={() => setTab(k)} style={{ flex: 1, height: 42, borderRadius: 8, fontWeight: 600, background: tab === k ? 'var(--tp)' : 'var(--card)', color: tab === k ? 'var(--bg-app)' : 'var(--ts)' }}>{l}</button>
        ))}
      </div>
      <div className="scroll col gap6">
        {listLoading && <SkeletonList rows={6} height={70} />}
        {!listLoading && (tab === 'u' ? explore : mine).map((id) => (
          <div key={id} role="button" className="list-card" style={{ padding: "11px 12px", cursor: "pointer" }} onClick={() => !APPS[id].system && setDetail(id)}>
            <Tile id={id} size={48} />
            <div className="col fill"><span className="t-btn">{APPS[id].name}</span><span className="t-small">{tab === 'u' ? APPS[id].desc : APPS[id].system ? APPS[id].desc : 'Installert'}</span></div>
            <Action id={id} />
          </div>
        ))}
        {tab === 'u' && explore.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 30 }}>Du har alle appene</div>}
      </div>
    </div>
  );
}
