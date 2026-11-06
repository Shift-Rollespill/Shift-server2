// perflab-panelet. Ingen tidtakere eller animasjoner: alt oppdateres bare når Lua sender noe.
const $ = (sel) => document.querySelector(sel);
const $$ = (sel) => [...document.querySelectorAll(sel)];
const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'shift_perflab';
const nui = (name, data = {}) => fetch(`https://${resource}/${name}`, {
  method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data),
}).then((r) => r.json()).catch(() => null);

const state = { profiles: [], active: 'alt', reps: 5, report: null };
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const num = (v, d = 2) => (v === null || v === undefined ? '–' : Number(v).toFixed(d).replace('.', ','));
const signed = (v, d = 2) => (v === null || v === undefined ? '–' : (v > 0 ? '+' : v < 0 ? '−' : '') + num(Math.abs(v), d));

function showTab(name) {
  $$('.tab').forEach((t) => t.classList.toggle('active', t.dataset.tab === name));
  $$('.view').forEach((v) => { v.hidden = v.dataset.view !== name; });
  if (name === 'ressurser') loadShim();
}
$$('.tab').forEach((t) => t.addEventListener('click', () => showTab(t.dataset.tab)));

function profileLabel(id) { return (state.profiles.find((p) => p.id === id) || {}).label || id; }

function fillSelect(sel, filter, value) {
  sel.innerHTML = state.profiles.filter(filter).map((p) =>
    `<option value="${esc(p.id)}">${esc(p.label)}${p.mode === 'restart' ? ' (restart)' : ''}</option>`).join('');
  if (value) sel.value = value;
}

function armNote() {
  const a = state.profiles.find((p) => p.id === $('#arm-a').value);
  const b = state.profiles.find((p) => p.id === $('#arm-b').value);
  let text;
  if (a && b && a.mode === 'live' && b.mode === 'live') {
    text = 'Begge er rene script: A og B veksles i samme økt (A/B/A/B) og sammenlignes i rå ms.';
  } else {
    text = `Restart-oppsett kan ikke veksles. Denne økta måler det som er aktivt nå (${profileLabel(state.active)}). `
      + 'Mål den andre armen etter restart; rapporten slår sammen øktene som andel av kontrollstedet.';
  }
  $('#arm-note').textContent = text;
}

function setStatus(data) {
  state.profiles = data.status.profiles;
  state.active = data.status.active;
  state.reps = data.config.reps;
  $('#reps').textContent = state.reps;
  fillSelect($('#arm-a'), () => true, 'alt');
  fillSelect($('#arm-b'), (p) => p.id !== 'alt', state.active !== 'alt' ? state.active : 'uten_hud');
  fillSelect($('#restart-profile'), (p) => p.mode === 'restart' || p.id === 'alt', state.active);
  $('#st-title').textContent = 'Klar';
  $('#st-bar').style.width = '0';
  $('#st-line').textContent = `Aktivt kartoppsett: ${profileLabel(state.active)}`;
  $('#sted-meta').textContent = `${data.config.points} steder · 8 s ventetid + 10 s måling hver`;
  armNote();
}

$('#arm-a').addEventListener('change', armNote);
$('#arm-b').addEventListener('change', armNote);
$$('.step').forEach((b) => b.addEventListener('click', () => {
  state.reps = Math.max(1, Math.min(20, state.reps + Number(b.dataset.d)));
  $('#reps').textContent = state.reps;
}));

$('#start').addEventListener('click', () => {
  const scenarios = {};
  $$('input[data-sc]').forEach((i) => { scenarios[i.dataset.sc] = i.checked; });
  nui('start', { a: $('#arm-a').value, b: $('#arm-b').value, reps: state.reps, scenarios });
});
$('#close').addEventListener('click', () => nui('close'));
document.addEventListener('keydown', (e) => { if (e.key === 'Escape') nui('close'); });

$('#set-restart').addEventListener('click', async () => {
  const id = $('#restart-profile').value;
  const ok = await nui('setRestart', { id });
  $('#restart-msg').textContent = ok
    ? `«${profileLabel(id)}» er skrevet til perflab.cfg. Restart dev i txAdmin for at det skal gjelde.`
    : 'Klarte ikke å skrive perflab.cfg.';
});

function renderReport(report, message) {
  state.report = report;
  const msg = $('#r-msg');
  msg.hidden = !message;
  msg.textContent = message || '';
  if (!report || !report.rows.length) {
    $('#r-rows').innerHTML = '<p class="muted small pad">Ingen målinger for dette A/B-paret ennå.</p>';
    $('#r-sure').textContent = '–'; $('#r-unsure').textContent = '–';
    return;
  }
  $('#r-sure').textContent = report.rows.filter((r) => r.dom === 'sikker').length;
  $('#r-unsure').textContent = report.rows.filter((r) => r.dom === 'usikker').length;
  $('#r-mode').textContent = report.normalize ? 'Andel av kontrollsted' : 'Rå bildetid';
  $('#r-ab').textContent = `A = ${report.a} · B = ${report.b}`;
  const cls = { sikker: 'sikker', usikker: 'usikker', 'ingen forskjell': 'ingen' };
  $('#r-rows').innerHTML = report.rows.map((r) => `
    <div class="tr"><span>${esc(r.navn)}${r.scenario !== 'sted' ? ` <small class="muted">${esc(r.scenario)}</small>` : ''}</span>
      <span>${num(r.aMs)}</span><span>${num(r.bMs)}</span>
      <span>${signed(r.diffMs)} ms${r.pct !== null && r.pct !== undefined ? ` (${signed(r.pct, 0)} %)` : ''}</span>
      <span>${signed(r.lo)} … ${signed(r.hi)}</span><span>${r.nA}/${r.nB}</span>
      <span><span class="badge ${cls[r.dom] || 'ingen'}"><i>${esc(r.dom[0].toUpperCase() + r.dom.slice(1))}</i></span></span></div>`).join('');
}

$('#refresh').addEventListener('click', async () => renderReport(await nui('report', { a: $('#arm-a').value, b: $('#arm-b').value })));
$('#save').addEventListener('click', async () => {
  const path = await nui('saveReport', { a: $('#arm-a').value, b: $('#arm-b').value });
  const msg = $('#r-msg');
  msg.hidden = false;
  msg.textContent = path ? `Rapport lagret på serveren: shift_perflab/${path}` : 'Ingen data å lagre.';
});

async function loadShim() {
  const data = await nui('shimData');
  const rows = Object.entries(data || {}).map(([res, d]) => ({ res, ...d }))
    .sort((a, b) => (b.activeMs || 0) - (a.activeMs || 0));
  if (!rows.length) return;
  const max = Math.max(...rows.map((r) => r.activeMs || r.idleMs || 0), 0.001);
  $('#s-rows').innerHTML = rows.map((r) => {
    const share = Math.min(1, (r.activeMs || r.idleMs || 0) / max);
    return `<div class="tr res"><span>${esc(r.res)}</span><span>${num(r.idleMs, 3)}</span><span>${num(r.activeMs, 3)}</span>
      <span><div class="track"><div class="${share > 0.5 ? 'hot' : ''}" style="width:${Math.max(2, share * 150)}px"></div></div></span>
      <span class="thread">${esc(r.top || '')}</span></div>`;
  }).join('');
}
$('#shim-refresh').addEventListener('click', loadShim);

window.addEventListener('message', (e) => {
  const { action, data } = e.data || {};
  if (action === 'visible') $('#panel').hidden = !data;
  else if (action === 'status') { setStatus(data); showTab('kjor'); }
  else if (action === 'progress') {
    $('#st-title').textContent = `Måler · steg ${data.done} av ${data.total}`;
    $('#st-bar').style.width = `${Math.round((data.done / Math.max(1, data.total)) * 100)}%`;
    $('#st-line').textContent = `${data.step} · ${profileLabel(data.arm)} · runde ${data.rep} av ${data.reps}`;
  } else if (action === 'report') { renderReport(data.report, data.message); showTab('resultat'); }
});
