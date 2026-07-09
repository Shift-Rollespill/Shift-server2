/* ============================================================================
   Kart-editor for sander-test
   - Tegn soner (polygon) og veier (linjer) rett på kartbildet
   - Kalibrering (2 punkter) kobler bildepiksler <-> spillkoordinater
   ============================================================================ */

'use strict';

// ---------- state ----------
const S = {
    open: false,
    tool: 'select',          // select | zone | road | calib
    zones: [],               // [{id, name, poly:[{x,y}] | cx,cy,r}]  (verdenskoord)
    roads: [],               // [{id, name, points:[{x,y}]}]          (verdenskoord)
    calib: null,             // {p1:{px,py,wx,wy}, p2:{...}}
    calibClickIndex: 0,      // 1/2 når vi venter på klikk i bildet
    draft: [],               // punkter (bildepiksler) mens man tegner
    view: { x: 0, y: 0, s: 0.5 },
    img: new Image(),
    imgOk: false,
    selected: null,          // {kind:'zone'|'road', id}
    panning: false,
    panStart: null,
    mouse: { x: 0, y: 0 },
    dialogCb: null,
    showGta: false,          // vis GTA sine interne sonegrenser
    gta: null,               // {minX, minY, step, cols, rows, names[], codes[]}
};

const $ = (id) => document.getElementById(id);
const canvas = $('canvas');
const ctx = canvas.getContext('2d');

function resName() {
    try { return GetParentResourceName(); } catch (e) { return 'sander-test'; }
}

function post(name, data) {
    try {
        return fetch(`https://${resName()}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data || {}),
        }).catch(() => {});
    } catch (e) { return Promise.resolve(); }
}

// ---------- kalibrering / transformasjoner ----------
function calibReady() {
    const c = S.calib;
    return !!(c && c.p1 && c.p2 &&
        Math.abs(c.p1.wx - c.p2.wx) > 1 && Math.abs(c.p1.wy - c.p2.wy) > 1 &&
        Math.abs(c.p1.px - c.p2.px) > 1 && Math.abs(c.p1.py - c.p2.py) > 1);
}

function tf() { // world -> image px koeffisienter
    const c = S.calib;
    const A = (c.p2.px - c.p1.px) / (c.p2.wx - c.p1.wx);
    const B = c.p1.px - A * c.p1.wx;
    const C = (c.p2.py - c.p1.py) / (c.p2.wy - c.p1.wy);
    const D = c.p1.py - C * c.p1.wy;
    return { A, B, C, D };
}

function worldToPx(w) {
    const t = tf();
    return { x: t.A * w.x + t.B, y: t.C * w.y + t.D };
}

function pxToWorld(p) {
    const t = tf();
    return { x: (p.x - t.B) / t.A, y: (p.y - t.D) / t.C };
}

// bilde-px <-> skjerm
function pxToScreen(p) { return { x: (p.x - S.view.x) * S.view.s, y: (p.y - S.view.y) * S.view.s }; }
function screenToPx(p) { return { x: p.x / S.view.s + S.view.x, y: p.y / S.view.s + S.view.y }; }

// ---------- tegning ----------
function resize() {
    canvas.width = canvas.clientWidth;
    canvas.height = canvas.clientHeight;
}

function drawPoly(pts, close, fill, stroke, width) {
    if (pts.length < 2) return;
    ctx.beginPath();
    pts.forEach((p, i) => {
        const s = pxToScreen(p);
        if (i === 0) ctx.moveTo(s.x, s.y); else ctx.lineTo(s.x, s.y);
    });
    if (close) ctx.closePath();
    if (fill) { ctx.fillStyle = fill; ctx.fill(); }
    ctx.strokeStyle = stroke;
    ctx.lineWidth = width;
    ctx.stroke();
}

function labelAt(px, text, color) {
    const s = pxToScreen(px);
    ctx.font = 'bold 13px Segoe UI';
    const w = ctx.measureText(text).width;
    ctx.fillStyle = 'rgba(10,12,15,0.75)';
    ctx.fillRect(s.x - w / 2 - 5, s.y - 9, w + 10, 18);
    ctx.fillStyle = color;
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText(text, s.x, s.y);
}

function centroid(pts) {
    let x = 0, y = 0;
    pts.forEach(p => { x += p.x; y += p.y; });
    return { x: x / pts.length, y: y / pts.length };
}

// GTA-sonekoden i rutenettet på et gitt verdenspunkt (for hover-visning)
function gtaCodeAt(wx, wy) {
    const g = S.gta;
    if (!g) return null;
    const c = Math.round((wx - g.minX) / g.step);
    const r = Math.round((wy - g.minY) / g.step);
    if (c < 0 || r < 0 || c >= g.cols || r >= g.rows) return null;
    return g.names[g.codes[r * g.cols + c] - 1] || null;
}

// Tegn GTA sine interne sonegrenser (rosa linjer der nabofelter er ulike)
function drawGtaGrid() {
    const g = S.gta;
    const half = g.step / 2;
    const W = canvas.width, H = canvas.height, M = 60;
    ctx.lineWidth = 2;
    ctx.strokeStyle = 'rgba(240, 60, 170, 0.85)';
    ctx.beginPath();
    for (let r = 0; r < g.rows; r++) {
        for (let c = 0; c < g.cols; c++) {
            const i = g.codes[r * g.cols + c];
            const wx = g.minX + c * g.step, wy = g.minY + r * g.step;
            if (c + 1 < g.cols && g.codes[r * g.cols + c + 1] !== i) {
                const sa = pxToScreen(worldToPx({ x: wx + half, y: wy - half }));
                const sb = pxToScreen(worldToPx({ x: wx + half, y: wy + half }));
                if (!(Math.max(sa.x, sb.x) < -M || Math.min(sa.x, sb.x) > W + M ||
                      Math.max(sa.y, sb.y) < -M || Math.min(sa.y, sb.y) > H + M)) {
                    ctx.moveTo(sa.x, sa.y); ctx.lineTo(sb.x, sb.y);
                }
            }
            if (r + 1 < g.rows && g.codes[(r + 1) * g.cols + c] !== i) {
                const sa = pxToScreen(worldToPx({ x: wx - half, y: wy + half }));
                const sb = pxToScreen(worldToPx({ x: wx + half, y: wy + half }));
                if (!(Math.max(sa.x, sb.x) < -M || Math.min(sa.x, sb.x) > W + M ||
                      Math.max(sa.y, sb.y) < -M || Math.min(sa.y, sb.y) > H + M)) {
                    ctx.moveTo(sa.x, sa.y); ctx.lineTo(sb.x, sb.y);
                }
            }
        }
    }
    ctx.stroke();
}

function render() {
    if (!S.open) return;
    ctx.clearRect(0, 0, canvas.width, canvas.height);

    // kartbilde
    if (S.imgOk) {
        const o = pxToScreen({ x: 0, y: 0 });
        ctx.imageSmoothingEnabled = true;
        ctx.drawImage(S.img, o.x, o.y, S.img.width * S.view.s, S.img.height * S.view.s);
    } else {
        ctx.fillStyle = '#8a93a0';
        ctx.font = '15px Segoe UI';
        ctx.textAlign = 'center';
        ctx.fillText('Fant ikke map.png – legg et skjermbilde av kartet i karteditor/map.png',
            canvas.width / 2, canvas.height / 2);
    }

    const ready = calibReady();

    // GTA-sonegrenser (under dine egne soner/veier)
    if (S.showGta && S.gta && ready) drawGtaGrid();

    // soner
    if (ready) {
        S.zones.forEach(z => {
            const sel = S.selected && S.selected.kind === 'zone' && S.selected.id === z.id;
            const stroke = sel ? '#ffd35c' : '#219ee7';
            const fill = sel ? 'rgba(255,211,92,0.18)' : 'rgba(33,158,231,0.16)';
            if (z.poly) {
                const pts = z.poly.map(worldToPx);
                drawPoly(pts, true, fill, stroke, 2);
                labelAt(centroid(pts), z.name, '#fff');
            } else if (z.r) {
                const c = worldToPx({ x: z.cx, y: z.cy });
                const rp = Math.abs(tf().A) * z.r * S.view.s;
                const sc = pxToScreen(c);
                ctx.beginPath();
                ctx.arc(sc.x, sc.y, rp, 0, Math.PI * 2);
                ctx.fillStyle = fill; ctx.fill();
                ctx.strokeStyle = stroke; ctx.lineWidth = 2; ctx.stroke();
                labelAt(c, z.name, '#fff');
            }
        });

        // veier
        S.roads.forEach(r => {
            const sel = S.selected && S.selected.kind === 'road' && S.selected.id === r.id;
            const pts = r.points.map(worldToPx);
            drawPoly(pts, false, null, sel ? '#ffd35c' : '#4caf50', 4);
            if (pts.length > 1) labelAt(pts[Math.floor(pts.length / 2)], r.name, '#c9f0cb');
        });
    }

    // kalibreringspunkter
    if (S.calib) {
        ['p1', 'p2'].forEach((k, i) => {
            const p = S.calib[k];
            if (!p) return;
            const s = pxToScreen({ x: p.px, y: p.py });
            ctx.beginPath();
            ctx.arc(s.x, s.y, 7, 0, Math.PI * 2);
            ctx.fillStyle = '#ff6b6b';
            ctx.fill();
            ctx.fillStyle = '#fff';
            ctx.font = 'bold 11px Segoe UI';
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            ctx.fillText(String(i + 1), s.x, s.y);
        });
    }

    // utkast (pågående tegning)
    if (S.draft.length > 0) {
        const col = S.tool === 'road' ? '#4caf50' : '#ffd35c';
        drawPoly(S.draft, S.tool === 'zone' && S.draft.length > 2, null, col, 2);
        S.draft.forEach(p => {
            const s = pxToScreen(p);
            ctx.beginPath();
            ctx.arc(s.x, s.y, 4, 0, Math.PI * 2);
            ctx.fillStyle = col;
            ctx.fill();
        });
        // strek til musa
        const last = pxToScreen(S.draft[S.draft.length - 1]);
        ctx.beginPath();
        ctx.moveTo(last.x, last.y);
        ctx.lineTo(S.mouse.x, S.mouse.y);
        ctx.strokeStyle = 'rgba(255,255,255,0.35)';
        ctx.setLineDash([5, 5]);
        ctx.lineWidth = 1.5;
        ctx.stroke();
        ctx.setLineDash([]);
    }

    requestAnimationFrame(render);
}

// ---------- UI-oppdatering ----------
function setTool(tool) {
    S.tool = tool;
    S.draft = [];
    S.calibClickIndex = 0;
    document.querySelectorAll('.tool').forEach(b => b.classList.remove('active'));
    $('tool-' + tool).classList.add('active');
    $('calib-panel').classList.toggle('hidden', tool !== 'calib');
    $('calib-click-hint').classList.add('hidden');
    hideSel();
    updateDraftUI();
}

function updateDraftUI() {
    const n = S.draft.length;
    const need = S.tool === 'zone' ? 3 : 2;
    $('draft-info').classList.toggle('hidden', n === 0);
    $('draft-info').textContent = n + ' punkt' + (n === 1 ? '' : 'er');
    $('btn-finish').classList.toggle('hidden', n < need);
    $('btn-undo').classList.toggle('hidden', n === 0);
    $('btn-cancel-draft').classList.toggle('hidden', n === 0);
}

function updateCalibUI() {
    const c = S.calib || {};
    $('calib-p1-status').textContent = c.p1 ? 'Punkt 1: satt ✓' : 'Punkt 1: ikke satt';
    $('calib-p2-status').textContent = c.p2 ? 'Punkt 2: satt ✓' : 'Punkt 2: ikke satt';
    const ready = calibReady();
    const st = $('calib-status');
    st.textContent = ready ? 'Kalibrert ✓' : 'IKKE kalibrert';
    st.className = ready ? 'ok' : 'bad';
    $('nocalib-banner').classList.toggle('hidden', ready);
}

function listRow(kind, item) {
    const div = document.createElement('div');
    div.className = 'item';
    if (S.selected && S.selected.kind === kind && S.selected.id === item.id) div.classList.add('sel');

    const dot = document.createElement('span');
    dot.className = 'dot ' + kind;
    div.appendChild(dot);

    const nm = document.createElement('span');
    nm.className = 'nm';
    nm.textContent = item.name;
    div.appendChild(nm);

    const ren = document.createElement('button');
    ren.className = 'mini';
    ren.textContent = '✎';
    ren.title = 'Endre navn';
    ren.onclick = (e) => { e.stopPropagation(); askName('Nytt navn for «' + item.name + '»', item.name,
        (name) => post(kind === 'zone' ? 'renameZone' : 'renameRoad', { id: item.id, name })); };
    div.appendChild(ren);

    const del = document.createElement('button');
    del.className = 'mini danger';
    del.textContent = '🗑';
    del.title = 'Slett';
    del.onclick = (e) => { e.stopPropagation();
        post(kind === 'zone' ? 'deleteZone' : 'deleteRoad', { id: item.id }); hideSel(); };
    div.appendChild(del);

    div.onclick = () => { S.selected = { kind, id: item.id }; centerOn(kind, item); refreshLists(); };
    return div;
}

function refreshLists() {
    const lz = $('list-zones'); lz.innerHTML = '';
    const lr = $('list-roads'); lr.innerHTML = '';
    if (S.zones.length === 0) lz.innerHTML = '<div class="empty">Ingen soner enda</div>';
    if (S.roads.length === 0) lr.innerHTML = '<div class="empty">Ingen veier enda</div>';
    S.zones.forEach(z => lz.appendChild(listRow('zone', z)));
    S.roads.forEach(r => lr.appendChild(listRow('road', r)));
}

function centerOn(kind, item) {
    if (!calibReady()) return;
    let p;
    if (kind === 'zone') p = item.poly ? centroid(item.poly.map(worldToPx)) : worldToPx({ x: item.cx, y: item.cy });
    else p = centroid(item.points.map(worldToPx));
    S.view.x = p.x - canvas.width / (2 * S.view.s);
    S.view.y = p.y - canvas.height / (2 * S.view.s);
}

// ---------- navn-dialog ----------
function askName(title, initial, cb) {
    $('dialog-title').textContent = title;
    $('dialog-input').value = initial || '';
    $('dialog').classList.remove('hidden');
    S.dialogCb = cb;
    setTimeout(() => $('dialog-input').focus(), 50);
}

function dialogOk() {
    const name = $('dialog-input').value.trim();
    if (!name) return;
    $('dialog').classList.add('hidden');
    const cb = S.dialogCb; S.dialogCb = null;
    if (cb) cb(name);
}

function dialogCancel() {
    $('dialog').classList.add('hidden');
    S.dialogCb = null;
}

// ---------- valg-panel ----------
function showSel(kind, item, screenPos) {
    S.selected = { kind, id: item.id };
    const p = $('selpanel');
    $('sel-name').textContent = item.name;
    $('sel-kart').classList.toggle('hidden', kind !== 'zone');
    $('sel-kart').textContent = 'Kartnavn: ' + (item.kart ? 'PÅ' : 'AV');
    p.classList.remove('hidden');
    p.style.left = Math.min(screenPos.x + 12, canvas.width - 280) + 'px';
    p.style.top = Math.min(screenPos.y + 12, canvas.height - 60) + 'px';
    refreshLists();
}

function hideSel() {
    S.selected = null;
    $('selpanel').classList.add('hidden');
    refreshLists();
}

function getSelectedItem() {
    if (!S.selected) return null;
    const list = S.selected.kind === 'zone' ? S.zones : S.roads;
    return list.find(i => i.id === S.selected.id) || null;
}

// ---------- treff-testing ----------
function pointInPoly(p, poly) {
    let inside = false;
    for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) {
        const a = poly[i], b = poly[j];
        if ((a.y > p.y) !== (b.y > p.y) &&
            p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) inside = !inside;
    }
    return inside;
}

function distToSeg(p, a, b) {
    const dx = b.x - a.x, dy = b.y - a.y;
    const l2 = dx * dx + dy * dy;
    let t = l2 === 0 ? 0 : ((p.x - a.x) * dx + (p.y - a.y) * dy) / l2;
    t = Math.max(0, Math.min(1, t));
    const x = a.x + t * dx, y = a.y + t * dy;
    return Math.hypot(p.x - x, p.y - y);
}

function hitTest(imgPx) {
    const tol = 8 / S.view.s;
    // veier først (tynne)
    for (const r of S.roads) {
        const pts = r.points.map(worldToPx);
        for (let i = 0; i < pts.length - 1; i++) {
            if (distToSeg(imgPx, pts[i], pts[i + 1]) < tol) return { kind: 'road', item: r };
        }
    }
    for (const z of S.zones) {
        if (z.poly) {
            if (pointInPoly(imgPx, z.poly.map(worldToPx))) return { kind: 'zone', item: z };
        } else if (z.r) {
            const c = worldToPx({ x: z.cx, y: z.cy });
            const rp = Math.abs(tf().A) * z.r;
            if (Math.hypot(imgPx.x - c.x, imgPx.y - c.y) < rp) return { kind: 'zone', item: z };
        }
    }
    return null;
}

// ---------- fullfør tegning ----------
function finishDraft() {
    const need = S.tool === 'zone' ? 3 : 2;
    if (S.draft.length < need) return;
    if (!calibReady()) return;

    const worldPts = S.draft.map(p => {
        const w = pxToWorld(p);
        return { x: Math.round(w.x * 10) / 10, y: Math.round(w.y * 10) / 10 };
    });

    if (S.tool === 'zone') {
        askName('Navn på sonen', '', (name) => {
            post('saveZone', { name, points: worldPts });
            S.draft = []; updateDraftUI();
        });
    } else {
        askName('Navn på veien', '', (name) => {
            post('saveRoad', { name, points: worldPts });
            S.draft = []; updateDraftUI();
        });
    }
}

// ---------- input ----------
canvas.addEventListener('mousedown', (e) => {
    if (e.button === 2 || e.button === 1) {          // høyre/midt = panorer
        S.panning = true;
        S.panStart = { x: e.clientX, y: e.clientY, vx: S.view.x, vy: S.view.y };
        return;
    }
    if (e.button !== 0) return;
    const imgPx = screenToPx({ x: e.offsetX, y: e.offsetY });

    if (S.tool === 'calib' && S.calibClickIndex > 0) {
        post('calibPoint', { index: S.calibClickIndex, px: imgPx.x, py: imgPx.y });
        S.calibClickIndex = 0;
        $('calib-click-hint').classList.add('hidden');
        return;
    }

    if (S.tool === 'zone' || S.tool === 'road') {
        if (!calibReady()) return;
        S.draft.push(imgPx);
        updateDraftUI();
        return;
    }

    if (S.tool === 'select') {
        if (!calibReady()) return;
        const hit = hitTest(imgPx);
        if (hit) showSel(hit.kind, hit.item, { x: e.offsetX, y: e.offsetY });
        else hideSel();
    }
});

canvas.addEventListener('mousemove', (e) => {
    S.mouse = { x: e.offsetX, y: e.offsetY };
    if (S.panning && S.panStart) {
        S.view.x = S.panStart.vx - (e.clientX - S.panStart.x) / S.view.s;
        S.view.y = S.panStart.vy - (e.clientY - S.panStart.y) / S.view.s;
    }
    // koordinatvisning (+ GTA-felt under pekeren når laget er på)
    if (calibReady()) {
        const w = pxToWorld(screenToPx({ x: e.offsetX, y: e.offsetY }));
        let txt = 'X: ' + w.x.toFixed(0) + '  Y: ' + w.y.toFixed(0);
        if (S.showGta && S.gta) {
            const code = gtaCodeAt(w.x, w.y);
            if (code) txt += '  ·  GTA: ' + code;
        }
        $('coords').textContent = txt;
    } else {
        $('coords').textContent = '';
    }
});

window.addEventListener('mouseup', () => { S.panning = false; });
canvas.addEventListener('contextmenu', (e) => e.preventDefault());

canvas.addEventListener('wheel', (e) => {
    e.preventDefault();
    const before = screenToPx({ x: e.offsetX, y: e.offsetY });
    S.view.s *= e.deltaY < 0 ? 1.15 : 1 / 1.15;
    S.view.s = Math.max(0.05, Math.min(8, S.view.s));
    const after = screenToPx({ x: e.offsetX, y: e.offsetY });
    S.view.x += before.x - after.x;
    S.view.y += before.y - after.y;
}, { passive: false });

canvas.addEventListener('dblclick', () => finishDraft());

window.addEventListener('keydown', (e) => {
    if (!S.open) return;
    if (!$('dialog').classList.contains('hidden')) {
        if (e.key === 'Enter') dialogOk();
        if (e.key === 'Escape') dialogCancel();
        return;
    }
    if (e.key === 'Enter') finishDraft();
    if (e.key === 'Backspace') { S.draft.pop(); updateDraftUI(); }
    if (e.key === 'Escape') {
        if (S.draft.length > 0) { S.draft = []; updateDraftUI(); }
        else post('close');
    }
});

// ---------- knapper ----------
$('tool-select').onclick = () => setTool('select');
$('tool-zone').onclick   = () => setTool('zone');
$('tool-road').onclick   = () => setTool('road');
$('tool-calib').onclick  = () => setTool('calib');
$('btn-close').onclick   = () => post('close');
$('btn-finish').onclick  = () => finishDraft();
$('btn-undo').onclick    = () => { S.draft.pop(); updateDraftUI(); };
$('btn-cancel-draft').onclick = () => { S.draft = []; updateDraftUI(); };
$('dialog-ok').onclick     = dialogOk;
$('dialog-cancel').onclick = dialogCancel;
$('sel-close').onclick     = hideSel;
$('sel-rename').onclick = () => {
    const item = getSelectedItem();
    if (!item) return;
    askName('Nytt navn for «' + item.name + '»', item.name, (name) =>
        post(S.selected.kind === 'zone' ? 'renameZone' : 'renameRoad', { id: item.id, name }));
};
$('sel-delete').onclick = () => {
    const item = getSelectedItem();
    if (!item) return;
    post(S.selected.kind === 'zone' ? 'deleteZone' : 'deleteRoad', { id: item.id });
    hideSel();
};
$('sel-kart').onclick = () => {
    const item = getSelectedItem();
    if (!item || S.selected.kind !== 'zone') return;
    item.kart = !item.kart;
    $('sel-kart').textContent = 'Kartnavn: ' + (item.kart ? 'PÅ' : 'AV');
    post('toggleKart', { id: item.id, on: item.kart });
};
$('btn-calib-1').onclick = () => { S.calibClickIndex = 1; $('calib-click-hint').classList.remove('hidden'); };
$('btn-calib-2').onclick = () => { S.calibClickIndex = 2; $('calib-click-hint').classList.remove('hidden'); };
$('btn-gta').onclick = () => {
    S.showGta = !S.showGta;
    $('btn-gta').classList.toggle('active', S.showGta);
    if (S.showGta && !S.gta) post('requestGtaZones');   // hentes fra spillet ved behov
};

// ---------- meldinger fra Lua ----------
window.addEventListener('message', (e) => {
    const m = e.data || {};
    if (m.action === 'open') {
        S.open = true;
        S.zones = m.areas || [];
        S.roads = m.roads || [];
        S.calib = m.calib || null;
        $('app').classList.remove('hidden');
        resize();
        if (calibReady() && m.player) {
            const p = worldToPx({ x: m.player.x, y: m.player.y });
            S.view.s = 1;
            S.view.x = p.x - canvas.width / 2;
            S.view.y = p.y - canvas.height / 2;
        }
        updateCalibUI();
        refreshLists();
        updateDraftUI();
        requestAnimationFrame(render);
    } else if (m.action === 'data') {
        S.zones = m.areas || [];
        S.roads = m.roads || [];
        S.calib = m.calib || null;
        updateCalibUI();
        refreshLists();
    } else if (m.action === 'gtaZones') {
        S.gta = m.grid || null;
    } else if (m.action === 'close') {
        S.open = false;
        S.draft = [];
        $('app').classList.add('hidden');
    }
});

// ---------- oppstart ----------
S.img.onload  = () => { S.imgOk = true; };
S.img.onerror = () => { S.imgOk = false; };
S.img.src = 'map.png';

window.addEventListener('resize', resize);
resize();
