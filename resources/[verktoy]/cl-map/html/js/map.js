App.screens.map = {
    centerHints: true,
    map: null,
    layers: {},
    style: 'atlas',
    dark: false,
    cfg: null,
    youMarker: null,
    wpMarker: null,
    player: null,
    waypoint: null,
    night: false,
    hoverTimer: 0,
    hovering: false,
    hoverInfo: null,
    initialised: false,

    init(data) {
        this.cfg = data.map || {};
        if (!this.map) this.createMap();
    },

    createMap() {
        const t = this.cfg.transform || [0.01423702, 58.85859, -0.01424839, 119.4973];
        const CRS = L.extend({}, L.CRS.Simple, {
            projection: L.Projection.LonLat,
            scale: z => Math.pow(2, z),
            zoom: s => Math.log(s) / Math.LN2,
            distance: (a, b) => Math.hypot(b.lng - a.lng, b.lat - a.lat),
            transformation: new L.Transformation(t[0], t[1], t[2], t[3]),
            infinite: true,
        });
        this.zoomOffset = Math.log2(Math.max(window.innerHeight, 540) / 1080);
        const minZoom = (Number(this.cfg.minZoom) || 3.25) + this.zoomOffset;
        const maxZoom = (this.cfg.maxZoom || 7) + this.zoomOffset;
        this.map = L.map('map', {
            crs: CRS,
            minZoom, maxZoom,
            zoomControl: false, attributionControl: false,
            zoomSnap: 0.25, zoomDelta: 0.5, wheelPxPerZoomLevel: 80,
            doubleClickZoom: false, keyboard: false,
            inertia: true, inertiaDeceleration: 2500,
            maxBounds: L.latLngBounds([-5000, -4200], [8400, 4700]), maxBoundsViscosity: 1.0,
            fadeAnimation: false, zoomAnimation: true, markerZoomAnimation: true,
        });
        const tiles = this.cfg.tiles || {};
        const bounds = L.latLngBounds([-5200, -4135], [8371, 4600]);
        // Egne fliser: havet langt fra land er gjennomsiktig og slike fliser finnes ikke som filer,
        // så de hentes overalt (ingen bounds) og en manglende flis blir bare gjennomsiktig.
        // Satellitt hentes fra Rockstar og holdes innenfor kartet.
        const TOM = 'data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7';
        const opts = (egne) => ({ tileSize: 256, minNativeZoom: 0, maxNativeZoom: this.cfg.maxZoom || 7, noWrap: true, ...(egne ? {} : { bounds }), keepBuffer: 3, updateWhenZooming: false, errorTileUrl: TOM });
        // Ved delvis zoom gir flisekantene halvgjennomsiktige sprekker der bakgrunnen skinner
        // gjennom. To like lag oppå hverandre dekker sprekkene (bildene hentes bare én gang).
        // Kystfliser (med gjennomsiktighet) er .webp, alle andre .jpg – lista ligger i <mappe>/kant.json.
        const KartLag = L.TileLayer.extend({
            getTileUrl(c) {
                const z = this._getZoomForUrl();
                const kant = this.options.kant;
                const v = this.options.versjon ? `?v=${this.options.versjon}` : '';
                return `${this.options.mappe}/${z}/${c.x}/${c.y}.${kant && kant[z] && kant[z].has(`${c.x}/${c.y}`) ? 'webp' : 'jpg'}${v}`;
            },
        });
        const dobbel = (mappe) => {
            const lag = [new KartLag('', { ...opts(true), mappe }), new KartLag('', { ...opts(true), mappe })];
            // kant.json har også et versjonsnummer fra genereringen; det legges på adressen så
            // nettleseren ikke viser gamle fliser fra hurtigbufferen etter en ny generering.
            fetch(`${mappe}/kant.json?t=${Date.now()}`, { cache: 'no-store' }).then(r => r.json()).then(k => {
                const kant = {};
                Object.entries(k).forEach(([z, l]) => { if (Array.isArray(l)) kant[z] = new Set(l); });
                // Ikke redraw(): den runder ikke av zoomen ved delvis zoom (ber da om «4.75/…»).
                lag.forEach(l => {
                    l.options.kant = kant;
                    l.options.versjon = k.versjon || '';
                    if (l._map) { l._removeAllTiles(); l._resetView(); }
                });
            }).catch(() => {});
            return L.layerGroup(lag);
        };
        this.layers.light = dobbel(tiles.light || 'tiles/light');
        this.layers.dark = dobbel(tiles.dark || 'tiles/dark');
        this.layers.satellite = L.tileLayer(tiles.satellite || tiles.light || '', opts(false));
        this.layers.light.addTo(this.map);
        this.activeLayer = 'light';

        Etiketter.init(this.map, () => this.zoomOffset);

        this.map.on('click', (e) => this.onMapClick(e));
        this.map.on('mousemove', (e) => this.onMouseMove(e));
        this.map.getContainer().addEventListener('mouseleave', () => { this.hovering = false; this.hoverInfo = null; this.renderZone(); });
        this.map.setView(this.toLL(0, 0), 4 + this.zoomOffset);
        window.addEventListener('resize', () => {
            const next = Math.log2(Math.max(window.innerHeight, 540) / 1080);
            const zoom = this.map.getZoom() + next - this.zoomOffset;
            this.zoomOffset = next;
            this.map.setMinZoom((Number(this.cfg.minZoom) || 3.25) + next);
            this.map.setMaxZoom((this.cfg.maxZoom || 7) + next);
            this.map.setZoom(zoom, { animate: false });
        });
        this.initialised = true;
    },

    toLL(x, y) { return L.latLng(y, x); },

    // Valgt tema (knappen oppe til høyre) huskes i CEF sin localStorage; ellers Config.Theme.
    temaValg() {
        try { return localStorage.getItem('clmap_tema') || null; } catch (e) { return null; }
    },

    settTema(valg) {
        try { localStorage.setItem('clmap_tema', valg); } catch (e) { /* privat modus o.l. */ }
        this.applyTheme();
    },

    tegnTemaknapp() {
        let el = App.el('map-tema');
        if (!el) {
            el = document.createElement('div');
            el.id = 'map-tema';
            el.className = 'tema-velger';
            el.innerHTML = '<button data-tema="auto"><i class="fa-solid fa-circle-half-stroke"></i>Auto</button>'
                + '<button data-tema="light"><i class="fa-solid fa-sun"></i>Lys</button>'
                + '<button data-tema="dark"><i class="fa-solid fa-moon"></i>Mørk</button>';
            el.addEventListener('click', (e) => {
                const b = e.target.closest('[data-tema]');
                if (!b) return;
                App.sfx('SELECT');
                this.settTema(b.dataset.tema);
            });
            L.DomEvent.disableClickPropagation(el);
            App.el('screen-map').appendChild(el);
        }
        const valg = this.temaValg() || App.settings.map_theme || 'auto';
        el.querySelectorAll('[data-tema]').forEach(b => b.classList.toggle('aktiv', b.dataset.tema === valg));
    },

    applyTheme() {
        const theme = (Kartskaper.aapen && Kartskaper.tema) || this.temaValg() || App.settings.map_theme || 'auto';
        if (!Kartskaper.aapen) this.tegnTemaknapp();
        const style = App.settings.map_style || 'atlas';
        const dark = theme === 'dark' || (theme === 'auto' && this.night);
        this.dark = dark; this.style = style;
        const screen = App.el('screen-map');
        screen.classList.toggle('dark', dark);
        screen.classList.toggle('satellite', style === 'satellite');
        const layer = style === 'satellite' ? 'satellite' : (dark ? 'dark' : 'light');
        if (layer !== this.activeLayer) {
            this.map.removeLayer(this.layers[this.activeLayer]);
            this.layers[layer].addTo(this.map);
            this.activeLayer = layer;
        }
        Etiketter.settTema(dark || style === 'satellite' ? 'dark' : 'light');
        Etiketter.planlegg();
    },

    enter(payload) {
        this.applyTheme();
        setTimeout(() => { if (this.map) this.map.invalidateSize(false); }, 30);
        if (!payload.back) {
            const z = (Number(App.settings.map_zoom) || 4) + this.zoomOffset;
            if (this.player) this.map.setView(this.toLL(this.player.x, this.player.y), z, { animate: false });
            else this.map.setZoom(z, { animate: false });
        }
        this.renderZone();
    },

    leave() {},

    hints() {
        if (Kartskaper.aapen) return [];
        return [
            { keys: [{ svg: 'mouse' }], pad: ['accept'], label: App.str('set_waypoint', 'Set Waypoint') },
            { keys: ['PGUP', 'PGDN'], pad: ['rt'], label: App.str('zoom', 'Zoom') },
            { keys: ['M', 'ESC'], pad: ['cancel'], join: '/', label: App.str('exit', 'Exit') },
        ];
    },

    setData(m) {
        if (!this.cfg) return;
        this.waypoint = m.waypoint || null;
        this.night = !!m.night;
        if (m.player) this.player = m.player;
        if (!this.map) this.createMap();
        this.applyTheme();
        this.renderYou();
        this.renderWaypoint();
        this.renderZone();
        if (this.player && !this._centered) {
            this._centered = true;
            this.map.setView(this.toLL(this.player.x, this.player.y), (Number(App.settings.map_zoom) || 4) + this.zoomOffset, { animate: false });
        }
    },

    setPlayer(m) {
        if (!this.cfg) return;
        this.player = m.player || this.player;
        const wp = m.waypoint || null;
        const changed = JSON.stringify(wp) !== JSON.stringify(this.waypoint);
        this.waypoint = wp;
        if (m.night !== undefined && m.night !== this.night) { this.night = !!m.night; if (this.map) this.applyTheme(); }
        if (!this.map) return;
        this.renderYou();
        if (changed) this.renderWaypoint();
        if (!this.hovering) this.renderZone();
    },

    renderYou() {
        if (!this.player) return;
        const ll = this.toLL(this.player.x, this.player.y);
        if (!this.youMarker) {
            this.youMarker = L.marker(ll, {
                icon: L.divIcon({ className: 'you-icon', html: `<div class="you-marker"><div style="--h:0deg" class="arr">${SVG.arrow}</div></div>`, iconSize: [44, 44], iconAnchor: [22, 22] }),
                interactive: true, zIndexOffset: 1000,
            }).addTo(this.map);
            this.youMarker.on('click', (e) => { L.DomEvent.stopPropagation(e); this.panTo(this.player.x, this.player.y); });
        } else {
            this.youMarker.setLatLng(ll);
        }
        const el = this.youMarker.getElement();
        if (el) { const svg = el.querySelector('svg'); if (svg) svg.style.setProperty('--h', `${-(this.player.heading || 0)}deg`); }
    },

    renderWaypoint() {
        if (this.wpMarker) { this.map.removeLayer(this.wpMarker); this.wpMarker = null; }
        if (!this.waypoint) return;
        this.wpMarker = L.marker(this.toLL(this.waypoint.x, this.waypoint.y), {
            icon: L.divIcon({ className: 'wp-icon', html: '<div class="wp-marker"><div class="ic"></div></div>', iconSize: [36, 36], iconAnchor: [18, 18] }),
            zIndexOffset: 900,
        }).addTo(this.map);
        this.wpMarker.on('click', (e) => { L.DomEvent.stopPropagation(e); this.removeWaypoint(); });
    },

    panTo(x, y) {
        const ll = this.toLL(x, y);
        const z = Math.max(this.map.getZoom(), 5);
        this.map.flyTo(ll, z, { duration: 0.45 });
    },

    renderZone() {
        const info = (this.hovering && this.hoverInfo) ? this.hoverInfo : this.player;
        const z1 = App.el('map-zone-1'), z2 = App.el('map-zone-2'), z3 = App.el('map-zone-3');
        if (!info) { z1.textContent = ''; z2.textContent = ''; z3.textContent = ''; return; }
        z1.textContent = info.zone || '';
        z2.textContent = info.street ? (info.cross ? `${info.street} / ${info.cross}` : info.street) : '';
        if (App.data && App.data.debug) {
            const c = this.hovering && this.hoverInfo ? this.hoverInfo : this.player;
            z3.textContent = c && c.x !== undefined ? `x ${c.x.toFixed(1)}  y ${c.y.toFixed(1)}` : '';
        }
    },

    onMouseMove(e) {
        if (Kartskaper.aapen) return Kartskaper.musFlytt(e);
        this.hovering = true;
        const x = e.latlng.lng, y = e.latlng.lat;
        this._hoverXY = { x, y };
        if (this.hoverTimer) return;
        this.hoverTimer = setTimeout(async () => {
            this.hoverTimer = 0;
            const xy = this._hoverXY;
            const r = await App.post('mapHover', xy);
            if (r && this.hovering) { this.hoverInfo = { ...r, x: xy.x, y: xy.y }; this.renderZone(); }
        }, 180);
    },

    onMapClick(e) {
        if (Kartskaper.aapen) return Kartskaper.kartKlikk(e);
        this.setWaypoint(e.latlng.lng, e.latlng.lat);
    },

    async setWaypoint(x, y) {
        App.sfx('SELECT');
        const wp = await App.post('mapWaypoint', { x, y });
        this.waypoint = wp && wp.x !== undefined ? wp : { x, y };
        this.renderWaypoint();
    },

    async removeWaypoint() {
        App.sfx('BACK');
        await App.post('mapRemoveWaypoint');
        this.waypoint = null;
        this.renderWaypoint();
    },

    pan(ax, ay) {
        if (!this.map) return;
        const speed = 18;
        this.map.panBy([ax * speed, ay * speed], { animate: false });
    },

    input(action) {
        if (Kartskaper.aapen) return Kartskaper.tast(action);
        switch (action) {
            case 'rt': this.map.zoomIn(0.5); break;
            case 'lt': this.map.zoomOut(0.5); break;
            case 'accept':
                if (this.player) this.panTo(this.player.x, this.player.y);
                break;
            case 'm':
                App.sfx('BACK');
                App.close();
                break;
            case 'cancel':
                App.back();
                break;
        }
    },
};
