// Kun for eksport til shift_kart-sider (tools/eksporter_shift_kart.py). Lastes med
// index.html?eksport=light|dark&k=5&z=6.75 fra en lokal webserver i ressursmappen.
// Tegner bare etikettene (gjennomsiktig bakgrunn) i print-z6-rutenettet; Python legger dem
// oppå kartet. Etikettene plasseres for hele kartet på én gang, så kollisjonene blir like på
// alle sidene og ingen tekst kuttes ulikt ved sidekantene.
(function () {
    const q = new URLSearchParams(location.search);
    const tema = q.get('eksport') || 'light';
    const K = Number(q.get('k') || 5);
    const Z = Number(q.get('z') || 6.75);
    document.documentElement.classList.add('eksport');

    window.__visSide = async (r, c) => {
        window.__klar = false;
        const m = App.screens.map.map;
        m.invalidateSize(false);
        const str = m.getSize();
        // Øvre venstre hjørne av kartflaten skal være sidens hjørne i print-z6-rutenettet.
        m.setView(m.unproject(L.point(c * 4096 + str.x / 2, r * 4096 + str.y / 2), 6), 6, { animate: false });
        window.__storrelse = [str.x, str.y];
        Etiketter.tegn();
        await Promise.all([...document.querySelectorAll('.et-skilt')].map(i => i.decode().catch(() => {})));
        window.__klar = true;
        return document.querySelectorAll('.etikett-lag > *').length;
    };

    window.addEventListener('load', async () => {
        const kart = await fetch(q.get('kart') || '../data/kartdata.json').then(r => r.json()).catch(() => ({}));
        window.postMessage({ action: 'open', screen: 'map', data: {
            appearance: {}, strings: {}, device: 'keyboard',
            map: { tiles: { light: '', dark: '' }, minZoom: 0, maxZoom: 10, transform: [0.01423702, 58.85859, -0.01424839, 119.4973] },
            values: { map_theme: tema, map_style: 'atlas', map_zoom: 6, menu_scanlines: false, menu_hints: false },
        } }, '*');
        setTimeout(async () => {
            const s = App.screens.map;
            s.zoomOffset = 0;
            s.map.setMinZoom(0);
            s.map.setMaxZoom(10);
            // Uten dette dytter Leaflet visningen innover ved kartkanten, og sidene forskyves.
            s.map.setMaxBounds(null);
            Etiketter.eksport = { z: Z, k: K, alt: true };
            Etiketter.settTema(tema);
            Kartskaper.settData({ kart });
            await Etiketter.klar;
            await document.fonts.ready;
            window.__startet = true;
        }, 300);
    });
})();
