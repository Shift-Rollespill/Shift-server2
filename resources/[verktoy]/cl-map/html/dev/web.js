// Webkartskaper (index.html?web=1 via tools/webserver.mjs): åpner kartskaperen direkte i
// nettleseren med kartdata fra webserveren. Ligger utenfor «files» i fxmanifest.
(function () {
    let tema = 'dark';
    try { tema = localStorage.getItem('clmap_tema_web') || 'dark'; } catch (e) { /* ingen lagring */ }
    document.documentElement.classList.add('web');
    document.title = 'Kartskaper – cl-map';

    window.addEventListener('load', async () => {
        const svar = await fetch('/api/kart').then(r => r.json()).catch(() => null);
        const cfg = {
            appearance: {}, strings: {}, device: 'keyboard',
            map: { tiles: { light: 'tiles/light', dark: 'tiles/dark' }, minZoom: 3.25, maxZoom: 7, transform: [0.01423702, 58.85859, -0.01424839, 119.4973] },
            values: { map_theme: tema, map_style: 'atlas', map_zoom: 4.5, menu_scanlines: false, menu_hints: false, menu_sounds: false },
        };
        window.postMessage({ action: 'kartskaper', data: cfg }, '*');
        Kartskaper.tema = tema;
        setTimeout(() => {
            window.postMessage({ action: 'kartData', data: svar || { kart: {} } }, '*');
            const s = App.screens.map;
            s.map.setView(s.toLL(150, -500), 4.4 + s.zoomOffset, { animate: false });
            if (!svar) Kartskaper.blink('Fant ikke kartskaper-serveren (node tools/webserver.mjs)');
        }, 200);

        // Husk temaet i nettleseren
        document.addEventListener('click', (e) => {
            const b = e.target.closest('[data-tema]');
            if (b) try { localStorage.setItem('clmap_tema_web', b.dataset.tema); } catch (er) { /* ingen lagring */ }
        });
    });
})();
