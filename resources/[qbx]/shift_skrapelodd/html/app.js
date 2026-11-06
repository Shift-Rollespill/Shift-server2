// Kløver-skrapelodd. Rutenett og gevinst kommer fra serveren; her skrapes belegget bort med musa.
const PAD = 10, TW = 118, TH = 112, GAP = 5, COLS = 3, ROWS = 4;
const CW = 384, GH = PAD + ROWS * TH + (ROWS - 1) * GAP + 8, CH = GH + 92;
const TEX = 2; // belegget er tegnet i 2x
const PAPER = '#F4F1E8', GOLD = '#E9B92E';

const ICONS = { // 48x48, {c} = fyll, mørke detaljer #16201A
  100: '<circle cx="24" cy="24" r="17" fill="{c}"/><circle cx="24" cy="24" r="12" fill="none" stroke="#16201A" stroke-width="2.5"/><path d="M20 17v14M20 25l7-8M22 23l6 8" stroke="#16201A" stroke-width="2.6" stroke-linecap="round" fill="none"/>',
  200: '<rect x="5" y="12" width="36" height="26" rx="4" fill="{c}"/><path d="M9 12 L33 6 L36 12Z" fill="{c}"/><rect x="29" y="20" width="15" height="11" rx="3" fill="#16201A"/><circle cx="35" cy="25.5" r="2.4" fill="{c}"/>',
  500: '<ellipse cx="23" cy="26" rx="17" ry="12.5" fill="{c}"/><path d="M14 17 L13 9 L20 14Z" fill="{c}"/><rect x="37" y="21" width="7" height="9" rx="3" fill="{c}"/><rect x="12" y="34" width="6" height="8" rx="2" fill="{c}"/><rect x="27" y="34" width="6" height="8" rx="2" fill="{c}"/><rect x="18" y="15.5" width="10" height="3" rx="1.5" fill="#16201A"/><circle cx="32" cy="23" r="2" fill="#16201A"/>',
  1000: '<rect x="3" y="12" width="42" height="25" rx="3" fill="{c}"/><circle cx="24" cy="24.5" r="7.5" fill="#16201A"/><path d="M22.5 21.5l2.5-1.5v9" stroke="{c}" stroke-width="2.2" stroke-linecap="round" fill="none"/><rect x="7" y="16" width="6" height="5" rx="1" fill="#16201A"/><rect x="35" y="28" width="6" height="5" rx="1" fill="#16201A"/>',
  5000: '<ellipse cx="22" cy="36" rx="16" ry="6" fill="{c}"/><rect x="6" y="28" width="32" height="8" fill="{c}"/><ellipse cx="22" cy="28" rx="16" ry="6" fill="{c}"/><path d="M6 32 Q22 40 38 32" stroke="#16201A" stroke-width="2" fill="none"/><rect x="6" y="18" width="32" height="10" fill="{c}"/><ellipse cx="22" cy="18" rx="16" ry="6" fill="{c}"/><path d="M6 24 Q22 32 38 24" stroke="#16201A" stroke-width="2" fill="none"/><ellipse cx="22" cy="18" rx="10" ry="3.4" fill="none" stroke="#16201A" stroke-width="1.8"/><ellipse cx="38" cy="38" rx="7" ry="3" fill="{c}"/>',
  10000: '<path d="M17 6 L31 6 L27 13 L21 13Z" fill="{c}"/><rect x="18" y="12" width="12" height="4" rx="2" fill="#16201A"/><path d="M21 16 C8 22 6 42 16 44 L32 44 C42 42 40 22 27 16Z" fill="{c}"/><path d="M21 26 v12 M21 32 l7 -6 M23 31 l6 7" stroke="#16201A" stroke-width="2.8" stroke-linecap="round" fill="none"/>',
  50000: '<path d="M24 4 L44 15 L4 15Z" fill="{c}"/><rect x="5" y="16" width="38" height="3" fill="{c}"/><rect x="8" y="21" width="6" height="15" fill="{c}"/><rect x="17" y="21" width="6" height="15" fill="{c}"/><rect x="26" y="21" width="6" height="15" fill="{c}"/><rect x="35" y="21" width="6" height="15" fill="{c}"/><rect x="4" y="38" width="40" height="5" fill="{c}"/><circle cx="24" cy="11" r="2.4" fill="#16201A"/>',
};

const $ = (id) => document.getElementById(id);
const root = $('root'), stage = $('stage'), canvas = $('cover'), ctx = canvas.getContext('2d');
const coverImg = new Image();
coverImg.src = 'img/cover.png';

const kr = (n) => n.toLocaleString('nb-NO').replace(/\s/g, ' ') + ' kr';
const tileXY = (i) => [PAD + (i % COLS) * (TW + GAP), PAD + Math.floor(i / COLS) * (TH + GAP)];
const KEY = (k) => `<span class="k">${k}</span>`;
const CTRL_SCRATCH = `<span>Hold ${KEY('VENSTRE MUS')}og skrap</span><span class="dot"></span><span>${KEY('ESC')}lukk</span>`;
const CTRL_DONE = `<span>${KEY('ESC')}lukk</span>`;

function rng(seed) { // mulberry32 – samme skjelvende streker hver gang
  return () => {
    seed |= 0; seed = (seed + 0x6D2B79F5) | 0;
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function sketchRect(x, y, w, h, col, sw, rnd) {
  let out = '';
  for (let p = 0; p < 2; p++) {
    const pts = [];
    for (const [ax, ay, bx, by] of [[x, y, x + w, y], [x + w, y, x + w, y + h], [x + w, y + h, x, y + h], [x, y + h, x, y]]) {
      for (let k = 0; k < 5; k++) {
        const t = k / 5;
        pts.push([ax + (bx - ax) * t + (rnd() * 2.8 - 1.4), ay + (by - ay) * t + (rnd() * 2.8 - 1.4)]);
      }
    }
    pts.push(pts[0]);
    const d = 'M' + pts.map(([a, b]) => `${a.toFixed(1)} ${b.toFixed(1)}`).join(' L');
    out += `<path d="${d}" fill="none" stroke="${col}" stroke-width="${p === 0 ? sw : 1.6}" stroke-linejoin="round" opacity="${p === 0 ? 1 : 0.55}"/>`;
  }
  return out;
}

let state = null; // { cells, prize, wins:Set, done, scratching, last, moves }

function renderTiles(showWins) {
  const rnd = rng(8);
  let svg = '', html = '';
  state.cells.forEach((a, i) => {
    const [tx, ty] = tileXY(i);
    const win = showWins && state.wins.has(i);
    const col = win || a === 50000 ? GOLD : PAPER;
    svg += sketchRect(tx + 4, ty + 4, TW - 8, TH - 8, win ? GOLD : PAPER, win ? 3.6 : 3, rnd);
    html += `<div class="t" style="left:${tx}px;top:${ty}px"><svg viewBox="0 0 48 48">${ICONS[a].replaceAll('{c}', col)}</svg>`
          + `<div class="a" style="color:${col}">${kr(a)}</div></div>`;
  });
  const frames = $('frames');
  frames.setAttribute('width', CW); frames.setAttribute('height', GH); frames.setAttribute('viewBox', `0 0 ${CW} ${GH}`);
  frames.innerHTML = svg;
  $('tiles').innerHTML = html;
}

function fit() {
  const s = Math.max(0.8, Math.min(1.6, (window.innerHeight * 0.8) / (CH + 110)));
  stage.style.transform = `scale(${s})`;
  stage.dataset.scale = s;
}

function drawCover() {
  ctx.globalCompositeOperation = 'source-over';
  ctx.clearRect(0, 0, canvas.width, canvas.height);
  if (coverImg.complete) ctx.drawImage(coverImg, 0, 0, canvas.width, canvas.height);
  else coverImg.onload = () => ctx.drawImage(coverImg, 0, 0, canvas.width, canvas.height);
}

// Musposisjon -> belegg-piksler (kortet er skalert og rotert -1°).
function toCanvas(e) {
  const r = canvas.getBoundingClientRect();
  const s = parseFloat(stage.dataset.scale || 1);
  const dx = e.clientX - (r.left + r.width / 2), dy = e.clientY - (r.top + r.height / 2);
  const a = Math.PI / 180; // roter tilbake +1°
  const x = (dx * Math.cos(a) - dy * Math.sin(a)) / s, y = (dx * Math.sin(a) + dy * Math.cos(a)) / s;
  return [(x + CW / 2) * TEX, (y + GH / 2) * TEX];
}

const BRUSH = 19 * TEX;
function scratch(x0, y0, x1, y1) {
  ctx.globalCompositeOperation = 'destination-out';
  ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  ctx.lineWidth = BRUSH * 2;
  ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke();
  // fillete kant: små biter langs streken
  const n = Math.max(1, Math.round(Math.hypot(x1 - x0, y1 - y0) / 10));
  for (let i = 0; i <= n; i++) {
    const t = i / n, a = Math.random() * Math.PI * 2, d = BRUSH * (0.85 + Math.random() * 0.3);
    ctx.beginPath();
    ctx.arc(x0 + (x1 - x0) * t + Math.cos(a) * d, y0 + (y1 - y0) * t + Math.sin(a) * d, 3 + Math.random() * 6, 0, Math.PI * 2);
    ctx.fill();
  }
}

// Andel skrapt per rute; ferdig når alle ruter er godt åpnet eller det meste er skrapt.
function progress() {
  const data = ctx.getImageData(0, 0, canvas.width, canvas.height).data;
  let all = 0, allGone = 0, minTile = 1;
  for (let i = 0; i < COLS * ROWS; i++) {
    const [tx, ty] = tileXY(i);
    let n = 0, gone = 0;
    for (let y = ty + 8; y < ty + TH - 8; y += 6) {
      for (let x = tx + 8; x < tx + TW - 8; x += 6) {
        n++;
        if (data[((y * TEX) * canvas.width + x * TEX) * 4 + 3] < 40) gone++;
      }
    }
    all += n; allGone += gone;
    minTile = Math.min(minTile, gone / n);
  }
  return { tiles: minTile, all: allGone / all };
}

function finish() {
  if (state.done) return;
  state.done = true; state.scratching = false;
  renderTiles(true);
  canvas.classList.add('gone');
  $('residue').classList.add('on');
  const win = state.prize > 0;
  $('ovframe').innerHTML = sketchRect(6, 6, 268, 100, win ? GOLD : PAPER, 3.4, rng(3));
  $('ovh').textContent = win ? 'DU VANT' : 'DESSVERRE';
  const v = $('ovv');
  v.textContent = win ? kr(state.prize) : 'Ingen gevinst';
  v.classList.toggle('n', !win);
  setTimeout(() => { if (state && state.done) $('ov').classList.remove('hidden'); }, 300);
  $('ctrl').innerHTML = CTRL_DONE;
}

function open(cells, prize) {
  state ={ cells, prize, wins: new Set(cells.map((a, i) => (prize > 0 && a === prize ? i : -1)).filter((i) => i >= 0)), done: false, scratching: false, last: null, moves: 0 };
  renderTiles(false);
  drawCover();
  canvas.classList.remove('gone');
  $('residue').classList.remove('on');
  $('ov').classList.add('hidden');
  $('ctrl').innerHTML = CTRL_SCRATCH;
  fit();
  root.classList.remove('hidden');
}

function hide() {
  root.classList.add('hidden');
  state = null;
}

const inGame = typeof GetParentResourceName === 'function';
function post(name) {
  if (!inGame) return Promise.resolve();
  return fetch(`https://${GetParentResourceName()}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' }).catch(() => {});
}

canvas.addEventListener('mousedown', (e) => {
  if (!state || state.done || e.button !== 0) return;
  state.scratching = true;
  state.last = toCanvas(e);
  scratch(...state.last, ...state.last);
});
window.addEventListener('mousemove', (e) => {
  if (!state || !state.scratching || state.done) return;
  const p = toCanvas(e);
  scratch(...state.last, ...p);
  state.last = p;
  if (++state.moves % 10 === 0) {
    const pr = progress();
    if (pr.tiles >= 0.45 || pr.all >= 0.8) finish();
  }
});
window.addEventListener('mouseup', () => {
  if (!state || !state.scratching) return;
  state.scratching = false;
  const pr = progress();
  if (pr.tiles >= 0.45 || pr.all >= 0.8) finish();
});
window.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && state) { hide(); post('close'); }
});
window.addEventListener('resize', () => { if (state) fit(); });

window.addEventListener('message', (e) => {
  const d = e.data || {};
  if (d.action === 'open') open(d.cells, d.prize);
  else if (d.action === 'close') hide();
});

// Forhåndsvisning i nettleser: index.html?demo=win|lose
if (!inGame) {
  document.body.style.background = '#3a4a3c';
  const demo = new URLSearchParams(location.search).get('demo') || 'win';
  const W = [500, 5000, 100, 200, 1000, 500, 5000, 100, 200, 10000, 1000, 5000];
  const L = [200, 50000, 100, 1000, 500, 10000, 50000, 200, 5000, 100, 1000, 500];
  open(demo === 'lose' ? L : W, demo === 'lose' ? 0 : 5000);
  window.addEventListener('keydown', (e) => { if (e.key === 'Escape') setTimeout(() => open(demo === 'lose' ? L : W, demo === 'lose' ? 0 : 5000), 600); });
}
