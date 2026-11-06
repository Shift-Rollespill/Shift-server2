// Fiske-HUD. Lua sender { action, ... } med SendNUIMessage.
const $ = (sel) => document.querySelector(sel);
const hint = $('#hint');
const reel = $('#reel');
const wait = $('#wait');
const fangst = $('#catch');

const TENSION_LIMIT = 0.73;

function place(el, x, y) {
    el.style.left = (x * 100).toFixed(3) + 'vw';
    el.style.top = (y * 100).toFixed(3) + 'vh';
}

const handlers = {
    // items: [{ key: 'LMB', label: 'KAST' }, ...] eller null
    hint({ items }) {
        if (!items || !items.length) return hint.classList.add('hidden');
        hint.replaceChildren(...items.map(({ key, label }) => {
            const item = document.createElement('span');
            item.className = 'item';
            const k = document.createElement('span');
            k.className = 'key';
            k.textContent = key;
            const l = document.createElement('span');
            l.className = 'label';
            l.textContent = label;
            item.append(k, l);
            return item;
        }));
        hint.classList.remove('hidden');
    },

    // dist i meter, progress 0–1 (fiskens plass på linja), tension 0–1
    reel({ show, dist, progress, tension, limit }) {
        if (!show) return reel.classList.add('hidden');
        reel.classList.remove('hidden');
        const lim = limit ?? TENSION_LIMIT;
        const p = Math.max(0, Math.min(1, progress)) * 100;
        const t = Math.max(0, Math.min(1, tension));
        reel.querySelector('.dist').textContent = dist.toFixed(1);
        reel.querySelector('.togo .fill').style.width = p + '%';
        reel.querySelector('.togo .knob').style.left = p + '%';
        const fill = reel.querySelector('.tension .fill');
        fill.style.width = (t * 100) + '%';
        fill.classList.toggle('warn', t >= 0.5 && t < lim);
        fill.classList.toggle('over', t >= lim);
        reel.querySelector('.tension .tick').style.left = (lim * 100) + '%';
        reel.querySelector('.tension-pct').textContent = Math.round(t * 100) + ' %';
    },

    wait({ show, x, y }) {
        if (!show) return wait.classList.add('hidden');
        place(wait, x, y);
        wait.classList.remove('hidden');
    },

    // name, kg, cm, rarity (VANLIG/UVANLIG/SJELDEN/EPISK)
    catch({ show, x, y, name, kg, cm, rarity }) {
        if (!show) return fangst.classList.add('hidden');
        if (name !== undefined) {
            fangst.querySelector('.catch-name').textContent = name;
            fangst.querySelector('.kg').textContent = Number(kg).toFixed(2);
            fangst.querySelector('.cm').textContent = cm;
            const r = fangst.querySelector('.rarity');
            r.textContent = rarity;
            r.className = 'rarity ' + rarity;
        }
        place(fangst, x, y);
        fangst.classList.remove('hidden');
    },
};

window.addEventListener('message', (e) => {
    const data = e.data;
    if (data && handlers[data.action]) handlers[data.action](data);
});
