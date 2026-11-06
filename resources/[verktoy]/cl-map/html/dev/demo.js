// Kun for forhåndsvisning i nettleser (index.html?demo=dark&x=..&y=..&z=..&skaper=1).
// Ligger utenfor «files» i fxmanifest, så den sendes aldri til spillere.
(function () {
    const q = new URLSearchParams(location.search);
    const tema = q.get('demo') || 'dark';
    const DEMO = { kart: {
        steder: [
            { id: 1, navn: 'Los Santos', type: 'by', soner: [], pos: { x: 250, y: -500 } },
            { id: 2, navn: 'Pillbox Hill', type: 'bydel', soner: ['PBOX'], forelder: 1 },
            { id: 3, navn: 'Legion', type: 'bydel', soner: ['LEGSQU'], forelder: 1 },
            { id: 4, navn: 'Grünerløkka', type: 'bydel', soner: ['TEXTI', 'SKID'], forelder: 1 },
            { id: 5, navn: 'Vespucci', type: 'bydel', soner: ['VESP', 'VCANA', 'BEACH'] },
            { id: 6, navn: 'Alamo Sea', type: 'vann', soner: [], pos: { x: 750, y: 4000 } },
        ],
        veier: [
            { id: 10, navn: 'Ring 3', nummer: 'Ring 3', gtaGate: 'Olympic Fwy', klasse: 'motorvei', skilt: { stil: 'ring' }, tekstAvstand: 400, skiltAvstand: 700, linjer: [] },
            { id: 11, navn: 'E18', nummer: 'E18', gtaGate: 'Del Perro Fwy', klasse: 'motorvei', skilt: { stil: 'europavei' }, tekstAvstand: 500, skiltAvstand: 600, linjer: [] },
            { id: 12, navn: 'Strawberry Ave', gtaGate: 'Strawberry Ave', klasse: 'gate', tekstAvstand: 350, skiltAvstand: 700, linjer: [] },
            { id: 13, navn: 'Vespucci Blvd', gtaGate: 'Vespucci Blvd', klasse: 'hovedvei', tekstAvstand: 350, skiltAvstand: 700, linjer: [] },
            { id: 14, navn: 'Elgin Ave', gtaGate: 'Elgin Ave', klasse: 'gate', tekstAvstand: 350, skiltAvstand: 700, linjer: [] },
            { id: 15, navn: 'Power St', gtaGate: 'Power St', klasse: 'gate', tekstAvstand: 350, skiltAvstand: 700, linjer: [] },
        ],
        punkter: [
            { id: 20, navn: 'Pillbox sykehus', kategori: 'helse', ikon: 'hospital', x: 307, y: -595 },
            { id: 21, navn: 'Mission Row politi', kategori: 'politi', ikon: 'shield-halved', x: 440, y: -982 },
            { id: 22, navn: 'Bean Machine', kategori: 'kafe', ikon: 'mug-hot', x: 120, y: -1030 },
            { id: 23, navn: 'Legion Square', kategori: 'natur', ikon: 'tree', x: 195, y: -935 },
            { id: 24, navn: 'Parkering', kategori: 'parkering', ikon: 'square-parking', x: 215, y: -810 },
            { id: 25, navn: '24/7', kategori: 'butikk', ikon: 'cart-shopping', x: 25, y: -1347 },
        ],
        aktiveGtaSoner: { DOWNT: true, MIRR: true },
        kategorier: {
            mat: { navn: 'Mat og drikke', farge: '#F28C38', ikon: 'utensils' }, kafe: { navn: 'Kafé', farge: '#C77B30', ikon: 'mug-hot' },
            butikk: { navn: 'Butikk', farge: '#E8B630', ikon: 'cart-shopping' }, helse: { navn: 'Helse', farge: '#E9546B', ikon: 'kit-medical' },
            politi: { navn: 'Politi', farge: '#4A7BD0', ikon: 'shield-halved' }, transport: { navn: 'Transport', farge: '#3E8EDE', ikon: 'bus' },
            parkering: { navn: 'Parkering', farge: '#3478F6', ikon: 'square-parking' }, natur: { navn: 'Natur og park', farge: '#3FAE5A', ikon: 'tree' },
            service: { navn: 'Tjenester', farge: '#8E8E93', ikon: 'wrench' },
        },
    } };
    const cfg = {
        appearance: {}, strings: {}, device: 'keyboard',
        map: { tiles: { light: 'tiles/light', dark: 'tiles/dark' }, minZoom: 3.25, maxZoom: 7, transform: [0.01423702, 58.85859, -0.01424839, 119.4973] },
        values: { map_theme: tema, map_style: 'atlas', map_zoom: Number(q.get('z') || 5), menu_scanlines: false, menu_hints: true },
    };
    window.addEventListener('load', () => {
        const x = Number(q.get('x') || 200), y = Number(q.get('y') || -900);
        if (q.get('skaper')) {
            window.postMessage({ action: 'kartskaper', data: cfg }, '*');
            Kartskaper.tema = tema;
        } else {
            window.postMessage({ action: 'open', screen: 'map', data: cfg }, '*');
        }
        setTimeout(() => {
            window.postMessage({ action: 'kartData', data: DEMO }, '*');
            window.postMessage({ action: 'mapData', player: { x, y, heading: 30, zone: 'Legion', street: 'Strawberry Ave' }, night: tema === 'dark' }, '*');
            setTimeout(() => {
                const s = App.screens.map;
                s.map.setView(s.toLL(x, y), Number(q.get('z') || 5) + s.zoomOffset, { animate: false });
                const v = q.get('velg');
                if (v) { const [typ, id] = v.split(':'); const el = Kartskaper.finn(typ, id); if (el) Kartskaper.velg(typ, el); }
                if (q.get('soner')) { Kartskaper.sonerSynlig = true; Kartskaper.tegnAlt(); }
            }, 300);
        }, 200);
    });
})();
