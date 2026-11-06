// Last-bench for shift_hud sin NUI: gammel mot ny build med SAMME meldingsstrøm.
// Laster hver build i hodeløs Edge (CDP), sender en scenario-strøm av NUI-meldinger
// (som Lua ville gjort) og måler hovedtråd-arbeid + tegning via Chrome-tracing.
//
// Bruk: node hudbench.mjs <gammel build-mappe> <ny build-mappe> [scenario] [gjentak]
//   scenario: kompass (kameraet snus, 20 Hz), heli (svevende helikopter, 10 Hz), ro (ingenting skjer)
import { spawn } from 'node:child_process';
import { mkdirSync } from 'node:fs';
import { readFile } from 'node:fs/promises';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';

const [, , OLD, NEW, SCENARIO = 'kompass', REPS = '3'] = process.argv;
const ROOTS = { old: path.resolve(OLD), new: path.resolve(NEW) };
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.svg': 'image/svg+xml',
  '.png': 'image/png', '.woff2': 'font/woff2', '.woff': 'font/woff', '.ttf': 'font/ttf', '.otf': 'font/otf' };
const srv = http.createServer(async (req, res) => {
  try {
    const [, which, ...rest] = decodeURIComponent(new URL(req.url, 'http://x').pathname).split('/');
    const f = path.join(ROOTS[which], ...rest);
    if (!f.startsWith(ROOTS[which])) throw 0;
    const data = await readFile(f);
    res.writeHead(200, { 'content-type': MIME[path.extname(f).toLowerCase()] || 'application/octet-stream' });
    res.end(data);
  } catch { res.writeHead(404); res.end(); }
});
await new Promise((r) => srv.listen(9336, '127.0.0.1', r));

const PORT = 9335;
const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const prof = path.join(os.tmpdir(), 'hudbench-edge');
mkdirSync(prof, { recursive: true });
const edge = spawn(EDGE, ['--headless=new', `--remote-debugging-port=${PORT}`, `--user-data-dir=${prof}`,
  '--no-first-run', '--disable-background-timer-throttling', '--disable-renderer-backgrounding',
  '--window-size=1920,1080', 'about:blank'], { stdio: 'ignore' });

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function j(url, method = 'GET') {
  for (let i = 0; i < 50; i++) { try { return await (await fetch(url, { method })).json(); } catch { await sleep(200); } }
  throw new Error('ingen devtools');
}
function connect(wsUrl) {
  const ws = new WebSocket(wsUrl);
  let id = 0; const pend = new Map(); const events = [];
  ws.onmessage = (m) => {
    const d = JSON.parse(m.data);
    if (d.id && pend.has(d.id)) { pend.get(d.id)(d); pend.delete(d.id); } else if (d.method) events.push(d);
  };
  const send = (method, params = {}) => new Promise((res) => { const i = ++id; pend.set(i, res); ws.send(JSON.stringify({ id: i, method, params })); });
  return new Promise((res) => { ws.onopen = () => res({ send, events, close: () => ws.close() }); });
}

// Meldingsstrømmen bygges i siden (setInterval), likt for gammel og ny build.
const SETUP = `
  window.GetParentResourceName = () => 'shift_hud';
  window.__post = (action, data) => window.dispatchEvent(new MessageEvent('message', { data: { action, data } }));
`;
const START = {
  kompass: `
    __post('UPDATE_MINIMAP_BOX', { top: 0.0625, left: 0.86875, width: 0.1125, height: 0.2, scale: 1, visibility: true });
    __post('UPDATE_STATS', { open: true, health: 100, armor: 0, hunger: 80, thirst: 70, stress: 0, voice: 3, talking: false });
    __post('UPDATE_COMPASS', { open: true, currentStreet: 'Alta Street', zone: 'Pillbox Hill', routeActive: false, heading: 0 });
    let h = 0; window.__n = 0;
    window.__iv = setInterval(() => { h = (h + 4.5) % 360; window.__n++; __post('UPDATE_COMPASS', { heading: h }); }, 50);`,
  heli: `
    __post('UPDATE_MINIMAP_BOX', { top: 0.0625, left: 0.86875, width: 0.1125, height: 0.2, scale: 1, visibility: true });
    __post('UPDATE_VEHICLE', { open: true, isHelicopter: true, speed: 0, speedUnit: 'KMT', altitude: 50, pitch: 0, roll: 0, rpm: 40, fuel: 80 });
    let t = 0; window.__n = 0; const last = {};
    // Svevende helikopter: små rykk i høyde/vinkel. ROUND=1 etterligner ny Lua (avrunding).
    window.__iv = setInterval(() => {
      t++;
      const raw = { altitude: 50 + Math.sin(t * 0.7) * 0.06, pitch: Math.sin(t * 1.3) * 0.04, roll: Math.cos(t * 0.9) * 0.04 };
      const v = window.ROUND ? { altitude: Math.round(raw.altitude * 2) / 2, pitch: Math.round(raw.pitch * 10) / 10, roll: Math.round(raw.roll * 10) / 10 } : raw;
      const changes = {}; let any = false;
      for (const k in v) if (last[k] !== v[k]) { last[k] = v[k]; changes[k] = v[k]; any = true; }
      if (any) { window.__n++; __post('UPDATE_VEHICLE', changes); }
    }, 100);`,
  ro: `
    __post('UPDATE_MINIMAP_BOX', { top: 0.0625, left: 0.86875, width: 0.1125, height: 0.2, scale: 1, visibility: true });
    __post('UPDATE_STATS', { open: true, health: 100, armor: 0, hunger: 80, thirst: 70, stress: 0, voice: 3, talking: false });
    __post('UPDATE_COMPASS', { open: true, currentStreet: 'Alta Street', zone: 'Pillbox Hill', heading: 10 });
    window.__n = 0;`,
};

const NAMES = ['Paint', 'RasterTask', 'UpdateLayerTree', 'Layerize', 'RecalculateStyles', 'UpdateLayoutTree', 'Layout',
  'PrePaint', 'CompositeLayers', 'FunctionCall', 'EventDispatch'];

async function run(which) {
  const t = await j(`http://127.0.0.1:${PORT}/json/new?about:blank`, 'PUT');
  const c = await connect(t.webSocketDebuggerUrl);
  await c.send('Page.enable');
  await c.send('Runtime.enable');
  await c.send('Page.addScriptToEvaluateOnNewDocument', { source: SETUP });
  await c.send('Page.navigate', { url: `http://127.0.0.1:9336/${which}/index.html` });
  await sleep(3000);
  if (SCENARIO === 'heli' && which === 'new') await c.send('Runtime.evaluate', { expression: 'window.ROUND = 1' });
  await c.send('Runtime.evaluate', { expression: START[SCENARIO] });
  await sleep(1000);
  await c.send('Tracing.start', { categories: 'devtools.timeline,disabled-by-default-devtools.timeline', transferMode: 'ReportEvents' });
  const n0 = (await c.send('Runtime.evaluate', { expression: 'window.__n', returnByValue: true })).result.result.value;
  await sleep(6000);
  const n1 = (await c.send('Runtime.evaluate', { expression: 'window.__n', returnByValue: true })).result.result.value;
  await c.send('Tracing.end');
  for (let i = 0; i < 100 && !c.events.some((e) => e.method === 'Tracing.tracingComplete'); i++) await sleep(100);
  const sum = {}; const cnt = {};
  for (const e of c.events) {
    if (e.method !== 'Tracing.dataCollected') continue;
    for (const ev of e.params.value) {
      if (!NAMES.includes(ev.name) || ev.ph !== 'X') continue;
      sum[ev.name] = (sum[ev.name] || 0) + (ev.dur || 0) / 1000;
      cnt[ev.name] = (cnt[ev.name] || 0) + 1;
    }
  }
  c.close();
  await j(`http://127.0.0.1:${PORT}/json/close/${t.id}`).catch(() => {});
  return { msgs: n1 - n0, sum, cnt };
}

const agg = { old: [], new: [] };
for (let r = 0; r < Number(REPS); r++) for (const w of r % 2 ? ['new', 'old'] : ['old', 'new']) agg[w].push(await run(w));

const median = (a) => { const s = [...a].sort((x, y) => x - y); return s[Math.floor(s.length / 2)]; };
console.log(`scenario=${SCENARIO} gjentak=${REPS} (6 s måling hver, ms per sekund, median)`);
console.log('hendelse'.padEnd(18), 'gammel'.padStart(9), 'ny'.padStart(9), '  antall gammel/ny');
for (const k of ['msgs', ...NAMES]) {
  const pick = (w) => agg[w].map((x) => (k === 'msgs' ? x.msgs : (x.sum[k] || 0)) / 6);
  const pc = (w) => median(agg[w].map((x) => (x.cnt[k] || 0) / 6));
  const o = median(pick('old')), n = median(pick('new'));
  if (o === 0 && n === 0) continue;
  console.log(k.padEnd(18), o.toFixed(2).padStart(9), n.toFixed(2).padStart(9), k === 'msgs' ? '  (meldinger/s)' : `  ${pc('old').toFixed(0)}/${pc('new').toFixed(0)} per s`);
}
edge.kill(); srv.close();
