// node skjermbilde.mjs <ut.png> <url> [ventMs] [js-etter-last]
// Starter Edge hodeløst, venter til siden er ferdig, kjører valgfri JS og tar skjermbilde (1440x900).
import { spawn } from 'node:child_process';
import { writeFileSync, mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const [ut, url, vent = '6000', js = ''] = process.argv.slice(2);
const port = 9300 + Math.floor(Math.random() * 500);
const prof = mkdtempSync(join(tmpdir(), 'edge-'));
const edge = spawn('C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe', [
    '--headless=new', '--hide-scrollbars', `--remote-debugging-port=${port}`, `--user-data-dir=${prof}`, '--window-size=1440,900', 'about:blank',
], { stdio: 'ignore' });

const sov = (ms) => new Promise(r => setTimeout(r, ms));
let mål;
for (let i = 0; i < 50 && !mål; i++) {
    await sov(200);
    try { mål = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(t => t.type === 'page'); } catch {}
}
const ws = new WebSocket(mål.webSocketDebuggerUrl);
await new Promise(r => ws.addEventListener('open', r));
let id = 0;
const vent_ = {};
ws.addEventListener('message', (e) => { const m = JSON.parse(e.data); if (m.id && vent_[m.id]) { vent_[m.id](m); delete vent_[m.id]; } });
const send = (method, params = {}) => new Promise(r => { const i = ++id; vent_[i] = r; ws.send(JSON.stringify({ id: i, method, params })); });
await send('Emulation.setDeviceMetricsOverride', { width: 1440, height: 900, deviceScaleFactor: 1, mobile: false });
await send('Page.enable');
await send('Page.navigate', { url });
await sov(Number(vent));
if (js) {
    const r = await send('Runtime.evaluate', { expression: js, awaitPromise: true, returnByValue: true });
    if (r.result && r.result.result) console.log(JSON.stringify(r.result.result.value ?? r.result.exceptionDetails ?? ''));
    await sov(1500);
}
const bilde = await send('Page.captureScreenshot', { format: 'png' });
writeFileSync(ut, Buffer.from(bilde.result.data, 'base64'));
console.log('lagret', ut);
ws.close();
edge.kill();
process.exit(0);
