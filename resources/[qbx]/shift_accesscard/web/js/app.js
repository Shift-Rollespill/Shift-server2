const embedded = new URLSearchParams(location.search).get('embedded') === '1';
if (embedded) document.body.classList.add('embedded');
const overlay = document.getElementById('overlay');
const cardEl = document.getElementById('card');
const hospitalCardEl = document.getElementById('hospital-card');
const certEl = document.getElementById('cert');
const voidLabel = { inactive: 'DEAKTIVERT', expired: 'UTLØPT' };

let currentCloseKey = 'Backspace';

function resourceName() {
    return (window.GetParentResourceName && window.GetParentResourceName()) || 'shift_accesscard';
}

function closeOverlay() {
    overlay.classList.add('hidden');
    certEl.classList.remove('flipped');

    if (embedded) { window.parent.postMessage({type:'externalClose'}, 'https://cfx-nui-shift_idcard'); return; }
    fetch(`https://${resourceName()}/closeCard`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({}),
    }).catch(() => {});
}

function showCard(card, closeKey) {
    currentCloseKey = closeKey || 'Backspace';
    overlay.dataset.mode = 'card';

    const cardStyle = card.cardStyle === 'hospital' ? 'hospital' : 'standard';
    overlay.dataset.cardStyle = cardStyle;

    if (cardStyle === 'hospital') {
        showHospitalCard(card);
    } else {
        showStandardCard(card);
    }

    document.getElementById('hint-key').textContent = currentCloseKey;

    overlay.classList.remove('hidden');
}

function showStandardCard(card) {
    cardEl.dataset.department = card.department || 'police';
    cardEl.dataset.status = card.status || 'active';

    if (card.departmentColor) {
        cardEl.style.setProperty('--accent', card.departmentColor);
    } else {
        cardEl.style.removeProperty('--accent');
    }

    document.getElementById('agency-logo').src = card.departmentLogo || 'img/politiet-logo.svg';
    document.getElementById('force-name').textContent = (card.departmentLabel || card.department || '').toUpperCase();
    document.getElementById('unit-label').textContent = card.unitLabel || card.rankLabel || '-';

    document.getElementById('card-photo').src = card.photoUrl || '';
    document.querySelector('#void-stamp span').textContent = voidLabel[card.status] || 'UGYLDIG';

    document.getElementById('card-lastname').textContent = card.lastName || '-';
    document.getElementById('card-firstname').textContent = card.firstName || '-';
    document.getElementById('card-level').textContent = card.accessLevel != null ? `Tilgangsnivå ${card.accessLevel}` : '';

    document.getElementById('card-issued').textContent = `Utstedt: ${card.issuedAt || '-'}${card.expiresAt ? ` | Gyldig til: ${card.expiresAt}` : ''}`;
    document.getElementById('card-serial').textContent = card.serial || '-';
}

// Sykehus-ID-badge (na kun ambulanse, se cardStyle i config/shared.lua). Egen funksjon fremfor
// a gjenbruke #card sine felt-id-er, siden layouten (bilde OVER navn, kort avdelingskode i
// stedet for et enhets-band, bla bunnlinje med org-navn) er strukturelt forskjellig, ikke bare
// omfarget.
function showHospitalCard(card) {
    hospitalCardEl.dataset.status = card.status || 'active';

    document.getElementById('hc-valid-date').textContent = card.expiresAt || 'Ikke tidsbegrenset';

    const photoWrap = document.getElementById('hc-photo-wrap');
    const hasPhoto = !!card.photoUrl;
    photoWrap.classList.toggle('has-photo', hasPhoto);
    document.getElementById('hc-photo').src = card.photoUrl || '';

    document.getElementById('hc-firstname').textContent = card.firstName || '-';
    document.getElementById('hc-lastname').textContent = card.lastName || '-';
    document.getElementById('hc-department').textContent = card.departmentShortLabel || card.departmentLabel || card.department || '-';

    // Linje 1 er fast tekst fra config (f.eks. "Prehospital Klinikk" - samme for alle kort i
    // etaten). Linje 2 er IKKE lenger config-styrt - den viser kortets faktiske tildelte
    // Avdeling (unitLabel), akkurat som politiets Kripos/Patrulje-visning.
    const subLines = Array.isArray(card.cardSubLines) ? card.cardSubLines : [];
    document.getElementById('hc-subline-1').textContent = subLines[0] || '';
    document.getElementById('hc-subline-2').textContent = card.unitLabel || '';

    const footerLogo = document.getElementById('hc-footer-logo');
    footerLogo.src = card.cardFooterLogo || 'img/oslo-universitetssykehus-logo.png';
    footerLogo.alt = card.cardFooterOrg || '';

    document.querySelector('#hc-void-stamp span').textContent = voidLabel[card.status] || 'UGYLDIG';
}

function showCertificate(cert, closeKey) {
    currentCloseKey = closeKey || 'Backspace';
    overlay.dataset.mode = 'certificate';
    certEl.classList.remove('flipped');

    certEl.dataset.department = cert.department || 'police';

    if (cert.departmentColor) {
        certEl.style.setProperty('--accent', cert.departmentColor);
    } else {
        certEl.style.removeProperty('--accent');
    }

    const forceLabel = (cert.departmentLabel || cert.department || '').toUpperCase();
    const birthYear = cert.birthdate && cert.birthdate.match(/\d{4}/);

    document.getElementById('cert-emblem').src = 'img/riksvapen.svg';
    document.getElementById('cert-photo').src = cert.photoUrl || '';
    document.getElementById('cert-badge-number').textContent = cert.serviceNumber || '-';
    document.getElementById('cert-force').textContent = forceLabel;

    document.getElementById('cert-lastname').textContent = cert.lastName || '-';
    document.getElementById('cert-firstname').textContent = cert.firstName || '-';
    document.getElementById('cert-birthdate').textContent = birthYear ? birthYear[0] : 'Ukjent';
    document.getElementById('cert-expires').textContent = cert.expiresAt || 'Ikke tidsbegrenset';
    document.getElementById('cert-back-force').textContent = forceLabel;
    document.getElementById('cert-back-serial').textContent = cert.serial || '-';

    document.getElementById('hint-key').textContent = currentCloseKey;

    overlay.classList.remove('hidden');
}

window.addEventListener('message', (event) => {
    const data = event.data;
    if (!data || !data.action) return;

    if (data.action === 'show') {
        showCard(data.card, data.closeKey);
    } else if (data.action === 'showCertificate') {
        showCertificate(data.certificate, data.closeKey);
    } else if (data.action === 'close') {
        overlay.classList.add('hidden');
        certEl.classList.remove('flipped');
    }
});

window.addEventListener('keydown', (event) => {
    if (overlay.classList.contains('hidden')) return;
    if ((event.key === 'Enter' || event.key === ' ') && overlay.dataset.mode === 'certificate') {
        event.preventDefault(); certEl.classList.toggle('flipped'); return;
    }
    if (event.key === currentCloseKey || event.key === 'Escape') {
        closeOverlay();
    }
});
