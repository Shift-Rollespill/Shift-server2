import { useCallback, useEffect, useRef, useState } from 'react';
import { leaderboard, me } from '../data';
import * as I from '../icons';
import { fetchNui } from '../nui';
import { useStore } from '../store';
import { Icon, Spacer, SubTop } from '../ui';

// Samme spill og samme toppliste (shift_fruitos_scores, game = 'stabel') som Stack i FruitOS-arkaden.
const W = 376, BH = 26, BASE = 220;
type Block = { x: number; w: number };

export default function Stack() {
  const [view, setView] = useState<'spill' | 'topp'>('spill');
  const [best, setBest] = useState(41);
  if (view === 'topp') return <Toppliste best={best} onBack={() => setView('spill')} />;
  return <Game best={best} onBest={setBest} onTop={() => setView('topp')} />;
}

function Game({ best, onBest, onTop }: { best: number; onBest: (n: number) => void; onTop: () => void }) {
  const [stack, setStack] = useState<Block[]>([{ x: (W - BASE) / 2, w: BASE }]);
  const [cur, setCur] = useState<Block & { dir: number }>({ x: 0, w: BASE, dir: 1 });
  const [over, setOver] = useState(false);
  const [paused, setPaused] = useState(false);
  const raf = useRef(0);
  const score = stack.length - 1;

  useEffect(() => {
    if (over || paused) return;
    let last = performance.now();
    const loop = (t: number) => {
      const dt = (t - last) / 16.7; last = t;
      setCur((c) => {
        const speed = 3 + Math.min(score, 30) * 0.12;
        let x = c.x + c.dir * speed * dt, dir = c.dir;
        if (x + c.w > W) { x = W - c.w; dir = -1; }
        if (x < 0) { x = 0; dir = 1; }
        return { ...c, x, dir };
      });
      raf.current = requestAnimationFrame(loop);
    };
    raf.current = requestAnimationFrame(loop);
    return () => cancelAnimationFrame(raf.current);
  }, [over, paused, score]);

  const drop = useCallback(() => {
    if (paused) return;
    if (over) { setStack([{ x: (W - BASE) / 2, w: BASE }]); setCur({ x: 0, w: BASE, dir: 1 }); setOver(false); return; }
    const top = stack[stack.length - 1];
    const left = Math.max(top.x, cur.x), right = Math.min(top.x + top.w, cur.x + cur.w);
    const w = right - left;
    if (w <= 0) {
      setOver(true);
      if (score > best) onBest(score);
      fetchNui('submitScore', { game: 'stabel', score });
      return;
    }
    setStack([...stack, { x: left, w }]);
    setCur({ x: cur.dir > 0 ? 0 : W - w, w, dir: cur.dir > 0 ? 1 : -1 });
  }, [stack, cur, over, paused, score, best, onBest]);

  useEffect(() => { const k = (e: KeyboardEvent) => { if (e.code === 'Space') drop(); }; window.addEventListener('keydown', k); return () => window.removeEventListener('keydown', k); }, [drop]);

  const visible = stack.slice(-18);
  const color = (i: number) => { const t = Math.min(i, 40) / 40; return `rgb(${Math.round(245 - 70 * t)}, ${Math.round(184 - 80 * t)}, ${Math.round(61 + 90 * t)})`; };
  return (
    <div className="page" style={{ background: '#141517', color: '#fff' }} onClick={drop}>
      <div className="row" style={{ position: 'absolute', top: 60, left: 16, right: 16, justifyContent: 'space-between', zIndex: 2 }}>
        <button className="center" onClick={(e) => { e.stopPropagation(); setPaused(!paused); }} style={{ width: 40, height: 40, borderRadius: 20, background: '#2d3035' }}><Icon i={paused ? I.faPlay : I.faPause} size={13} /></button>
        <button className="center" onClick={(e) => { e.stopPropagation(); onTop(); }} style={{ width: 40, height: 40, borderRadius: 20, background: '#2d3035' }}><Icon i={I.faTrophy} size={15} color="#f5b83d" /></button>
      </div>
      <div className="col center" style={{ position: 'absolute', top: 80, left: 0, right: 0 }}>
        <span style={{ fontSize: 56, fontWeight: 700, lineHeight: 1.1 }}>{score}</span>
        <span style={{ fontSize: 13, color: '#b4bac1' }}>{over ? 'Trykk for å prøve igjen' : `Rekord ${best}`}</span>
      </div>
      <div style={{ position: 'absolute', left: 0, right: 0, bottom: 110, height: 560 }}>
        {visible.map((b, i) => (
          <div key={stack.length - visible.length + i} style={{ position: 'absolute', left: b.x, width: b.w, height: BH, bottom: i * (BH + 2), borderRadius: 4, background: color(stack.length - visible.length + i) }} />
        ))}
        {!over && <div style={{ position: 'absolute', left: cur.x, width: cur.w, height: BH, bottom: visible.length * (BH + 2), borderRadius: 4, background: '#fff' }} />}
      </div>
      {!over && score === 0 && <div style={{ position: 'absolute', bottom: 70, left: 0, right: 0, textAlign: 'center', fontSize: 13, color: '#b4bac1' }}>Trykk for å slippe blokken</div>}
    </div>
  );
}

function Toppliste({ best, onBack }: { best: number; onBack: () => void }) {
  const live = useStore((st) => st.live);
  const myName = useStore((st) => st.myName);
  const [rows, setRows] = useState(live ? [] : leaderboard);
  useEffect(() => { fetchNui<{ name: string; score: number }[]>('getScores', { game: 'stabel' }).then((r) => r && setRows(r.map((x) => [x.name, x.score]))); }, []);
  const AMBER = '#f5b83d';
  return (
    <div className="page" style={{ background: '#141517', color: '#fff' }}>
      <Spacer h={50} />
      <SubTop title="Toppliste" sub="Stack · samme liste som på PC" onBack={onBack} />
      <div className="scroll col gap6" style={{ paddingTop: 16 }}>
        <div className="row gap12" style={{ padding: '0 14px', height: 64, borderRadius: 10, background: 'rgba(245,184,61,.14)', boxShadow: `inset 0 0 0 1px rgba(245,184,61,.5)` }}>
          <span style={{ fontWeight: 700, color: AMBER }}>#6</span>
          <div className="col fill"><span className="t-name">{live ? myName : me.name} (deg)</span><span className="t-small">Beste: {best}</span></div>
        </div>
        {rows.map(([n, v], i) => (
          <div key={n} className="row gap12" style={{ padding: '12px 14px', borderRadius: 10, background: '#232629' }}>
            <span style={{ width: 22, fontWeight: 700, color: i < 3 ? AMBER : '#949aa1' }}>{i + 1}</span>
            <span className="fill t-name">{n}</span><span className="t-btn" style={{ fontSize: 14 }}>{v}</span>
          </div>
        ))}
      </div>
      <div style={{ padding: '8px 16px 44px' }}><button className="btn" style={{ background: AMBER, color: '#2a1a00' }} onClick={onBack}><Icon i={I.faPlay} size={13} />Spill igjen</button></div>
    </div>
  );
}
