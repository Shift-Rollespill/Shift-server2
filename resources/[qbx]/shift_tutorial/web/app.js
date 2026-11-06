const root = document.getElementById('root');
const panel = document.getElementById('panel');
const spot = document.getElementById('spot');
const titleEl = document.getElementById('title');
const textEl = document.getElementById('text');
const buttonsEl = document.getElementById('buttons');
const dotsEl = document.getElementById('dots');
const countEl = document.getElementById('count');

const RESOURCE = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'shift_tutorial';

let step = null;
let lastPress = 0;

function post(name, data) {
    return fetch(`https://${RESOURCE}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data || {}),
    }).catch(() => {});
}

/** Lager en tastebrikke. Mellomrom tegnes som symbol. */
function kbd(key) {
    const el = document.createElement('span');
    el.className = 'kbd';
    const k = String(key || '').toUpperCase();
    if (k === 'SPACE' || k === 'MELLOMROM') {
        el.classList.add('space');
    } else {
        el.textContent = k;
    }
    return el;
}

/** Teksten fra Lua kan inneholde [[F2]], som blir til en tastebrikke. */
function renderText(text) {
    textEl.replaceChildren();
    // Indre boks: #text er en flex-boks som sentrerer loddrett, og teksten
    // må ligge samlet i én blokk for å brytes riktig rundt tastebrikkene.
    const line = document.createElement('span');
    line.className = 'line';
    String(text || '').split(/(\[\[[^\]]+\]\])/).forEach((part) => {
        const m = part.match(/^\[\[([^\]]+)\]\]$/);
        if (m) {
            line.appendChild(kbd(m[1]));
        } else if (part) {
            line.appendChild(document.createTextNode(part));
        }
    });
    textEl.appendChild(line);
}

function button({ key, label, action, waiting, primary }) {
    const el = document.createElement('button');
    el.className = 'btn' + (waiting ? ' waiting' : '') + (primary ? ' primary' : '');
    if (key) el.appendChild(kbd(key));
    const span = document.createElement('span');
    span.className = 'label';
    span.textContent = label;
    el.appendChild(span);
    if (action) el.addEventListener('click', () => trigger(action, el));
    el.dataset.action = action || '';
    return el;
}

function renderButtons(s) {
    buttonsEl.replaceChildren();

    switch (s.type) {
        case 'map':
            buttonsEl.appendChild(button({ key: s.mapKey || 'P', label: 'Åpne kart', action: 'openMap' }));
            buttonsEl.appendChild(button({ key: 'SPACE', label: 'Neste', action: 'next', primary: true }));
            break;
        case 'info':
            buttonsEl.appendChild(button({ key: 'SPACE', label: 'Neste', action: 'next', primary: true }));
            break;
        case 'inInv':
            // Lua fanger mellomrom her (inventaret har fokus), så knappen er bare visuell.
            buttonsEl.appendChild(button({ key: 'SPACE', label: 'Neste', action: null, primary: true }));
            break;
        case 'finish':
            buttonsEl.appendChild(button({ key: s.key || 'ESC', label: s.button || 'Åpne innstillinger', action: 'settings', primary: true }));
            break;
        default:
            // Ventesteg: spilleren må gjøre noe i spillet (åpne inventar/telefon osv.).
            buttonsEl.appendChild(button({ key: s.key, label: s.button || '', action: null, waiting: true }));
    }
}

function renderDots(index, total) {
    dotsEl.replaceChildren();
    for (let i = 1; i <= total; i++) {
        const dot = document.createElement('i');
        if (i === index) dot.className = 'on';
        dotsEl.appendChild(dot);
    }
    countEl.textContent = `${index} / ${total}`;
}

const PAD = 0.9; // vh rundt det som rammes inn

/**
 * Rammen rundt minimapet i shift_hud, i piksler. Tar med kompassbokstavene
 * rundt sirkelen og sone/gatenavn under den (shift_hud/.../minimap.css:
 * teksten starter 12 % av kartets høyde under kartet og er ca. 20 % høy,
 * og kan være opptil 125 % så bred som kartet).
 */
function mapFrame(r) {
    const W = window.innerWidth;
    const H = window.innerHeight;
    const mapW = r.width * W;
    const mapH = r.height * H;
    const cx = r.left * W + mapW / 2;
    const frameW = mapW * 1.4;
    const edge = H * 0.008;

    const left = Math.max(edge, cx - frameW / 2);
    const right = Math.min(W - edge, cx + frameW / 2);
    const top = Math.max(edge, r.top * H - mapH * 0.1);
    const bottom = Math.min(H - edge, r.top * H + mapH * 1.38);

    return { left, top, width: right - left, height: bottom - top };
}

function placeSpot(s) {
    spot.removeAttribute('style');

    if (s.rect && s.mapFrame) {
        const f = mapFrame(s.rect);
        spot.style.left = `${f.left}px`;
        spot.style.top = `${f.top}px`;
        spot.style.width = `${f.width}px`;
        spot.style.height = `${f.height}px`;
        return true;
    }

    if (s.rect) {
        // Brøkdeler av skjermen fra Lua (minimapet).
        const r = s.rect;
        spot.style.left = `calc(${r.left * 100}vw - ${PAD}vh)`;
        spot.style.top = `calc(${r.top * 100}vh - ${PAD}vh)`;
        spot.style.width = `calc(${r.width * 100}vw + ${PAD * 2}vh)`;
        spot.style.height = `calc(${r.height * 100}vh + ${PAD * 2}vh)`;
        return true;
    }

    if (s.css) {
        // CSS-verdier rett fra Config.Highlights.
        ['left', 'right', 'top', 'bottom', 'width', 'height'].forEach((k) => {
            if (s.css[k]) spot.style[k] = s.css[k];
        });
        return true;
    }

    return false;
}

function placePanel(s) {
    panel.className = '';
    panel.removeAttribute('style');
    panel.classList.add('pos-' + (s.position || 'center'));

    if (s.position === 'map') {
        const r = s.mapRect || s.rect;
        if (r) {
            // Rett til venstre for rammen rundt kartet, med toppene på linje.
            const f = mapFrame(r);
            panel.style.left = `calc(${f.left}px - 2.5vh)`;
            panel.style.top = `${f.top}px`;
        } else {
            panel.className = 'pos-center';
        }
    }
}

/** Krymper tittelen til den får plass på én linje (ingen "…"). */
function fitTitle() {
    titleEl.style.fontSize = '';
    const head = titleEl.parentElement;
    const cs = getComputedStyle(head);
    const room = head.clientWidth - parseFloat(cs.paddingLeft) - parseFloat(cs.paddingRight);
    if (room <= 0) return;

    // Mål bredden teksten trenger, uavhengig av feltets egen bredde.
    const probe = document.createElement('span');
    probe.style.cssText = 'position:absolute;visibility:hidden;white-space:nowrap;font:inherit;letter-spacing:inherit;text-transform:inherit;';
    probe.textContent = titleEl.textContent;
    titleEl.appendChild(probe);

    let size = parseFloat(getComputedStyle(titleEl).fontSize);
    while (probe.getBoundingClientRect().width > room && size > 10) {
        size -= 0.5;
        titleEl.style.fontSize = size + 'px';
    }
    probe.remove();
}

function show(s) {
    const changed = !step || step.index !== s.index || step.type !== s.type || step.text !== s.text;
    step = s;

    titleEl.textContent = s.title || '';
    fitTitle();
    renderText(s.text);
    renderButtons(s);
    renderDots(s.index, s.total);
    placePanel(s);
    requestAnimationFrame(fitTitle);

    const hasSpot = placeSpot(s);
    const waitingInGame = s.type === 'inInv' || s.type === 'closeInv' || s.type === 'inPhone';

    root.classList.toggle('has-spot', hasSpot);
    root.classList.toggle('dim-full', !hasSpot && !!s.interactive);
    root.classList.toggle('dim-light', !hasSpot && !s.interactive && !waitingInGame);
    root.classList.toggle('interactive', !!s.interactive);
    root.classList.toggle('can-skip', !!s.allowSkip && !!s.interactive);
    root.classList.add('show');

    if (changed) {
        panel.classList.remove('swap');
        void panel.offsetWidth;
        panel.classList.add('swap');
    }
}

function hide() {
    step = null;
    root.classList.remove('show');
}

/** Kort "trykk"-effekt på knappen, og send handlingen til Lua. */
function trigger(action, el) {
    const now = Date.now();
    if (now - lastPress < 250 || !step) return;
    lastPress = now;

    const target = el || buttonsEl.querySelector(`[data-action="${action}"]`) || buttonsEl.firstElementChild;
    if (target) {
        target.classList.add('pressed');
        setTimeout(() => target.classList.remove('pressed'), 150);
    }

    if (action) post(action, { index: step.index });
}

window.addEventListener('keydown', (e) => {
    if (!step || !step.interactive || e.repeat) return;

    if (step.type === 'finish') {
        // Siste kort: ESC åpner innstillingene (og avslutter tutorialen).
        if (e.code === 'Escape' || e.code === 'Enter') {
            e.preventDefault();
            trigger('settings');
        }
        return;
    }

    if (e.code === 'Space' || e.code === 'Enter') {
        e.preventDefault();
        trigger('next');
    } else if (step.type === 'map' && e.key && e.key.toUpperCase() === String(step.mapKey || 'M').toUpperCase()) {
        trigger('openMap');
    } else if (e.code === 'Backspace' && step.allowSkip) {
        post('skip');
    }
});

const cine = document.getElementById('cine');
const caption = document.getElementById('caption');
const cineTitle = document.getElementById('cine-title');

/* ---------- musikk under introen ---------- */

const audio = new Audio();
let music = { volume: 0.35, fadeInMs: 2500, fadeOutMs: 2500 };
let fadeTimer = null;

/** Endrer volumet jevnt til `target` over `ms`, og stopper til slutt om ønsket. */
function fadeMusic(target, ms, stopAfter) {
    clearInterval(fadeTimer);
    if (audio.paused) return;
    const from = audio.volume;
    const start = Date.now();
    const dur = Math.max(1, ms || 1);
    fadeTimer = setInterval(() => {
        const t = Math.min((Date.now() - start) / dur, 1);
        audio.volume = Math.max(0, Math.min(1, from + (target - from) * t));
        if (t >= 1) {
            clearInterval(fadeTimer);
            if (stopAfter) { audio.pause(); audio.currentTime = 0; }
        }
    }, 30);
}

function startMusic(cfg) {
    if (!cfg || !cfg.file) return;
    music = Object.assign(music, cfg);
    audio.src = cfg.file + '?v=13';
    audio.volume = 0;
    audio.currentTime = 0;
    // Mangler fila, gir play() en feil vi bare ignorerer (introen går uten musikk).
    audio.play().then(() => fadeMusic(music.volume, music.fadeInMs, false)).catch(() => {});
}

/** Intro-filmen: åpne/lukke filmstriper, vise tekst eller logo per skudd. */
function handleCine(data) {
    switch (data.state) {
        case 'open':
            cine.classList.toggle('skippable', !!data.skippable);
            cine.classList.add('open');
            startMusic(data.music);
            break;
        case 'musicOut':
            fadeMusic(0, data.ms || music.fadeOutMs, true);
            break;
        case 'shot':
            caption.textContent = data.text || '';
            caption.classList.toggle('show', !!data.text);
            cineTitle.classList.remove('show');
            break;
        case 'title':
            cineTitle.textContent = data.title || '';
            cineTitle.classList.add('show');
            break;
        case 'clear':
            caption.classList.remove('show');
            cineTitle.classList.remove('show');
            break;
        case 'close':
            fadeMusic(0, 600, true);
            caption.classList.remove('show');
            cineTitle.classList.remove('show');
            cine.classList.remove('open');
            break;
    }
}

window.addEventListener('message', (event) => {
    const data = event.data || {};

    switch (data.action) {
        case 'cine':
            handleCine(data);
            break;
        case 'show':
            show(data.step);
            break;
        case 'visible':
            root.classList.toggle('show', !!data.visible && !!step);
            break;
        case 'press':
            trigger(null);
            break;
        case 'hide':
            hide();
            break;
    }
});
