const $ = (id) => document.getElementById(id);

const FLAG = '<svg viewBox="0 0 22 16"><rect width="22" height="16" fill="#EF2B2D"/><rect x="6" width="4" height="16" fill="#fff"/><rect y="6" width="22" height="4" fill="#fff"/><rect x="7" width="2" height="16" fill="#002868"/><rect y="7" width="22" height="2" fill="#002868"/></svg>';

const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

function plateHtml(plate) {
    if (!plate) return '<span class="no-plate">INGEN SKILT</span>';
    return `<span class="plate"><span class="band">${FLAG}<span>N</span></span><span class="no">${esc(plate)}</span></span>`;
}

/* ---------------- radar i bil / håndholdt ---------------- */

let lastLockKey = null;
let lastPlates = { car: undefined, hand: undefined };

function setPlate(slot, plate) {
    if (lastPlates[slot] === plate) return;
    lastPlates[slot] = plate;
    $(`${slot}-plate`).innerHTML = plateHtml(plate);
}

function renderCar(d) {
    const el = $('car');
    const t = d.target, l = d.lock;
    const s = l ? 'laast' : t ? 'maal' : 'sok';
    el.dataset.state = s;

    $('car-limit').textContent = d.limit;
    $('car-maal').textContent = t ? t.speed : '––';
    $('f-maal').classList.toggle('empty', !t);
    $('car-laast').textContent = l ? l.speed : '––';
    $('f-laast').classList.toggle('empty', !l);
    $('car-egen').textContent = d.own ?? 0;

    if (l) {
        setPlate('car', l.plate);
        $('car-msg').textContent = `+${l.over} OVER · LÅST ${l.clock}`;
    } else if (t) {
        setPlate('car', t.plate);
        $('car-msg').textContent = `MÅL FORAN · ${t.distance} M`;
    } else {
        setPlate('car', null);
        $('car-msg').textContent = 'SØKER ETTER MÅL';
    }

    const lockKey = l ? `${l.plate}:${l.speed}:${l.clock}` : null;
    if (lockKey && lockKey !== lastLockKey) {
        el.classList.remove('flash');
        void el.offsetWidth;
        el.classList.add('flash');
    }
    lastLockKey = lockKey;
}

function renderHand(d) {
    const el = $('hand');
    const t = d.target, l = d.lock;
    $('hand-limit').textContent = d.limit;

    if (t) {
        const isLocked = l && l.plate === t.plate && t.speed > d.limit;
        el.dataset.state = isLocked ? 'laast' : 'maal';
        $('hand-val').textContent = t.speed;
        setPlate('hand', t.plate);
        $('hand-msg').textContent = isLocked ? `LÅST · +${l.over} OVER` : `${t.distance} M`;
    } else if (l) {
        el.dataset.state = 'laast';
        $('hand-val').textContent = l.speed;
        setPlate('hand', l.plate);
        $('hand-msg').textContent = `LÅST · +${l.over} OVER`;
    } else {
        el.dataset.state = 'sok';
        $('hand-val').textContent = '––';
        setPlate('hand', undefined);
        $('hand-plate').innerHTML = '';
        $('hand-msg').textContent = 'SIKT PÅ ET KJØRETØY';
    }
}

function hud(d) {
    const car = d.show && d.mode === 'bil';
    const hand = d.show && d.mode === 'haand';
    // Innholdet blir stående mens panelet glir ut, så det ikke blir tomt under animasjonen.
    const carEl = $('car');
    carEl.classList.toggle('on', car);
    if (d.mode === 'bil') {
        carEl.classList.toggle('hud', !!(d.layout && d.layout.hud));
        carEl.classList.toggle('hints', !!(d.layout && d.layout.hints));
        carEl.classList.toggle('linear', !!(d.layout && d.layout.style === 'linear'));
    }
    $('hand').classList.toggle('on', hand);
    if (car) renderCar(d);
    if (hand) renderHand(d);
}

/* ---------------- utskrift ---------------- */

// Dekorativ strekkode: faste bredder avledet av måle-ID-en, alltid lik for samme ark.
function barcode(text) {
    const svg = $('p-barcode');
    let x = 0, out = '', seed = 7;
    const bars = [2, 1, 1, 2, 3, 1];
    for (const ch of `*${text}*`) {
        seed = (seed * 31 + ch.charCodeAt(0)) % 9973;
        for (let i = 0; i < 6; i++) {
            const w = bars[(seed >> i) % bars.length] ?? 1;
            if (i % 2 === 0) out += `<rect x="${x}" y="0" width="${w}" height="34"/>`;
            x += w;
        }
        x += 1;
    }
    svg.setAttribute('viewBox', `0 0 ${x} 34`);
    svg.setAttribute('width', x * 1.1);
    svg.innerHTML = out;
}

function signature(name) {
    const parts = String(name || '').trim().split(/\s+/);
    if (parts.length < 2) return parts[0] || '';
    return `${parts[0][0]}. ${parts[parts.length - 1]}`;
}

function paper(d) {
    const r = d.data || {};
    const unitLabel = r.unit === 'haand' ? 'Håndholdt lasermåler' : 'Radar i patruljebil';
    const where = r.unit === 'haand' ? 'Håndholdt laser' : 'Foran patruljebil';

    $('p-id').textContent = r.id || '';
    $('p-speed').textContent = r.speed ?? '';
    $('p-limit').textContent = `${r.limit} km/t`;
    $('p-over').textContent = `+${r.over ?? Math.max(0, r.speed - r.limit)} km/t`;

    const rows = [
        ['Dato', esc(r.date)],
        ['Klokkeslett', esc(r.clock)],
        ['Sted', esc(r.place)],
        ['Kjøretøy', esc(r.colour ? `${r.model} · ${r.colour}` : r.model)],
        ['Registreringsnummer', plateHtml(r.plate)],
        ['Måling', esc(r.distance != null ? `${where} · ${r.distance} m` : where)],
    ];
    if (r.ownSpeed != null) rows.push(['Egen fart', esc(`${r.ownSpeed} km/t`)]);
    rows.push(['Måleenhet', esc(r.callsign ? `${unitLabel} (${r.callsign})` : unitLabel)]);

    $('p-rows').innerHTML = rows.map(([k, v]) => `<div class="p-row"><span class="rk">${k}</span><span class="rv">${v}</span></div>`).join('');

    $('p-officer').textContent = r.officer || '';
    $('p-rank').textContent = [r.rank, r.callsign].filter(Boolean).join(' · ');
    $('p-sig').textContent = signature(r.officer);
    barcode((r.id || '').replace('-', ''));

    $('key-show').classList.toggle('hidden', !d.canShow);
    $('paper-wrap').classList.remove('hidden');
}

/* ---------------- meldinger ---------------- */

window.addEventListener('message', (e) => {
    const d = e.data || {};
    if (d.action === 'hud') hud(d);
    else if (d.action === 'beep') {
        const a = $('beep');
        a.volume = 0.35;
        a.currentTime = 0;
        a.play().catch(() => {});
    } else if (d.action === 'paper') {
        if (d.open) paper(d);
        else $('paper-wrap').classList.add('hidden');
    }
});

/* Forhåndsvisning i nettleser: index.html?demo=bil|maal|haand|papir */
if (!window.GetParentResourceName) {
    const demo = new URLSearchParams(location.search).get('demo');
    if (demo) {
        document.body.style.background = 'linear-gradient(180deg,#6b7a8c,#3f474f 55%,#24272b)';
        const lock = { speed: 104, plate: '48KJT392', clock: '14:32:07', over: 24 };
        const target = { speed: 97, plate: '48KJT392', distance: 84 };
        if (demo === 'bil') hud({ show: true, mode: 'bil', limit: 80, own: 71, target, lock, layout: { hud: true, hints: false } });
        // Setter seg inn: tastehint først, speedometeret etter 1,2 s, tastehintene borte etter 4 s, radar av etter 6 s.
        if (demo === 'flyt') {
            const base = { mode: 'bil', limit: 80, own: 0 };
            setTimeout(() => hud({ ...base, show: true, layout: { hud: false, hints: true } }), 300);
            setTimeout(() => hud({ ...base, show: true, layout: { hud: true, hints: true } }), 1500);
            setTimeout(() => hud({ ...base, show: true, layout: { hud: true, hints: false } }), 4000);
            setTimeout(() => hud({ ...base, show: false, layout: { hud: true, hints: false } }), 6000);
        }
        if (demo === 'maal') hud({ show: true, mode: 'bil', limit: 80, own: 58, target: { speed: 72, plate: 'EL12345', distance: 84 } });
        if (demo === 'sok') hud({ show: true, mode: 'bil', limit: 80, own: 64 });
        if (demo === 'haand') hud({ show: true, mode: 'haand', limit: 80, target, lock });
        if (demo === 'papir') paper({ canShow: true, data: {
            id: 'RAD-104213', speed: 104, limit: 80, over: 24, plate: '48KJT392', model: 'Bravado Buffalo', colour: 'Svart',
            place: 'Great Ocean Hwy, Paleto Bay', distance: 84, ownSpeed: 71, unit: 'bil', date: '20.10.2026', clock: '14:32:07',
            officer: 'Ingrid Hansen', rank: 'Politibetjent', callsign: '1A-21',
        } });
    }
}
