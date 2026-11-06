// Etikettlag for kartet: steder (egne navn på GTA-soner), aktive GTA-soner,
// gatenavn langs veien, veiskilt og punkter (POI) med Font Awesome-ikon.
// Plasseringen gjøres på nytt etter hver zoom/flytting med en enkel, grådig
// kollisjonstest (høyest prioritet først), slik Apple Kart og Google Maps gjør.

const STED_TYPER = {
    by:     { prio: 100, min: 0,   kl: 'by' },
    vann:   { prio: 80,  min: 3.5, kl: 'vann' },
    bydel:  { prio: 70,  min: 4.25, kl: 'bydel' },
    omrade: { prio: 60,  min: 4.5, kl: 'bydel' },
    natur:  { prio: 60,  min: 4.5, kl: 'natur' },
    strok:  { prio: 40,  min: 5.25, kl: 'strok' },
};

const VEI_KLASSER = {
    motorvei: { navnMin: 4.5, skiltMin: 3.5, prio: 55 },
    hovedvei: { navnMin: 5,   skiltMin: 4,   prio: 50 },
    gate:     { navnMin: 5.75, skiltMin: 5,  prio: 45 },
};

const SKILT_STILER = {
    europavei: { bg: '#059165', fg: '#FFFFFF', tekst: n => n.replace(/^E\s*/i, 'E ') },
    riksvei:   { bg: '#00965E', fg: '#FFFFFF', tekst: n => n.replace(/^(rv|riksvei)\s*/i, '') },
    fylkesvei: { bg: '#FFFFFF', fg: '#000000', tekst: n => n.replace(/^(fv|fylkesvei)\s*/i, '') },
    ring:      { bg: '#FFFFFF', fg: '#000000', tekst: n => n },
};

function genererSkilt(nummer, stil) {
    const s = SKILT_STILER[stil] || SKILT_STILER.europavei;
    const tekst = s.tekst(String(nummer || '').trim()) || '?';
    const W = Math.max(360, 120 + tekst.length * 150);
    return `<svg xmlns="http://www.w3.org/2000/svg" width="${W / 10}" height="36" viewBox="0 0 ${W} 360"><rect width="${W}" height="360" rx="30" fill="${s.bg}"/>`
        + `<rect x="13" y="13" width="${W - 26}" height="334" rx="24" fill="none" stroke="${s.fg}" stroke-width="18"/>`
        + `<text x="${W / 2}" y="262" text-anchor="middle" font-family="Barlow Condensed,Inter,sans-serif" font-weight="700" font-size="250" fill="${s.fg}">${escapeHtml(tekst)}</text></svg>`;
}

// Ikon er enten et Font Awesome-navn eller en opplastet fil (egne/...).
function erEgen(ikon) {
    return typeof ikon === 'string' && ikon.startsWith('egne/');
}

function ikonHtml(ikon, klasse) {
    return erEgen(ikon)
        ? `<img class="${klasse || 'et-egen'}" src="${escapeHtml(ikon)}" alt="">`
        : `<i class="fa-solid fa-${escapeHtml(ikon || 'location-dot')}"></i>`;
}

function svgUrl(svg) {
    return 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
}

const Etiketter = {
    map: null,
    lag: null,
    kart: null,
    gtaSoner: {},
    gater: [],
    gateIndex: {},
    tema: 'dark',
    zoomOffset: () => 0,
    maalCanvas: null,
    klar: null,
    redigering: false,
    // Eksport til shift_kart-sider: { z, k } – alt synlig som på zoom z og k ganger større.
    eksport: null,

    init(map, zoomOffset) {
        this.map = map;
        this.zoomOffset = zoomOffset;
        map.createPane('etiketter');
        const pane = map.getPane('etiketter');
        pane.style.zIndex = 620;
        pane.style.pointerEvents = 'none';
        this.lag = L.DomUtil.create('div', 'etikett-lag', pane);
        this.lag.dataset.tema = this.tema;
        map.on('zoomstart', () => this.lag.classList.add('skjult'));
        map.on('zoomend moveend resize', () => this.planlegg());
        this.klar = Promise.all([
            fetch('data/veier.json').then(r => r.json()).then(d => {
                this.gater = d.gater || [];
                this.gateIndex = {};
                this.gater.forEach(g => { if (g.navn) (this.gateIndex[g.navn] = this.gateIndex[g.navn] || []).push(g); });
            }).catch(() => {}),
            fetch('data/gtasoner.json').then(r => r.json()).then(d => { this.gtaSoner = d || {}; }).catch(() => {}),
        ]).then(() => this.planlegg());
        // Teksten måles med Inter; tegn på nytt når fonten faktisk er lastet.
        if (document.fonts && document.fonts.ready) document.fonts.ready.then(() => this.planlegg());
        return this.klar;
    },

    settKart(kart) {
        this.kart = kart;
        this.planlegg();
    },

    settTema(tema) {
        this.tema = tema;
        if (this.lag) this.lag.dataset.tema = tema;
    },

    planlegg() {
        if (!this.map) return;
        cancelAnimationFrame(this._raf);
        this._raf = requestAnimationFrame(() => this.tegn());
    },

    z() {
        return this.eksport ? this.eksport.z : this.map.getZoom() - this.zoomOffset();
    },

    px(x, y) {
        return this.map.latLngToLayerPoint(L.latLng(y, x));
    },

    tekstBredde(tekst, font) {
        if (!this.maalCanvas) this.maalCanvas = document.createElement('canvas').getContext('2d');
        this.maalCanvas.font = font;
        return this.maalCanvas.measureText(tekst).width;
    },

    // Senter for et sted: egen plassering, ellers arealvektet senter av GTA-sonene, ellers polygonet.
    stedSenter(sted) {
        if (sted.pos) return sted.pos;
        let ax = 0, ay = 0, aa = 0;
        (sted.soner || []).forEach(kode => {
            const z = this.gtaSoner[kode];
            if (!z) return;
            (z.b || []).forEach(b => {
                const a = (b[2] - b[0]) * (b[3] - b[1]);
                ax += (b[0] + b[2]) / 2 * a; ay += (b[1] + b[3]) / 2 * a; aa += a;
            });
        });
        if (aa > 0) return { x: ax / aa, y: ay / aa };
        if (sted.poly && sted.poly.length) {
            const n = sted.poly.length;
            return { x: sted.poly.reduce((s, p) => s + p.x, 0) / n, y: sted.poly.reduce((s, p) => s + p.y, 0) / n };
        }
        return null;
    },

    veiLinjer(vei) {
        const ut = [];
        if (vei.gtaGate && this.gateIndex[vei.gtaGate]) {
            this.gateIndex[vei.gtaGate].forEach(g => g.l.forEach(l => {
                const p = [];
                for (let i = 0; i < l.length; i += 2) p.push([l[i], l[i + 1]]);
                ut.push(p);
            }));
        }
        (vei.linjer || []).forEach(l => ut.push(l.map(p => [p.x, p.y])));
        return ut;
    },

    // Det som redigeres i kartskaperen vinner alltid kollisjonstesten.
    erValgt(el) {
        return typeof Kartskaper !== 'undefined' && Kartskaper.aapen && Kartskaper.valgt && Kartskaper.valgt.el === el;
    },

    tegn() {
        if (!this.lag || !this.kart) return;
        const z = this.z();
        const b = this.map.getPixelBounds();
        const o = this.map.getPixelOrigin();
        const vis = { x1: b.min.x - o.x - 80, y1: b.min.y - o.y - 80, x2: b.max.x - o.x + 80, y2: b.max.y - o.y + 80 };
        // Ved eksport plasseres alt for hele kartet, så alle sidene får samme utvalg.
        const inne = (this.eksport && this.eksport.alt) ? () => true : (p) => p.x > vis.x1 && p.x < vis.x2 && p.y > vis.y1 && p.y < vis.y2;
        const kand = [];
        const K = this.eksport ? this.eksport.k : 1;
        const skala = (min) => K * Math.min(1.3, Math.pow(2, Math.max(0, z - min) * 0.25));

        // Steder
        const opptatt = new Set();
        (this.kart.steder || []).forEach(sted => {
            (sted.soner || []).forEach(k => opptatt.add(k));
            if (sted.skjult) return;
            const t = STED_TYPER[sted.type] || STED_TYPER.bydel;
            const min = sted.minZoom ?? t.min;
            if (z < min || (sted.maksZoom && z > sted.maksZoom)) return;
            const c = this.stedSenter(sted);
            if (!c) return;
            const p = this.px(c.x, c.y);
            if (!inne(p)) return;
            kand.push(this.stedKandidat(sted.navn, t.kl, this.erValgt(sted) ? 300 : t.prio, p, skala(min)));
        });
        // Aktive GTA-soner som ikke har fått eget navn
        Object.keys(this.kart.aktiveGtaSoner || {}).forEach(kode => {
            if (opptatt.has(kode)) return;
            const zn = this.gtaSoner[kode];
            if (!zn || z < 4.25) return;
            const p = this.px(zn.cx, zn.cy);
            if (!inne(p)) return;
            kand.push(this.stedKandidat(zn.navn, 'bydel', 65, p, skala(4.25)));
        });

        // Veier: skilt og navn langs linjen
        (this.kart.veier || []).forEach(vei => {
            const k = VEI_KLASSER[vei.klasse] || VEI_KLASSER.gate;
            const navnMin = vei.minZoom ?? k.navnMin;
            const harSkilt = vei.skilt && vei.skilt.stil !== 'ingen' && (vei.skilt.svg || vei.nummer);
            if (z < Math.min(navnMin, harSkilt ? k.skiltMin : 99)) return;
            const linjer = this.veiLinjer(vei).map(l => l.map(q => this.px(q[0], q[1])));
            if (harSkilt && z >= k.skiltMin) {
                const src = vei.skilt.svg ? svgUrl(vei.skilt.svg) : svgUrl(genererSkilt(vei.nummer, vei.skilt.stil));
                this.langsLinje(linjer, (vei.skiltAvstand || 700) * K, inne, null).forEach(pt => kand.push({
                    prio: k.prio + 5, bokser: [[pt.x - 18 * K, pt.y - 10 * K, pt.x + 18 * K, pt.y + 10 * K]],
                    html: `<img class="et-skilt" src="${src}" style="height:${17 * K}px;transform:translate(${pt.x}px,${pt.y}px) translate(-50%,-50%)">`,
                }));
            }
            const somNummer = vei.nummer && vei.navn && vei.navn.replace(/\s/g, '').toLowerCase() === vei.nummer.replace(/\s/g, '').toLowerCase();
            if (vei.navn && z >= navnMin && !(harSkilt && somNummer)) {
                const fs = 10 * skala(navnMin);
                const font = `500 ${fs}px Inter`;
                const w = this.tekstBredde(vei.navn, font) + 6;
                this.langsLinje(linjer, (vei.tekstAvstand || 400) * K, inne, w, (vei.skiltAvstand || 700) * K / 2).forEach(pt => {
                    const bokser = [];
                    const dx = Math.cos(pt.a), dy = Math.sin(pt.a);
                    for (let s = -w / 2; s <= w / 2; s += fs) {
                        const cx = pt.x + dx * s, cy = pt.y + dy * s;
                        bokser.push([cx - fs * 0.6, cy - fs * 0.6, cx + fs * 0.6, cy + fs * 0.6]);
                    }
                    kand.push({
                        prio: k.prio, bokser,
                        html: `<div class="et-gate" style="font-size:${fs.toFixed(1)}px;transform:translate(${pt.x}px,${pt.y}px) translate(-50%,-50%) rotate(${pt.a}rad)">${escapeHtml(vei.navn)}</div>`,
                    });
                });
            }
        });

        // Punkter
        const kat = this.kart.kategorier || {};
        (this.kart.punkter || []).forEach(pk => {
            if (z < (pk.minZoom ?? 5)) return;
            const p = this.px(pk.x, pk.y);
            if (!inne(p)) return;
            const k = kat[pk.kategori] || {};
            const farge = pk.farge || k.farge || '#8E8E93';
            const ikon = pk.ikon || k.ikon || 'location-dot';
            const w = this.tekstBredde(pk.navn, `600 ${11 * K}px Inter`);
            const marker = `<div class="et-poi${erEgen(ikon) ? ' egen' : ''}" style="--c:${farge};--k:${K};transform:translate(${p.x}px,${p.y}px)">${ikonHtml(ikon)}`;
            const m = 12 * K;
            kand.push({
                // Politi og sykehus går foran bydelsnavn; andre punkter viker for dem.
                prio: this.erValgt(pk) ? 300 : (['politi', 'helse'].includes(pk.kategori) || pk.viktig ? 90 : 30), bokser: [[p.x - m, p.y - m, p.x + m, p.y + m], [p.x + 14 * K, p.y - 8 * K, p.x + 18 * K + w, p.y + 8 * K]],
                html: marker + `<span>${escapeHtml(pk.navn)}</span></div>`,
                reserve: { bokser: [[p.x - m, p.y - m, p.x + m, p.y + m]], html: marker + '</div>' },
            });
        });

        // Bilder lagt på kartet: størrelse i meter, følger zoomen
        const bilder = [];
        (this.kart.bilder || []).forEach(b => {
            if (!b.fil || z < (b.minZoom ?? 0)) return;
            const p = this.px(b.x, b.y);
            const bredde = Math.abs(this.px(b.x + (b.bredde || 200), b.y).x - p.x);
            if (bredde < 4 || (!(this.eksport && this.eksport.alt) && !inne(p) && bredde < 400)) return;
            bilder.push(`<img class="et-bilde${this.erValgt(b) ? ' valgt' : ''}" src="${escapeHtml(b.fil)}" style="width:${bredde.toFixed(1)}px;opacity:${b.opasitet ?? 1};transform:translate(${p.x}px,${p.y}px) translate(-50%,-50%) rotate(${b.rotasjon || 0}deg)">`);
        });

        // Grådig plassering
        kand.sort((a, b) => b.prio - a.prio);
        const grid = new Map();
        const CELLE = 64 * K;
        const treff = (bx) => {
            for (let gx = Math.floor(bx[0] / CELLE); gx <= Math.floor(bx[2] / CELLE); gx++) {
                for (let gy = Math.floor(bx[1] / CELLE); gy <= Math.floor(bx[3] / CELLE); gy++) {
                    const liste = grid.get(gx + ':' + gy);
                    if (liste && liste.some(o => bx[0] < o[2] + 3 && bx[2] + 3 > o[0] && bx[1] < o[3] + 3 && bx[3] + 3 > o[1])) return true;
                }
            }
            return false;
        };
        const legg = (bx) => {
            for (let gx = Math.floor(bx[0] / CELLE); gx <= Math.floor(bx[2] / CELLE); gx++) {
                for (let gy = Math.floor(bx[1] / CELLE); gy <= Math.floor(bx[3] / CELLE); gy++) {
                    const k = gx + ':' + gy;
                    if (!grid.has(k)) grid.set(k, []);
                    grid.get(k).push(bx);
                }
            }
        };
        const html = [];
        let antall = 0;
        for (const k of kand) {
            if (antall >= 260 && !this.eksport) break;
            let valgt = k;
            if (k.bokser.some(treff)) {
                if (!k.reserve || k.reserve.bokser.some(treff)) continue;
                valgt = k.reserve;
            }
            valgt.bokser.forEach(legg);
            html.push(valgt.html);
            antall++;
        }
        this.lag.innerHTML = bilder.join('') + html.join('');
        this.lag.classList.remove('skjult');
    },

    stedKandidat(navn, kl, prio, p, skala) {
        const base = { by: [19, 700], vann: [12, 500], bydel: [10.5, 600], natur: [11, 500], strok: [9.5, 600] }[kl] || [10.5, 600];
        const fs = base[0] * skala;
        const caps = kl === 'bydel' || kl === 'strok';
        const tekst = caps ? navn.toUpperCase() : navn;
        const w = this.tekstBredde(tekst, `${base[1]} ${fs}px Inter`) * (caps ? 1.14 : 1) + 4;
        const linjer = w > 150 * (this.eksport ? this.eksport.k : 1) && tekst.includes(' ') ? 2 : 1;
        const bw = linjer === 2 ? w * 0.6 : w;
        const bh = fs * 1.3 * linjer;
        return {
            prio, bokser: [[p.x - bw / 2, p.y - bh / 2, p.x + bw / 2, p.y + bh / 2]],
            html: `<div class="et-sted et-${kl}${linjer === 2 ? ' to' : ''}" style="font-size:${fs.toFixed(1)}px;${linjer === 2 ? `width:${Math.ceil(bw + 2)}px;` : ''}transform:translate(${p.x}px,${p.y}px) translate(-50%,-50%)">${escapeHtml(navn)}</div>`,
        };
    },

    // Punkter langs linjene med minst «avstand» px mellom hver (på tvers av segmenter).
    // Med «bredde» kreves et nesten rett stykke så teksten kan ligge langs veien.
    langsLinje(linjer, avstand, inne, bredde, forskyv) {
        const valgt = [];
        const STEG = 24;
        linjer.forEach(l => {
            let rest = forskyv ? (forskyv % avstand) : avstand / 2;
            for (let i = 1; i < l.length; i++) {
                const a = l[i - 1], b = l[i];
                const len = Math.hypot(b.x - a.x, b.y - a.y);
                if (len < 0.01) continue;
                for (let s = Math.min(rest, len); s <= len; s += STEG) {
                    const t = s / len;
                    const pt = { x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t };
                    rest = STEG;
                    if (!inne(pt)) continue;
                    if (valgt.some(v => Math.hypot(v.x - pt.x, v.y - pt.y) < avstand)) continue;
                    if (bredde) {
                        const vin = this.retning(l, i - 1, s, bredde);
                        if (vin === null) continue;
                        pt.a = vin;
                    }
                    valgt.push(pt);
                }
            }
        });
        return valgt;
    },

    // Vinkel for et tekststykke sentrert på punktet, eller null om veien svinger for mye.
    retning(l, seg, s, bredde) {
        const punkt = (idx, off) => {
            let i = idx, rest = off;
            if (rest >= 0) {
                while (i < l.length - 1) {
                    const len = Math.hypot(l[i + 1].x - l[i].x, l[i + 1].y - l[i].y);
                    if (rest <= len) { const t = rest / (len || 1); return { x: l[i].x + (l[i + 1].x - l[i].x) * t, y: l[i].y + (l[i + 1].y - l[i].y) * t }; }
                    rest -= len; i++;
                }
                return null;
            }
            rest = -rest;
            while (i >= 0) {
                const len = Math.hypot(l[i + 1].x - l[i].x, l[i + 1].y - l[i].y);
                const fra = (i === idx) ? s : len;
                if (rest <= fra) { const t = (fra - rest) / (len || 1); return { x: l[i].x + (l[i + 1].x - l[i].x) * t, y: l[i].y + (l[i + 1].y - l[i].y) * t }; }
                rest -= fra; i--;
            }
            return null;
        };
        const p0 = punkt(seg, s - bredde / 2), p1 = punkt(seg, s + bredde / 2), pm = punkt(seg, s);
        if (!p0 || !p1 || !pm) return null;
        const a1 = Math.atan2(pm.y - p0.y, pm.x - p0.x), a2 = Math.atan2(p1.y - pm.y, p1.x - pm.x);
        let d = Math.abs(a1 - a2); if (d > Math.PI) d = 2 * Math.PI - d;
        if (d > 0.5) return null;
        let a = Math.atan2(p1.y - p0.y, p1.x - p0.x);
        if (a > Math.PI / 2) a -= Math.PI;
        if (a < -Math.PI / 2) a += Math.PI;
        return a;
    },

    // Nærmeste GTA-gate til et verdenspunkt (kartskaperen: klikk på en vei).
    nærmesteGate(x, y, maks) {
        let best = null, bd = maks || 60;
        this.gater.forEach(g => g.l.forEach((l, li) => {
            for (let i = 2; i < l.length; i += 2) {
                const ax = l[i - 2], ay = l[i - 1], bx = l[i], by = l[i + 1];
                const dx = bx - ax, dy = by - ay;
                const t = Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy || 1)));
                const d = Math.hypot(x - (ax + dx * t), y - (ay + dy * t));
                if (d < bd) { bd = d; best = { gate: g, linje: li }; }
            }
        }));
        return best;
    },

    // Navnløse veier: samle segmentene som henger sammen med det valgte.
    sammenhengende(gate, start) {
        const ende = (l) => [[l[0], l[1]], [l[l.length - 2], l[l.length - 1]]];
        const valgt = new Set([start]);
        const kø = [start];
        while (kø.length && valgt.size < 400) {
            const e = ende(gate.l[kø.shift()]);
            gate.l.forEach((l, i) => {
                if (valgt.has(i)) return;
                const f = ende(l);
                if (e.some(p => f.some(q => Math.abs(p[0] - q[0]) < 3 && Math.abs(p[1] - q[1]) < 3))) { valgt.add(i); kø.push(i); }
            });
        }
        return [...valgt].map(i => {
            const l = gate.l[i], p = [];
            for (let j = 0; j < l.length; j += 2) p.push({ x: l[j], y: l[j + 1] });
            return p;
        });
    },
};
