// Tastebar i samme stil som shift_vehiclehints (kopi fra shift_bilforhandler):
// står nede i høyre hjørne mens man bruker en FruitOS-maskin.
const wrap = document.getElementById('wrap');
const bar = document.getElementById('bar');

// Ikoner i tasteboksene (samme strektegning som musa i illenium-appearance).
const svg = (body) => '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">' + body + '</svg>';
const ICONS = {
    // GTA-mus (som i spillets egne tastehint): hvit omriss uten boks,
    // venstre knapp fylt, hjul i midten.
    // Tegnet etter spillets eget museikon (som i «QUICK MOVE»): fylt venstre
    // knapp, åpen høyre knapp, hjul i midten og kroppen under med en bue opp mot hjulet.
    mouse: '<svg viewBox="0 0 20 24" fill="none" stroke="currentColor" stroke-width="1.1" stroke-linejoin="round" stroke-linecap="round">'
        + '<rect x="2.2" y="1.8" width="5.5" height="6.6" rx="0.8" fill="currentColor" stroke="none"/>'
        + '<rect x="12.2" y="2.35" width="5.05" height="5.5" rx="0.5"/>'
        + '<rect x="8.95" y="2.4" width="1.9" height="8" rx="0.95"/>'
        + '<path d="M2.4 10.4H5C6.6 10.4 7.4 13.6 9.9 13.6S13.2 10.4 14.8 10.4H17.2V15A7.4 7.6 0 0 1 2.4 15Z"/></svg>',
    // Samme mus, men med hjulet fylt (= rull).
    wheel: '<svg viewBox="0 0 20 24" fill="none" stroke="currentColor" stroke-width="1.1" stroke-linejoin="round" stroke-linecap="round">'
        + '<rect x="2.75" y="2.35" width="5.05" height="5.5" rx="0.5"/>'
        + '<rect x="12.2" y="2.35" width="5.05" height="5.5" rx="0.5"/>'
        + '<rect x="8.95" y="2.4" width="1.9" height="8" rx="0.95" fill="currentColor"/>'
        + '<path d="M2.4 10.4H5C6.6 10.4 7.4 13.6 9.9 13.6S13.2 10.4 14.8 10.4H17.2V15A7.4 7.6 0 0 1 2.4 15Z"/></svg>',
    // Én tasteboks med små trekanter (som spillets piltast-ikon):
    // lr = venstre/høyre, ud = opp/ned.
    lr: '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M4 12 8.6 8.2v7.6zM20 12l-4.6 3.8V8.2z"/></svg>',
    ud: '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 4l3.8 4.6H8.2zM12 20l-3.8-4.6h7.6z"/></svg>',
};

function render(hints) {
    bar.replaceChildren();
    hints.forEach((hint, index) => {
        if (index > 0) {
            const sep = document.createElement('div');
            sep.className = 'sep';
            bar.appendChild(sep);
        }
        const item = document.createElement('div');
        item.className = 'item';
        (hint.keys || (hint.key ? [hint.key] : [])).forEach((key) => {
            const badge = document.createElement('span');
            badge.className = 'key';
            if (key === 'mouse' || key === 'wheel') {
                badge.className = 'mouse';
                badge.innerHTML = ICONS[key];
            } else if (ICONS[key]) {
                badge.classList.add('icon');
                badge.innerHTML = ICONS[key];
            } else {
                badge.textContent = key;
            }
            item.appendChild(badge);
        });
        const label = document.createElement('span');
        label.className = 'label';
        label.textContent = hint.label;
        item.appendChild(label);
        bar.appendChild(item);
    });
}

window.addEventListener('message', (event) => {
    const data = event.data || {};
    if (data.action === 'hints') {
        if (data.show) {
            render(data.hints || []);
            wrap.classList.add('show');
        } else {
            wrap.classList.remove('show');
        }
    }
});
