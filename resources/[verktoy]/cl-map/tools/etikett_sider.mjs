// node etikett_sider.mjs <url> <utmappe>
// Åpner eksportsiden i Edge (hodeløst, 4096×4096, gjennomsiktig bakgrunn) og tar ett
// PNG-bilde per shift_kart-side: etiketter_<r>_<c>.png for r 0–2, c 0–1.
import { spawn } from 'node:child_process';
import { writeFileSync, mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const [url, ut] = process.argv.slice(2);
const port = 9300 + Math.floor(Math.random() * 500);
const prof = mkdtempSync(join(tmpdir(), 'edge-'));
const edge = spawn('C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe', [
    '--headless=new', '--hide-scrollbars', `--remote-debugging-port=${port}`, `--user-data-dir=${prof}`,
    '--window-size=4096,4096', '--force-device-scale-factor=1', 'about:blank',
], { stdio: 'ignore' });

const sov = (ms) => new Promise(r => setTimeout(r, ms));
let mål;
for (let i = 0; i < 75 && !mål; i++) {
    await sov(200);
    try { mål = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(t => t.type === 'page'); } catch {}
}
if (!mål) { console.error('Fant ikke Edge'); edge.kill(); process.exit(1); }
const ws = new WebSocket(mål.webSocketDebuggerUrl);
await new Promise(r => ws.addEventListener('open', r));
let id = 0;
const svar = {};
ws.addEventListener('message', (e) => { const m = JSON.parse(e.data); if (m.id && svar[m.id]) { svar[m.id](m); delete svar[m.id]; } });
const send = (method, params = {}) => new Promise(r => { const i = ++id; svar[i] = r; ws.send(JSON.stringify({ id: i, method, params })); });
const evaluer = async (js) => (await send('Runtime.evaluate', { expression: js, awaitPromise: true, returnByValue: true })).result?.result?.value;

await send('Emulation.setDeviceMetricsOverride', { width: 4096, height: 4096, deviceScaleFactor: 1, mobile: false });
await send('Emulation.setDefaultBackgroundColorOverride', { color: { r: 0, g: 0, b: 0, a: 0 } });
await send('Page.enable');
await send('Page.navigate', { url });
for (let i = 0; i < 150; i++) {
    await sov(200);
    if (await evaluer('window.__startet === true')) break;
}
for (let r = 0; r < 3; r++) {
    for (let c = 0; c < 2; c++) {
        const n = await evaluer(`window.__visSide(${r}, ${c})`);
        await sov(400);
        const bilde = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: false });
        writeFileSync(join(ut, `etiketter_${r}_${c}.png`), Buffer.from(bilde.result.data, 'base64'));
        const str = await evaluer("window.__storrelse");
        console.log(`STATUS: etiketter side ${r}_${c} (${n} etiketter, flate ${str})`);
    }
}
ws.close();
edge.kill();
process.exit(0);
