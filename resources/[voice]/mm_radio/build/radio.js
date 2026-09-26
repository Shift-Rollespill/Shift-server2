const preview = !window.invokeNative && new URLSearchParams(location.search).has('preview');
const app = document.getElementById('app');
app.innerHTML = `
  <section class="radio-device" aria-label="Radio" hidden>
    <button class="side-volume volume-up" type="button" aria-label="Øk volum"></button>
    <button class="side-volume volume-down" type="button" aria-label="Senk volum"></button>
    <div class="radio-screen">
      <header class="radio-top"><span>SHIFT</span><time></time></header>
      <div class="radio-page home-page">
        <div class="channel-display"><h1 class="active-channel"></h1><p class="connection" aria-live="polite"></p></div>
        <form class="channel-form" novalidate>
          <input id="channel" aria-label="Kanalnummer" inputmode="numeric" autocomplete="off" maxlength="4" placeholder="1" aria-describedby="radio-message">
          <button class="primary" type="submit">Koble til</button>
        </form>
        <p class="radio-message" id="radio-message" role="status"></p>
        <button class="quiet settings-link" type="button">Innstillinger</button>
      </div>
      <div class="radio-page settings-page" hidden>
        <h1>Innstillinger</h1>
        
        <div class="size-setting"><span id="size-label">Størrelse</span><button id="size" class="ui-select" type="button" aria-haspopup="listbox" aria-expanded="false" aria-labelledby="size-label size-value"><span id="size-value">Normal</span><span aria-hidden="true">⌄</span></button><div id="size-options" role="listbox" aria-label="Radiostørrelse" hidden><button type="button" role="option" data-size="40" aria-selected="false">Liten</button><button type="button" role="option" data-size="50" aria-selected="true">Normal</button><button type="button" role="option" data-size="60" aria-selected="false">Stor</button></div></div>
        <label class="setting">Flytt radioen<input id="move" class="ui-check" type="checkbox"></label>
        
      </div>
      <div class="radio-page empty-page" hidden><p>Tomt batteri</p></div>
      <output class="volume-readout" aria-live="polite" hidden></output>
    </div>
    <button class="radio-home" type="button" aria-label="Tilbake" title="Tilbake / lukk radioen"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path d="m10 6-6 6 6 6M4 12h10a5 5 0 0 1 5 5"/></svg></button>
  </section>`;
const $ = selector => app.querySelector(selector);
const device = $('.radio-device'), field = $('#channel');
const clock = new Intl.DateTimeFormat('nb-NO', {timeZone:'Europe/Oslo', hour:'2-digit', minute:'2-digit', hourCycle:'h23'});
function updateClock() { $('.radio-top time').textContent = clock.format(new Date()); }
setInterval(updateClock, 1000);
field.addEventListener('keydown', event => {
  if (event.ctrlKey || event.metaKey || event.key.length !== 1) return;
  if (!/^[0-9]$/.test(event.key)) event.preventDefault();
});
field.addEventListener('input', () => { field.value = field.value.replace(/[^0-9]/g, ''); });
device.addEventListener('contextmenu', event => event.preventDefault());
device.addEventListener('mousedown', event => {if(event.button === 1) event.preventDefault();});
let state = { volume: 50, channel: 0, onRadio: false, battery: 100, maxChannel: 1000, userData: {} };
let page = 'home', volumeTimer, tipTimer, positionDrag;
const speakers = new Map();
let audioContext;
function sound(kind) {
  if (state.userData.enableClicks === false || state.volume === 0) return;
  if (kind === 'talk-on' || kind === 'talk-off') {
    if (!preview) return; // pma-voice owns send/receive clicks in FiveM, even when this UI is closed.
    const audio = new Audio(`./mic_click_${kind === 'talk-on' ? 'on' : 'off'}.ogg`);
    audio.volume = state.volume / 100 * .35; audio.play().catch(() => {}); return;
  }
  try {
    audioContext ||= new (window.AudioContext || window.webkitAudioContext)();
    audioContext.resume().catch(() => {});
    const tones = kind === 'connect' ? [720, 1080] : kind === 'disconnect' ? [650, 420] : [kind === 'volume' ? 850 : 1150];
    tones.forEach((frequency, index) => {
      const oscillator = audioContext.createOscillator(), gain = audioContext.createGain();
      const start = audioContext.currentTime + index * .09, end = start + .055;
      oscillator.type = 'sine'; oscillator.frequency.value = frequency;
      gain.gain.setValueAtTime(0, start); gain.gain.linearRampToValueAtTime(.055 * state.volume / 100, start + .006); gain.gain.exponentialRampToValueAtTime(.0001, end);
      oscillator.connect(gain); gain.connect(audioContext.destination); oscillator.start(start); oscillator.stop(end + .01);
      oscillator.onended = () => {oscillator.disconnect(); gain.disconnect();};
    });
  } catch { /* Audio may be unavailable before a browser gesture. */ }
}
const clampVolume = value => Math.max(0, Math.min(100, Math.round(Number(value) || 0)));
function message(text) { $('.radio-message').textContent = text; }

async function nui(action, data = {}) {
  if (preview) {
    // Local simulation only. No preview action contacts the game server.
    if (action === 'join') {applyState({ onRadio: true, channel: data }); sound('connect');}
    if (action === 'leave') {applyState({ onRadio: false, channel: 0 }); sound('disconnect');}
    if (action === 'hideUI') message('');
    return 'ok';
  }
  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'mm_radio';
  const response = await fetch(`https://${resource}/${action}`, { method: 'POST', headers: {'Content-Type':'application/json; charset=UTF-8'}, body: JSON.stringify(data) });
  if (!response.ok) throw new Error('Radio callback failed');
  return response.json();
}
function perform(action, data) { return nui(action, data).catch(() => message('Kunne ikke utføre handlingen. Prøv igjen.')); }
function renderVolume() {
  $('.volume-readout').textContent = state.volume === 0 ? 'Lyd av' : `Lyd ${state.volume} / 100`;
  $('.volume-up').setAttribute('aria-label', `Øk volum. Lydnivå ${state.volume}`);
  $('.volume-down').setAttribute('aria-label', `Senk volum. Lydnivå ${state.volume}`);
}
function render() {
  const powered = state.battery > 0;
  $('.radio-top time').textContent = state.time || '';
  $('.home-page').hidden = !powered || page !== 'home';
  $('.settings-page').hidden = !powered || page !== 'settings';
  $('.empty-page').hidden = powered;
  const talking = state.onRadio && powered && !state.insideJammerZone && speakers.size > 0;
  device.classList.toggle('talking', talking);
  $('.connection').textContent = state.insideJammerZone ? 'Signal forstyrret' : talking ? [...speakers.values()].some(Boolean) ? 'Sender …' : 'Mottar …' : state.onRadio ? 'Tilkoblet' : '';
  $('.connection').classList.toggle('connected', state.onRadio && !state.insideJammerZone);
  $('.active-channel').textContent = state.onRadio ? String(state.channel).replace('.', ',') : '';
  $('.active-channel').classList.toggle('long-channel', String(state.channel).length > 5);
  $('.primary').textContent = state.onRadio ? 'Koble fra' : 'Koble til';
  field.hidden = !!state.onRadio;
  $('.primary').classList.toggle('is-connected', !!state.onRadio);
  $('#clicks').checked = !!state.userData.enableClicks;
  const size = Number(state.userData.radioSizeMultiplier) || 50;
  $('#size-value').textContent = ({40:'Liten',50:'Normal',60:'Stor'})[size] || String(size);
  app.querySelectorAll('[data-size]').forEach(option => option.setAttribute('aria-selected', Number(option.dataset.size) === size));
  const coords = state.userData.radio?.coords || {x:20,y:20};
  device.style.right = `${Number(coords.x) || 0}px`;
  device.style.bottom = `${Number(coords.y) || 0}px`;
  device.style.transform = `scale(${(Number(state.userData.radioSizeMultiplier) || 50) / 50})`;
  if (preview) window.dispatchEvent(new CustomEvent('preview-radio-size', {detail: Number(state.userData.radioSizeMultiplier) || 50}));
  renderVolume();
}
function applyState(data) {
  if (data.onRadio === false || data.battery === 0 || (data.channel !== undefined && data.channel !== state.channel)) speakers.clear();
  state = { ...state, ...data, userData: {...state.userData, ...data.userData} };
  state.volume = clampVolume(state.volume);
  render();
}
window.addEventListener('message', ({data: event}) => {
  if (!event || typeof event.action !== 'string') return;
  if (event.action === 'setRadioVisible') {
    page = 'home'; device.hidden = false; field.value = ''; message(''); applyState(event.data);
  } else if (event.action === 'updateRadio') applyState(event.data);
  else if (event.action === 'setRadioHide') { device.hidden = true; page = 'home'; }
  else if (event.action === 'updateTime' || event.action === 'UpdateTime') applyState({time:event.data});
  else if (event.action === 'insideJammer') applyState({insideJammerZone:event.data});
  else if (event.action === 'notify') message(String(event.data?.msg || ''));
  else if (event.action === 'updateRadioTalking' && state.onRadio) {
    if (event.data.radioTalking) speakers.set(event.data.radioId, !!event.data.isLocal);
    else speakers.delete(event.data.radioId);
    render();
  } else if (event.action === 'updateRadioList') {
    for (const id of speakers.keys()) if (!Object.hasOwn(event.data || {}, id)) speakers.delete(id);
    render();
  }
  // No player names or member list are rendered.
});
$('.channel-form').addEventListener('submit', async event => {
  event.preventDefault();
  if (state.onRadio) {message(''); await perform('leave'); return;}
  const raw = field.value.trim().replace(',', '.');
  const channel = Number(raw);
  if (!/^\d+$/.test(raw) || channel < 1 || channel > state.maxChannel) {
    message(`Skriv en kanal fra 1 til ${state.maxChannel}.`); field.focus(); return;
  }
  if (state.battery <= 0) return;
  message(''); $('.primary').disabled = true;
  try { await nui('join', channel); } catch { message('Kunne ikke koble til. Prøv igjen.'); }
  finally { $('.primary').disabled = false; }
});
$('.settings-link').addEventListener('click', () => { page = 'settings'; render(); });
function back() {
  if (!$('#size-options').hidden) {closeSizes(); return;}
  if (page !== 'home') { page = 'home'; $('#move').checked = false; device.classList.remove('positioning'); render(); }
  else perform('hideUI');
}
$('.radio-home').addEventListener('click', back);
window.addEventListener('keydown', event => { if (event.key === 'Escape' && !device.hidden) {event.preventDefault(); back();} });

// Debounce repeated side-button presses into one game volume update.
function commitVolume() { clearTimeout(volumeTimer); perform('volumeChange', state.volume); }
function setVolume(value) {
  state.volume = clampVolume(value); renderVolume();
  $('.volume-readout').hidden = false; clearTimeout(tipTimer); sound('volume');
  tipTimer = setTimeout(() => { $('.volume-readout').hidden = true; }, 1200);
  clearTimeout(volumeTimer);
  volumeTimer = setTimeout(commitVolume, 160);
}
$('.volume-up').addEventListener('click', () => setVolume(state.volume + 5));
$('.volume-down').addEventListener('click', () => setVolume(state.volume - 5));
device.addEventListener('click', event => { if (event.target.closest('button:not(.side-volume)')) sound('click'); });
$('#clicks').addEventListener('change', event => { state.userData.enableClicks = event.target.checked; perform('enableClicks', event.target.checked); });
function closeSizes(focus = true) { $('#size-options').hidden = true; $('#size').setAttribute('aria-expanded','false'); if(focus) $('#size').focus(); }
function openSizes() { $('#size-options').hidden = false; $('#size').setAttribute('aria-expanded','true'); $('#size-options [aria-selected="true"]')?.focus(); }
$('#size').addEventListener('click', () => $('#size-options').hidden ? openSizes() : closeSizes());
$('#size').addEventListener('keydown', event => {if (['ArrowDown','ArrowUp'].includes(event.key)) {event.preventDefault(); openSizes();}});
app.querySelectorAll('[data-size]').forEach((option, index, options) => {
  option.addEventListener('click', () => {state.userData.radioSizeMultiplier = Number(option.dataset.size); render(); closeSizes(); perform('updateRadioSize', {radio:state.userData.radioSizeMultiplier, overlay:state.userData.overlaySizeMultiplier || 50});});
  option.addEventListener('keydown', event => {
    if (['ArrowDown','ArrowUp','Home','End'].includes(event.key)) {
      event.preventDefault(); const next = event.key === 'Home' ? 0 : event.key === 'End' ? options.length-1 : (index + (event.key === 'ArrowDown' ? 1 : options.length-1)) % options.length; options[next].focus();
    } else if(event.key === 'Tab') closeSizes(false);
  });
});
document.addEventListener('pointerdown', event => {if(!event.target.closest('.size-setting')) closeSizes(false);});
if (preview) window.addEventListener('message', event => {
  if(event.origin !== location.origin || event.source !== parent || event.data.type !== 'preview-talk') return;
  if(!state.onRadio || state.battery <= 0) {if(event.data.active) message('Koble til en kanal først.'); return;}
  if(event.data.active) speakers.set('preview',true); else speakers.delete('preview');
  sound(event.data.active ? 'talk-on' : 'talk-off'); render();
});
$('#move').addEventListener('change', event => device.classList.toggle('positioning', event.target.checked));
if (preview) { $('#move').disabled = true; $('#move').title = 'Plasseringen kan endres inne i spillet.'; }
device.addEventListener('pointerdown', event => {
  if (event.target !== device || !$('#move').checked || preview || event.button !== 0) return;
  device.setPointerCapture(event.pointerId);
  positionDrag = {id:event.pointerId, x:event.clientX, y:event.clientY, right:parseFloat(device.style.right), bottom:parseFloat(device.style.bottom)};
});
device.addEventListener('pointermove', event => {
  if (positionDrag?.id !== event.pointerId) return;
  const coords = {x:Math.max(0, Math.min(innerWidth-326, positionDrag.right+positionDrag.x-event.clientX)), y:Math.max(0, Math.min(innerHeight-660, positionDrag.bottom+positionDrag.y-event.clientY))};
  state.userData.radio = {coords}; device.style.right = `${coords.x}px`; device.style.bottom = `${coords.y}px`;
});
function endPositionDrag(event) { if(positionDrag?.id !== event.pointerId)return; positionDrag=null; perform('updateRadioPosition',state.userData.radio.coords); }
device.addEventListener('pointerup', endPositionDrag);
device.addEventListener('pointercancel', endPositionDrag);
