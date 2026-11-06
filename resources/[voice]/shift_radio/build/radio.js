// SHIFT radio: the radio screen and the on-screen channel lists.
// Design: Figma "Shift Radio – flerkanal" (HmPECX5RMcdW2YmPzh3oGI).
const preview = !window.invokeNative && new URLSearchParams(location.search).has('preview');
const app = document.getElementById('app');

const ICON = {
  mic: '<path d="M12 2a3 3 0 0 0-3 3v7a3 3 0 0 0 6 0V5a3 3 0 0 0-3-3Z"/><path d="M19 10v2a7 7 0 0 1-14 0v-2"/><path d="M12 19v3"/>',
  micOff: '<path d="M2 2l20 20"/><path d="M18.89 13.23A7.12 7.12 0 0 0 19 12v-2"/><path d="M5 10v2a7 7 0 0 0 12 5"/><path d="M15 9.34V5a3 3 0 0 0-5.68-1.33"/><path d="M9 9v3a3 3 0 0 0 5.12 2.12"/><path d="M12 19v3"/>',
  users: '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>',
  user: '<path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>',
  volDown: '<path d="M11 5 6 9H2v6h4l5 4V5Z"/><path d="M15.5 8.5a5 5 0 0 1 0 7"/>',
  volUp: '<path d="M11 5 6 9H2v6h4l5 4V5Z"/><path d="M15.5 8.5a5 5 0 0 1 0 7"/><path d="M19 5a10 10 0 0 1 0 14"/>',
  leave: '<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><path d="m16 17 5-5-5-5"/><path d="M21 12H9"/>',
  plus: '<path d="M5 12h14"/><path d="M12 5v14"/>',
  back: '<path d="m15 18-6-6 6-6"/>',
  down: '<path d="m6 9 6 6 6-6"/>',
  settings: '<path d="M21 4h-7"/><path d="M10 4H3"/><path d="M21 12h-9"/><path d="M8 12H3"/><path d="M21 20h-5"/><path d="M12 20H3"/><path d="M14 2v4"/><path d="M8 10v4"/><path d="M16 18v4"/>',
  headset: '<path d="M3 14h3a2 2 0 0 1 2 2v3a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a9 9 0 0 1 18 0v7a2 2 0 0 1-2 2h-1a2 2 0 0 1-2-2v-3a2 2 0 0 1 2-2h3"/>',
  backspace: '<path d="M10 5a2 2 0 0 0-1.34.52l-6.33 5.74a1 1 0 0 0 0 1.48l6.33 5.74A2 2 0 0 0 10 19h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2z"/><path d="m12 9 6 6"/><path d="m18 9-6 6"/>',
  check: '<path d="M20 6 9 17l-5-5"/>',
  close: '<path d="m10 6-6 6 6 6M4 12h10a5 5 0 0 1 5 5"/>',
};
const icon = name => `<svg class="ic" viewBox="0 0 24 24" aria-hidden="true">${ICON[name]}</svg>`;
const bars = '<span class="bars" aria-hidden="true"><i></i><i></i><i></i><i></i></span>';
const esc = value => String(value ?? '').replace(/[&<>"']/g, ch => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'})[ch]);
const fmt = channel => Number(channel).toFixed(2);
const colour = value => /^#[0-9a-f]{3,8}$/i.test(String(value)) ? value : '#8A939C';
let channelNames = {};
// Names belong to whole channel numbers (Shared.RadioNames): 2 is OP-HOVED, 2.50 has none.
const nameOf = channel => Number.isInteger(Number(channel)) ? (channelNames[String(Number(channel))] || '') : '';

app.innerHTML = `
  <section class="overlay" aria-label="Radiokanaler" hidden></section>
  <section class="radio-device" aria-label="Radio" hidden>
    <button class="side-volume volume-up" type="button" aria-label="Øk volum"></button>
    <button class="side-volume volume-down" type="button" aria-label="Senk volum"></button>
    <div class="radio-screen">
      <header class="radio-top d"><span class="brand">SHIFT</span><time class="t"></time>
        <svg class="battery" viewBox="0 0 18 10" aria-hidden="true"><rect x=".5" y=".5" width="14" height="9" rx="2" fill="none" stroke="rgba(255,255,255,.6)"/><rect class="level" x="2" y="2" width="11" height="6" rx="1" fill="#00B4C8"/><rect x="15.5" y="3" width="1.5" height="4" rx=".5" fill="rgba(255,255,255,.6)"/></svg>
      </header>
      <div class="page" data-page="home"></div>
      <div class="page" data-page="channel" hidden></div>
      <div class="page" data-page="add" hidden></div>
      <div class="page" data-page="settings" hidden></div>
      <div class="page empty-battery d" data-page="battery" hidden>Tomt batteri</div>
      <output class="toast t" aria-live="polite" hidden></output>
    </div>
    <button class="radio-home" type="button" aria-label="Tilbake" title="Tilbake / lukk radioen">${icon('close')}</button>
  </section>`;

const $ = selector => app.querySelector(selector);
const device = $('.radio-device'), overlay = $('.overlay');
const pages = Object.fromEntries([...app.querySelectorAll('[data-page]')].map(el => [el.dataset.page, el]));
const clock = new Intl.DateTimeFormat('nb-NO', {timeZone:'Europe/Oslo', hour:'2-digit', minute:'2-digit', hourCycle:'h23'});

let state = { battery: 100, maxChannel: 1000, maxChannels: 3, channels: [], volume: 50, identity: null, selfId: null };
let prefs = {};                  // per-character settings (radioSettings2 KVP on the client)
let roster = [];                 // [{channel, tx, members:[{id,name,callsign,colour,tx,talking}]}]
let overlayMode = 'default', maxRows = 5;
let localTalk = null;            // our own push-to-talk, shown before the server confirms it
let page = 'home', current = null, entry = '';
let toastTimer, volumeTimer, positionDrag, overlayDrag, audioContext;
let overlayMoving = false;

// ---------- sound ----------
function sound(kind) {
  if (prefs.enableClicks === false) return;
  if (kind === 'talk-on' || kind === 'talk-off') {
    if (!preview) return; // pma-voice owns the send/receive clicks in game.
    const audio = new Audio(`./mic_click_${kind === 'talk-on' ? 'on' : 'off'}.ogg`);
    audio.volume = .35; audio.play().catch(() => {}); return;
  }
  try {
    audioContext ||= new (window.AudioContext || window.webkitAudioContext)();
    audioContext.resume().catch(() => {});
    const tones = kind === 'connect' ? [720, 1080] : kind === 'disconnect' ? [650, 420] : [kind === 'volume' ? 850 : 1150];
    tones.forEach((frequency, index) => {
      const oscillator = audioContext.createOscillator(), gain = audioContext.createGain();
      const start = audioContext.currentTime + index * .09, end = start + .055;
      oscillator.type = 'sine'; oscillator.frequency.value = frequency;
      gain.gain.setValueAtTime(0, start); gain.gain.linearRampToValueAtTime(.03, start + .006); gain.gain.exponentialRampToValueAtTime(.0001, end);
      oscillator.connect(gain); gain.connect(audioContext.destination); oscillator.start(start); oscillator.stop(end + .01);
      oscillator.onended = () => { oscillator.disconnect(); gain.disconnect(); };
    });
  } catch { /* Audio may be unavailable before a gesture. */ }
}

// ---------- game bridge ----------
async function nui(action, data = {}) {
  if (preview) return Preview.handle(action, data);
  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'shift_radio';
  const response = await fetch(`https://${resource}/${action}`, { method:'POST', headers:{'Content-Type':'application/json; charset=UTF-8'}, body:JSON.stringify(data) });
  if (!response.ok) throw new Error('Radio callback failed');
  return response.json();
}
function perform(action, data) { return nui(action, data).catch(() => toast('Kunne ikke utføre handlingen. Prøv igjen.', true)); }

function toast(text, warn = false) {
  const el = $('.toast');
  el.textContent = text; el.classList.toggle('warn', warn); el.hidden = !text;
  clearTimeout(toastTimer);
  if (text) toastTimer = setTimeout(() => { el.hidden = true; }, 3500);
}

// ---------- data helpers ----------
const channelInfo = channel => state.channels.find(c => c.channel === channel);
const rosterFor = channel => roster.find(c => c.channel === channel);
const filterOn = channel => prefs.filters?.[fmt(channel)] === true;
const txChannel = () => state.channels.find(c => c.tx)?.channel ?? 0;
function members(channel) {
  const list = (rosterFor(channel)?.members || []).map(m => ({...m,
    talking: m.talking || (localTalk && localTalk.channel === channel && localTalk.id === m.id) || false}));
  return list.sort((a, b) => (b.talking - a.talking) || (b.tx - a.tx) || String(a.name).localeCompare(String(b.name), 'nb'));
}
function whoRow(m, tag = '') {
  const c = colour(m.colour);
  return `<div class="who${m.talking ? ' talking' : ''}" style="--c:${c}"><span class="edge"></span>`
    + (m.callsign ? `<span class="chip d">${esc(m.callsign)}</span>` : '')
    + `<span class="name t">${esc(m.name)}</span>`
    + (tag ? `<span class="tag d">${tag}</span>` : '')
    + (m.talking ? bars : '') + '</div>';
}

// ---------- radio screen ----------
function renderHome() {
  const chans = state.channels;
  const me = state.identity ? whoRow({...state.identity, talking:false}, 'Deg') : '';
  if (!chans.length) {
    return `${me}<div class="spacer"></div>
      <div class="empty">${icon('headset')}<span class="d">Ingen aktive kanaler</span>
      <span class="t">Du kan lytte på opptil ${state.maxChannels} kanaler samtidig og sende på én.</span></div>
      <div class="spacer"></div>
      <button class="btn primary d" data-action="open-add">${icon('plus')}Legg til kanal</button>
      <button class="btn quiet t" data-action="open-settings">${icon('settings')}Innstillinger</button>`;
  }
  // With more than three channels the cards drop to one line each so all fit on screen.
  const compact = chans.length > 3;
  const cards = chans.map(c => {
    const list = members(c.channel);
    const talker = list.find(m => m.talking);
    const name = nameOf(c.channel);
    const pill = `<span class="pill d ${c.tx ? 'tx' : 'rx'}">${c.tx ? 'TX' : 'RX'}</span>`;
    if (compact) {
      return `<button class="card compact${c.tx ? ' tx' : ''}${talker ? ' live' : ''}" data-action="open-channel" data-channel="${c.channel}">
        <span class="freq d">${fmt(c.channel)}</span><span class="cname d">${esc(name)}</span>
        <span class="count t">${talker ? bars : icon('user')}${list.length}</span>${pill}</button>`;
    }
    const colours = list.slice(0, 5).map(m => `<i style="--c:${colour(m.colour)}"></i>`).join('');
    return `<button class="card${c.tx ? ' tx' : ''}" data-action="open-channel" data-channel="${c.channel}">
      <span class="row"><span class="freq d">${fmt(c.channel)}</span>${name ? `<span class="cname d">${esc(name)}</span>` : ''}${pill}</span>
      <span class="row"><span class="colours">${colours}</span><span class="count t">${icon('user')}${list.length}</span>
      <span class="now t${talker ? ' on' : ''}">${bars}${talker ? esc(talker.name) : 'stille'}</span></span></button>`;
  }).join('');
  const full = chans.length >= state.maxChannels;
  return `${me}<div class="section d"><span>Kanaler</span><span>${chans.length} / ${state.maxChannels}</span></div>${cards}
    ${full ? '' : `<button class="btn dashed d" data-action="open-add">${icon('plus')}Legg til kanal</button>`}
    <div class="spacer"></div>
    ${compact ? '' : '<p class="hint t">Trykk på et kort for medlemmer. TX = kanalen du sender på.</p>'}
    <button class="btn quiet t" data-action="open-settings">${icon('settings')}Innstillinger</button>`;
}

function renderChannel() {
  const c = channelInfo(current);
  if (!c) { page = 'home'; return null; }
  const list = members(c.channel), only = filterOn(c.channel);
  const shown = only ? list.filter(m => m.talking) : list;
  const volume = c.volume ?? state.volume;
  return `<div class="head"><button class="back" data-action="home" aria-label="Tilbake">${icon('back')}</button>
      <span class="title num d">${fmt(c.channel)}${nameOf(c.channel) ? `<small>${esc(nameOf(c.channel))}</small>` : ''}</span><span class="pill d ${c.tx ? 'tx' : 'rx'}">${c.tx ? 'TX' : 'RX'}</span></div>
    <div class="controls">
      <button class="${c.tx ? 'on' : ''}" data-action="set-tx" data-channel="${c.channel}" title="${c.tx ? 'Du sender på denne kanalen' : 'Send på denne kanalen'}" aria-label="Send på denne kanalen">${icon(c.tx ? 'mic' : 'micOff')}</button>
      <button class="${only ? 'on' : ''}" data-action="filter" data-channel="${c.channel}" title="${only ? 'Vis alle i kanalen' : 'Vis kun de som snakker'}" aria-label="Filter">${icon(only ? 'user' : 'users')}</button>
      <button data-action="vol" data-step="-5" data-channel="${c.channel}" aria-label="Senk volum">${icon('volDown')}</button>
      <button data-action="vol" data-step="5" data-channel="${c.channel}" aria-label="Øk volum">${icon('volUp')}</button>
    </div>
    <div class="volume"><div class="row t"><span>Volum</span><b>${volume} %</b></div><div class="track"><i style="width:${volume}%"></i></div></div>
    <div class="section d"><span>${only ? 'Snakker nå' : 'Medlemmer'}</span><span>${list.length}</span></div>
    <div class="members">${shown.length ? shown.map(m => whoRow(m)).join('') : `<p class="none t">${only ? 'Ingen snakker' : 'Ingen andre her ennå'}</p>`}</div>
    <div class="spacer"></div>
    <button class="btn danger d" data-action="leave" data-channel="${c.channel}">${icon('leave')}Forlat kanal</button>`;
}

function renderAdd() {
  const full = state.channels.length >= state.maxChannels;
  const value = entry || '—';
  return `<div class="head"><button class="back" data-action="home" aria-label="Tilbake">${icon('back')}</button><span class="title d">Ny kanal</span></div>
    <div class="display"><span class="value d${entry ? '' : ' placeholder'}">${esc(value)}<span class="caret"></span></span>
      <span class="help t">Kanal 1–${state.maxChannel} · maks to desimaler</span></div>
    <div class="keypad">${['1','2','3','4','5','6','7','8','9','.','0','del'].map(k =>
      `<button class="d" data-action="key" data-key="${k}" aria-label="${k === 'del' ? 'Slett' : k}">${k === 'del' ? icon('backspace') : k}</button>`).join('')}</div>
    <div class="spacer"></div>
    <p class="usage t">${state.channels.length} av ${state.maxChannels} kanaler i bruk</p>
    <button class="btn primary d" data-action="connect" ${full ? 'disabled' : ''}>Koble til</button>`;
}

function renderSettings() {
  const size = Number(prefs.radioSizeMultiplier) || 50;
  const sizeName = ({40:'Liten', 50:'Normal', 60:'Stor'})[size] || 'Normal';
  const check = (action, on, label) => `<div class="setting t"><span>${label}</span><button class="check" role="switch" aria-checked="${on}" data-action="${action}" aria-label="${label}">${icon('check')}</button></div>`;
  return `<div class="head"><button class="back" data-action="home" aria-label="Tilbake">${icon('back')}</button><span class="title d">Innstillinger</span></div>
    <div class="settings">
      <div class="setting t"><span>Størrelse</span><button class="select t" data-action="size">${sizeName}${icon('down')}</button></div>
      ${check('move', device.classList.contains('positioning'), 'Flytt radioen')}
      ${check('overlay', prefs.overlay?.show !== false, 'Vis kanaloverlay')}
      ${check('move-overlay', overlayMoving, 'Flytt kanallistene')}
      ${hasOverlayPosition() ? `<div class="setting t"><span>Plassering</span><button class="select t" data-action="reset-overlay">Tilbakestill</button></div>` : ''}
      ${check('clicks', prefs.enableClicks !== false, 'Klikkelyd')}
    </div>
    <div class="spacer"></div>
    <p class="hint t">Navn og kallesignal hentes automatisk fra karakteren og MDT-en.</p>`;
}

function renderDevice() {
  const powered = state.battery > 0;
  $('.radio-top time').textContent = clock.format(new Date());
  $('.battery .level').setAttribute('width', String(Math.max(0, Math.min(11, Math.round(11 * state.battery / 100)))));
  let html = null;
  if (powered) {
    if (page === 'channel') html = renderChannel();
    if (page === 'add') html = renderAdd();
    if (page === 'settings') html = renderSettings();
    if (page === 'home' || html === null) { page = 'home'; html = renderHome(); }
  }
  for (const [name, el] of Object.entries(pages)) el.hidden = powered ? name !== page : name !== 'battery';
  if (powered) pages[page].innerHTML = html;
  const coords = prefs.radio?.coords || {x:20, y:20};
  device.style.right = `${Number(coords.x) || 0}px`;
  device.style.bottom = `${Number(coords.y) || 0}px`;
  device.style.transform = `scale(${(Number(prefs.radioSizeMultiplier) || 50) / 50})`;
  if (preview) window.dispatchEvent(new CustomEvent('preview-radio-size', {detail: Number(prefs.radioSizeMultiplier) || 50}));
}

// ---------- on-screen lists ----------
// The lists can be dragged anywhere while "Flytt kanallistene" is on. The position is
// stored as a share of the screen, anchored to the nearest side, so it lands in the
// same place on every resolution and the lists grow away from the screen edge.
const hasOverlayPosition = () => Number.isFinite(prefs.overlay?.x) && Number.isFinite(prefs.overlay?.y);
function placeOverlay() {
  if (overlayDrag) return; // the pointer owns the position until release
  const o = prefs.overlay || {};
  const right = o.side === 'right';
  overlay.classList.toggle('right', right);
  if (hasOverlayPosition()) {
    overlay.style.top = `${o.y * 100}vh`;
    overlay.style.left = right ? 'auto' : `${o.x * 100}vw`;
    overlay.style.right = right ? `${o.x * 100}vw` : 'auto';
  } else overlay.style.top = overlay.style.left = overlay.style.right = '';
}

function renderOverlay() {
  const moving = overlayMoving && !device.hidden;
  const visible = moving || (overlayMode !== 'never' && prefs.overlay?.show !== false && roster.length > 0);
  overlay.hidden = !visible;
  overlay.classList.toggle('moving', moving);
  if (!visible) { overlay.innerHTML = ''; return; }
  const open = !device.hidden && state.battery > 0;
  placeOverlay();
  const label = moving ? '<div class="ov-move d">Dra for å flytte</div>' : '';
  if (!roster.length) { overlay.innerHTML = `${label}<div class="ov-channel bare"><div class="ov-head"><span class="tick"></span><span class="freq d">Kanallister</span></div></div>`; return; }
  overlay.innerHTML = label + roster.map(rc => {
    const list = members(rc.channel), only = filterOn(rc.channel);
    // "Vis alle" lists everyone on the channel, yourself included; the filter keeps talkers only.
    const shown = only ? list.filter(m => m.talking) : list;
    const rows = shown.slice(0, maxRows), extra = shown.length - rows.length;
    const info = only && !shown.length ? 'Ingen snakker' : extra > 0 ? `+${extra} til` : '';
    const vol = channelInfo(rc.channel)?.volume ?? state.volume;
    const controls = open ? `<div class="ov-controls">
        <button class="${rc.tx ? 'on' : ''}" data-action="set-tx" data-channel="${rc.channel}" data-tip="${rc.tx ? 'Du sender her' : 'Send på denne kanalen'}">${icon(rc.tx ? 'mic' : 'micOff')}</button>
        <button class="${only ? 'on' : ''}" data-action="filter" data-channel="${rc.channel}" data-tip="${only ? 'Vis alle' : 'Vis kun de som snakker'}">${icon(only ? 'user' : 'users')}</button>
        <button data-action="vol" data-step="-5" data-channel="${rc.channel}" data-tip="Volum ned">${icon('volDown')}</button>
        <span class="vol d">${vol}</span>
        <button data-action="vol" data-step="5" data-channel="${rc.channel}" data-tip="Volum opp">${icon('volUp')}</button>
        <button class="leave" data-action="leave" data-channel="${rc.channel}" data-tip="Forlat kanal">${icon('leave')}</button>
      </div>` : '';
    const lines = rows.map(m => `<div class="ov-line${m.talking ? ' talking' : ''}" style="--c:${colour(m.colour)}"><span class="sq"></span>`
      + (m.callsign ? `<span class="d">${esc(m.callsign)}</span>` : '') + `<span class="t">${esc(m.name)}</span>${m.talking ? bars : ''}</div>`).join('');
    const bare = !controls && !lines && !info;
    return `<div class="ov-channel${rc.tx ? ' tx' : ''}${bare ? ' bare' : ''}">
      <div class="ov-head"><span class="tick"></span><span class="freq d">${fmt(rc.channel)}</span>${nameOf(rc.channel) ? `<span class="cname d">${esc(nameOf(rc.channel))}</span>` : ''}<span class="role d">${rc.tx ? 'TX' : 'RX'}</span><span class="num t">· ${list.length}</span></div>
      ${controls}${lines}${info ? `<div class="ov-info">${info}</div>` : ''}</div>`;
  }).join('');
}

function render() { renderDevice(); renderOverlay(); }

function applyState(data) {
  if (data.userData) prefs = {...prefs, ...data.userData};
  if (data.channelName && typeof data.channelName === 'object') channelNames = data.channelName;
  state = {...state, ...data};
  if (Array.isArray(data.channels)) state.channels = data.channels.map(c => ({channel:Number(c.channel), tx:!!c.tx, volume:Math.round(Number(c.volume ?? 50))}));
  render();
}

window.addEventListener('message', ({data: event}) => {
  if (!event || typeof event.action !== 'string') return;
  const data = event.data;
  if (event.action === 'setRadioVisible') {
    page = 'home'; current = null; entry = ''; device.hidden = false; toast(''); applyState(data);
  } else if (event.action === 'updateRadio') applyState(data || {});
  else if (event.action === 'setRadioHide') { device.hidden = true; page = 'home'; device.classList.remove('positioning'); overlayMoving = false; renderOverlay(); }
  else if (event.action === 'roster') {
    roster = Array.isArray(data?.channels) ? data.channels.map(c => ({...c, channel:Number(c.channel), members:Array.isArray(c.members) ? c.members : []})) : [];
    if (data?.selfId) state.selfId = data.selfId;
    if (data?.settings) {
      overlayMode = data.settings.overlay || 'default';
      maxRows = Number(data.settings.maxRows) || 5;
      if (data.settings.channelName && typeof data.settings.channelName === 'object') channelNames = data.settings.channelName;
      if (data.settings.userData && device.hidden) prefs = {...prefs, ...data.settings.userData};
    }
    render();
  } else if (event.action === 'talking') {
    localTalk = data?.talking ? {channel:Number(data.channel), id:data.id} : null;
    render();
  } else if (event.action === 'updateTime' || event.action === 'UpdateTime') renderDevice();
  else if (event.action === 'insideJammer') { if (data) toast('Signal forstyrret', true); }
  else if (event.action === 'notify') toast(String(data?.msg || ''), true);
});

// ---------- actions ----------
async function setVolume(channel, step) {
  const c = channelInfo(channel);
  if (!c) return;
  c.volume = Math.max(0, Math.min(100, (c.volume ?? state.volume) + step));
  if (c.tx) state.volume = c.volume;
  sound('volume'); render();
  clearTimeout(volumeTimer);
  volumeTimer = setTimeout(() => perform('channelVolume', {channel:c.channel, volume:c.volume}), 160);
}

function pressKey(key) {
  if (key === 'del') entry = entry.slice(0, -1);
  else if (key === '.') { if (entry && !entry.includes('.')) entry += '.'; }
  else {
    const next = entry + key;
    if (/^\d{1,4}(\.\d{0,2})?$/.test(next) && Number(next) <= state.maxChannel) entry = next;
  }
  render();
}

async function connect() {
  const raw = entry.replace(/\.$/, '');
  const value = Number(raw);
  if (!/^\d{1,4}(\.\d{1,2})?$/.test(raw) || value < 1 || value > state.maxChannel) {
    toast(`Skriv en kanal fra 1 til ${state.maxChannel}.`, true); return;
  }
  if (state.channels.some(c => c.channel === Math.round(value * 100) / 100)) { toast(`Radioen står allerede på ${fmt(value)}.`, true); return; }
  const ok = await nui('addChannel', value).catch(() => false);
  if (ok) { sound('connect'); entry = ''; page = 'home'; render(); }
}

const cycle = (list, value) => list[(list.indexOf(value) + 1) % list.length];

async function act(button) {
  const action = button.dataset.action, channel = Number(button.dataset.channel);
  if (action === 'home') { page = 'home'; overlayMoving = false; device.classList.remove('positioning'); render(); }
  else if (action === 'open-add') { entry = ''; page = 'add'; render(); }
  else if (action === 'open-settings') { page = 'settings'; render(); }
  else if (action === 'open-channel') { current = channel; page = 'channel'; render(); }
  else if (action === 'key') pressKey(button.dataset.key);
  else if (action === 'connect') connect();
  else if (action === 'set-tx') { if (txChannel() !== channel && await nui('setTx', channel).catch(() => false)) sound('connect'); }
  else if (action === 'filter') {
    const only = !filterOn(channel);
    prefs.filters = {...(prefs.filters || {}), [fmt(channel)]: only};
    render(); perform('setFilter', {channel, only});
  } else if (action === 'vol') setVolume(channel, Number(button.dataset.step));
  else if (action === 'leave') {
    if (await nui('removeChannel', channel).catch(() => false)) { sound('disconnect'); if (page === 'channel' && current === channel) page = 'home'; render(); }
  } else if (action === 'size') {
    prefs.radioSizeMultiplier = cycle([40, 50, 60], Number(prefs.radioSizeMultiplier) || 50);
    render(); perform('updateRadioSize', {radio:prefs.radioSizeMultiplier, overlay:prefs.overlaySizeMultiplier || 50});
  } else if (action === 'move') { device.classList.toggle('positioning'); render(); }
  else if (action === 'overlay') {
    prefs.overlay = {...(prefs.overlay || {}), show: prefs.overlay?.show === false};
    render(); saveOverlay();
  } else if (action === 'move-overlay') { overlayMoving = !overlayMoving; render(); }
  else if (action === 'reset-overlay') {
    const {x, y, ...rest} = prefs.overlay || {};
    prefs.overlay = {...rest, side:'left'};
    render(); saveOverlay();
  } else if (action === 'clicks') {
    prefs.enableClicks = prefs.enableClicks === false;
    render(); perform('enableClicks', prefs.enableClicks);
  }
}

app.addEventListener('click', event => {
  const button = event.target.closest('[data-action]');
  if (!button || button.disabled) return;
  if (button.closest('.radio-device')) sound('click');
  act(button);
});
device.addEventListener('contextmenu', event => event.preventDefault());
device.addEventListener('mousedown', event => { if (event.button === 1) event.preventDefault(); });

function back() {
  if (page !== 'home') { page = 'home'; device.classList.remove('positioning'); overlayMoving = false; render(); }
  else perform('hideUI');
}
$('.radio-home').addEventListener('click', back);
window.addEventListener('keydown', event => {
  if (device.hidden) return;
  if (event.key === 'Escape') { event.preventDefault(); back(); return; }
  if (page === 'add') {
    if (/^[0-9]$/.test(event.key)) pressKey(event.key);
    else if (event.key === '.' || event.key === ',') pressKey('.');
    else if (event.key === 'Backspace') pressKey('del');
    else if (event.key === 'Enter') connect();
  }
});

// The physical side buttons change the channel on screen, or the transmit channel.
const sideChannel = () => (page === 'channel' && channelInfo(current)) ? current : txChannel() || state.channels[0]?.channel;
$('.volume-up').addEventListener('click', () => { const c = sideChannel(); if (c) { setVolume(c, 5); toast(`Volum ${fmt(c)}: ${channelInfo(c).volume} %`); } });
$('.volume-down').addEventListener('click', () => { const c = sideChannel(); if (c) { setVolume(c, -5); toast(`Volum ${fmt(c)}: ${channelInfo(c).volume} %`); } });

// Dragging the radio when "Flytt radioen" is on.
device.addEventListener('pointerdown', event => {
  if (event.target !== device || !device.classList.contains('positioning') || preview || event.button !== 0) return;
  device.setPointerCapture(event.pointerId);
  positionDrag = {id:event.pointerId, x:event.clientX, y:event.clientY, right:parseFloat(device.style.right), bottom:parseFloat(device.style.bottom)};
});
device.addEventListener('pointermove', event => {
  if (positionDrag?.id !== event.pointerId) return;
  const coords = {x:Math.max(0, Math.min(innerWidth-326, positionDrag.right+positionDrag.x-event.clientX)), y:Math.max(0, Math.min(innerHeight-660, positionDrag.bottom+positionDrag.y-event.clientY))};
  prefs.radio = {coords}; device.style.right = `${coords.x}px`; device.style.bottom = `${coords.y}px`;
});
function endPositionDrag(event) { if (positionDrag?.id !== event.pointerId) return; positionDrag = null; perform('updateRadioPosition', prefs.radio.coords); }
device.addEventListener('pointerup', endPositionDrag);
device.addEventListener('pointercancel', endPositionDrag);

function saveOverlay() {
  const o = prefs.overlay || {};
  perform('overlaySettings', {show: o.show !== false, side: o.side === 'right' ? 'right' : 'left',
    x: hasOverlayPosition() ? o.x : null, y: hasOverlayPosition() ? o.y : null});
}
// Dragging the channel lists.
overlay.addEventListener('pointerdown', event => {
  if (!overlay.classList.contains('moving') || event.button !== 0 || event.target.closest('button')) return;
  event.preventDefault();
  overlay.setPointerCapture(event.pointerId);
  const rect = overlay.getBoundingClientRect();
  overlayDrag = {id:event.pointerId, dx:event.clientX - rect.left, dy:event.clientY - rect.top};
});
overlay.addEventListener('pointermove', event => {
  if (overlayDrag?.id !== event.pointerId) return;
  const rect = overlay.getBoundingClientRect();
  const left = Math.max(0, Math.min(innerWidth - rect.width, event.clientX - overlayDrag.dx));
  const top = Math.max(0, Math.min(innerHeight - rect.height, event.clientY - overlayDrag.dy));
  // While dragging, always measure from the left; the side is chosen on release.
  overlay.classList.remove('right');
  overlay.style.left = `${left}px`; overlay.style.right = 'auto'; overlay.style.top = `${top}px`;
});
function endOverlayDrag(event) {
  if (overlayDrag?.id !== event.pointerId) return;
  overlayDrag = null;
  const rect = overlay.getBoundingClientRect();
  const right = rect.left + rect.width / 2 > innerWidth / 2;
  prefs.overlay = {...(prefs.overlay || {}), side: right ? 'right' : 'left',
    x: Math.round((right ? innerWidth - rect.right : rect.left) / innerWidth * 10000) / 10000,
    y: Math.round(rect.top / innerHeight * 10000) / 10000};
  render(); saveOverlay();
}
overlay.addEventListener('pointerup', endOverlayDrag);
overlay.addEventListener('pointercancel', endOverlayDrag);

setInterval(() => { if (!device.hidden) $('.radio-top time').textContent = clock.format(new Date()); }, 1000);

// ---------- local preview (no game server) ----------
const Preview = {
  people: {
    'S-32': {id:2, name:'Hansen. I', callsign:'S-32', colour:'#5DB6E5'},
    'L-14': {id:3, name:'Berg. J', callsign:'L-14', colour:'#EEC64E'},
    'H-03': {id:4, name:'Solberg. M', callsign:'H-03', colour:'#E03232'},
    'T-21': {id:5, name:'Nordmann. O', callsign:'T-21', colour:'#EA8E50'},
    'K-07': {id:6, name:'Lie. S', callsign:'K-07', colour:'#9C6EAF'},
    'P':    {id:7, name:'Olsen. P', callsign:null, colour:'#8A939C'},
  },
  me: {id:1, name:'Dahl. K', callsign:'S-11', colour:'#5DB6E5'},
  demo: {'2.00':['S-32','L-14','H-03','T-21','K-07','P'], '1.00':['K-07'], '5.00':['P','S-32'], '3.00':['L-14'], '7.00':['H-03','P']},
  talking: new Set(),
  roster() {
    roster = state.channels.map(c => ({channel:c.channel, tx:c.tx, members:[
      {...this.me, tx:c.tx, talking:false},
      ...(this.demo[fmt(c.channel)] || []).map((key, i) => ({...this.people[key], tx:i % 2 === 0, talking:this.talking.has(`${fmt(c.channel)}:${key}`)})),
    ]}));
  },
  handle(action, data) {
    const chans = state.channels;
    if (action === 'addChannel') {
      const channel = Math.round(Number(data) * 100) / 100;
      if (chans.length >= state.maxChannels || chans.some(c => c.channel === channel)) return false;
      chans.push({channel, tx:!chans.some(c => c.tx), volume:50});
    } else if (action === 'removeChannel') {
      const i = chans.findIndex(c => c.channel === Number(data));
      if (i < 0) return false;
      const [gone] = chans.splice(i, 1);
      if (gone.tx && chans[0]) { chans[0].tx = true; chans.sort((a, b) => b.tx - a.tx); }
    } else if (action === 'setTx') {
      chans.forEach(c => { c.tx = c.channel === Number(data); });
      chans.sort((a, b) => b.tx - a.tx);
    } else if (action === 'hideUI') { device.hidden = true; renderOverlay(); setTimeout(() => { device.hidden = false; render(); }, 1200); return true; }
    else return true;
    this.roster(); render();
    return true;
  },
  start() {
    document.body.classList.add('radio-preview');
    channelNames = {'1':'OP-SENTRAL','2':'OP-HOVED','3':'OP-2','4':'OP-3','5':'OP-BAPS','6':'OH-SENTRAL','7':'OH-HOVED','8':'OH-2','9':'OH-3'};
    state.maxChannels = 5;
    state.channels = [{channel:2, tx:true, volume:70}, {channel:1, tx:false, volume:40}, {channel:5, tx:false, volume:40}];
    prefs = {radioSizeMultiplier:50, filters:{'1.00':true, '5.00':true}, overlay:{show:true, side:'left'}, radio:{coords:{x:0, y:0}}};
    state.identity = this.me; state.selfId = this.me.id; state.battery = 85;
    this.talking = new Set(['2.00:S-32', '5.00:P']);
    this.roster(); device.hidden = false; render();
    // A talker comes and goes so the lists can be judged while they change.
    setInterval(() => { const key = '2.00:L-14'; this.talking.has(key) ? this.talking.delete(key) : this.talking.add(key); this.roster(); render(); }, 2600);
    window.addEventListener('message', event => {
      if (event.origin !== location.origin || event.source !== parent) return;
      if (event.data.type === 'preview-talk') {
        const tx = txChannel();
        if (!tx) { if (event.data.active) toast('Legg til en kanal først.', true); return; }
        localTalk = event.data.active ? {channel:tx, id:this.me.id} : null;
        sound(event.data.active ? 'talk-on' : 'talk-off'); render();
      }
      if (event.data.type === 'blank-screen') $('.radio-screen').style.visibility = event.data.blank ? 'hidden' : 'visible';
      if (event.data.type === 'preview-battery') applyState({battery: event.data.empty ? 0 : 85});
    });
  },
};
if (preview) Preview.start();

// Announce the page to the game: messages sent before this point are lost.
if (!preview) nui('ready').catch(() => {});
