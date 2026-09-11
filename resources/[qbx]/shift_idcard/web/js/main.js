import { fetchNui } from './fetchNui.js';
import config from './config.js';

const getElementById = (id) => document.getElementById(id);
const setVisibility = (visibility) => getElementById('um-idcard').style.visibility = visibility;

const escapeHtml = (value) => String(value ?? '').replace(/[&<>"']/g, (char) => ({
  '&': '&amp;',
  '<': '&lt;',
  '>': '&gt;',
  '"': '&quot;',
  "'": '&#039;',
}[char]));

const setBadgeVisibility = (badge) => {
  const badgeElement = getElementById('badge');
  if (!badge || badge === 'none') {
    badgeElement.style.display = 'none';
    return;
  }

  getElementById('badgeimg').src = `badges/${badge.img}.png`;
  getElementById('badgegrade').textContent = badge.grade;
  badgeElement.style.display = 'flex';
};

let closeTimer;
let externalCloseKey;
const closeFunction = () => {
  clearTimeout(closeTimer);
  externalCloseKey = null;
  getElementById('document-content').replaceChildren();
  getElementById('um-idcard').classList.remove('animate__animated', 'animate__fadeInLeft', 'animate__faster');
  setVisibility('hidden');
  setBadgeVisibility('none');
  fetchNui('closeIdCard');
};

const field = (label, value) => `
  <div class="field">
    <span>${escapeHtml(label)}</span>
    <strong>${escapeHtml(value)}</strong>
  </div>
`;

const renderIdCard = (data) => `
  <div class="nor-card id-layout">
    <div class="security-lines"></div>
    <header>
      <div class="no-box">NO</div>
      <div class="id-title">
        <b>NORGE NOREG NORGA</b>
        <span>NORWAY</span>
      </div>
      <div class="id-type">
        <div class="id-card-symbol" aria-hidden="true"></div>
        <b>ID-KORT</b>
        <span>IDENTITY CARD</span>
      </div>
    </header>
    <main>
      <div class="id-photo-wrap">
        <img class="portrait large" src="${escapeHtml(data.mugShot)}">
      </div>
      <section class="id-fields">
        ${field('Etternavn - Etternamn - Sohkanamma / Surname', data.lastname)}
        ${field('Fornavn - Førenamn - Ovdánamma / Given names', data.firstname)}
        ${field('Kjønn - Sohkabealli / Sex', data.sex)}
        ${field('Fødselsdato - Riegádanáigi / Date of birth', data.birthdate)}
        ${field('Dokumentnr. - Dokumeantanr. / Document No.', data.documentNumber || data.documentNo)}
        ${field('Kortet går ut - Manjimus dohkkenbeaivi / Date of expiry', data.expires)}
        <div class="signature-block">
          ${field('Navnetrekk - Namnetrekk - Vuolláičálus / Signature', '')}
          <span class="signature">${escapeHtml(`${data.firstname || ''} ${data.lastname || ''}`)}</span>
        </div>
      </section>
      <section class="id-side">
        <img class="portrait small" src="${escapeHtml(data.mugShot)}">
        ${field('Høyde - Høgd / Height', `${data.height || ''} CM`)}
        ${field('Nasjonalitet - Riikkavulosvuoh̆ta / Nationality', data.nationality || 'Norwegian')}
      </section>
    </main>
  </div>
`;

const renderDriverLicense = (data) => `
  <div class="nor-card license-layout">
    <div class="license-pattern"></div>
    <header>
      <div class="country-mark">N</div>
      <div class="license-title">
        <b>F&Oslash;RERKORT F&Oslash;RARKORT</b>
      </div>
      <span class="license-country">NORGE<br>NOREG</span>
    </header>
    <main>
      <div class="license-photo-wrap">
        <img class="portrait license-photo" src="${escapeHtml(data.mugShot)}">
      </div>
      <section class="license-fields">
        ${field('1.', data.lastname)}
        ${field('2.', data.firstname)}
        ${field('3.', `${data.birthdate || ''} -`)}
        <div class="split">
          ${field('4a.', data.issued)}
          ${field('4c.', data.authority || 'Statens vegvesen')}
        </div>
        <div class="split">
          ${field('4b.', data.expires)}
          ${field('4d.', data.citizenid)}
        </div>
        ${field('5.', data.documentNumber || data.documentNo)}
        <div class="license-sign-row">
          <b>7.</b>
          <span class="signature">${escapeHtml(`${data.firstname || ''} ${data.lastname || ''}`)}</span>
        </div>
      </section>
      <div class="license-chip" aria-hidden="true">
        <span>${escapeHtml(`${data.documentNumber || data.documentNo || ''}`.slice(0, 8))}</span>
      </div>
    </main>
    <div class="license-classes">9.&nbsp;&nbsp;${escapeHtml(data.classes || data.type || 'A BE DE S T')}</div>
    <div class="license-model">E&Oslash;S-modell</div>
    <footer class="license-languages">
      DRIVING LICENCE &bull; PERMIS DE CONDUIRE &bull; F&Uuml;HRERSCHEIN &bull; K&Ouml;RKORT &bull; AJOKORTTI &bull; K&Oslash;REKORT &bull; PRAWO JAZDY &bull; LICENZJA TAS-SEWQAN &bull; PERMISO DE CONDUCCI&Oacute;N &bull; VOZA&#268;KA DOZVOLA
    </footer>
  </div>
`;

const renderTemporaryPermit = (data) => `
  <div class="temporary-paper">
    <img class="paper-logo-img" src="vegvesen-logo.svg" alt="Statens vegvesen">
    <h1>Midlertidig f&oslash;rerbevis</h1>
    <div class="paper-grid">
      <section>
        <p><b>1.</b> ${escapeHtml(data.lastname)}</p>
        <p><b>2.</b> ${escapeHtml(data.firstname)}</p>
        <p><b>3.</b> ${escapeHtml(data.birthdate)}</p>
        <p><b>5.</b> ${escapeHtml(data.documentNumber || data.documentNo)}</p>
        <p><b>9.</b> ${escapeHtml(data.classes || 'B')}</p>
      </section>
      <section>
        <div class="permit-row"><b>9.</b><b>10.</b><b>11.</b><b>12.</b></div>
        <div class="permit-row"><span>B</span><span>${escapeHtml(data.validFrom)}</span><span>${escapeHtml(data.validTo)}</span><span></span></div>
      </section>
      <section class="wide"><b>12.</b></section>
      <section>
        <b>Arsak:</b>
        <p>${escapeHtml(data.reason || 'Nytt forerkort er under produksjon')}</p>
      </section>
      <section>
        <b>Gyldig til og med:</b>
        <p>${escapeHtml(data.validTo)}</p>
      </section>
      <section class="stamp">
        <p>Dette dokumentet er utstedt i Statens vegvesens selvbetjeningslosning og inneholder derfor ikke offentlig stempel og underskrift.</p>
        <small>Statens vegvesen ${escapeHtml(data.validFrom)}</small>
      </section>
    </div>
    <footer>Midlertidig f&oslash;rerbevis er bare gyldig sammen med legitimasjon med bilde. Gjelder bare for kjoring i Norge.</footer>
  </div>
`;

const renderFallbackCard = (playerData, license) => `
  <div class="nor-card id-layout fallback-card">
    <header><b>${escapeHtml(license.header || playerData.cardtype)}</b></header>
    <main>
      <img class="portrait large" src="${escapeHtml(playerData.mugShot)}">
      <section>
        ${field('Etternavn', playerData.lastname)}
        ${field('Fornavn', playerData.firstname)}
        ${field('Fødselsdato', playerData.birthdate)}
        ${field('Kjønn', playerData.sex)}
        ${field('Nasjonalitet', playerData.nationality)}
      </section>
    </main>
  </div>
`;

const openIdCard = (playerData) => {
  clearTimeout(closeTimer);
  externalCloseKey = null;
  const license = config.licenses[playerData.cardtype] || {};
  const wrapper = getElementById('um-idcard');
  const content = getElementById('document-content');

  wrapper.className = `anim document-${playerData.cardtype}`;
  wrapper.style.backgroundImage = license.backgroundImage ? `url(${license.backgroundImage})` : 'none';
  wrapper.style.backgroundColor = license.background || '#f3f3f3';

  if (playerData.cardtype === 'id_card') {
    content.innerHTML = renderIdCard(playerData);
  } else if (playerData.cardtype === 'driver_license') {
    content.innerHTML = renderDriverLicense(playerData);
  } else if (playerData.cardtype === 'temporary_driver_permit') {
    content.innerHTML = renderTemporaryPermit(playerData);
  } else {
    content.innerHTML = renderFallbackCard(playerData, license);
  }

  wrapper.classList.add('animate__animated', 'animate__fadeInLeft', 'animate__faster');
  setBadgeVisibility(playerData.badge);
  setVisibility('visible');
  autoClose();
};

const autoClose = () => {
  if (!config.idCardSettings.autoClose.status) return;
  closeTimer = setTimeout(closeFunction, config.idCardSettings.autoClose.time);
};

window.addEventListener('message', (event) => {
  const { type, playerData, configData } = event.data || {};
  const currentFrame = getElementById('document-content').querySelector('iframe');
  if (type === 'externalClose' && currentFrame && event.source === currentFrame.contentWindow) {
    closeFunction(); return;
  }
  if (type === 'forceClose') { closeFunction(); return; }
  if (type === 'externalDocument') {
    clearTimeout(closeTimer);
    const payload = event.data.document;
    externalCloseKey = payload.closeKey || 'Backspace';
    const wrapper = getElementById('um-idcard');
    wrapper.className = 'anim document-external animate__animated animate__fadeInLeft animate__faster';
    wrapper.style.backgroundImage = 'none';
    setBadgeVisibility('none');
    const frame = document.createElement('iframe');
    frame.title = payload.action === 'showCertificate' ? 'Tjenestebevis' : 'Adgangskort';
    frame.src = 'https://cfx-nui-shift_accesscard/web/index.html?embedded=1';
    frame.addEventListener('load', () => {
      frame.contentWindow.postMessage(payload, 'https://cfx-nui-shift_accesscard');
      frame.focus();
    }, {once:true});
    getElementById('document-content').replaceChildren(frame);
    setVisibility('visible');
    if (payload.autoCloseMs > 0) closeTimer = setTimeout(closeFunction, payload.autoCloseMs);
    return;
  }
  if (type === 'playerData') {
    openIdCard(playerData);
  } else if (type === 'configData') {
    Object.assign(config, configData);
  }
});

document.addEventListener('keydown', (e) => {
  if (e.key !== (externalCloseKey || config.idCardSettings.closeKey) && e.key !== 'Escape') return;
  closeFunction();
});
