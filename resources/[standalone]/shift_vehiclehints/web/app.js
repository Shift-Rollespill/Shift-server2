const wrap = document.getElementById('wrap');
const bar = document.getElementById('bar');

let rendered = '';
let animApplied = false;
let followHud = true;

function num(value, fallback) {
    return typeof value === 'number' ? value : fallback;
}

function applyAnimation(anim) {
    if (!anim || animApplied) return;
    animApplied = true;

    const root = document.documentElement.style;
    root.setProperty('--enter-time', num(anim.enter, 550) + 'ms');
    root.setProperty('--exit-time', num(anim.exit, 300) + 'ms');
    root.setProperty('--hud-gap', num(anim.hudGap, 16.5) + 'vw');
    root.setProperty('--hud-slide', num(anim.hudSlide, 550) + 'ms');
    root.setProperty('--s', num(anim.scale, 0.8));

    followHud = anim.followHud !== false;
    wrap.classList.toggle('center', !followHud);
}

/**
 * Flytter baren inn (speedometeret er framme) eller ut i hjørnet.
 * @param {boolean} hud
 * @param {boolean} instant hopp rett dit uten å gli
 */
function setHud(hud, instant) {
    hud = followHud && !!hud;
    if (wrap.classList.contains('hud') === hud) return;

    if (instant) {
        wrap.classList.add('instant');
        wrap.classList.toggle('hud', hud);
        // Reflow så posisjonen settes før overgangen slås på igjen.
        void wrap.offsetWidth;
        wrap.classList.remove('instant');
    } else {
        wrap.classList.toggle('hud', hud);
    }
}

function render(hints) {
    const key = JSON.stringify(hints);
    if (key === rendered) return;

    rendered = key;
    bar.replaceChildren();

    hints.forEach((hint, index) => {
        if (index > 0) {
            const sep = document.createElement('div');
            sep.className = 'sep';
            bar.appendChild(sep);
        }

        const item = document.createElement('div');
        item.className = 'item';

        if (hint.key) {
            const badge = document.createElement('span');
            badge.className = 'key';
            badge.textContent = hint.key;
            item.appendChild(badge);
        }

        const label = document.createElement('span');
        label.className = 'label';
        label.textContent = hint.label;
        item.appendChild(label);

        bar.appendChild(item);
    });
}

function show(data) {
    applyAnimation(data.anim);
    render(data.hints || []);

    // Er baren skjult, skal den tone inn der den hører hjemme. Står den
    // allerede framme (f.eks. bare teksten endret seg), glir den som vanlig.
    const wasVisible = wrap.classList.contains('show');
    setHud(data.hud, !wasVisible);
    wrap.classList.add('show');
}

function hide() {
    wrap.classList.remove('show');
}

window.addEventListener('message', (event) => {
    const data = event.data || {};

    switch (data.action) {
        case 'show':
            show(data);
            break;
        case 'hud':
            setHud(data.hud, false);
            break;
        case 'hide':
            hide();
            break;
    }
});
