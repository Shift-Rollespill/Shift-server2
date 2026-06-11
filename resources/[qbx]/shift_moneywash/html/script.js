'use strict';

const overlay      = document.getElementById('overlay');
const billsCont    = document.getElementById('bills-container');
const doorRing     = document.getElementById('door-ring');
const doorFlap     = document.getElementById('door-flap');
const doorCount    = document.getElementById('door-count');
const counterText  = document.getElementById('counter-text');
const progressFill = document.getElementById('progress-fill');
const lightPower   = document.getElementById('light-power');
const lightWash    = document.getElementById('light-wash');

let totalBills   = 0;
let inserted     = 0;
let billAmount   = 0;
let animPending  = false;   // prevent rapid multi-click during fly animation

/* ─── Message from Lua ─── */
window.addEventListener('message', function (e) {
    const d = e.data;
    if (d.type === 'openWasher') {
        openWasher(d.stackCount, d.stackAmount);
    } else if (d.type === 'closeWasher') {
        hideUI();
    }
});

/* ─── Open UI ─── */
function openWasher(count, amount) {
    totalBills   = count;
    inserted     = 0;
    billAmount   = amount;
    animPending  = false;

    doorCount.textContent  = '0';
    counterText.innerHTML  = '0 / <span id="total-span">' + count + '</span> sedler lagt inn';
    counterText.classList.remove('done');
    progressFill.style.width = '0%';

    doorRing.classList.remove('full');
    doorFlap.classList.remove('open');
    lightPower.classList.add('on-power');
    lightWash.classList.remove('on-wash');

    buildBills(count, amount);
    overlay.classList.add('visible');

    // Open machine door shortly after the panel fades in.
    setTimeout(function () { doorFlap.classList.add('open'); }, 350);
}

function hideUI() {
    overlay.classList.remove('visible');
    lightPower.classList.remove('on-power');
    lightWash.classList.remove('on-wash');
    doorFlap.classList.remove('open');
    billsCont.innerHTML = '';
}

/* ─── Build bill notes ─── */
function formatNOK(n) {
    return new Intl.NumberFormat('nb-NO').format(Math.round(n)) + ' kr';
}

/* Deterministic pseudo-random layout — same result every time for same index. */
function billLayout(i, total) {
    const cols   = total <= 3 ? total : (total <= 6 ? Math.ceil(total / 2) : 4);
    const rows   = Math.ceil(total / cols);
    const col    = i % cols;
    const row    = Math.floor(i / cols);

    // Base grid position (as percent of container)
    const cellW  = 90 / cols;
    const cellH  = 80 / rows;
    const baseX  = col * cellW + 5;
    const baseY  = row * cellH + 8;

    // Small deterministic offset to break up the grid
    const offX   = ((i * 47 + 11) % 16) - 8;
    const offY   = ((i * 31 +  7) % 14) - 7;
    const rot    = ((i * 23 +  3) % 26) - 13;

    return { x: baseX + offX, y: baseY + offY, r: rot };
}

function buildBills(count, amount) {
    billsCont.innerHTML = '';
    for (let i = 0; i < count; i++) {
        const pos = billLayout(i, count);

        const note = document.createElement('div');
        note.className = 'bill-note';
        note.style.left      = pos.x + '%';
        note.style.top       = pos.y + '%';
        note.style.transform = 'rotate(' + pos.r + 'deg)';
        note.style.zIndex    = i + 1;

        note.innerHTML =
            '<div class="bill-bg">' +
                '<span class="bill-amount">' + formatNOK(amount) + '</span>' +
                '<span class="bill-nok">NOK</span>' +
            '</div>';

        note.addEventListener('click', function () { onBillClick(note); });
        billsCont.appendChild(note);
    }
}

/* ─── Click a bill ─── */
function onBillClick(note) {
    if (animPending) return;
    animPending = true;
    note.removeEventListener('click', arguments.callee);

    // Calculate vector from bill center to machine door center.
    const noteRect = note.getBoundingClientRect();
    const doorRect = doorRing.getBoundingClientRect();

    const dx = (doorRect.left + doorRect.width  / 2) - (noteRect.left + noteRect.width  / 2);
    const dy = (doorRect.top  + doorRect.height / 2) - (noteRect.top  + noteRect.height / 2);

    // Fly the bill toward the door then remove it.
    const baseTransform = note.style.transform;
    note.animate(
        [
            { transform: baseTransform + ' scale(1)',          opacity: 1 },
            { transform: 'translate(' + dx + 'px, ' + dy + 'px) scale(0.1) rotate(0deg)', opacity: 0 },
        ],
        { duration: 420, easing: 'ease-in', fill: 'forwards' }
    ).finished.then(function () {
        note.remove();
        animPending = false;
        onInserted();
    });
}

/* ─── One bill inserted ─── */
function onInserted() {
    inserted++;
    doorCount.textContent = inserted;
    counterText.innerHTML = inserted + ' / ' + totalBills + ' sedler lagt inn';
    progressFill.style.width = ((inserted / totalBills) * 100) + '%';

    // Brief border flash
    doorRing.style.borderColor = '#a5d6a7';
    setTimeout(function () { doorRing.style.borderColor = ''; }, 200);

    if (inserted >= totalBills) {
        allInserted();
    }
}

/* ─── All bills inserted ─── */
function allInserted() {
    doorRing.classList.add('full');
    lightWash.classList.add('on-wash');
    counterText.innerHTML = 'Alt inn — starter vask...';
    counterText.classList.add('done');

    // Close door first, then signal Lua and hide.
    doorFlap.classList.remove('open');
    setTimeout(function () {
        fetch('https://shift_moneywash/washReady', {
            method:  'POST',
            headers: { 'Content-Type': 'application/json' },
            body:    JSON.stringify({ done: true }),
        });
        hideUI();
    }, 1100);
}

/* ─── Escape = cancel ─── */
document.addEventListener('keydown', function (e) {
    if (e.key !== 'Escape') return;
    if (!overlay.classList.contains('visible')) return;

    hideUI();
    fetch('https://shift_moneywash/washCanceled', {
        method:  'POST',
        headers: { 'Content-Type': 'application/json' },
        body:    JSON.stringify({ canceled: true }),
    });
});
