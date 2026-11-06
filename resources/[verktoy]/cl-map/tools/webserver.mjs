// Webkartskaper for cl-map: node tools/webserver.mjs [port]  →  http://127.0.0.1:5202
// Lager og redigerer kartet i nettleseren (steder, GTA-soner, veier, skilt, punkter), lagrer i
// data/kartdata.json (FiveM-serveren plukker opp endringer selv) og eksporterer nye
// shift_kart-sider med tools/eksporter_shift_kart.py. Lytter bare på 127.0.0.1.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const HER = path.dirname(fileURLToPath(import.meta.url));
const RES = path.resolve(HER, '..');
// Flere kart: data/kart/<id>.json. data/aktivt.txt sier hvilket kart spillet bruker.
const KARTMAPPE = path.join(RES, 'data', 'kart');
const AKTIVT = path.join(RES, 'data', 'aktivt.txt');
const GAMMEL = path.join(RES, 'data', 'kartdata.json');
const EGNE = path.join(RES, 'html', 'egne');
const SKILT = path.join(RES, 'data', 'skilt');
const SANDER = path.resolve(RES, '..', '..', '[sanders-ting]', 'sander-test', 'zonenavn.json');
const PORT = Number(process.argv[2] || 5202);

const KATEGORIER = {
    mat: { navn: 'Mat og drikke', farge: '#F28C38', ikon: 'utensils' },
    kafe: { navn: 'Kafé', farge: '#C77B30', ikon: 'mug-hot' },
    butikk: { navn: 'Butikk', farge: '#E8B630', ikon: 'cart-shopping' },
    helse: { navn: 'Helse', farge: '#E9546B', ikon: 'kit-medical' },
    politi: { navn: 'Politi', farge: '#4A7BD0', ikon: 'shield-halved' },
    transport: { navn: 'Transport', farge: '#3E8EDE', ikon: 'bus' },
    parkering: { navn: 'Parkering', farge: '#3478F6', ikon: 'square-parking' },
    natur: { navn: 'Natur og park', farge: '#3FAE5A', ikon: 'tree' },
    utdanning: { navn: 'Utdanning', farge: '#A0785A', ikon: 'graduation-cap' },
    moro: { navn: 'Underholdning', farge: '#D55BC6', ikon: 'star' },
    service: { navn: 'Tjenester', farge: '#8E8E93', ikon: 'wrench' },
    bil: { navn: 'Bil', farge: '#5E6E86', ikon: 'car' },
};

// ---------- kartdata ----------
let kart;
let kartId;
const kartFil = (id) => path.join(KARTMAPPE, `${id}.json`);
const gyldigId = (id) => typeof id === 'string' && /^[a-z0-9-]{1,40}$/.test(id);
const aktivtId = () => { try { return fs.readFileSync(AKTIVT, 'utf8').trim(); } catch { return null; } };

function importerSanderTest(k) {
    if (!fs.existsSync(SANDER)) return 0;
    const d = JSON.parse(fs.readFileSync(SANDER, 'utf8'));
    let n = 0;
    const perNavn = {};
    for (const [kode, navn] of Object.entries(d.zones || {})) {
        if (!navn || !String(navn).trim()) continue;
        let s = perNavn[navn];
        if (!s) { s = { id: ++k.nesteId, navn, type: 'bydel', soner: [] }; perNavn[navn] = s; k.steder.push(s); n++; }
        s.soner.push(kode.toUpperCase());
    }
    for (const a of d.areas || []) {
        if (!a.name || !Array.isArray(a.poly) || a.poly.length < 3) continue;
        let s = perNavn[a.name];
        if (!s) { s = { id: ++k.nesteId, navn: a.name, type: 'strok', soner: [] }; perNavn[a.name] = s; k.steder.push(s); n++; }
        s.poly = a.poly;
    }
    for (const r of d.roads || []) {
        if (!r.name || !Array.isArray(r.points) || r.points.length < 2) continue;
        k.veier.push({ id: ++k.nesteId, navn: r.name, klasse: 'hovedvei', linjer: [r.points], tekstAvstand: 400, skiltAvstand: 700 });
        n++;
    }
    return n;
}

function liste(v) {
    return Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.values(v) : []);
}

function tomtKart(navn) {
    return { navn, versjon: 1, nesteId: 0, steder: [], veier: [], punkter: [], bilder: [], aktiveGtaSoner: {}, kategorier: KATEGORIER };
}

function last(id) {
    fs.mkdirSync(KARTMAPPE, { recursive: true });
    // Første gang: flytt gamle data/kartdata.json inn som «Mine navn», ellers importer sander-test.
    if (fs.existsSync(GAMMEL) && !fs.existsSync(kartFil('mine-navn'))) {
        const k = JSON.parse(fs.readFileSync(GAMMEL, 'utf8'));
        k.navn = k.navn || 'Mine navn';
        fs.writeFileSync(kartFil('mine-navn'), JSON.stringify(k, null, 2));
        fs.renameSync(GAMMEL, GAMMEL + '.flyttet');
        if (!aktivtId()) fs.writeFileSync(AKTIVT, 'mine-navn');
    }
    if (!fs.readdirSync(KARTMAPPE).some(f => f.endsWith('.json'))) {
        if (fs.existsSync(GAMMEL)) {
            const k = JSON.parse(fs.readFileSync(GAMMEL, 'utf8'));
            k.navn = k.navn || 'Mine navn';
            fs.writeFileSync(kartFil('mine-navn'), JSON.stringify(k, null, 2));
            fs.renameSync(GAMMEL, GAMMEL + '.flyttet');
        } else {
            const k = tomtKart('Mine navn');
            const n = importerSanderTest(k);
            console.log(`Nytt kart: ${n} element importert fra sander-test/zonenavn.json`);
            fs.writeFileSync(kartFil('mine-navn'), JSON.stringify(k, null, 2));
        }
        if (!aktivtId()) fs.writeFileSync(AKTIVT, 'mine-navn');
    }
    const finnes = (x) => x && fs.existsSync(kartFil(x));
    kartId = finnes(id) ? id : finnes(aktivtId()) ? aktivtId() : fs.readdirSync(KARTMAPPE).find(f => f.endsWith('.json')).slice(0, -5);
    kart = JSON.parse(fs.readFileSync(kartFil(kartId), 'utf8'));
    kart.navn = kart.navn || kartId;
    for (const k of ['steder', 'veier', 'punkter', 'bilder']) kart[k] = liste(kart[k]);
    if (!kart.aktiveGtaSoner || Array.isArray(kart.aktiveGtaSoner)) kart.aktiveGtaSoner = {};
    if (!kart.kategorier || Array.isArray(kart.kategorier)) kart.kategorier = KATEGORIER;
    kart.nesteId = Math.max(kart.nesteId || 0, ...['steder', 'veier', 'punkter', 'bilder'].flatMap(k => kart[k].map(e => e.id || 0)));
}

function lagre() {
    const fil = kartFil(kartId);
    fs.writeFileSync(fil + '.tmp', JSON.stringify(kart, null, 2));
    fs.renameSync(fil + '.tmp', fil);
}

function kartListe() {
    const aktiv = aktivtId();
    return fs.readdirSync(KARTMAPPE).filter(f => f.endsWith('.json')).map(f => {
        const id = f.slice(0, -5);
        let navn = id;
        try { navn = JSON.parse(fs.readFileSync(kartFil(id), 'utf8')).navn || id; } catch { /* ødelagt fil */ }
        return { id, navn, aktiv: id === aktiv, valgt: id === kartId };
    }).sort((a, b) => a.navn.localeCompare(b.navn));
}

const tall = (v) => { const n = Number(v); return Number.isFinite(n) ? n : undefined; };
const tekst = (v, maks = 80) => (typeof v === 'string' && v.replace(/[\u0000-\u001f]/g, '').slice(0, maks)) || undefined;
const punkter = (l, maks = 4000) => liste(l).slice(0, maks).map(p => ({ x: tall(p.x), y: tall(p.y) }))
    .filter(p => p.x !== undefined && p.y !== undefined).map(p => ({ x: Math.round(p.x * 10) / 10, y: Math.round(p.y * 10) / 10 }));

const RENS = {
    steder: (s) => ({
        navn: tekst(s.navn) || 'Uten navn', type: tekst(s.type, 16) || 'bydel', forelder: tall(s.forelder) ?? null,
        soner: liste(s.soner).map(k => tekst(k, 16)).filter(Boolean).map(k => k.toUpperCase()),
        poly: s.poly ? punkter(s.poly, 400) : undefined,
        pos: s.pos && tall(s.pos.x) !== undefined ? { x: tall(s.pos.x), y: tall(s.pos.y) } : undefined,
        minZoom: tall(s.minZoom), maksZoom: tall(s.maksZoom), skjult: s.skjult === true || undefined,
    }),
    veier: (v) => ({
        navn: tekst(v.navn) || 'Uten navn', nummer: tekst(v.nummer, 16), klasse: tekst(v.klasse, 16) || 'gate',
        gtaGate: tekst(v.gtaGate, 64), linjer: liste(v.linjer).slice(0, 200).map(l => punkter(l)).filter(l => l.length >= 2),
        skilt: v.skilt && typeof v.skilt === 'object' ? {
            stil: tekst(v.skilt.stil, 16) || 'europavei',
            svg: typeof v.skilt.svg === 'string' && v.skilt.svg.length < 60000 ? v.skilt.svg : undefined,
            kilde: tekst(v.skilt.kilde, 200),
        } : undefined,
        tekstAvstand: tall(v.tekstAvstand) ?? 400, skiltAvstand: tall(v.skiltAvstand) ?? 700, minZoom: tall(v.minZoom),
    }),
    bilder: (b) => ({
        navn: tekst(b.navn) || 'Bilde', fil: tekst(b.fil, 120), x: tall(b.x) ?? 0, y: tall(b.y) ?? 0,
        bredde: Math.max(5, Math.min(5000, tall(b.bredde) ?? 200)), rotasjon: tall(b.rotasjon) ?? 0,
        opasitet: Math.max(0.05, Math.min(1, tall(b.opasitet) ?? 1)), minZoom: tall(b.minZoom),
    }),
    punkter: (p) => ({
        navn: tekst(p.navn) || 'Uten navn', ikon: tekst(p.ikon, 120) || 'location-dot', kategori: tekst(p.kategori, 24) || 'service',
        farge: tekst(p.farge, 9), x: tall(p.x) ?? 0, y: tall(p.y) ?? 0, minZoom: tall(p.minZoom),
    }),
};

// ---------- skilt fra Wikimedia (én om gangen, cache i data/skilt) ----------
let skiltKo = Promise.resolve();
function hentSkilt(fil) {
    if (typeof fil !== 'string' || !/^[\w]+\.svg$/.test(fil) || fil.length > 48) return Promise.resolve({ feil: 'Ugyldig skiltnavn' });
    const cache = path.join(SKILT, fil);
    if (fs.existsSync(cache)) return Promise.resolve({ svg: fs.readFileSync(cache, 'utf8'), kilde: fil.replace(/_/g, ' ') + ' · Wikimedia Commons (cache)' });
    const jobb = skiltKo.then(async () => {
        const r = await fetch('https://commons.wikimedia.org/wiki/Special:FilePath/' + fil, { headers: { 'User-Agent': 'ShiftRP-cl-map/1.0 (kartskaper)' }, redirect: 'follow' });
        const body = await r.text();
        await new Promise(res => setTimeout(res, 2000));
        if (r.status !== 200 || !body.includes('<svg') || body.length > 60000) return { feil: r.status === 404 ? `Fant ikke ${fil} på Wikimedia, bruker generert skilt` : `Wikimedia svarte ${r.status}, bruker generert skilt` };
        fs.mkdirSync(SKILT, { recursive: true });
        fs.writeFileSync(cache, body);
        return { svg: body, kilde: fil.replace(/_/g, ' ') + ' · Wikimedia Commons' };
    }).catch(e => ({ feil: 'Nettfeil: ' + e.message }));
    skiltKo = jobb;
    return jobb;
}

// ---------- eksport ----------
const eksport = { kjorer: false, logg: [], ferdig: false, feil: null, tema: null };
function startEksport(tema, k) {
    if (eksport.kjorer) return { feil: 'En eksport kjører allerede' };
    tema = ['light', 'dark', 'begge'].includes(tema) ? tema : 'begge';
    k = Math.min(10, Math.max(2, Number(k) || 5));
    Object.assign(eksport, { kjorer: true, logg: ['Starter …'], ferdig: false, feil: null, tema });
    const p = spawn('python', ['-I', 'eksporter_shift_kart.py', tema, String(k)], { cwd: HER, windowsHide: true,
        env: { ...process.env, PYTHONIOENCODING: 'utf-8', CLMAP_KARTDATA: `../data/kart/${kartId}.json` } });
    let rest = '', feil = '';
    p.stdout.on('data', (d) => {
        rest += d.toString();
        const linjer = rest.split(/\r?\n/);
        rest = linjer.pop();
        linjer.filter(l => l.startsWith('STATUS: ')).forEach(l => eksport.logg.push(l.slice(8)));
    });
    p.stderr.on('data', (d) => { feil = (feil + d.toString()).slice(-1500); });
    p.on('error', (e) => { Object.assign(eksport, { kjorer: false, feil: 'Kunne ikke starte python: ' + e.message }); });
    p.on('close', (kode) => {
        eksport.kjorer = false;
        if (kode === 0) eksport.ferdig = true;
        else { eksport.feil = 'Eksporten feilet: ' + (feil.split(/\r?\n/).filter(Boolean).pop() || `kode ${kode}`); console.error(feil); }
    });
    return { ok: true };
}

// ---------- HTTP ----------
const MIME = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8',
    '.json': 'application/json; charset=utf-8', '.png': 'image/png', '.webp': 'image/webp', '.svg': 'image/svg+xml',
    '.woff2': 'font/woff2', '.gif': 'image/gif', '.zip': 'application/zip' };

function send(res, kode, data, type = 'application/json; charset=utf-8') {
    res.writeHead(kode, { 'Content-Type': type, 'Cache-Control': 'no-store' });
    res.end(typeof data === 'string' || Buffer.isBuffer(data) ? data : JSON.stringify(data));
}

function body(req) {
    return new Promise((ok) => {
        let b = '';
        req.on('data', d => { b += d; if (b.length > 2e6) req.destroy(); });
        req.on('end', () => { try { ok(JSON.parse(b || '{}')); } catch { ok({}); } });
    });
}

const API = {
    async kart() { return { kart, kartId, kartListe: kartListe() }; },
    async kartVelg({ id }) {
        if (!gyldigId(id) || !fs.existsSync(kartFil(id))) return { feil: 'Fant ikke kartet' };
        last(id);
        return API.kart();
    },
    async kartNytt({ navn, kopier }) {
        navn = tekst(navn, 60) || 'Nytt kart';
        let id = navn.toLowerCase().replace(/æ/g, 'ae').replace(/ø/g, 'o').replace(/å/g, 'a').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') || 'kart';
        const base = id;
        let n = 2;
        while (fs.existsSync(kartFil(id))) id = `${base}-${n++}`;
        const k = kopier ? { ...JSON.parse(JSON.stringify(kart)), navn } : tomtKart(navn);
        fs.writeFileSync(kartFil(id), JSON.stringify(k, null, 2));
        last(id);
        return API.kart();
    },
    async kartGiNavn({ navn }) {
        kart.navn = tekst(navn, 60) || kart.navn;
        lagre();
        return API.kart();
    },
    async kartAktiver() {
        fs.writeFileSync(AKTIVT, kartId);
        return API.kart();
    },
    async lastOpp({ navn, data }) {
        const m = typeof data === 'string' && data.match(/^data:image\/(png|jpeg|webp|svg\+xml|gif);base64,(.+)$/);
        if (!m) return { feil: 'Bare PNG, JPG, WEBP, SVG eller GIF' };
        const buf = Buffer.from(m[2], 'base64');
        if (buf.length > 8e6) return { feil: 'Bildet er større enn 8 MB' };
        const ext = { png: 'png', jpeg: 'jpg', webp: 'webp', 'svg+xml': 'svg', gif: 'gif' }[m[1]];
        const base = (tekst(navn, 60) || 'bilde').replace(/\.[a-z0-9]+$/i, '').toLowerCase()
            .replace(/æ/g, 'ae').replace(/ø/g, 'o').replace(/å/g, 'a').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') || 'bilde';
        let fil = `${base}.${ext}`;
        let n = 2;
        while (fs.existsSync(path.join(EGNE, fil))) fil = `${base}-${n++}.${ext}`;
        fs.mkdirSync(EGNE, { recursive: true });
        fs.writeFileSync(path.join(EGNE, fil), buf);
        return { fil: `egne/${fil}` };
    },
    async egne() {
        fs.mkdirSync(EGNE, { recursive: true });
        return { filer: fs.readdirSync(EGNE).filter(f => /\.(png|jpe?g|webp|svg|gif)$/i.test(f)).map(f => `egne/${f}`) };
    },
    async kartLagre({ typ, element }) {
        if (!RENS[typ] || !element || typeof element !== 'object') return { feil: 'Ugyldig' };
        const rent = RENS[typ](element);
        const id = tall(element.id);
        const i = id !== undefined ? kart[typ].findIndex(e => e.id === id) : -1;
        if (i >= 0) { rent.id = id; kart[typ][i] = rent; } else { rent.id = ++kart.nesteId; kart[typ].push(rent); }
        lagre();
        return { element: JSON.parse(JSON.stringify(rent)) };
    },
    async kartLagreMange({ typ, elementer }) {
        if (!RENS[typ] || !Array.isArray(elementer)) return { feil: 'Ugyldig' };
        const ut = elementer.slice(0, 2000).map(e => { const r = RENS[typ](e); r.id = ++kart.nesteId; kart[typ].push(r); return r; });
        lagre();
        return { elementer: JSON.parse(JSON.stringify(ut)) };
    },
    async kartSlett({ typ, id }) {
        if (!RENS[typ]) return { feil: 'Ugyldig' };
        kart[typ] = kart[typ].filter(e => e.id !== Number(id));
        if (typ === 'steder') kart.steder.forEach(s => { if (s.forelder === Number(id)) s.forelder = null; });
        lagre();
        return { ok: true };
    },
    async kartSoneAktiv({ kode, aktiv }) {
        kode = tekst(kode, 16);
        if (!kode) return { feil: 'Ugyldig' };
        if (aktiv) kart.aktiveGtaSoner[kode.toUpperCase()] = true; else delete kart.aktiveGtaSoner[kode.toUpperCase()];
        lagre();
        return { ok: true };
    },
    async hentSkilt({ fil }) { return hentSkilt(fil); },
    async kartEksporter({ tema, k }) { return startEksport(tema, k); },
    async eksportStatus() {
        const t = eksport.tema;
        const temaer = t === 'begge' ? ['light', 'dark'] : t ? [t] : [];
        const forh = temaer.filter(x => fs.existsSync(path.join(RES, 'eksport', `forhandsvisning_${x}.png`)))
            .map(x => `/eksport/forhandsvisning_${x}.png?${Date.now()}`);
        const zip = fs.existsSync(path.join(RES, 'eksport', 'shift_kart_ny.zip'));
        return { ...eksport, forhandsvisning: forh.length ? forh : null, zip: zip ? '/eksport/shift_kart_ny.zip' : null };
    },
};

const STATISK = ['/html/', '/data/kart/', '/eksport/forhandsvisning_', '/eksport/shift_kart_ny.zip'];

http.createServer(async (req, res) => {
    try {
        const u = new URL(req.url, 'http://x');
        if (u.pathname === '/') { res.writeHead(302, { Location: '/html/index.html?web=1' }); return res.end(); }
        if (u.pathname.startsWith('/api/')) {
            const navn = u.pathname.slice(5);
            if (!API[navn]) return send(res, 404, { feil: 'Ukjent' });
            return send(res, 200, await API[navn](req.method === 'POST' ? await body(req) : {}));
        }
        if (!STATISK.some(p => u.pathname.startsWith(p))) return send(res, 404, 'Ikke funnet', 'text/plain');
        const fil = path.normalize(path.join(RES, decodeURIComponent(u.pathname)));
        if (!fil.startsWith(RES) || !fs.existsSync(fil) || fs.statSync(fil).isDirectory()) return send(res, 404, 'Ikke funnet', 'text/plain');
        // Fliser kan hurtigbufres; resten sjekkes på nytt så endringer i JS/CSS slår igjennom.
        const buffer = u.pathname.startsWith('/html/tiles/') ? 'max-age=3600' : 'no-cache';
        res.writeHead(200, { 'Content-Type': MIME[path.extname(fil)] || 'application/octet-stream', 'Cache-Control': buffer });
        fs.createReadStream(fil).pipe(res);
    } catch (e) {
        console.error(e);
        send(res, 500, { feil: e.message });
    }
}).listen(PORT, '127.0.0.1', () => {
    last();
    console.log(`Kartskaper: http://127.0.0.1:${PORT}  (${kart.navn}: ${kart.steder.length} steder, ${kart.veier.length} veier, ${kart.punkter.length} punkter)`);
});
