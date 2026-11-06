// Idle-cost benchmark for FiveM NUI pages: loads each ui_page in headless Edge via CDP,
// lets it settle, then measures CPU task time, style/layout work, rAF calls and running
// animations over a fixed window. Read-only against the resource files.
import { spawn } from 'node:child_process';
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import path from 'node:path';
import http from 'node:http';
import { readFile } from 'node:fs/promises';

const ROOT = 'C:/Shift/dev/resources';
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.jpg': 'image/jpeg', '.webp': 'image/webp', '.woff2': 'font/woff2', '.woff': 'font/woff', '.ttf': 'font/ttf', '.ogg': 'audio/ogg', '.mp3': 'audio/mpeg', '.gif': 'image/gif' };
const srv = http.createServer(async (req, res) => {
  try {
    const p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    const f = path.join(ROOT, p);
    if (!f.startsWith(path.normalize(ROOT))) { res.writeHead(403); return res.end(); }
    const data = await readFile(f);
    res.writeHead(200, { 'content-type': MIME[path.extname(f).toLowerCase()] || 'application/octet-stream' });
    res.end(data);
  } catch { res.writeHead(404); res.end(); }
});
await new Promise((r) => srv.listen(9334, '127.0.0.1', r));
const pageUrl = (file) => 'http://127.0.0.1:9334/' + path.relative(ROOT, file).split(path.sep).map(encodeURIComponent).join('/');


const [, , listFile, outFile, settleArg, windowArg] = process.argv;
const SETTLE = Number(settleArg || 4000);
const WINDOW = Number(windowArg || 8000);
const PORT = 9333;
const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const prof = path.join(path.dirname(outFile), 'edgeprof');
mkdirSync(prof, { recursive: true });

const pages = JSON.parse(readFileSync(listFile, 'utf8'));
const edge = spawn(EDGE, [`--headless=new`, `--remote-debugging-port=${PORT}`, `--user-data-dir=${prof}`,
  '--no-first-run', '--allow-file-access-from-files', '--disable-background-timer-throttling',
  '--disable-renderer-backgrounding', '--window-size=1920,1080', 'about:blank'], { stdio: 'ignore' });

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function j(url, method = 'GET') {
  for (let i = 0; i < 50; i++) {
    try { const r = await fetch(url, { method }); return await r.json(); } catch { await sleep(200); }
  }
  throw new Error('no devtools');
}

function connect(wsUrl) {
  const ws = new WebSocket(wsUrl);
  let id = 0; const pend = new Map(); const events = [];
  ws.onmessage = (m) => {
    const d = JSON.parse(m.data);
    if (d.id && pend.has(d.id)) { pend.get(d.id)(d); pend.delete(d.id); } else if (d.method) events.push(d);
  };
  const send = (method, params = {}) => new Promise((res) => { const i = ++id; pend.set(i, res); ws.send(JSON.stringify({ id: i, method, params })); });
  return new Promise((res) => { ws.onopen = () => res({ ws, send, events }); });
}

const PRELUDE = (res) => `
  window.GetParentResourceName = () => ${JSON.stringify(res)};
  window.invokeNative = () => {};
  window.__raf = 0; const _raf = window.requestAnimationFrame.bind(window);
  window.requestAnimationFrame = (cb) => { window.__raf++; return _raf(cb); };
  window.__iv = 0; window.__ivMin = 1e9; const _si = window.setInterval.bind(window);
  window.setInterval = (f, t, ...a) => { window.__iv++; window.__ivMin = Math.min(window.__ivMin, t || 0); return _si(f, t, ...a); };
  window.__to = 0; const _st = window.setTimeout.bind(window);
  window.setTimeout = (f, t, ...a) => { window.__to++; return _st(f, t, ...a); };
`;

function metricsMap(r) { const o = {}; for (const m of r.result.metrics) o[m.name] = m.value; return o; }

const results = [];
for (const p of pages) {
  const t = await j(`http://127.0.0.1:${PORT}/json/new?about:blank`, 'PUT');
  const c = await connect(t.webSocketDebuggerUrl);
  await c.send('Page.enable');
  await c.send('Runtime.enable');
  await c.send('Performance.enable', { timeDomain: 'threadTicks' });
  await c.send('Page.addScriptToEvaluateOnNewDocument', { source: PRELUDE(p.name) });
  const t0 = Date.now();
  await c.send('Page.navigate', { url: pageUrl(p.file) });
  await sleep(SETTLE);
  const ev = async (expr) => (await c.send('Runtime.evaluate', { expression: expr, returnByValue: true })).result?.result?.value;
  const m0 = metricsMap(await c.send('Performance.getMetrics'));
  const raf0 = await ev('window.__raf'); const to0 = await ev('window.__to');
  await sleep(WINDOW);
  const m1 = metricsMap(await c.send('Performance.getMetrics'));
  const raf1 = await ev('window.__raf'); const to1 = await ev('window.__to');
  const anims = await ev(`(document.getAnimations ? document.getAnimations() : []).filter(a => a.playState === 'running').map(a => (a.animationName || a.constructor.name) + '@' + (a.effect && a.effect.target ? (a.effect.target.id || a.effect.target.className || a.effect.target.tagName) : '?')).slice(0, 8)`);
  const animCount = await ev(`(document.getAnimations ? document.getAnimations() : []).filter(a => a.playState === 'running').length`);
  const visible = await ev(`(() => { let n = 0; for (const el of document.body ? document.body.querySelectorAll('*') : []) { const r = el.getBoundingClientRect(); const s = getComputedStyle(el); if (r.width > 0 && r.height > 0 && s.visibility !== 'hidden' && s.opacity !== '0' && s.display !== 'none') n++; } return n; })()`);
  const iv = await ev('window.__iv'); const ivMin = await ev('window.__ivMin');
  const errs = c.events.filter((e) => e.method === 'Runtime.exceptionThrown').length;
  const sec = WINDOW / 1000;
  const r = {
    name: p.name, page: p.page,
    taskMsPerSec: +(((m1.TaskDuration - m0.TaskDuration) * 1000) / sec).toFixed(2),
    scriptMsPerSec: +(((m1.ScriptDuration - m0.ScriptDuration) * 1000) / sec).toFixed(2),
    styleMsPerSec: +(((m1.RecalcStyleDuration - m0.RecalcStyleDuration) * 1000) / sec).toFixed(2),
    layoutMsPerSec: +(((m1.LayoutDuration - m0.LayoutDuration) * 1000) / sec).toFixed(2),
    styleRecalcsPerSec: +((m1.RecalcStyleCount - m0.RecalcStyleCount) / sec).toFixed(1),
    layoutsPerSec: +((m1.LayoutCount - m0.LayoutCount) / sec).toFixed(1),
    rafPerSec: +(((raf1 || 0) - (raf0 || 0)) / sec).toFixed(1),
    timeoutsPerSec: +(((to1 || 0) - (to0 || 0)) / sec).toFixed(1),
    intervals: iv, intervalMinMs: ivMin === 1e9 ? null : ivMin,
    runningAnimations: animCount, animSample: anims, visibleElements: visible, exceptions: errs,
    nodes: m1.Nodes, jsHeapMB: +((m1.JSHeapUsedSize || 0) / 1048576).toFixed(1),
  };
  results.push(r);
  console.log(`${((Date.now()-t0)/1000).toFixed(0).padStart(3)}s ${r.name.padEnd(26)} task=${String(r.taskMsPerSec).padStart(7)}ms/s style=${String(r.styleRecalcsPerSec).padStart(6)}/s raf=${String(r.rafPerSec).padStart(5)}/s anim=${String(r.runningAnimations).padStart(3)} vis=${String(r.visibleElements).padStart(4)} iv=${r.intervals}(${r.intervalMinMs}) heap=${r.jsHeapMB}MB exc=${r.exceptions}`);
  c.ws.close();
  await fetch(`http://127.0.0.1:${PORT}/json/close/${t.id}`).catch(() => {});
}
writeFileSync(outFile, JSON.stringify(results, null, 1));
edge.kill();
srv.close();
process.exit(0);
