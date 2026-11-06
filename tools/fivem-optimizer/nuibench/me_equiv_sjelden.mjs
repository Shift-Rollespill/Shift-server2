// Equivalence harness: old vs new qbx_core html/me.html script under a stub DOM.
// Same random message stream, same frame ticks -> compare every element's class + transform per tick.
import { readFileSync } from 'node:fs';
import vm from 'node:vm';

const [, , oldFile, newFile, seedArg, ticksArg] = process.argv;
const script = (f) => readFileSync(f, 'utf8').match(/<script>([\s\S]*?)<\/script>/)[1];

function makeEnv(src) {
  let now = 0;
  let rafQ = [];
  let rafCalls = 0;
  const timers = [];
  const els = [];
  const body = {
    children: [],
    appendChild(el) { el.parentNode = body; this.children.push(el); },
    removeChild(el) { el.parentNode = null; this.children = this.children.filter((c) => c !== el); },
  };
  const mkEl = () => {
    const cls = new Set();
    const el = {
      parentNode: null, textContent: '', style: { transform: '' }, _id: els.length,
      classList: { add: (c) => cls.add(c), remove: (c) => cls.delete(c), contains: (c) => cls.has(c) },
      set className(v) { cls.clear(); v.split(/\s+/).filter(Boolean).forEach((c) => cls.add(c)); },
      get className() { return [...cls].sort().join(' '); },
    };
    els.push(el);
    return el;
  };
  let handler = null;
  const ctx = {
    document: { createElement: mkEl, body },
    window: { innerWidth: 1920, innerHeight: 1080, addEventListener: (t, f) => { if (t === 'message') handler = f; } },
    requestAnimationFrame: (cb) => { rafCalls++; rafQ.push(cb); return rafQ.length; },
    setTimeout: (f, t) => { const id = timers.length + 1; timers.push({ id, at: now + (t || 0), f, done: false }); return id; },
    clearTimeout: (id) => { const t = timers.find((x) => x.id === id); if (t) t.done = true; },
    Math,
  };
  vm.createContext(ctx);
  vm.runInContext(src, ctx);
  return {
    send(m) { handler({ data: m }); },
    tick() {
      now += 16;
      for (const t of timers) if (!t.done && t.at <= now) { t.done = true; t.f(); }
      const q = rafQ; rafQ = [];
      for (const cb of q) cb(now);
    },
    snapshot() {
      return body.children.map((e) => `${e._id}|${e.textContent}|${e.className}|${e.style.transform}`).join('\n');
    },
    get rafCalls() { return rafCalls; },
  };
}

let seed = Number(seedArg || 1);
const rnd = () => { seed = (seed + 0x6D2B79F5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const TICKS = Number(ticksArg || 20000);
const RATE = Number(process.argv[6] || 0.01);

const A = makeEnv(script(oldFile));
const B = makeEnv(script(newFile));
let diffs = 0, idleTicks = 0;
const live = new Set();
for (let i = 0; i < TICKS; i++) {
  const r = rnd();
  const msgs = [];
  if (r < RATE) { const id = 1 + Math.floor(rnd() * 4); live.add(id); msgs.push({ action: 'meShow', id, text: 'tekst ' + i }); }
  else if (r < RATE * 6) { const id = 1 + Math.floor(rnd() * 4); live.delete(id); msgs.push({ action: 'meHide', id }); }
  if (rnd() < 0.5) {
    const items = [];
    for (let id = 1; id <= 4; id++) if (rnd() < 0.8) items.push({ id, v: rnd() < 0.85, x: rnd(), y: rnd() });
    msgs.push({ action: 'mePos', items });
  }
  for (const m of msgs) { A.send(JSON.parse(JSON.stringify(m))); B.send(JSON.parse(JSON.stringify(m))); }
  A.tick(); B.tick();
  if (A.snapshot() !== B.snapshot()) {
    diffs++;
    if (diffs <= 3) console.log('DIFF at tick', i, '\nold:\n' + A.snapshot() + '\nnew:\n' + B.snapshot());
  }
  if (A.snapshot() === '') idleTicks++;
}
console.log(JSON.stringify({ seed: seedArg, ticks: TICKS, diffs, idleTicks, rafOld: A.rafCalls, rafNew: B.rafCalls }));
