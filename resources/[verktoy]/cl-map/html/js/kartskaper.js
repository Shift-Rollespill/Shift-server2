// Kartskaper: admin-verktøy for etikettene i kartet. Steder lages av GTA-soner
// (flere soner kan dele ett navn, og steder kan ligge inni hverandre), veier
// hentes fra GTA sitt veinett med ett klikk og får navn og skilt, og punkter
// (POI) får Font Awesome-ikon og kategorifarge. Design: Figma «Etiketter + kartskaper».

// UTENFOR_SPILL = ren forhåndsvisning uten noe å lagre til (index.html?demo); WEB har en webserver bak seg.
const UTENFOR_SPILL = typeof GetParentResourceName !== 'function' && !WEB;

const TYPE_NAVN = { by: 'By', bydel: 'Bydel', strok: 'Strøk', omrade: 'Område', natur: 'Natur', vann: 'Vann' };
const KLASSE_NAVN = { motorvei: 'Motorvei', hovedvei: 'Hovedvei', gate: 'Gate' };
const SKILT_NAVN = { europavei: 'Europavei', riksvei: 'Riksvei', fylkesvei: 'Fylkesvei', ring: 'Ring', ingen: 'Ingen' };
const BLIP_KATEGORI = { Government: 'politi', Jobs: 'service', Services: 'service', Shops: 'butikk', Locations: 'service' };

const IKON_ORD = {
    sykehus: 'hospital', lege: 'user-doctor', helse: 'kit-medical', apotek: 'prescription-bottle-medical',
    politi: 'shield-halved', fengsel: 'building-lock', brann: 'fire-extinguisher', mat: 'utensils',
    restaurant: 'utensils', kafe: 'mug-hot', kaffe: 'mug-hot', bar: 'martini-glass', butikk: 'cart-shopping',
    klær: 'shirt', frisør: 'scissors', bensin: 'gas-pump', parkering: 'square-parking', buss: 'bus',
    tog: 'train', fly: 'plane', båt: 'ship', havn: 'anchor', bil: 'car', verksted: 'wrench', bank: 'building-columns',
    minibank: 'money-bill', skole: 'graduation-cap', park: 'tree', strand: 'umbrella-beach', hotell: 'hotel',
    kirke: 'church', kino: 'film', musikk: 'music', trening: 'dumbbell', hus: 'house', kontor: 'building',
};

// Lua sin json.encode gjør tomme tabeller om til {} – gjør dem til lister igjen.
function liste(v) {
    return Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.values(v) : []);
}

function normaliser(typ, el) {
    if (typ === 'steder') { el.soner = liste(el.soner); if (el.poly) el.poly = liste(el.poly); }
    if (typ === 'veier') el.linjer = liste(el.linjer).map(liste);
    return el;
}

function filnavnSkilt(nummer, stil) {
    const n = String(nummer || '').replace(/[^0-9]/g, '');
    if (!n) return null;
    return { europavei: `Riksvei_E_${n}.svg`, riksvei: `Riksvei_${n}.svg`, fylkesvei: `Fylkesvei_${n}.svg`, ring: `Vei_Ring${n}.svg` }[stil] || null;
}

function gjettSkiltStil(nummer) {
    const s = String(nummer || '').trim().toLowerCase();
    if (/^e\s*\d/.test(s)) return 'europavei';
    if (/^(rv|riksvei)/.test(s)) return 'riksvei';
    if (/^(fv|fylkesvei)/.test(s)) return 'fylkesvei';
    if (/^ring/.test(s)) return 'ring';
    return null;
}

const Kartskaper = {
    aapen: false,
    tema: 'dark',
    kart: null,
    fane: 'steder',
    verktoy: 'velg',
    valgt: null,        // { typ: 'steder'|'veier'|'punkter'|'sone', el }
    modus: null,        // 'leggTilSone' | 'flyttEtikett' | 'tegnLinje'
    sonerSynlig: false,
    sok: '',
    ikoner: null,
    ikonSok: '',
    blips: null,
    linjeUtkast: [],
    lag: {},

    get m() { return App.screens.map.map; },

    // ---------- data fra server ----------
    settData(d) {
        this.kart = d && d.kart ? d.kart : { steder: [], veier: [], punkter: [], aktiveGtaSoner: {}, kategorier: {} };
        ['steder', 'veier', 'punkter', 'bilder'].forEach(k => { this.kart[k] = liste(this.kart[k]).map(e => normaliser(k, e)); });
        if (d && d.kartListe) { this.kartListe = d.kartListe; this.kartId = d.kartId; }
        this.kart.aktiveGtaSoner = Array.isArray(this.kart.aktiveGtaSoner) ? {} : (this.kart.aktiveGtaSoner || {});
        this.kart.kategorier = Array.isArray(this.kart.kategorier) ? {} : (this.kart.kategorier || {});
        Etiketter.settKart(this.kart);
        if (this.aapen) this.tegnAlt();
    },

    endret(typ, el, ref) {
        if (!this.kart) return;
        normaliser(typ, el);
        const rad = this.kart[typ];
        const i = rad.findIndex(e => e.id === el.id);
        if (i >= 0) rad[i] = el; else rad.push(el);
        if (this.valgt && this.valgt.typ === typ && (this.valgt.el.id === el.id || (ref && this.valgt.el.ref === ref))) {
            this.valgt.el = JSON.parse(JSON.stringify(el));
            this.valgt.endret = false;
        }
        Etiketter.settKart(this.kart);
        if (this.aapen) this.tegnAlt();
    },

    slettet(typ, id) {
        if (!this.kart) return;
        this.kart[typ] = this.kart[typ].filter(e => e.id !== id);
        if (typ === 'steder') this.kart.steder.forEach(s => { if (s.forelder === id) s.forelder = null; });
        if (this.valgt && this.valgt.typ === typ && this.valgt.el.id === id) this.valgt = null;
        Etiketter.settKart(this.kart);
        if (this.aapen) this.tegnAlt();
    },

    soneAktiv(kode, aktiv) {
        if (!this.kart) return;
        if (aktiv) this.kart.aktiveGtaSoner[kode] = true; else delete this.kart.aktiveGtaSoner[kode];
        Etiketter.planlegg();
        if (this.aapen) this.tegnAlt();
    },

    kategori(n, k) {
        if (!this.kart) return;
        this.kart.kategorier[n] = k;
        Etiketter.planlegg();
    },

    eksport: { tema: 'begge', k: 5, kjorer: false, logg: [] },

    // Webkartskaperen spør serveren om framdriften hvert sekund til eksporten er ferdig.
    følgEksport() {
        clearInterval(this._eksportTimer);
        this._eksportTimer = setInterval(async () => {
            const s = await App.post('eksportStatus');
            if (!s) return;
            this.eksport.logg = (s.logg || []).map(t => ({ tekst: t }));
            if (s.feil) this.eksport.logg.push({ tekst: s.feil, feil: true });
            this.eksport.kjorer = s.kjorer;
            this.eksport.forhandsvisning = s.ferdig ? s.forhandsvisning : null;
            this.eksport.zip = s.ferdig ? s.zip : null;
            if (!s.kjorer) clearInterval(this._eksportTimer);
            if (this.aapen && this.valgt && this.valgt.typ === 'eksport') this.tegnInspektor();
        }, 1000);
    },

    eksportStatus(d) {
        if (d.status) this.eksport.logg.push({ tekst: d.status });
        if (d.feil) this.eksport.logg.push({ tekst: d.feil, feil: true });
        if (d.ferdig || d.feil) this.eksport.kjorer = false;
        this.eksport.logg = this.eksport.logg.slice(-12);
        if (this.aapen && this.valgt && this.valgt.typ === 'eksport') this.tegnInspektor();
    },

    // ---------- flere kart (webkartskaperen) ----------
    tegnKartvelger() {
        const box = App.el('ks-kartvelger');
        if (!box || !this.kartListe) return;
        // Kartet kommer inn i spillet via «Kartsider» (shift_kart-teksturene), ikke som eget skript.
        const valg = this.kartListe.map(k => `<option value="${k.id}"${k.id === this.kartId ? ' selected' : ''}>${escapeHtml(k.navn)}</option>`).join('');
        box.innerHTML = `<select id="ks-kartvalg">${valg}</select>`
            + `<button class="ks-mini" data-handling="kartGiNavn" title="Gi nytt navn"><i class="fa-solid fa-pen"></i></button>`
            + `<button class="ks-mini" data-handling="kartNytt" title="Nytt kart"><i class="fa-solid fa-plus"></i></button>`;
    },

    byttKart(d) {
        if (!d || !d.kart) return this.blink(d && d.feil ? d.feil : 'Fikk ikke kontakt med kartskaper-serveren');
        this.valgt = null;
        this.settData(d);
    },

    // ---------- opplasting av egne ikoner og bilder ----------
    async hentEgne() {
        if (!WEB) return;
        const d = await App.post('egne');
        this.egne = (d && d.filer) || [];
    },

    lastOppValgt(input) {
        const fil = input.files && input.files[0];
        input.value = '';
        if (!fil) return;
        const les = new FileReader();
        les.onload = async () => {
            const svar = await App.post('lastOpp', { navn: fil.name, data: les.result });
            if (!svar || !svar.fil) return this.blink((svar && svar.feil) || 'Opplastingen feilet');
            await this.hentEgne();
            if (this.valgt && this._lastOppTil === 'ikon' && this.valgt.typ === 'punkter') this.valgt.el.ikon = svar.fil;
            if (this.valgt && this._lastOppTil === 'bilde' && this.valgt.typ === 'bilder') {
                this.valgt.el.fil = svar.fil;
                if (!this.valgt.el.navn || this.valgt.el.navn === 'Nytt bilde') this.valgt.el.navn = fil.name.replace(/\.[a-z0-9]+$/i, '');
            }
            this.blink('Lastet opp ' + svar.fil.replace(/^egne\//, ''), true);
            this.endreUtkast(true);
        };
        les.readAsDataURL(fil);
    },

    // ---------- åpne / lukke ----------
    aapne() {
        if (!this.kart) this.settData(null);
        this.aapen = true;
        this.bygg();
        this.hentEgne().then(() => { if (this.aapen) this.tegnAlt(); });
        this.rot.classList.remove('hidden');
        App.el('app').classList.add('kartskaper-aapen');
        if (!this.ikoner) fetch('data/fa-ikoner.json').then(r => r.json()).then(l => { this.ikoner = l; if (this.valgt && this.valgt.typ === 'punkter') this.tegnInspektor(); }).catch(() => { this.ikoner = []; });
        setTimeout(() => { if (this.m) { App.screens.map.applyTheme(); this.tegnAlt(); } }, 0);
    },

    lukk(stille) {
        if (!this.aapen) return;
        this.aapen = false;
        this.modus = null;
        this.valgt = null;
        Object.values(this.lag).forEach(l => l && this.m && this.m.removeLayer(l));
        this.lag = {};
        if (this.rot) this.rot.classList.add('hidden');
        App.el('app').classList.remove('kartskaper-aapen');
        Etiketter.settKart(this.kart);
        if (!stille) App.close();
    },

    bygg() {
        if (this.rot) return;
        const rot = document.createElement('div');
        rot.id = 'kartskaper';
        rot.innerHTML = `
            <div class="ks-panel ks-venstre">
                <div class="ks-tittel"><b>Kartskaper</b><span>Steder, GTA-soner, veier, punkter og bilder</span></div>
                ${WEB ? '<div class="ks-kartvelger" id="ks-kartvelger"></div>' : ''}
                <div class="ks-seg" data-gruppe="fane">
                    <button data-fane="steder">Steder</button><button data-fane="soner">Soner</button>
                    <button data-fane="veier">Veier</button><button data-fane="punkter">Punkter</button><button data-fane="bilder">Bilder</button>
                </div>
                <label class="ks-sok"><i class="fa-solid fa-magnifying-glass"></i><input id="ks-sok" placeholder="Søk etter navn eller GTA-kode" spellcheck="false" autocomplete="off"></label>
                <div class="ks-liste" id="ks-liste"></div>
                <div class="ks-knapper" id="ks-knapper"></div>
            </div>
            <div class="ks-verktoy">
                <button data-verktoy="velg"><i class="fa-solid fa-arrow-pointer"></i>Velg</button>
                <button data-verktoy="punkt"><i class="fa-solid fa-map-location-dot"></i>Punkt</button>
                <button data-verktoy="vei"><i class="fa-solid fa-route"></i>Vei</button>
                <button data-verktoy="bilde"><i class="fa-solid fa-image"></i>Bilde</button>
                <button data-handling="soner" id="ks-soner"><i class="fa-solid fa-layer-group"></i>GTA-soner</button>
                <button data-handling="eksportPanel" id="ks-eksport"><i class="fa-solid fa-file-export"></i>Kartsider</button>
                <span class="ks-skille"></span>
                <div class="ks-seg liten" data-gruppe="tema"><button data-tema="dark">Mørk</button><button data-tema="light">Lys</button></div>
                <span class="ks-skille"></span>
                ${WEB ? '' : '<button data-handling="lukk" title="Lukk"><i class="fa-solid fa-xmark"></i></button>'}
            </div>
            <div class="ks-panel ks-hoyre hidden" id="ks-inspektor"></div>
            <div class="ks-status" id="ks-status"></div>
            <input type="file" id="ks-fil" accept="image/png,image/jpeg,image/webp,image/svg+xml,image/gif" hidden>`;
        App.el('app').appendChild(rot);
        this.rot = rot;
        L.DomEvent.disableClickPropagation(rot);
        L.DomEvent.disableScrollPropagation(rot);
        rot.addEventListener('click', (e) => this.klikk(e));
        rot.addEventListener('input', (e) => this.inndata(e));
        rot.addEventListener('change', (e) => this.inndata(e, true));
        rot.addEventListener('keydown', (e) => this.tastInput(e));
        App.el('ks-fil').addEventListener('change', (e) => this.lastOppValgt(e.target));
    },

    // ---------- tegning ----------
    tegnAlt() {
        if (!this.rot) return;
        this.rot.querySelectorAll('[data-fane]').forEach(b => b.classList.toggle('aktiv', b.dataset.fane === this.fane));
        this.rot.querySelectorAll('[data-verktoy]').forEach(b => b.classList.toggle('aktiv', b.dataset.verktoy === this.verktoy));
        this.rot.querySelectorAll('[data-tema]').forEach(b => b.classList.toggle('aktiv', b.dataset.tema === this.tema));
        App.el('ks-soner').classList.toggle('pa', this.sonerSynlig);
        App.el('ks-eksport').classList.toggle('pa', !!(this.valgt && this.valgt.typ === 'eksport'));
        this.tegnKartvelger();
        this.tegnListe();
        this.tegnInspektor();
        this.tegnKartlag();
        this.forhandsvis();
        this.status();
    },

    tegnListe() {
        const box = App.el('ks-liste');
        const knapper = App.el('ks-knapper');
        const q = this.sok.trim().toLowerCase();
        const treff = (...s) => !q || s.some(v => String(v || '').toLowerCase().includes(q));
        let html = '';
        let kn = '';
        if (this.fane === 'steder') {
            const steder = this.kart.steder;
            const barn = {};
            steder.forEach(s => { (barn[s.forelder || 0] = barn[s.forelder || 0] || []).push(s); });
            const rad = (s, d) => {
                const meta = (s.soner || []).length ? (s.soner.length > 3 ? `${s.soner.length} soner` : s.soner.join(' · ')) : (s.poly ? 'tegnet område' : 'uten sone');
                const valgt = this.valgt && this.valgt.typ === 'steder' && this.valgt.el.id === s.id;
                let h = '';
                if (treff(s.navn, ...(s.soner || []))) {
                    h += `<div class="ks-rad${valgt ? ' valgt' : ''}" data-velg="steder" data-id="${s.id}" style="padding-left:${10 + d * 16}px"><div><b>${escapeHtml(s.navn)}</b><span>${TYPE_NAVN[s.type] || 'Bydel'} · ${escapeHtml(meta)}</span></div>${s.skjult ? '<i class="fa-solid fa-eye-slash"></i>' : ''}</div>`;
                }
                (barn[s.id] || []).sort((a, b) => a.navn.localeCompare(b.navn)).forEach(c => { h += rad(c, d + 1); });
                return h;
            };
            const ids = new Set(steder.map(s => s.id));
            steder.filter(s => !s.forelder || !ids.has(s.forelder)).sort((a, b) => a.navn.localeCompare(b.navn)).forEach(s => { html += rad(s, 0); });
            kn = '<button class="ks-knapp blaa" data-handling="nyttSted">+ Nytt sted</button>';
        } else if (this.fane === 'soner') {
            const brukt = {};
            this.kart.steder.forEach(s => (s.soner || []).forEach(k => { brukt[k] = s.navn; }));
            Object.entries(Etiketter.gtaSoner).sort((a, b) => a[1].navn.localeCompare(b[1].navn)).forEach(([kode, z]) => {
                if (!treff(kode, z.navn, brukt[kode])) return;
                const aktiv = !!this.kart.aktiveGtaSoner[kode];
                const valgt = this.valgt && this.valgt.typ === 'sone' && this.valgt.el.kode === kode;
                html += `<div class="ks-rad${valgt ? ' valgt' : ''}" data-velg="sone" data-id="${kode}"><div><b>${escapeHtml(z.navn)}</b><span><em>${kode}</em>${brukt[kode] ? ' → ' + escapeHtml(brukt[kode]) : ''}</span></div>`
                    + `<span class="ks-bryter${aktiv ? ' pa' : ''}" data-handling="soneAktiv" data-kode="${kode}" title="Vis GTA-navnet på kartet"></span></div>`;
            });
            kn = `<div class="ks-tips">Aktive soner viser GTA-navnet sitt på kartet. Legg en sone i et sted for å gi den et eget navn.</div>`;
        } else if (this.fane === 'veier') {
            this.kart.veier.slice().sort((a, b) => a.navn.localeCompare(b.navn)).forEach(v => {
                if (!treff(v.navn, v.nummer, v.gtaGate)) return;
                const valgt = this.valgt && this.valgt.typ === 'veier' && this.valgt.el.id === v.id;
                const skilt = v.skilt && v.skilt.stil !== 'ingen' && (v.skilt.svg || v.nummer)
                    ? `<img class="ks-skilt-mini" src="${svgUrl(v.skilt.svg || genererSkilt(v.nummer, v.skilt.stil))}">` : '';
                html += `<div class="ks-rad${valgt ? ' valgt' : ''}" data-velg="veier" data-id="${v.id}">${skilt}<div><b>${escapeHtml(v.navn)}</b><span>${KLASSE_NAVN[v.klasse] || 'Gate'}${v.gtaGate ? ' · ' + escapeHtml(v.gtaGate) : ''}</span></div></div>`;
            });
            const mangler = this.manglendeGater().length;
            kn = (mangler ? `<button class="ks-knapp blaa" data-handling="alleGater">+ Legg til alle GTA-gater (${mangler})</button>` : '')
                + `<div class="ks-tips">Velg <b>Vei</b> i verktøylinjen og klikk på en vei i kartet for å hente én gate fra GTA. Gatene kan døpes om etterpå.</div>`;
        } else if (this.fane === 'bilder') {
            this.kart.bilder.slice().sort((a, b) => a.navn.localeCompare(b.navn)).forEach(b => {
                if (!treff(b.navn)) return;
                const valgt = this.valgt && this.valgt.typ === 'bilder' && this.valgt.el.id === b.id;
                html += `<div class="ks-rad${valgt ? ' valgt' : ''}" data-velg="bilder" data-id="${b.id}"><span class="ks-mini-bilde">${b.fil ? `<img src="${escapeHtml(b.fil)}">` : ''}</span><div><b>${escapeHtml(b.navn)}</b><span>${Math.round(b.bredde || 200)} m bredt</span></div></div>`;
            });
            kn = `<div class="ks-tips">Velg <b>Bilde</b> i verktøylinjen og klikk i kartet, eller last opp under. Bildet følger kartet og kommer med i kartsidene.</div>`;
        } else {
            const kat = this.kart.kategorier;
            this.kart.punkter.slice().sort((a, b) => a.navn.localeCompare(b.navn)).forEach(p => {
                if (!treff(p.navn, (kat[p.kategori] || {}).navn)) return;
                const k = kat[p.kategori] || {};
                const valgt = this.valgt && this.valgt.typ === 'punkter' && this.valgt.el.id === p.id;
                html += `<div class="ks-rad${valgt ? ' valgt' : ''}" data-velg="punkter" data-id="${p.id}"><span class="ks-prikk${erEgen(p.ikon) ? ' egen' : ''}" style="--c:${p.farge || k.farge || '#8E8E93'}">${ikonHtml(p.ikon || k.ikon)}</span><div><b>${escapeHtml(p.navn)}</b><span>${escapeHtml(k.navn || p.kategori)}</span></div></div>`;
            });
            if (this.blips) {
                html += `<div class="ks-under">Fra spillet (${this.blips.length} blips)</div>`;
                this.blips.forEach((b, i) => {
                    if (!treff(b.navn)) return;
                    html += `<div class="ks-rad blip"><div><b>${escapeHtml(b.navn)}</b><span>${escapeHtml(b.kategori || '')} · ${Math.round(b.x)}, ${Math.round(b.y)}</span></div><button class="ks-mini" data-handling="importerBlip" data-i="${i}">+ Punkt</button></div>`;
                });
            }
            kn = WEB ? '<div class="ks-tips">Velg <b>Punkt</b> i verktøylinjen og klikk i kartet for å lage et nytt punkt.</div>'
                : '<button class="ks-knapp" data-handling="hentBlips">Hent blips fra spillet</button>';
        }
        box.innerHTML = html || '<div class="ks-tom">Ingenting her ennå.</div>';
        knapper.innerHTML = kn;
    },

    felt(navn, innhold) {
        return `<div class="ks-felt"><label>${navn}</label>${innhold}</div>`;
    },

    seg(gruppe, valg, aktiv) {
        return `<div class="ks-seg" data-gruppe="${gruppe}">${Object.entries(valg).map(([k, v]) => `<button data-verdi="${k}" class="${k === aktiv ? 'aktiv' : ''}">${v}</button>`).join('')}</div>`;
    },

    glider(navn, felt, min, max, steg, verdi, tekst) {
        return `<div class="ks-glider"><div><span>${navn}</span><b id="ks-gl-${felt}">${tekst}</b></div><input type="range" data-felt="${felt}" min="${min}" max="${max}" step="${steg}" value="${verdi}"></div>`;
    },

    tegnInspektor() {
        const box = App.el('ks-inspektor');
        if (!this.valgt) { box.classList.add('hidden'); return; }
        box.classList.remove('hidden');
        const { typ, el } = this.valgt;
        let h = '';
        const lagre = (slett) => `<div class="ks-handlinger">${slett ? '<button class="ks-knapp rod" data-handling="slett">Slett</button>' : '<span></span>'}<button class="ks-knapp blaa" data-handling="lagre">${this.valgt.endret || !el.id ? 'Lagre' : 'Lagret'}</button></div>`;
        if (typ === 'steder') {
            const ned = new Set([el.id]);
            let endring = true;
            while (endring) { endring = false; this.kart.steder.forEach(s => { if (s.forelder && ned.has(s.forelder) && !ned.has(s.id)) { ned.add(s.id); endring = true; } }); }
            const forelderValg = this.kart.steder.filter(s => !ned.has(s.id)).sort((a, b) => a.navn.localeCompare(b.navn))
                .map(s => `<option value="${s.id}"${el.forelder === s.id ? ' selected' : ''}>${escapeHtml(s.navn)}</option>`).join('');
            const chips = (el.soner || []).map(k => `<span class="ks-chip"><b>${k}</b>${escapeHtml((Etiketter.gtaSoner[k] || {}).navn || '')}<i data-handling="fjernSone" data-kode="${k}">×</i></span>`).join('');
            const t = STED_TYPER[el.type] || STED_TYPER.bydel;
            h = `<div class="ks-ihead"><b>Sted</b><span>Esc lukker</span></div>`
                + this.felt('Navn', `<input data-felt="navn" value="${escapeHtml(el.navn || '')}" spellcheck="false">`)
                + this.felt('Ligger i', `<select data-felt="forelder"><option value="">—</option>${forelderValg}</select>`)
                + this.felt('Type', this.seg('type', TYPE_NAVN, el.type || 'bydel'))
                + this.felt('GTA-soner som får dette navnet', `<div class="ks-chips">${chips}<span class="ks-chip ny${this.modus === 'leggTilSone' ? ' aktiv' : ''}" data-handling="leggTilSone">${this.modus === 'leggTilSone' ? 'Klikk på soner i kartet…' : '+ Legg til sone'}</span></div>`
                    + `<input class="ks-kode" data-handling-enter="kode" placeholder="eller skriv kode, f.eks. LEGSQU" spellcheck="false">`)
                + this.felt('Etikett', `<div class="ks-rad-knapper"><button class="ks-knapp${this.modus === 'flyttEtikett' ? ' blaa' : ''}" data-handling="flyttEtikett">Flytt etikett</button><button class="ks-knapp" data-handling="tilbakestillPos"${el.pos ? '' : ' disabled'}>Tilbakestill</button><button class="ks-knapp" data-handling="skjul">${el.skjult ? 'Vis' : 'Skjul'}</button></div>`)
                + this.glider('Vises fra zoom', 'minZoom', 0, 7, 0.25, el.minZoom ?? t.min, el.minZoom == null ? `auto (${t.min})` : el.minZoom)
                + lagre(!!el.id);
        } else if (typ === 'sone') {
            const z = Etiketter.gtaSoner[el.kode] || {};
            const brukere = this.kart.steder.filter(s => (s.soner || []).includes(el.kode));
            h = `<div class="ks-ihead"><b>${escapeHtml(z.navn || el.kode)}</b><span>GTA-sone ${el.kode}</span></div>`
                + `<div class="ks-bryterrad"><span>Vis GTA-navnet på kartet</span><span class="ks-bryter${this.kart.aktiveGtaSoner[el.kode] ? ' pa' : ''}" data-handling="soneAktiv" data-kode="${el.kode}"></span></div>`
                + this.felt('Brukes av', brukere.length ? brukere.map(s => `<div class="ks-lenke" data-velg="steder" data-id="${s.id}">${escapeHtml(s.navn)}</div>`).join('') : '<div class="ks-tips">Ingen steder ennå.</div>')
                + `<div class="ks-handlinger"><span></span><button class="ks-knapp blaa" data-handling="stedFraSone">Lag sted av sonen</button></div>`;
        } else if (typ === 'veier') {
            const segs = el.gtaGate && Etiketter.gateIndex[el.gtaGate] ? Etiketter.gateIndex[el.gtaGate].reduce((n, g) => n + g.l.length, 0) : 0;
            const stil = (el.skilt && el.skilt.stil) || 'ingen';
            const skilt = stil !== 'ingen' && (el.skilt.svg || el.nummer) ? `<img src="${svgUrl(el.skilt.svg || genererSkilt(el.nummer, stil))}">` : '<div class="ks-skilt-tom">Ingen skilt</div>';
            h = `<div class="ks-ihead"><b>Vei</b><span>Esc lukker</span></div>`
                + (el.gtaGate ? `<div class="ks-gta"><em>GTA</em>${escapeHtml(el.gtaGate)} · ${segs} segmenter</div>` : '')
                + this.felt('Navn', `<input data-felt="navn" value="${escapeHtml(el.navn || '')}" spellcheck="false">`)
                + this.felt('Nummer', `<input data-felt="nummer" value="${escapeHtml(el.nummer || '')}" placeholder="f.eks. E6, Rv4, Fv150, Ring 3" spellcheck="false">`)
                + this.felt('Klasse', this.seg('klasse', KLASSE_NAVN, el.klasse || 'gate'))
                + this.felt('Skilt', this.seg('skilt', SKILT_NAVN, stil)
                    + `<div class="ks-skilt">${skilt}<div><b>${escapeHtml((el.skilt && el.skilt.kilde) || (el.skilt && el.skilt.svg ? 'Egen SVG' : 'Generert lokalt'))}</b><span id="ks-skilt-status">${this.skiltStatus || ''}</span></div></div>`
                    + `<button class="ks-knapp bred" data-handling="hentSkilt"${stil === 'ingen' ? ' disabled' : ''}>Hent skilt fra nettet</button>`)
                + this.glider('Gatenavn hver', 'tekstAvstand', 150, 1200, 50, el.tekstAvstand || 400, `${el.tekstAvstand || 400} px`)
                + this.glider('Skilt hver', 'skiltAvstand', 200, 2000, 50, el.skiltAvstand || 700, `${el.skiltAvstand || 700} px`)
                + this.felt('Egne linjer', `<div class="ks-rad-knapper"><button class="ks-knapp${this.modus === 'tegnLinje' ? ' blaa' : ''}" data-handling="tegnLinje">${this.modus === 'tegnLinje' ? 'Ferdig (Enter)' : 'Tegn linje'}</button><button class="ks-knapp" data-handling="fjernLinjer"${(el.linjer || []).length ? '' : ' disabled'}>Fjern ${(el.linjer || []).length}</button></div>`)
                + lagre(!!el.id);
        } else if (typ === 'eksport') {
            const e = this.eksport;
            h = `<div class="ks-ihead"><b>Kartsider</b><span>shift_kart</span></div>`
                + `<div class="ks-tips">Lager nye minimap-sider (pausekart og minimap i spillet) av dette kartet, med steder, veinavn, skilt og punkter bakt inn – slik shift_kart er laget. Havet langt fra land blir gjennomsiktig.</div>`
                + this.felt('Tema', this.seg('eksportTema', { begge: 'Begge', light: 'Lys', dark: 'Mørk' }, e.tema)
                    + (e.tema === 'begge' ? '<div class="ks-tips">Lyst kart om dagen, mørkt kart om natten (20–06) og under tak – i tunneler og parkeringshus. Byttes automatisk i spillet.</div>' : ''))
                + this.glider('Størrelse på navn og ikoner', 'eksportK', 3, 8, 0.5, e.k, `${e.k}×`)
                + `<button class="ks-knapp blaa bred" data-handling="eksporter"${e.kjorer ? ' disabled' : ''}>${e.kjorer ? 'Lager kartsider …' : 'Lag kartsider'}</button>`
                + (e.forhandsvisning ? `<div class="ks-forh-rad">${[].concat(e.forhandsvisning).map(f => `<a class="ks-forh" href="${f}" target="_blank"><img src="${f}"></a>`).join('')}</div>` : '')
                + (e.zip ? `<a class="ks-knapp bred lenke" href="${e.zip}" download>Last ned shift_kart_ny.zip</a>` : '')
                + `<div class="ks-logg">${e.logg.map(l => `<div class="${l.feil ? 'feil' : ''}">${escapeHtml(l.tekst)}</div>`).join('') || '<div>Tar 3–6 minutter. Resultatet havner i cl-map/eksport/shift_kart_ny (og som zip) og byttes inn for shift_kart før restart.</div>'}</div>`;
        } else if (typ === 'bilder') {
            const egne = (this.egne || []).map(f => `<button class="${f === el.fil ? 'aktiv' : ''}" data-bildefil="${escapeHtml(f)}" title="${escapeHtml(f)}"><img src="${escapeHtml(f)}"></button>`).join('');
            h = `<div class="ks-ihead"><b>Bilde</b><span>Dra markøren for å flytte</span></div>`
                + this.felt('Navn', `<input data-felt="navn" value="${escapeHtml(el.navn || '')}" spellcheck="false">`)
                + this.felt('Bilde', `<div class="ks-ikoner bilder">${egne || '<div class="ks-tips">Ingen opplastede bilder ennå.</div>'}</div>`
                    + `<button class="ks-knapp bred" data-handling="lastOpp" data-til="bilde"><i class="fa-solid fa-upload"></i> Last opp bilde</button>`)
                + this.glider('Bredde på kartet', 'bredde', 10, 3000, 10, el.bredde || 200, `${el.bredde || 200} m`)
                + this.glider('Rotasjon', 'rotasjon', -180, 180, 1, el.rotasjon || 0, `${el.rotasjon || 0}°`)
                + this.glider('Synlighet', 'opasitet', 0.1, 1, 0.05, el.opasitet ?? 1, `${Math.round((el.opasitet ?? 1) * 100)} %`)
                + this.glider('Vises fra zoom', 'minZoom', 0, 7, 0.25, el.minZoom ?? 0, el.minZoom ?? 0)
                + lagre(!!el.id);
        } else if (typ === 'punkter') {
            const kat = this.kart.kategorier;
            const k = kat[el.kategori] || {};
            const katValg = Object.entries(kat).map(([n, v]) => `<option value="${n}"${n === el.kategori ? ' selected' : ''}>${escapeHtml(v.navn)}</option>`).join('');
            h = `<div class="ks-ihead"><b>Punkt</b><span>Dra markøren for å flytte</span></div>`
                + this.felt('Navn', `<input data-felt="navn" value="${escapeHtml(el.navn || '')}" spellcheck="false">`)
                + this.felt('Kategori', `<select data-felt="kategori">${katValg}</select>`)
                + this.felt('Ikon', `<input id="ks-ikonsok" value="${escapeHtml(this.ikonSok)}" placeholder="sykehus, hospital, car …" spellcheck="false">`
                    + `<div class="ks-ikoner" style="--c:${el.farge || k.farge || '#8E8E93'}">${this.ikonRutenett(el.ikon || k.ikon)}</div>`
                    + (WEB ? `<button class="ks-knapp bred" data-handling="lastOpp" data-til="ikon"><i class="fa-solid fa-upload"></i> Last opp eget ikon</button>` : ''))
                + this.felt('Farge', `<input type="color" data-felt="farge" value="${el.farge || k.farge || '#8E8E93'}">`)
                + this.glider('Vises fra zoom', 'minZoom', 0, 7, 0.25, el.minZoom ?? 5, el.minZoom ?? 5)
                + lagre(!!el.id);
        }
        box.innerHTML = h;
    },

    ikonRutenett(valgt) {
        const q = this.ikonSok.trim().toLowerCase();
        let liste = this.ikoner || [];
        if (q) {
            const ekstra = Object.entries(IKON_ORD).filter(([o]) => o.startsWith(q)).map(([, i]) => i);
            liste = [...new Set([...ekstra, ...liste.filter(i => i.includes(q))])];
        } else {
            liste = [...new Set([valgt, ...Object.values(this.kart.kategorier).map(k => k.ikon), ...Object.values(IKON_ORD)])].filter(Boolean);
        }
        const egne = (this.egne || []).filter(f => !q || f.toLowerCase().includes(q));
        return [...egne, ...liste.slice(0, 60)].map(i => `<button class="${i === valgt ? 'aktiv' : ''}" data-ikon="${escapeHtml(i)}" title="${escapeHtml(i)}">${ikonHtml(i)}</button>`).join('')
            || '<div class="ks-tips">Ingen treff.</div>';
    },

    // Kartlag i kartskaperen: GTA-soner, valgt vei, flytt-håndtak, linjeutkast.
    tegnKartlag() {
        const m = this.m;
        if (!m) return;
        Object.values(this.lag).forEach(l => l && m.removeLayer(l));
        this.lag = {};
        const valgteSoner = new Set(this.valgt && this.valgt.typ === 'steder' ? (this.valgt.el.soner || []) : (this.valgt && this.valgt.typ === 'sone' ? [this.valgt.el.kode] : []));
        if (this.sonerSynlig || valgteSoner.size) {
            const g = L.layerGroup();
            Object.entries(Etiketter.gtaSoner).forEach(([kode, z]) => {
                const valgt = valgteSoner.has(kode);
                if (!this.sonerSynlig && !valgt) return;
                (z.b || []).forEach(b => {
                    const r = L.rectangle([[b[1], b[0]], [b[3], b[2]]], {
                        color: '#FF5FA2', weight: valgt ? 2 : 1, dashArray: '6 4', opacity: valgt ? 1 : 0.55,
                        fillColor: '#FF5FA2', fillOpacity: valgt ? 0.16 : 0.03, interactive: false,
                    });
                    g.addLayer(r);
                });
                if (this.sonerSynlig || valgt) {
                    g.addLayer(L.marker(L.latLng(z.cy, z.cx), { interactive: false, icon: L.divIcon({ className: 'ks-sonekode' + (valgt ? ' valgt' : ''), html: kode, iconSize: [60, 14], iconAnchor: [30, 7] }) }));
                }
            });
            this.lag.soner = g.addTo(m);
        }
        if (this.valgt && this.valgt.typ === 'veier') {
            const linjer = Etiketter.veiLinjer(this.valgt.el).map(l => l.map(p => L.latLng(p[1], p[0])));
            this.lag.vei = L.polyline(linjer, { color: '#0A84FF', weight: 5, opacity: 0.75, interactive: false }).addTo(m);
        }
        if (this.modus === 'tegnLinje' && this.linjeUtkast.length) {
            this.lag.utkast = L.polyline(this.linjeUtkast.map(p => L.latLng(p.y, p.x)), { color: '#FFB340', weight: 3, dashArray: '4 4', interactive: false }).addTo(m);
        }
        if (this.valgt && ['steder', 'punkter', 'bilder'].includes(this.valgt.typ)) {
            const el = this.valgt.el;
            const c = this.valgt.typ === 'steder' ? Etiketter.stedSenter(el) : { x: el.x, y: el.y };
            if (c) {
                const h = L.marker(L.latLng(c.y, c.x), { draggable: true, zIndexOffset: 2000, icon: L.divIcon({ className: 'ks-handtak', iconSize: [16, 16], iconAnchor: [8, 8] }) });
                h.on('dragend', () => {
                    const ll = h.getLatLng();
                    if (this.valgt.typ === 'steder') el.pos = { x: ll.lng, y: ll.lat }; else { el.x = ll.lng; el.y = ll.lat; }
                    this.endreUtkast();
                });
                this.lag.handtak = h.addTo(m);
            }
        }
    },

    // Etikettene viser utkastet mens det redigeres.
    forhandsvis() {
        if (!this.kart) return;
        if (!this.valgt || !['steder', 'veier', 'punkter', 'bilder'].includes(this.valgt.typ)) { Etiketter.settKart(this.kart); return; }
        const { typ, el } = this.valgt;
        const kopi = { ...this.kart, [typ]: this.kart[typ].filter(e => !el.id || e.id !== el.id).concat([el]) };
        Etiketter.settKart(kopi);
    },

    status() {
        const s = App.el('ks-status');
        const t = {
            leggTilSone: 'Klikk på GTA-soner for å legge dem til · Esc for ferdig',
            flyttEtikett: 'Klikk der etiketten skal stå',
            tegnLinje: `Klikk punkter langs veien (${this.linjeUtkast.length}) · Enter for ferdig · Esc avbryt`,
        }[this.modus] || { velg: 'Klikk på et punkt, en vei, et bilde eller en sone', punkt: 'Klikk i kartet for å lage et nytt punkt', vei: 'Klikk på en vei for å hente hele gaten fra GTA', bilde: 'Klikk der bildet skal ligge' }[this.verktoy];
        s.innerHTML = `<span>${t}</span><em id="ks-pos">${this._pos || ''}</em>`;
    },

    // ---------- valg og redigering ----------
    velg(typ, el, ny) {
        this.modus = null;
        this.skiltStatus = '';
        this.valgt = el ? { typ, el: JSON.parse(JSON.stringify(el)), endret: !!ny } : null;
        if (el && typ !== 'sone') this.fane = typ;
        this.tegnAlt();
    },

    finn(typ, id) {
        if (typ === 'sone') return Etiketter.gtaSoner[id] ? { kode: id } : null;
        return this.kart[typ].find(e => String(e.id) === String(id));
    },

    endreUtkast(full) {
        if (!this.valgt) return;
        this.valgt.endret = true;
        const knapp = this.rot.querySelector('[data-handling="lagre"]');
        if (knapp) knapp.textContent = 'Lagre';
        if (full) this.tegnInspektor();
        this.tegnKartlag();
        this.forhandsvis();
    },

    async lagre() {
        if (!this.valgt || this.valgt.typ === 'sone') return;
        const { typ, el } = this.valgt;
        if (typ === 'steder' && !(el.navn || '').trim()) return this.blink('Stedet må ha et navn');
        el.ref = el.ref || ('r' + Math.random().toString(36).slice(2, 10));
        App.sfx('SELECT');
        if (UTENFOR_SPILL) {
            const kopi = JSON.parse(JSON.stringify(el));
            kopi.id = kopi.id || Date.now();
            delete kopi.ref;
            return this.endret(typ, kopi, el.ref);
        }
        const svar = await App.post('kartLagre', { typ, element: el });
        if (WEB) {
            if (svar && svar.element) this.endret(typ, svar.element, el.ref);
            else this.blink('Kunne ikke lagre – kjører kartskaper-serveren?');
        }
    },

    async slett() {
        if (!this.valgt || !this.valgt.el.id) return;
        const { typ, el } = this.valgt;
        App.sfx('BACK');
        if (UTENFOR_SPILL) return this.slettet(typ, el.id);
        await App.post('kartSlett', { typ, id: el.id });
        if (WEB) this.slettet(typ, el.id);
    },

    blink(tekst, ok) {
        const s = App.el('ks-status');
        if (!ok) s.classList.add('feil');
        s.querySelector('span').textContent = tekst;
        setTimeout(() => { s.classList.remove('feil'); this.status(); }, 2200);
    },

    async hentSkilt() {
        const el = this.valgt.el;
        const stil = (el.skilt && el.skilt.stil) || gjettSkiltStil(el.nummer) || 'europavei';
        const fil = filnavnSkilt(el.nummer, stil);
        if (!fil) { this.skiltStatus = 'Skriv et nummer først'; return this.tegnInspektor(); }
        this.skiltStatus = 'Henter ' + fil + ' …';
        this.tegnInspektor();
        let svar = null;
        if (UTENFOR_SPILL) {
            try {
                const api = `https://commons.wikimedia.org/w/api.php?action=query&titles=File:${encodeURIComponent(fil)}&prop=imageinfo&iiprop=url&format=json&origin=*`;
                const d = await fetch(api).then(r => r.json());
                const side = Object.values(d.query.pages)[0];
                if (side && side.imageinfo) svar = { svg: await fetch(side.imageinfo[0].url).then(r => r.text()), kilde: fil + ' · Wikimedia Commons' };
            } catch (e) { svar = null; }
        } else {
            svar = await App.post('hentSkilt', { nummer: el.nummer, stil, fil });
        }
        if (this.valgt && this.valgt.el === el) {
            if (svar && svar.svg) {
                el.skilt = { stil, svg: svar.svg, kilde: svar.kilde };
                this.skiltStatus = 'Hentet – husk å lagre';
            } else {
                el.skilt = { stil, svg: null, kilde: null };
                this.skiltStatus = (svar && svar.feil) || 'Fant ikke skiltet på nettet, bruker generert skilt';
            }
            this.endreUtkast(true);
        }
    },

    // ---------- hendelser ----------
    klikk(e) {
        const t = e.target.closest('[data-handling],[data-fane],[data-verktoy],[data-tema],[data-velg],[data-verdi],[data-ikon],[data-bildefil],[data-kart]');
        if (!t) return;
        if (t.dataset.fane) { this.fane = t.dataset.fane; this.blips = this.fane === 'punkter' ? this.blips : null; return this.tegnAlt(); }
        if (t.dataset.verktoy) { this.verktoy = t.dataset.verktoy; this.modus = null; return this.tegnAlt(); }
        if (t.dataset.tema) { this.tema = t.dataset.tema; App.screens.map.applyTheme(); return this.tegnAlt(); }
        if (t.dataset.ikon) { this.valgt.el.ikon = t.dataset.ikon; return this.endreUtkast(true); }
        if (t.dataset.bildefil) {
            this.valgt.el.fil = t.dataset.bildefil;
            if (!this.valgt.el.navn || this.valgt.el.navn === 'Nytt bilde') this.valgt.el.navn = t.dataset.bildefil.replace(/^egne\//, '').replace(/\.[a-z]+$/, '');
            return this.endreUtkast(true);
        }
        if (t.dataset.velg && !t.dataset.handling) {
            const el = this.finn(t.dataset.velg, t.dataset.id);
            if (!el) return;
            this.velg(t.dataset.velg, el);
            const c = t.dataset.velg === 'steder' ? Etiketter.stedSenter(el) : t.dataset.velg === 'punkter' ? el : t.dataset.velg === 'sone' ? { x: Etiketter.gtaSoner[el.kode].cx, y: Etiketter.gtaSoner[el.kode].cy } : null;
            if (c) this.m.flyTo(L.latLng(c.y, c.x), Math.max(this.m.getZoom(), 4.5 + App.screens.map.zoomOffset), { duration: 0.4 });
            else if (t.dataset.velg === 'veier') { const l = this.lag.vei; if (l) this.m.flyToBounds(l.getBounds(), { padding: [80, 80], duration: 0.4 }); }
            return;
        }
        if (t.dataset.verdi) {
            const gruppe = t.closest('[data-gruppe]').dataset.gruppe;
            const el = this.valgt && this.valgt.el;
            if (!el) return;
            if (gruppe === 'type') el.type = t.dataset.verdi;
            if (gruppe === 'klasse') el.klasse = t.dataset.verdi;
            if (gruppe === 'skilt') { el.skilt = { stil: t.dataset.verdi, svg: null, kilde: null }; this.skiltStatus = ''; }
            if (gruppe === 'eksportTema') { this.eksport.tema = t.dataset.verdi; return this.tegnInspektor(); }
            return this.endreUtkast(true);
        }
        const h = t.dataset.handling;
        const el = this.valgt && this.valgt.el;
        switch (h) {
            case 'lukk': return this.lukk();
            case 'soner': this.sonerSynlig = !this.sonerSynlig; return this.tegnAlt();
            case 'lagre': return this.lagre();
            case 'slett': return this.slett();
            case 'nyttSted': {
                const c = this.m.getCenter();
                return this.velg('steder', { navn: 'Nytt sted', type: 'bydel', soner: [], pos: { x: c.lng, y: c.lat } }, true);
            }
            case 'soneAktiv': {
                e.stopPropagation();
                const kode = t.dataset.kode;
                const aktiv = !this.kart.aktiveGtaSoner[kode];
                if (UTENFOR_SPILL) return this.soneAktiv(kode, aktiv);
                return App.post('kartSoneAktiv', { kode, aktiv }).then(() => { if (WEB) this.soneAktiv(kode, aktiv); });
            }
            case 'stedFraSone': {
                const z = Etiketter.gtaSoner[el.kode];
                return this.velg('steder', { navn: z.navn, type: 'bydel', soner: [el.kode] }, true);
            }
            case 'leggTilSone': this.modus = this.modus === 'leggTilSone' ? null : 'leggTilSone'; return this.tegnAlt();
            case 'fjernSone': el.soner = el.soner.filter(k => k !== t.dataset.kode); return this.endreUtkast(true);
            case 'flyttEtikett': this.modus = this.modus === 'flyttEtikett' ? null : 'flyttEtikett'; return this.tegnAlt();
            case 'tilbakestillPos': el.pos = null; return this.endreUtkast(true);
            case 'skjul': el.skjult = !el.skjult; return this.endreUtkast(true);
            case 'hentSkilt': return this.hentSkilt();
            case 'lastOpp':
                this._lastOppTil = t.dataset.til;
                return App.el('ks-fil').click();
            case 'kartNytt': {
                const navn = prompt('Navn på det nye kartet:', 'Nytt kart');
                if (!navn) return;
                const kopier = confirm('Starte som en kopi av kartet du har oppe nå?\n\nOK = kopi, Avbryt = tomt kart');
                return App.post('kartNytt', { navn, kopier }).then(d => this.byttKart(d));
            }
            case 'kartGiNavn': {
                const navn = prompt('Nytt navn på kartet:', this.kart.navn || '');
                if (!navn) return;
                return App.post('kartGiNavn', { navn }).then(d => this.byttKart(d));
            }
            case 'kartAktiver':
                return App.post('kartAktiver').then(d => { this.byttKart(d); this.blink('Dette kartet brukes nå i spillet (innen 5 sekunder)', true); });
            case 'eksportPanel':
                this.modus = null;
                this.valgt = this.valgt && this.valgt.typ === 'eksport' ? null : { typ: 'eksport', el: {} };
                return this.tegnAlt();
            case 'eksporter':
                if (UTENFOR_SPILL) { this.eksport.logg = [{ tekst: 'Start kartskaperen med node tools/webserver.mjs for å eksportere.', feil: true }]; return this.tegnInspektor(); }
                this.eksport.kjorer = true;
                this.eksport.logg = [{ tekst: 'Starter …' }];
                App.post('kartEksporter', { tema: this.eksport.tema, k: this.eksport.k }).then((r) => {
                    if (r && r.feil) this.eksportStatus({ feil: r.feil });
                    else if (WEB) this.følgEksport();
                });
                return this.tegnInspektor();
            case 'tegnLinje':
                if (this.modus === 'tegnLinje') return this.ferdigLinje();
                this.modus = 'tegnLinje'; this.linjeUtkast = []; return this.tegnAlt();
            case 'fjernLinjer': el.linjer = []; return this.endreUtkast(true);
            case 'hentBlips': return this.hentBlips();
            case 'alleGater': return this.leggTilAlleGater();
            case 'importerBlip': {
                const b = this.blips[Number(t.dataset.i)];
                const kat = BLIP_KATEGORI[b.kategori] || 'service';
                return this.velg('punkter', { navn: b.navn, kategori: kat, ikon: (this.kart.kategorier[kat] || {}).ikon, x: b.x, y: b.y }, true);
            }
        }
    },

    inndata(e, endelig) {
        const t = e.target;
        if (t.id === 'ks-kartvalg') {
            if (!endelig) return;
            return App.post('kartVelg', { id: t.value }).then(d => this.byttKart(d));
        }
        if (t.id === 'ks-sok') { this.sok = t.value; return this.tegnListe(); }
        if (t.id === 'ks-ikonsok') {
            this.ikonSok = t.value;
            const g = this.rot.querySelector('.ks-ikoner');
            if (g) g.innerHTML = this.ikonRutenett(this.valgt.el.ikon);
            return;
        }
        const felt = t.dataset.felt;
        if (felt === 'eksportK') {
            this.eksport.k = Number(t.value);
            const lbl = App.el('ks-gl-eksportK');
            if (lbl) lbl.textContent = `${t.value}×`;
            return;
        }
        if (!felt || !this.valgt) return;
        const el = this.valgt.el;
        if (t.type === 'range') {
            el[felt] = Number(t.value);
            const lbl = App.el('ks-gl-' + felt);
            const enhet = { bredde: ' m', rotasjon: '°' }[felt];
            if (lbl) lbl.textContent = felt.endsWith('Avstand') ? `${t.value} px` : felt === 'opasitet' ? `${Math.round(t.value * 100)} %` : `${t.value}${enhet || ''}`;
        } else if (felt === 'forelder') {
            el.forelder = t.value ? Number(t.value) : null;
        } else {
            el[felt] = t.value;
            if (felt === 'nummer' && (!el.skilt || el.skilt.stil === 'ingen' || !el.skilt.svg)) {
                const stil = gjettSkiltStil(t.value);
                if (stil) el.skilt = { stil, svg: null, kilde: null };
            }
        }
        if (felt === 'kategori' && !el.ikon) el.ikon = (this.kart.kategorier[el.kategori] || {}).ikon;
        this.endreUtkast(endelig && (felt === 'nummer' || felt === 'kategori' || felt === 'forelder'));
    },

    tastInput(e) {
        if (e.key === 'Enter' && e.target.dataset.handlingEnter === 'kode') {
            const kode = e.target.value.trim().toUpperCase();
            if (Etiketter.gtaSoner[kode] && this.valgt && !(this.valgt.el.soner || []).includes(kode)) {
                this.valgt.el.soner = [...(this.valgt.el.soner || []), kode];
                this.endreUtkast(true);
            } else {
                this.blink(`Fant ikke GTA-sonen «${kode}»`);
            }
            e.stopPropagation();
        }
    },

    // GTA-gater med navn som ikke er lagt inn ennå (veinettet i data/veier.json).
    manglendeGater() {
        const har = new Set(this.kart.veier.map(v => v.gtaGate).filter(Boolean));
        return Etiketter.gater.filter(g => g.navn && !har.has(g.navn) && !(g.navn in (this._sett || {})))
            .filter((g, i, a) => a.findIndex(x => x.navn === g.navn) === i);
    },

    // Alle navngitte GTA-gater som veier: motorvei fra GTA-flagget, lange gater som hovedvei.
    async leggTilAlleGater() {
        const nye = this.manglendeGater().map(g => {
            let len = 0, motor = false;
            Etiketter.gateIndex[g.navn].forEach(x => {
                motor = motor || !!x.m;
                x.l.forEach(l => { for (let i = 2; i < l.length; i += 2) len += Math.hypot(l[i] - l[i - 2], l[i + 1] - l[i - 1]); });
            });
            return { navn: g.navn, gtaGate: g.navn, klasse: motor ? 'motorvei' : (len > 2500 ? 'hovedvei' : 'gate'),
                linjer: [], tekstAvstand: 400, skiltAvstand: 700, skilt: { stil: 'ingen' } };
        });
        if (!nye.length) return;
        App.sfx('SELECT');
        if (UTENFOR_SPILL) {
            nye.forEach((v, i) => this.endret('veier', { ...v, id: Date.now() + i }));
            return;
        }
        const svar = await App.post('kartLagreMange', { typ: 'veier', elementer: nye });
        if (svar && svar.elementer) {
            svar.elementer.forEach(e => this.kart.veier.push(normaliser('veier', e)));
            Etiketter.settKart(this.kart);
            this.tegnAlt();
            this.blink(`La til ${svar.elementer.length} gater fra GTA`, true);
        } else {
            this.blink('Kunne ikke lagre – kjører kartskaper-serveren?');
        }
    },

    async hentBlips() {
        let liste = null;
        if (!UTENFOR_SPILL) liste = await App.post('kartBlips');
        this.blips = Array.isArray(liste) ? liste : [];
        this.tegnListe();
    },

    soneVed(x, y) {
        let best = null, ba = Infinity;
        Object.entries(Etiketter.gtaSoner).forEach(([kode, z]) => (z.b || []).forEach(b => {
            if (x >= b[0] && x <= b[2] && y >= b[1] && y <= b[3]) {
                const a = (b[2] - b[0]) * (b[3] - b[1]);
                if (a < ba) { ba = a; best = kode; }
            }
        }));
        return best;
    },

    meterPerPx() {
        return 1 / (Math.pow(2, this.m.getZoom()) * 0.01424);
    },

    kartKlikk(e) {
        const x = e.latlng.lng, y = e.latlng.lat;
        const el = this.valgt && this.valgt.el;
        if (this.modus === 'flyttEtikett' && el) { el.pos = { x, y }; this.modus = null; return this.endreUtkast(true); }
        if (this.modus === 'tegnLinje') { this.linjeUtkast.push({ x, y }); this.tegnKartlag(); return this.status(); }
        if (this.modus === 'leggTilSone' && el) {
            const kode = this.soneVed(x, y);
            if (!kode) return;
            el.soner = el.soner || [];
            if (el.soner.includes(kode)) el.soner = el.soner.filter(k => k !== kode); else el.soner.push(kode);
            return this.endreUtkast(true);
        }
        if (this.verktoy === 'bilde') {
            this.verktoy = 'velg';
            this.velg('bilder', { navn: 'Nytt bilde', fil: (this.egne || [])[0] || null, x, y, bredde: 200, rotasjon: 0, opasitet: 1 }, true);
            if (!this.egne || !this.egne.length) { this._lastOppTil = 'bilde'; App.el('ks-fil').click(); }
            return;
        }
        if (this.verktoy === 'punkt') {
            const kat = 'service';
            this.verktoy = 'velg';
            return this.velg('punkter', { navn: 'Nytt punkt', kategori: kat, ikon: (this.kart.kategorier[kat] || {}).ikon || 'location-dot', x, y }, true);
        }
        const mpp = this.meterPerPx();
        if (this.verktoy === 'vei') {
            const n = Etiketter.nærmesteGate(x, y, 14 * mpp);
            if (!n) return this.blink('Fant ingen vei her – klikk nærmere midt i veien');
            const navn = n.gate.navn;
            if (navn) {
                const fins = this.kart.veier.find(v => v.gtaGate === navn);
                if (fins) return this.velg('veier', fins);
                return this.velg('veier', { navn, gtaGate: navn, klasse: n.gate.m ? 'motorvei' : 'gate', linjer: [], tekstAvstand: 400, skiltAvstand: 700, skilt: { stil: 'ingen' } }, true);
            }
            return this.velg('veier', { navn: '', gtaGate: null, klasse: 'gate', linjer: Etiketter.sammenhengende(n.gate, n.linje), tekstAvstand: 400, skiltAvstand: 700, skilt: { stil: 'ingen' } }, true);
        }
        // Velg: punkt, så vei, så sone, så stedsetikett
        const naer = (px) => px * mpp;
        const pk = this.kart.punkter.map(p => [p, Math.hypot(p.x - x, p.y - y)]).filter(a => a[1] < naer(14)).sort((a, b) => a[1] - b[1])[0];
        if (pk) return this.velg('punkter', pk[0]);
        const bl = this.kart.bilder.map(b => [b, Math.hypot(b.x - x, b.y - y)]).filter(a => a[1] < Math.max(naer(16), (a[0].bredde || 200) / 2)).sort((a, b) => a[1] - b[1])[0];
        if (bl) return this.velg('bilder', bl[0]);
        let bestVei = null, bd = naer(10);
        this.kart.veier.forEach(v => Etiketter.veiLinjer(v).forEach(l => {
            for (let i = 1; i < l.length; i++) {
                const [ax, ay] = l[i - 1], [bx, by] = l[i];
                const dx = bx - ax, dy = by - ay;
                const t = Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy || 1)));
                const d = Math.hypot(x - (ax + dx * t), y - (ay + dy * t));
                if (d < bd) { bd = d; bestVei = v; }
            }
        }));
        if (bestVei) return this.velg('veier', bestVei);
        if (this.sonerSynlig) {
            const kode = this.soneVed(x, y);
            if (kode) return this.velg('sone', { kode });
        }
        const sted = this.kart.steder.map(s => [s, Etiketter.stedSenter(s)]).filter(a => a[1] && Math.hypot(a[1].x - x, a[1].y - y) < naer(40))
            .sort((a, b) => Math.hypot(a[1].x - x, a[1].y - y) - Math.hypot(b[1].x - x, b[1].y - y))[0];
        if (sted) return this.velg('steder', sted[0]);
        this.velg(null, null);
    },

    musFlytt(e) {
        const x = e.latlng.lng, y = e.latlng.lat;
        const kode = this.soneVed(x, y);
        this._pos = `${kode ? kode + ' · ' : ''}${x.toFixed(0)}, ${y.toFixed(0)}`;
        const p = App.el('ks-pos');
        if (p) p.textContent = this._pos;
    },

    ferdigLinje() {
        if (this.valgt && this.linjeUtkast.length >= 2) {
            this.valgt.el.linjer = [...(this.valgt.el.linjer || []), this.linjeUtkast];
        }
        this.linjeUtkast = [];
        this.modus = null;
        this.endreUtkast(true);
    },

    tast(action) {
        switch (action) {
            case 'cancel':
                if (this.modus === 'tegnLinje') { this.linjeUtkast = []; this.modus = null; return this.tegnAlt(); }
                if (this.modus) { this.modus = null; return this.tegnAlt(); }
                if (this.valgt) return this.velg(null, null);
                return WEB ? null : this.lukk();
            case 'accept':
                if (this.modus === 'tegnLinje') return this.ferdigLinje();
                return;
            case 'rt': return this.m.zoomIn(0.5);
            case 'lt': return this.m.zoomOut(0.5);
        }
    },
};
