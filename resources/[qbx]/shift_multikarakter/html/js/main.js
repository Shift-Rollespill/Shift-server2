(function () {
    'use strict';

    const resourceName = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'shift_multikarakter';
    const inGame = !!window.invokeNative || location.protocol === 'https:';

    async function fetchNui(name, data) {
        if (!inGame) return previewNui(name, data);
        try {
            const res = await fetch(`https://${resourceName}/${name}`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                body: JSON.stringify(data || {})
            });
            return await res.json();
        } catch (e) {
            return undefined;
        }
    }

    // ------------------------------------------------------------------
    // Skalering: tegnet for 1920 × 1080, alt følger skjermhøyden.
    // ------------------------------------------------------------------
    function applyScale() {
        document.documentElement.style.setProperty('--s', String(window.innerHeight / 1080));
    }
    window.addEventListener('resize', applyScale);
    applyScale();

    // ------------------------------------------------------------------
    // Data
    // ------------------------------------------------------------------
    const ICONS = {
        person: '<path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>',
        plus: '<line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>',
    };

    const HELP_SECTIONS = [
        {
            title: 'Telefon',
            body: 'Du får en telefon automatisk med det samme du oppretter en karakter. Ingen butikk eller kommando er nødvendig.',
            icon: '<rect x="5" y="2" width="14" height="20"/><line x1="12" y1="18" x2="12.01" y2="18"/>'
        },
        {
            title: 'Førerkort',
            body: 'Du starter med en midlertidig kjøretillatelse. For et ekte førerkort, oppsøk Statens vegvesen og bruk target for å åpne «Trafikkskole». Ta teoriprøven og deretter oppkjøring for klassen du trenger (f.eks. klasse B).',
            icon: '<rect x="2" y="5" width="20" height="14"/><line x1="2" y1="10" x2="22" y2="10"/>'
        },
        {
            title: 'Jobb',
            body: 'De fleste jobber krever at en sjef ansetter deg via bossmenyen på jobbens kontor. Se etter target (øyet) der. Noen jobber, som bussjåfør, kan startes helt på egen hånd uten ansettelse.',
            icon: '<rect x="2" y="7" width="20" height="14"/><path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"/>'
        },
        {
            title: 'Target',
            body: 'Hold musen over noe interaktivt (dører, NPC-er, gjenstander), så dukker det opp valg rundt en ring. Klikk på det du vil gjøre.',
            icon: '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>'
        },
        {
            title: 'Innstillinger',
            body: 'Trykk I for å åpne innstillingsmenyen. Der styrer du HUD-plassering, kompass, kjøretøy-HUD og andre faste visningsvalg.',
            icon: '<line x1="4" y1="21" x2="4" y2="14"/><line x1="4" y1="10" x2="4" y2="3"/><line x1="12" y1="21" x2="12" y2="12"/><line x1="12" y1="8" x2="12" y2="3"/><line x1="20" y1="21" x2="20" y2="16"/><line x1="20" y1="12" x2="20" y2="3"/><line x1="1" y1="14" x2="7" y2="14"/><line x1="9" y1="8" x2="15" y2="8"/><line x1="17" y1="16" x2="23" y2="16"/>'
        },
        {
            title: 'Kommandoer',
            body: '/id viser server-ID-en din. /jobb viser jobben og graden din. /meg [tekst] beskriver hva karakteren din gjør. /fart [km/t] setter fartsbegrenser når du kjører (0 slår den av). /getup reiser deg hvis du sitter eller ligger.',
            icon: '<polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/>'
        },
    ];

    const MONTH_NAMES = ['januar', 'februar', 'mars', 'april', 'mai', 'juni', 'juli', 'august', 'september', 'oktober', 'november', 'desember'];
    const MONTH_SHORT = ['Jan', 'Feb', 'Mar', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Des'];
    const WEEKDAYS = ['Ma', 'Ti', 'On', 'To', 'Fr', 'Lø', 'Sø'];
    const YEAR_MIN = 1900;
    const YEAR_MAX = 2006;

    // Oversatt til norsk fra qbx_core sin data/nationalities.lua (samme
    // rekkefølge). Noen få sjeldne har ingen fast norsk form og er laget etter
    // vanlige norske adjektivmønstre.
    const NATIONALITIES = ['Afghansk', 'Albansk', 'Algerisk', 'Amerikansk', 'Andorransk', 'Angolansk', 'Antiguansk', 'Argentinsk', 'Armensk', 'Arubansk', 'Australsk', 'Østerriksk', 'Aserbajdsjansk', 'Bahamansk', 'Bahrainsk', 'Bangladeshisk', 'Barbadisk', 'Barbudansk', 'Hviterussisk', 'Belgisk', 'Belizisk', 'Beninsk', 'Bermudisk', 'Bhutansk', 'Boliviansk', 'Bosnisk', 'Brasiliansk', 'Britisk', 'Bruneisk', 'Bulgarsk', 'Burkinsk', 'Burmesisk', 'Burundisk', 'Kambodsjansk', 'Kamerunsk', 'Kanadisk', 'Kappverdisk', 'Caymansk', 'Sentralafrikansk', 'Tsjadisk', 'Chilensk', 'Kinesisk', 'Colombiansk', 'Komorisk', 'Kongolesisk', 'Costaricansk', 'Kroatisk', 'Cubansk', 'Curaçaosk', 'Kypriotisk', 'Tsjekkisk', 'Dansk', 'Djiboutisk', 'Dominikansk', 'Nederlandsk', 'Øst-timoresisk', 'Ecuadoriansk', 'Egyptisk', 'Emiratisk', 'Ekvatorialguineansk', 'Eritreisk', 'Estisk', 'Etiopisk', 'Fijiansk', 'Filippinsk', 'Finsk', 'Fransk', 'Gabonsk', 'Gambisk', 'Georgisk', 'Tysk', 'Ghanesisk', 'Gresk', 'Grenadisk', 'Guatemalansk', 'Guinea-Bissausk', 'Guineansk', 'Guyansk', 'Haitisk', 'Hercegovinsk', 'Honduransk', 'Ungarsk', 'Kiribatisk', 'Islandsk', 'Indisk', 'Indonesisk', 'Iransk', 'Irakisk', 'Irsk', 'Israelsk', 'Italiensk', 'Elfenbensk', 'Jamaicansk', 'Japansk', 'Jordansk', 'Kasakhstansk', 'Kenyansk', 'St. Kitts og Nevis-isk', 'Kuwaitisk', 'Kirgisisk', 'Laotisk', 'Latvisk', 'Libanesisk', 'Liberisk', 'Libysk', 'Liechtensteinsk', 'Litauisk', 'Luxembourgsk', 'Makedonsk', 'Madagassisk', 'Malawisk', 'Malaysisk', 'Maldivisk', 'Malisk', 'Maltesisk', 'Marshallesisk', 'Mauritansk', 'Mauritisk', 'Meksikansk', 'Mikronesisk', 'Moldovsk', 'Monegaskisk', 'Mongolsk', 'Montenegrinsk', 'Marokkansk', 'Lesothisk', 'Botswansk', 'Mosambikisk', 'Namibisk', 'Naurisk', 'Nepalsk', 'Newzealandsk', 'Nicaraguansk', 'Nigeriansk', 'Niueisk', 'Vanuatisk', 'Nord-marianisk', 'Nordkoreansk', 'Nordirsk', 'Norsk', 'Omansk', 'Pakistansk', 'Palausk', 'Palestinsk', 'Panamansk', 'Papuansk', 'Paraguayansk', 'Peruansk', 'Polsk', 'Portugisisk', 'Qatarsk', 'Rumensk', 'Russisk', 'Rwandisk', 'St. Lucisk', 'Salvadoransk', 'Samoansk', 'San Marinsk', 'Sao Tomeisk', 'Saudiarabisk', 'Skotsk', 'Senegalesisk', 'Serbisk', 'Seychellisk', 'Sierraleonsk', 'Singaporsk', 'Slovakisk', 'Slovensk', 'Salomonøysk', 'Somalisk', 'Sørafrikansk', 'Sørkoreansk', 'Sørsudansk', 'Spansk', 'Srilankesisk', 'Sudansk', 'Surinamsk', 'Swazisk', 'Svensk', 'Sveitsisk', 'Syrisk', 'Taiwansk', 'Tadsjikisk', 'Tanzaniansk', 'Thailandsk', 'Togolesisk', 'Tongansk', 'Trinidadisk', 'Tunisisk', 'Tyrkisk', 'Turkmensk', 'Tuvaluisk', 'Ugandisk', 'Ukrainsk', 'Uruguayansk', 'Usbekisk', 'Venezuelansk', 'Vietnamesisk', 'Vincentisk', 'Wallisisk', 'Walisisk', 'Jemenittisk', 'Zambisk', 'Zimbabwisk'];

    // ------------------------------------------------------------------
    // Hjelpere
    // ------------------------------------------------------------------
    const $ = (id) => document.getElementById(id);

    function svg(paths, size, stroke) {
        return `<svg width="${size || 20}" height="${size || 20}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${stroke || 2.4}" stroke-linecap="square" stroke-linejoin="miter">${paths}</svg>`;
    }

    function escapeHtml(text) {
        return String(text == null ? '' : text).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    }

    function parseBirthdate(birthdate) {
        if (!birthdate) return null;
        const parts = String(birthdate).split('-').map(Number);
        if (parts.length !== 3 || parts.some((n) => Number.isNaN(n))) return null;
        const [year, month, day] = parts;
        return { year, month, day };
    }

    function calcAge({ year, month, day }) {
        const today = new Date();
        let age = today.getFullYear() - year;
        const hadBirthday = today.getMonth() + 1 > month || (today.getMonth() + 1 === month && today.getDate() >= day);
        if (!hadBirthday) age--;
        return age;
    }

    function formatBirthdate({ year, month, day }) {
        return `${day}. ${MONTH_NAMES[month - 1]} ${year}`;
    }

    function formatMoney(amount) {
        const n = Math.max(0, Math.floor(Number(amount) || 0));
        const grouped = String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
        return currency.position === 'before' ? `${currency.symbol}${grouped}` : `${grouped} ${currency.symbol}`;
    }

    // ------------------------------------------------------------------
    // Elementer
    // ------------------------------------------------------------------
    const app = $('app');
    const spawnVeil = $('spawn-veil');
    const start = $('start');
    const selectView = $('select-view');
    const createView = $('create-view');
    const slotList = $('slot-list');
    const slotCount = $('slot-count');
    const charCard = $('char-card');
    const btnPlay = $('btn-play');
    const btnDelete = $('btn-delete');
    const keystrip = $('keystrip');

    const menuCycleLocation = $('menu-cycle-location');
    const menuHelp = $('menu-help');

    const help = $('help');
    const helpRail = $('help-rail');
    const helpTitle = $('help-title');
    const helpText = $('help-text');

    const setup = $('setup');
    const setupIntro = $('setup-intro');
    const setupBank = $('setup-bank');
    const setupTutorial = $('setup-tutorial');
    const bankCards = $('bank-cards');
    const bankLater = $('bank-later');
    const setupError = $('setup-error');
    const btnSetupBack = $('btn-setup-back');
    const btnSetupNext = $('btn-setup-next');
    const setupNextLabel = $('setup-next-label');

    const bandLayer = $('band-layer');
    const band = $('band');
    const bandAccent = $('band-accent');
    const bandContent = $('band-content');

    const btnCreateBack = $('btn-create-back');
    const btnCreateNext = $('btn-create-next');
    const createError = $('create-error');
    const inputFirstname = $('input-firstname');
    const inputLastname = $('input-lastname');
    const inputNationality = $('input-nationality');
    const nationalitySuggestions = $('nationality-suggestions');
    const genderMale = $('gender-male');
    const genderFemale = $('gender-female');

    // ------------------------------------------------------------------
    // Tilstand
    // ------------------------------------------------------------------
    let characters = [];
    let activeIndex = 0;
    let previewWalkIn = true;
    let view = 'select';            // 'start' | 'select' | 'create' | 'setup'
    let gender = 'male';

    let banks = [];                 // [{ id, label, color, logo, bonus, fee, perks[] }]
    let bankAllowLater = true;
    let currency = { symbol: 'kr', position: 'after' };

    let setupSteps = [];            // ['bank', 'tutorial'] -- det som faktisk vises
    let setupIndex = 0;
    let choice = { bank: null, tutorial: 'view' };
    let setupSending = false;
    let creating = false;
    let startPressed = false;

    let bandMode = null;            // null | 'delete' | 'wait' | 'error'
    let bandActions = {};
    let waitTimer = null;

    // ------------------------------------------------------------------
    // Ikoner til bankfordeler (config: perks[].icon)
    // ------------------------------------------------------------------
    const PERK_ICONS = {
        shirt: '<path d="M8 3l-5 3 2 5 3-1v11h8V10l3 1 2-5-5-3a4 4 0 0 1-8 0z"/>',
        cart: '<circle cx="9" cy="20" r="1.5"/><circle cx="18" cy="20" r="1.5"/><path d="M2 3h3l3 12h11l2-8H7"/>',
        car: '<path d="M3 16v-4l2-5h14l2 5v4"/><rect x="2" y="12" width="20" height="5"/><circle cx="7" cy="18" r="1.6"/><circle cx="17" cy="18" r="1.6"/>',
        scooter: '<circle cx="5" cy="17" r="3"/><circle cx="19" cy="17" r="3"/><path d="M5 17h8l3-9h3"/><path d="M14 8h-3"/>',
        fuel: '<rect x="3" y="3" width="11" height="18"/><line x1="3" y1="10" x2="14" y2="10"/><path d="M14 8l4 3v7a2 2 0 0 0 4 0V9l-3-3"/>',
        medical: '<rect x="3" y="3" width="18" height="18"/><line x1="12" y1="7" x2="12" y2="17"/><line x1="7" y1="12" x2="17" y2="12"/>',
        house: '<path d="M3 11l9-8 9 8"/><path d="M5 9v12h14V9"/><rect x="10" y="14" width="4" height="7"/>',
        transfer: '<polyline points="16 3 20 7 16 11"/><line x1="4" y1="7" x2="20" y2="7"/><polyline points="8 21 4 17 8 13"/><line x1="20" y1="17" x2="4" y2="17"/>',
        percent: '<line x1="19" y1="5" x2="5" y2="19"/><circle cx="6.5" cy="6.5" r="2.5"/><circle cx="17.5" cy="17.5" r="2.5"/>',
        shield: '<path d="M12 2l8 3v6c0 5-3.5 9-8 11-4.5-2-8-6-8-11V5z"/>',
        star: '<polygon points="12 2 15 9 22 9 16.5 14 18.5 21 12 17 5.5 21 7.5 14 2 9 9 9"/>',
        atm: '<rect x="2" y="5" width="20" height="14"/><line x1="2" y1="10" x2="22" y2="10"/><line x1="6" y1="15" x2="10" y2="15"/>',
    };

    // ------------------------------------------------------------------
    // Tastestripe
    // ------------------------------------------------------------------
    const ARROW = (rot) => `<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="4" stroke-linecap="square" style="transform:rotate(${rot}deg)"><polyline points="15 18 9 12 15 6"/></svg>`;
    const KEY_LR = ARROW(0) + ARROW(180);
    // Enter-tasten som ikon (tegnet ↵ i skrifta ble alt for lite).
    const ENTER_ICON = '<svg class="enter-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="square" stroke-linejoin="miter"><polyline points="9 10 4 15 9 20"/><path d="M20 4v7a4 4 0 0 1-4 4H5"/></svg>';
    const KEY_UD = ARROW(90) + ARROW(270);

    function renderKeys(hints) {
        keystrip.innerHTML = hints.map((h, i) =>
            `${i ? '<span class="slash">/</span>' : ''}<span class="hint"><span class="key${h.enter ? ' key-enter' : ''}">${h.key}</span>${escapeHtml(h.text)}</span>`
        ).join('');
    }

    function refreshKeys() {
        if (!help.classList.contains('hidden')) {
            renderKeys([{ key: KEY_LR, text: 'Bytt tema' }, { key: 'ESC', text: 'Lukk' }]);
            return;
        }
        if (view === 'select') {
            const slot = activeSlot();
            const hints = [{ key: KEY_UD, text: 'Velg' }];
            hints.push({ key: ENTER_ICON, enter: true, text: slot && slot.exists ? 'Spill' : 'Ny karakter' });
            if (slot && slot.exists) hints.push({ key: 'DEL', text: 'Slett' });
            hints.push({ key: 'H', text: 'Hjelp' });
            renderKeys(hints);
        } else if (view === 'create') {
            const hints = [{ key: 'TAB', text: 'Neste felt' }, { key: ENTER_ICON, enter: true, text: 'Opprett' }];
            if (hasCharacters()) hints.push({ key: 'ESC', text: 'Tilbake' });
            renderKeys(hints);
        } else if (view === 'setup') {
            const hints = [
                { key: KEY_LR, text: 'Velg' },
                { key: ENTER_ICON, enter: true, text: isLastSetupStep() ? 'Fullfør' : 'Neste' },
            ];
            if (setupIndex > 0) hints.push({ key: 'ESC', text: 'Tilbake' });
            renderKeys(hints);
        } else {
            keystrip.innerHTML = '';
        }
    }

    // ------------------------------------------------------------------
    // Hjelp
    // ------------------------------------------------------------------
    let activeHelpIndex = 0;

    HELP_SECTIONS.forEach((section, i) => {
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.title = section.title;
        btn.innerHTML = svg(section.icon, 22, 2);
        btn.addEventListener('click', () => selectHelpSection(i));
        helpRail.appendChild(btn);
    });

    function selectHelpSection(i) {
        activeHelpIndex = (i + HELP_SECTIONS.length) % HELP_SECTIONS.length;
        [...helpRail.children].forEach((el, idx) => el.classList.toggle('active', idx === activeHelpIndex));
        helpTitle.textContent = HELP_SECTIONS[activeHelpIndex].title;
        helpText.textContent = HELP_SECTIONS[activeHelpIndex].body;
    }
    selectHelpSection(0);

    function openHelp() {
        help.classList.remove('hidden');
        menuHelp.classList.add('active');
        refreshKeys();
    }

    function closeHelp() {
        help.classList.add('hidden');
        menuHelp.classList.remove('active');
        refreshKeys();
    }

    menuHelp.addEventListener('click', () => (help.classList.contains('hidden') ? openHelp() : closeHelp()));
    $('help-close').addEventListener('click', closeHelp);
    menuCycleLocation.addEventListener('click', () => fetchNui('cycleLocation', {}));

    // ------------------------------------------------------------------
    // Bånd-dialog (slett / venter / feil)
    // ------------------------------------------------------------------
    function openBand(mode, html, opts) {
        opts = opts || {};
        clearTimeout(waitTimer);
        bandMode = mode;
        bandActions = opts.actions || {};
        band.classList.toggle('wait', mode === 'wait');
        bandAccent.classList.toggle('danger', !!opts.danger);
        bandContent.className = 'band-content' + (mode === 'wait' ? ' wait-content' : '');
        bandContent.innerHTML = html;
        // Start animasjonen på nytt hver gang båndet åpnes.
        bandLayer.classList.add('hidden');
        void bandLayer.offsetWidth;
        bandLayer.classList.remove('hidden');

        bandContent.querySelectorAll('[data-band]').forEach((btn) => {
            btn.addEventListener('click', () => {
                const fn = bandActions[btn.dataset.band];
                if (fn) fn();
            });
        });
    }

    function closeBand() {
        clearTimeout(waitTimer);
        bandMode = null;
        bandActions = {};
        bandLayer.classList.add('hidden');
    }

    function bandButtons(primaryKey, primaryLabel, secondaryKey, secondaryLabel) {
        return `<div class="band-buttons">
            <button type="button" class="primary" data-band="primary"><span class="key dark${primaryKey === ENTER_ICON ? ' key-enter' : ''}">${primaryKey}</span>${escapeHtml(primaryLabel)}</button>
            ${secondaryLabel ? `<button type="button" class="secondary" data-band="secondary"><span class="key">${secondaryKey}</span>${escapeHtml(secondaryLabel)}</button>` : ''}
        </div>`;
    }

    // DESIGN.md: ventevisningen vises bare når det tar lengre tid enn normalt.
    function showWaitAfterDelay(title) {
        clearTimeout(waitTimer);
        waitTimer = setTimeout(() => {
            openBand('wait', `<h2>${escapeHtml(title)}</h2>
                <svg class="spinner" viewBox="0 0 64 64"><circle cx="32" cy="32" r="26" fill="none" stroke="rgba(255,255,255,0.15)" stroke-width="5"/><path d="M32 6 A26 26 0 0 1 58 32" fill="none" stroke="#00b4d8" stroke-width="5"/></svg>`);
        }, 600);
    }

    // ------------------------------------------------------------------
    // Karaktervalg
    // ------------------------------------------------------------------
    function activeSlot() {
        return characters[activeIndex];
    }

    function hasCharacters() {
        return characters.some((c) => c.exists);
    }

    function visibleSlotIndexes() {
        const firstEmpty = characters.findIndex((c) => !c.exists);
        const out = [];
        characters.forEach((c, i) => { if (c.exists || i === firstEmpty) out.push(i); });
        return out;
    }

    function renderSlots() {
        slotList.innerHTML = '';
        const used = characters.filter((c) => c.exists).length;
        slotCount.textContent = `${used} av ${characters.length} plasser`;

        visibleSlotIndexes().forEach((i) => {
            const slot = characters[i];
            const row = document.createElement('button');
            row.type = 'button';
            row.className = 'row' + (slot.exists ? '' : ' empty') + (i === activeIndex ? ' marked' : '');
            if (slot.exists) {
                row.innerHTML = `<span class="edge"></span>
                    <span class="row-icon">${svg(ICONS.person, 20)}</span>
                    <span class="label">${escapeHtml(slot.firstname)} ${escapeHtml(slot.lastname)}</span>
                    <span class="row-value">${escapeHtml(slot.job || 'Ingen jobb')}</span>`;
            } else {
                row.innerHTML = `<span class="edge"></span>
                    <span class="row-icon">${svg(ICONS.plus, 20, 3)}</span>
                    <span class="label">Ny karakter</span>
                    <span class="row-value">Ledig plass</span>`;
            }
            row.addEventListener('click', () => {
                if (slot.exists) selectSlot(i);
                else { selectSlot(i, true); startCreate(); }
            });
            slotList.appendChild(row);
        });
    }

    function renderCard() {
        const slot = activeSlot();
        if (!slot || !slot.exists) {
            charCard.classList.add('hidden');
            btnDelete.classList.add('hidden');
            btnPlay.lastElementChild.textContent = 'Ny karakter';
            return;
        }

        $('card-citizen').textContent = `Plass ${activeIndex + 1}`;
        $('card-name').textContent = `${slot.firstname} ${slot.lastname}`;
        $('card-job').textContent = slot.job || 'Ingen jobb';
        const parsed = parseBirthdate(slot.birthdate);
        $('card-birth').textContent = parsed ? formatBirthdate(parsed) : 'Ukjent';
        $('card-age').textContent = parsed ? `${calcAge(parsed)} år` : '–';

        btnDelete.classList.remove('hidden');
        btnPlay.lastElementChild.textContent = 'Spill';

        // Kortet spilles inn på nytt ved hvert bytte.
        charCard.classList.remove('hidden');
        charCard.style.animation = 'none';
        void charCard.offsetWidth;
        charCard.style.animation = '';
    }

    function selectSlot(i, silent) {
        activeIndex = i;
        const slot = activeSlot();
        renderSlots();
        refreshKeys();

        if (!slot || !slot.exists) {
            renderCard();
            return;
        }
        if (silent) return;

        // Gå-inn: navnet kan vises mens karakteren går inn. Ellers venter vi
        // til karakteren faktisk står der, så kortet ikke kommer før kroppen.
        if (previewWalkIn) {
            renderCard();
            fetchNui('previewCharacter', { citizenid: slot.citizenid });
        } else {
            charCard.classList.add('hidden');
            fetchNui('previewCharacter', { citizenid: slot.citizenid }).then(() => {
                if (activeSlot() === slot) renderCard();
            });
        }
    }

    function moveSlot(delta) {
        const list = visibleSlotIndexes();
        if (list.length === 0) return;
        let pos = list.indexOf(activeIndex);
        pos = pos === -1 ? 0 : (pos + delta + list.length) % list.length;
        selectSlot(list[pos]);
    }

    function playActive() {
        const slot = activeSlot();
        if (!slot) return;
        if (!slot.exists) {
            startCreate();
            return;
        }
        // Skjul med en gang: innlastingen på serveren tar et øyeblikk.
        app.classList.add('hidden');
        fetchNui('playCharacter', { citizenid: slot.citizenid });
    }

    function askDelete() {
        const slot = activeSlot();
        if (!slot || !slot.exists) return;
        openBand('delete', `<h2>Slette karakteren?</h2>
            <p>${escapeHtml(slot.firstname)} ${escapeHtml(slot.lastname)} blir slettet for godt. Dette kan ikke angres.</p>
            ${bandButtons(ENTER_ICON, 'Slett', 'ESC', 'Avbryt')}`, {
            danger: true,
            actions: {
                primary: () => {
                    closeBand();
                    fetchNui('deleteCharacter', { citizenid: slot.citizenid });
                },
                secondary: closeBand,
            },
        });
    }

    btnPlay.addEventListener('click', playActive);
    btnDelete.addEventListener('click', askDelete);

    // ------------------------------------------------------------------
    // Visninger
    // ------------------------------------------------------------------
    function setMode(mode) {
        app.dataset.mode = mode; // styrer hvilke lag som vises (se style.css)
    }

    function showSelect() {
        view = 'select';
        setMode('menu');
        closeCalendar();
        start.classList.add('hidden');
        setup.classList.add('hidden');
        createView.classList.add('hidden');
        selectView.classList.remove('hidden');
        renderSlots();
        renderCard();
        refreshKeys();
    }

    function resetCreateForm() {
        inputFirstname.value = '';
        inputLastname.value = '';
        inputNationality.value = '';
        $('input-birthdate').value = '';
        setBirthdate('');
        nationalitySelected = false;
        refreshValidation();
    }

    function startCreate() {
        resetCreateForm();
        showCreate(true);
    }

    function showCreate(freshPreview) {
        view = 'create';
        setMode('menu');
        start.classList.add('hidden');
        setup.classList.add('hidden');
        selectView.classList.add('hidden');
        createView.classList.remove('hidden');
        createError.classList.add('hidden');
        btnCreateBack.classList.toggle('hidden', !hasCharacters());

        if (freshPreview) {
            // Alltid en ny start på mann-modellen, uansett hva som ble vist før.
            gender = 'male';
            genderMale.classList.add('active');
            genderFemale.classList.remove('active');
            fetchNui('previewGender', { gender: 'male' });
        }
        nationalitySuggestions.classList.add('hidden');
        refreshKeys();
        setTimeout(() => { if (view === 'create' && !inputFirstname.value) inputFirstname.focus(); }, 50);
    }

    btnCreateBack.addEventListener('click', () => {
        if (hasCharacters()) {
            const firstExisting = characters.findIndex((c) => c.exists);
            showSelect();
            if (!activeSlot() || !activeSlot().exists) selectSlot(firstExisting);
            else selectSlot(activeIndex);
        }
    });

    // Etter startskjermen: karaktervalget, eller rett til «ny karakter».
    function showMenu() {
        if (hasCharacters()) showSelect();
        else startCreate();
    }

    // ------------------------------------------------------------------
    // Startskjerm
    // ------------------------------------------------------------------
    function showStart(cfg) {
        view = 'start';
        setMode('start');
        startPressed = false;
        const title = String(cfg.title || 'Shift Rollespill').trim();
        const words = title.split(/\s+/);
        // Første ord hvitt, resten tonet ned, som et ordmerke i tekst.
        $('start-title').innerHTML = `<span class="w1">${escapeHtml(words[0])}</span>` +
            (words.length > 1 ? `<span class="gap"></span><span class="w2">${escapeHtml(words.slice(1).join(' '))}</span>` : '');
        const tag = $('start-tag');
        tag.textContent = cfg.tagline || '';
        tag.classList.toggle('hidden', !cfg.tagline);
        const version = $('start-version');
        version.textContent = cfg.version || '';
        version.classList.toggle('hidden', !cfg.version);
        // Stil: 'center' (standard), 'left' eller 'band' (Config.StartScreen.Style).
        start.dataset.style = ['center', 'left', 'band'].includes(cfg.style) ? cfg.style : 'center';
        selectView.classList.add('hidden');
        createView.classList.add('hidden');
        setup.classList.add('hidden');
        start.classList.remove('hidden');
        refreshKeys();
    }

    async function pressStart() {
        if (startPressed) return;
        startPressed = true;
        start.classList.add('leaving');
        await fetchNui('startPressed', {});
        start.classList.remove('leaving');
        showMenu();
    }

    $('start-bar').addEventListener('click', pressStart);

    // ------------------------------------------------------------------
    // Fødselsdato: dd.mm.åååå + kalender
    // ------------------------------------------------------------------
    const dateFieldRoot = $('date-field-root');
    const inputBirthdate = $('input-birthdate');
    const dateIconBtn = $('date-icon-btn');
    const calendarEl = $('calendar-picker');

    let birthdateIso = '';
    let calendarOpen = false;
    let calendarView = 'days';
    let cursorYear = YEAR_MAX - 25;
    let cursorMonth = 0;

    function daysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate();
    }

    function firstWeekdayMonIndexed(year, month) {
        return (new Date(year, month, 1).getDay() + 6) % 7;
    }

    function isoToDisplay(iso) {
        const m = iso.match(/^(\d{4})-(\d{2})-(\d{2})$/);
        return m ? `${m[3]}.${m[2]}.${m[1]}` : '';
    }

    function formatDigitsAsDisplay(digits) {
        return [digits.slice(0, 2), digits.slice(2, 4), digits.slice(4, 8)].filter(Boolean).join('.');
    }

    function parseDisplayToIso(display) {
        const digits = display.replace(/\D/g, '');
        if (digits.length !== 8) return null;
        const day = Number(digits.slice(0, 2));
        const month = Number(digits.slice(2, 4));
        const year = Number(digits.slice(4, 8));
        if (month < 1 || month > 12) return null;
        if (year < YEAR_MIN || year > YEAR_MAX) return null;
        if (day < 1 || day > new Date(year, month, 0).getDate()) return null;
        return `${String(year).padStart(4, '0')}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
    }

    function setBirthdate(iso) {
        birthdateIso = iso || '';
        updateCheck('check-birthdate', birthdateIso !== '');
    }

    inputBirthdate.addEventListener('input', () => {
        const digits = inputBirthdate.value.replace(/\D/g, '').slice(0, 8);
        inputBirthdate.value = formatDigitsAsDisplay(digits);
        setBirthdate(parseDisplayToIso(inputBirthdate.value));
    });
    dateIconBtn.addEventListener('click', () => (calendarOpen ? closeCalendar() : openCalendar()));

    document.addEventListener('mousedown', (e) => {
        if (calendarOpen && !dateFieldRoot.contains(e.target)) closeCalendar();
    });

    function openCalendar() {
        if (birthdateIso) {
            cursorYear = Number(birthdateIso.slice(0, 4));
            cursorMonth = Number(birthdateIso.slice(5, 7)) - 1;
        }
        calendarView = 'days';
        calendarOpen = true;
        calendarEl.classList.remove('hidden');
        renderCalendar();
    }

    function closeCalendar() {
        calendarOpen = false;
        calendarEl.classList.add('hidden');
    }

    function stepMonth(delta) {
        let m = cursorMonth + delta;
        let y = cursorYear;
        if (m < 0) { m = 11; y -= 1; }
        if (m > 11) { m = 0; y += 1; }
        if (y < YEAR_MIN || y > YEAR_MAX) return;
        cursorMonth = m;
        cursorYear = y;
        renderCalendar();
    }

    function stepYear(delta) {
        const y = cursorYear + delta;
        if (y < YEAR_MIN || y > YEAR_MAX) return;
        cursorYear = y;
        renderCalendar();
    }

    const CHEV_L = '<polyline points="15 18 9 12 15 6"/>';
    const CHEV_R = '<polyline points="9 18 15 12 9 6"/>';

    function calHeader(title, onTitle, onPrev, onNext) {
        const header = document.createElement('div');
        header.className = 'cal-head';
        if (onPrev) {
            const prev = document.createElement('button');
            prev.type = 'button';
            prev.innerHTML = svg(CHEV_L, 18, 3);
            prev.addEventListener('click', onPrev);
            header.appendChild(prev);
        }
        const t = document.createElement('button');
        t.type = 'button';
        t.className = 'cal-title' + (onTitle ? '' : ' static');
        t.textContent = title;
        if (onTitle) t.addEventListener('click', onTitle);
        header.appendChild(t);
        if (onNext) {
            const next = document.createElement('button');
            next.type = 'button';
            next.innerHTML = svg(CHEV_R, 18, 3);
            next.addEventListener('click', onNext);
            header.appendChild(next);
        }
        return header;
    }

    function renderCalendar() {
        calendarEl.innerHTML = '';
        const selY = birthdateIso ? Number(birthdateIso.slice(0, 4)) : null;
        const selM = birthdateIso ? Number(birthdateIso.slice(5, 7)) - 1 : null;
        const selD = birthdateIso ? Number(birthdateIso.slice(8, 10)) : null;

        if (calendarView === 'days') {
            calendarEl.appendChild(calHeader(
                `${MONTH_NAMES[cursorMonth]} ${cursorYear}`,
                () => { calendarView = 'months'; renderCalendar(); },
                () => stepMonth(-1),
                () => stepMonth(1)
            ));

            const weekdays = document.createElement('div');
            weekdays.className = 'cal-weekdays';
            weekdays.innerHTML = WEEKDAYS.map((d) => `<span>${d}</span>`).join('');
            calendarEl.appendChild(weekdays);

            const grid = document.createElement('div');
            grid.className = 'cal-days';
            const prevMonth = cursorMonth === 0 ? 11 : cursorMonth - 1;
            const prevYear = cursorMonth === 0 ? cursorYear - 1 : cursorYear;
            const nextMonth = cursorMonth === 11 ? 0 : cursorMonth + 1;
            const nextYear = cursorMonth === 11 ? cursorYear + 1 : cursorYear;
            const offset = firstWeekdayMonIndexed(cursorYear, cursorMonth);
            const total = daysInMonth(cursorYear, cursorMonth);
            const prevTotal = daysInMonth(prevYear, prevMonth);

            const cells = [];
            for (let i = 0; i < offset; i++) cells.push({ day: prevTotal - offset + 1 + i, month: prevMonth, year: prevYear, faded: true });
            for (let d = 1; d <= total; d++) cells.push({ day: d, month: cursorMonth, year: cursorYear, faded: false });
            let trailing = 1;
            while (cells.length < 42) cells.push({ day: trailing++, month: nextMonth, year: nextYear, faded: true });

            cells.forEach((cell) => {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'cal-day' + (cell.faded ? ' faded' : '') +
                    (selD === cell.day && selM === cell.month && selY === cell.year ? ' selected' : '');
                btn.textContent = String(cell.day);
                btn.addEventListener('click', () => {
                    if (cell.year < YEAR_MIN || cell.year > YEAR_MAX) return;
                    cursorMonth = cell.month;
                    cursorYear = cell.year;
                    const iso = `${cell.year}-${String(cell.month + 1).padStart(2, '0')}-${String(cell.day).padStart(2, '0')}`;
                    setBirthdate(iso);
                    inputBirthdate.value = isoToDisplay(iso);
                    closeCalendar();
                });
                grid.appendChild(btn);
            });
            calendarEl.appendChild(grid);
        } else if (calendarView === 'months') {
            calendarEl.appendChild(calHeader(
                String(cursorYear),
                () => { calendarView = 'years'; renderCalendar(); },
                () => stepYear(-1),
                () => stepYear(1)
            ));
            const grid = document.createElement('div');
            grid.className = 'cal-grid';
            MONTH_SHORT.forEach((m, i) => {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'cal-cell' + (i === cursorMonth ? ' selected' : '');
                btn.textContent = m;
                btn.addEventListener('click', () => { cursorMonth = i; calendarView = 'days'; renderCalendar(); });
                grid.appendChild(btn);
            });
            calendarEl.appendChild(grid);
        } else {
            calendarEl.appendChild(calHeader(`${YEAR_MIN} – ${YEAR_MAX}`));
            const grid = document.createElement('div');
            grid.className = 'cal-grid cal-years';
            let selectedBtn = null;
            for (let y = YEAR_MAX; y >= YEAR_MIN; y--) {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'cal-cell' + (y === cursorYear ? ' selected' : '');
                if (y === cursorYear) selectedBtn = btn;
                btn.textContent = String(y);
                btn.addEventListener('click', () => { cursorYear = y; calendarView = 'months'; renderCalendar(); });
                grid.appendChild(btn);
            }
            calendarEl.appendChild(grid);
            if (selectedBtn) grid.scrollTop = selectedBtn.offsetTop - grid.offsetTop - 80;
        }
    }

    // ------------------------------------------------------------------
    // Skjema: navn, nasjonalitet, kjønn
    // ------------------------------------------------------------------
    function isValidName(value) {
        const trimmed = value.trim();
        return trimmed.length >= 2 && trimmed.length <= 16 && /^[A-Za-zÆØÅæøåÉéÜüÖöÄä'-]+$/.test(trimmed);
    }

    function updateCheck(id, valid) {
        $(id).classList.toggle('hidden', !valid);
    }

    // Nasjonalitet må være et ekte valg fra lista, ikke fritekst.
    let nationalitySelected = false;
    let suggestionIndex = -1;

    function currentMatches() {
        const query = inputNationality.value.trim().toLowerCase();
        if (!query) return NATIONALITIES;
        // Treff som begynner med søket først, korteste først («nor» gir Norsk øverst).
        const hits = NATIONALITIES.filter((n) => n.toLowerCase().includes(query));
        const rank = (n) => (n.toLowerCase().startsWith(query) ? 0 : 1);
        return hits.sort((a, b) => rank(a) - rank(b) || a.length - b.length || a.localeCompare(b, 'nb'));
    }

    function pickNationality(n) {
        inputNationality.value = n;
        nationalitySelected = true;
        nationalitySuggestions.classList.add('hidden');
        refreshValidation();
    }

    function renderNationalitySuggestions() {
        const matches = currentMatches().slice(0, 40);
        nationalitySuggestions.innerHTML = '';
        if (suggestionIndex >= matches.length) suggestionIndex = matches.length - 1;

        if (matches.length === 0) {
            nationalitySuggestions.innerHTML = '<div class="none">Ingen treff</div>';
        } else {
            matches.forEach((n, i) => {
                const el = document.createElement('div');
                el.className = 'suggestion' + (i === suggestionIndex ? ' active' : '');
                el.textContent = n;
                // mousedown (ikke click) så den kommer før feltets blur.
                el.addEventListener('mousedown', (e) => {
                    e.preventDefault();
                    pickNationality(n);
                });
                nationalitySuggestions.appendChild(el);
            });
        }
        nationalitySuggestions.classList.remove('hidden');
        const active = nationalitySuggestions.querySelector('.active');
        if (active) active.scrollIntoView({ block: 'nearest' });
    }

    inputNationality.addEventListener('focus', () => { suggestionIndex = -1; renderNationalitySuggestions(); });
    inputNationality.addEventListener('input', () => {
        nationalitySelected = false;
        suggestionIndex = inputNationality.value.trim() ? 0 : -1;
        renderNationalitySuggestions();
        refreshValidation();
    });
    inputNationality.addEventListener('keydown', (e) => {
        if (nationalitySuggestions.classList.contains('hidden')) return;
        const matches = currentMatches().slice(0, 40);
        if (e.key === 'ArrowDown') {
            e.preventDefault();
            suggestionIndex = Math.min(matches.length - 1, suggestionIndex + 1);
            renderNationalitySuggestions();
        } else if (e.key === 'ArrowUp') {
            e.preventDefault();
            suggestionIndex = Math.max(0, suggestionIndex - 1);
            renderNationalitySuggestions();
        } else if (e.key === 'Enter' && suggestionIndex >= 0 && matches[suggestionIndex]) {
            e.preventDefault();
            e.stopPropagation();
            pickNationality(matches[suggestionIndex]);
        }
    });
    inputNationality.addEventListener('blur', () => {
        nationalitySuggestions.classList.add('hidden');
        // Skriver man nøyaktig navnet på en nasjonalitet, teller det også.
        if (!nationalitySelected) {
            const typed = inputNationality.value.trim().toLowerCase();
            const hit = NATIONALITIES.find((n) => n.toLowerCase() === typed);
            if (hit) {
                inputNationality.value = hit;
                nationalitySelected = true;
            }
        }
        refreshValidation();
    });

    function refreshValidation() {
        updateCheck('check-firstname', isValidName(inputFirstname.value));
        updateCheck('check-lastname', isValidName(inputLastname.value));
        updateCheck('check-nationality', nationalitySelected);
    }

    [inputFirstname, inputLastname].forEach((el) => el.addEventListener('input', refreshValidation));

    function setGender(next) {
        if (gender === next) return;
        gender = next;
        genderMale.classList.toggle('active', gender === 'male');
        genderFemale.classList.toggle('active', gender === 'female');
        fetchNui('previewGender', { gender });
    }
    genderMale.addEventListener('click', () => setGender('male'));
    genderFemale.addEventListener('click', () => setGender('female'));

    function validateForm() {
        if (!isValidName(inputFirstname.value)) return 'Fornavnet må være 2–16 bokstaver.';
        if (!isValidName(inputLastname.value)) return 'Etternavnet må være 2–16 bokstaver.';
        if (!birthdateIso) return 'Skriv inn en gyldig fødselsdato (dd.mm.åååå).';
        if (!nationalitySelected) return 'Velg en nasjonalitet fra lista.';
        return null;
    }

    function createNext() {
        const problem = validateForm();
        if (problem) {
            createError.textContent = problem;
            createError.classList.remove('hidden');
            return;
        }
        createError.classList.add('hidden');
        closeCalendar();
        nationalitySuggestions.classList.add('hidden');
        if (document.activeElement) document.activeElement.blur();
        submitCharacter();
    }

    btnCreateNext.addEventListener('click', createNext);

    async function submitCharacter() {
        if (creating) return;
        creating = true;
        btnCreateNext.disabled = true;
        showWaitAfterDelay('Oppretter karakter');

        const result = await fetchNui('createCharacter', {
            firstname: inputFirstname.value.trim(),
            lastname: inputLastname.value.trim(),
            birthdate: birthdateIso,
            gender,
            nationality: inputNationality.value.trim(),
        });
        creating = false;
        btnCreateNext.disabled = false;

        if (result === 'ok') {
            // Ressursen lukker UI-et selv og åpner karakterskaperen.
            closeBand();
            return;
        }

        openBand('error', `<h2>Kunne ikke opprette karakteren</h2>
            <p>Noe gikk galt. Sjekk opplysningene og prøv igjen.</p>
            ${bandButtons(ENTER_ICON, 'Tilbake', null, null)}`, {
            danger: true,
            actions: { primary: () => { closeBand(); showCreate(false); } },
        });
    }

    // ------------------------------------------------------------------
    // Karakterinfo: bank og tutorial. Kommer ETTER karakterskaperen
    // (illenium-appearance), rett før spilleren kommer inn i byen.
    // ------------------------------------------------------------------
    function isLastSetupStep() {
        return setupIndex >= setupSteps.length - 1;
    }

    function bankLogo(bank) {
        const wordmark = `<span class="wordmark">${escapeHtml(bank.label)}</span>`;
        if (!bank.logo && !bank.logoOnDark) return wordmark;
        // Mangler bildet, vises navnet i stedet.
        const fallback = "this.replaceWith(Object.assign(document.createElement('span'),{className:'wordmark '+this.className,textContent:this.alt}))";
        const img = (src, cls) => `<img class="${cls}" src="${escapeHtml(src)}" alt="${escapeHtml(bank.label)}" onerror="${fallback}">`;
        // Lys logo på mørkt kort, original logo når kortet er valgt (hvitt).
        return img(bank.logoOnDark || bank.logo, 'on-dark') + img(bank.logo || bank.logoOnDark, 'on-white');
    }

    function renderBankCards() {
        bankCards.innerHTML = '';
        bankCards.style.gridTemplateColumns = `repeat(${Math.min(Math.max(banks.length, 1), 3)}, minmax(0, 1fr))`;
        banks.forEach((bank) => {
            const card = document.createElement('button');
            card.type = 'button';
            card.className = 'choice-card bank-card' + (choice.bank === bank.id ? ' selected' : '');
            card.style.setProperty('--brand', bank.color || '#00b4d8');
            const perks = (bank.perks || []).map((p) => {
                const perk = typeof p === 'string' ? { label: p } : p;
                const icon = PERK_ICONS[perk.icon] || PERK_ICONS.star;
                return `<li><span class="perk-icon">${svg(icon, 18, 2.2)}</span><span class="perk-label">${escapeHtml(perk.label)}</span>${perk.value ? `<span class="perk-value">${escapeHtml(perk.value)}</span>` : ''}</li>`;
            }).join('');
            card.innerHTML = `<span class="card-top"></span>
                <span class="logo-plate">${bankLogo(bank)}</span>
                <span class="bank-info">
                    ${bank.bonus > 0 ? `<span class="bank-bonus">Velkomstbonus <b>${formatMoney(bank.bonus)}</b></span>` : ''}
                    ${bank.fee ? `<span class="bank-fee">${escapeHtml(bank.fee)}</span>` : ''}
                </span>
                ${perks ? `<span class="perk-title">Fordeler</span><ul class="bank-perks">${perks}</ul>` : ''}`;
            card.addEventListener('click', () => { choice.bank = bank.id; renderSetup(); });
            card.addEventListener('dblclick', () => { choice.bank = bank.id; setupNext(); });
            bankCards.appendChild(card);
        });
        bankLater.classList.toggle('hidden', !bankAllowLater);
        bankLater.classList.toggle('marked', choice.bank === 'none');
    }

    bankLater.addEventListener('click', () => { choice.bank = 'none'; renderSetup(); });
    bankLater.addEventListener('dblclick', () => { choice.bank = 'none'; setupNext(); });

    document.querySelectorAll('.tutorial-card').forEach((card) => {
        card.addEventListener('click', () => { choice.tutorial = card.dataset.tutorial; renderSetup(); });
        card.addEventListener('dblclick', () => { choice.tutorial = card.dataset.tutorial; setupNext(); });
    });

    function renderSetup() {
        const step = setupSteps[setupIndex];
        document.querySelectorAll('.step-label').forEach((el) => {
            el.textContent = `Steg ${setupIndex + 1} av ${setupSteps.length}`;
        });
        setupBank.classList.toggle('hidden', step !== 'bank');
        setupTutorial.classList.toggle('hidden', step !== 'tutorial');
        setupNextLabel.textContent = isLastSetupStep() ? 'Fullfør' : 'Neste';
        btnSetupBack.classList.toggle('hidden', setupIndex === 0);

        if (step === 'bank') {
            setupIntro.textContent = bankAllowLater
                ? 'Velg din første bankkonto, eller ta valget senere.'
                : 'Velg din første bankkonto.';
            renderBankCards();
        } else {
            setupIntro.textContent = 'Vil du ha en kort innføring før du starter?';
            document.querySelectorAll('.tutorial-card').forEach((card) => {
                card.classList.toggle('selected', card.dataset.tutorial === choice.tutorial);
            });
        }
        refreshKeys();
    }

    function openSetup(data) {
        const bankCfg = data.bankChoice || {};
        bankAllowLater = bankCfg.allowLater !== false;
        banks = bankCfg.enabled && Array.isArray(bankCfg.banks) ? bankCfg.banks : [];
        if (bankCfg.currency) currency = bankCfg.currency;

        setupSteps = [];
        if (banks.length > 0) setupSteps.push('bank');
        if (data.tutorialChoice === true) setupSteps.push('tutorial');
        choice = { bank: banks.length ? banks[0].id : 'none', tutorial: 'view' };
        setupSending = false;

        if (setupSteps.length === 0) {
            fetchNui('setupDone', {});
            return;
        }

        view = 'setup';
        setMode('setup');
        closeBand();
        closeHelp();
        start.classList.add('hidden');
        setup.classList.remove('hidden');
        app.classList.remove('hidden');
        showSetupStep(0);
    }

    function showSetupStep(index) {
        setupIndex = index;
        setupError.classList.add('hidden');
        // Spill inn panelet på nytt ved hvert steg.
        const panel = setup.querySelector('.setup-panel');
        panel.style.animation = 'none';
        void panel.offsetWidth;
        panel.style.animation = '';
        renderSetup();
    }

    function setupOptions() {
        if (setupSteps[setupIndex] === 'bank') {
            const ids = banks.map((b) => b.id);
            if (bankAllowLater) ids.push('none');
            return { key: 'bank', ids };
        }
        return { key: 'tutorial', ids: ['view', 'skip'] };
    }

    function moveSetupChoice(delta) {
        const { key, ids } = setupOptions();
        let pos = ids.indexOf(choice[key]);
        pos = pos === -1 ? 0 : (pos + delta + ids.length) % ids.length;
        choice[key] = ids[pos];
        renderSetup();
    }

    function setupBack() {
        if (setupSending || setupIndex === 0) return;
        showSetupStep(setupIndex - 1);
    }

    function setupNext() {
        if (setupSending) return;
        if (setupSteps[setupIndex] === 'bank' && !choice.bank) {
            setupError.textContent = 'Velg en bank, eller fortsett uten bankkonto.';
            setupError.classList.remove('hidden');
            return;
        }
        if (!isLastSetupStep()) {
            showSetupStep(setupIndex + 1);
            return;
        }
        setupSending = true;
        btnSetupNext.disabled = true;
        fetchNui('setupDone', {
            bank: setupSteps.includes('bank') ? choice.bank : null,
            tutorial: setupSteps.includes('tutorial') ? choice.tutorial : null,
        }).then(() => { btnSetupNext.disabled = false; });
    }

    btnSetupBack.addEventListener('click', setupBack);
    btnSetupNext.addEventListener('click', setupNext);

    // ------------------------------------------------------------------
    // Tastatur
    // ------------------------------------------------------------------
    document.addEventListener('keydown', (e) => {
        if (app.classList.contains('hidden')) return;
        const typing = e.target && e.target.tagName === 'INPUT';

        if (view === 'start') {
            if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); pressStart(); }
            return;
        }

        if (bandMode) {
            if (bandMode === 'wait') return;
            if (e.key === 'Enter') { e.preventDefault(); if (bandActions.primary) bandActions.primary(); }
            else if (e.key === 'Escape') { e.preventDefault(); (bandActions.secondary || bandActions.primary || closeBand)(); }
            return;
        }

        if (!help.classList.contains('hidden')) {
            if (e.key === 'Escape' || e.key === 'h' || e.key === 'H') { e.preventDefault(); closeHelp(); }
            else if (e.key === 'ArrowRight' || e.key === 'ArrowDown') { e.preventDefault(); selectHelpSection(activeHelpIndex + 1); }
            else if (e.key === 'ArrowLeft' || e.key === 'ArrowUp') { e.preventDefault(); selectHelpSection(activeHelpIndex - 1); }
            return;
        }

        if (view === 'select') {
            if (e.key === 'ArrowDown' || e.key === 's' || e.key === 'S') { e.preventDefault(); moveSlot(1); }
            else if (e.key === 'ArrowUp' || e.key === 'w' || e.key === 'W') { e.preventDefault(); moveSlot(-1); }
            else if (e.key === 'Enter') { e.preventDefault(); playActive(); }
            else if (e.key === 'Delete') { e.preventDefault(); askDelete(); }
            else if (e.key === 'h' || e.key === 'H') { e.preventDefault(); openHelp(); }
        } else if (view === 'create') {
            if (e.key === 'Enter') {
                e.preventDefault();
                createNext();
            } else if (e.key === 'Escape') {
                e.preventDefault();
                if (calendarOpen) closeCalendar();
                else if (!nationalitySuggestions.classList.contains('hidden')) nationalitySuggestions.classList.add('hidden');
                else if (hasCharacters()) btnCreateBack.click();
            } else if (!typing && (e.key === 'h' || e.key === 'H')) {
                e.preventDefault();
                openHelp();
            }
        } else if (view === 'setup') {
            if (e.key === 'ArrowRight' || e.key === 'ArrowDown' || e.key === 'd' || e.key === 'D') { e.preventDefault(); moveSetupChoice(1); }
            else if (e.key === 'ArrowLeft' || e.key === 'ArrowUp' || e.key === 'a' || e.key === 'A') { e.preventDefault(); moveSetupChoice(-1); }
            else if (e.key === 'Enter') { e.preventDefault(); setupNext(); }
            else if (e.key === 'Escape' || e.key === 'Backspace') { e.preventDefault(); setupBack(); }
        }
    });

    // ------------------------------------------------------------------
    // NUI-meldinger
    // ------------------------------------------------------------------
    window.addEventListener('message', (event) => {
        const { action, data } = event.data || {};

        if (action === 'setCharacters') {
            characters = data.characters || [];
            previewWalkIn = data.previewWalkIn !== false;
            menuCycleLocation.classList.toggle('hidden', data.enableCycleLocation === false);

            // Sist spilte karakter (husket på klienten), ellers den første.
            activeIndex = data.lastCitizenId
                ? characters.findIndex((c) => c.exists && c.citizenid === data.lastCitizenId)
                : -1;
            if (activeIndex === -1) activeIndex = characters.findIndex((c) => c.exists);
            if (activeIndex === -1) activeIndex = 0;

            creating = false;
            closeBand();
            closeHelp();
            setup.classList.add('hidden');
            app.classList.remove('hidden');

            if (data.startScreen) showStart(data.startScreen);
            else showMenu();
        }

        if (action === 'showSetup') {
            openSetup(data || {});
        }

        if (action === 'close') {
            closeBand();
            app.classList.add('hidden');
        }

        if (action === 'spawnIntroStart') {
            const ms = (data && data.fadeMs) || 900;
            spawnVeil.style.setProperty('--spawn-veil-ms', `${ms}ms`);
            spawnVeil.classList.remove('hidden', 'fade-out');
        }

        if (action === 'spawnIntroFade') {
            spawnVeil.classList.remove('hidden');
            spawnVeil.classList.add('fade-out');
        }

        if (action === 'spawnIntroEnd') {
            spawnVeil.classList.add('hidden');
            spawnVeil.classList.remove('fade-out');
        }
    });

    // ------------------------------------------------------------------
    // Forhåndsvisning i vanlig nettleser (aldri i FiveM)
    // ?setup i adressen åpner karakterinfo-stegene direkte.
    // ------------------------------------------------------------------
    const PREVIEW_BANKS = {
        enabled: true,
        allowLater: true,
        currency: { symbol: 'kr', position: 'after' },
        banks: [
            {
                id: 'fleeca', label: 'Fleeca', color: '#2F9E44', logo: 'img/banks/fleeca.png', logoOnDark: 'img/banks/fleeca-light.png', bonus: 250, fee: 'Overføringsgebyr 1 %',
                perks: [
                    { icon: 'shirt', label: 'Klesbutikker', value: '3 % tilbake' },
                    { icon: 'cart', label: 'Dagligvarer', value: '2 % tilbake' },
                ],
            },
            {
                id: 'maze', label: 'Maze Bank', color: '#D3262E', logo: 'img/banks/maze.png', logoOnDark: 'img/banks/maze-light.png', bonus: 350, fee: 'Overføringsgebyr 1 %',
                perks: [
                    { icon: 'car', label: 'Bilutleie', value: '4 % tilbake' },
                    { icon: 'fuel', label: 'Drivstoff', value: '3 % tilbake' },
                ],
            },
        ],
    };

    function previewNui(name, data) {
        if (name === 'createCharacter') {
            return new Promise((resolve) => setTimeout(() => {
                const r = window.__previewCreateResult || 'ok';
                if (r === 'ok') {
                    app.classList.add('hidden');
                    setTimeout(() => window.postMessage({ action: 'showSetup', data: { bankChoice: PREVIEW_BANKS, tutorialChoice: true } }, '*'), 400);
                }
                resolve(r);
            }, 900));
        }
        if (name === 'setupDone') {
            window.__previewSetup = data;
            app.classList.add('hidden');
        }
        if (name === 'startPressed') {
            return new Promise((resolve) => setTimeout(() => resolve('ok'), 300));
        }
        if (name === 'deleteCharacter') {
            characters = characters.map((c) => (c.citizenid === data.citizenid ? { exists: false } : c));
            const first = characters.findIndex((c) => c.exists);
            activeIndex = first === -1 ? 0 : first;
            showMenu();
        }
        return Promise.resolve('ok');
    }

    if (!inGame) {
        document.body.classList.add('preview');
        const params = new URLSearchParams(location.search);
        setTimeout(() => {
            if (params.has('setup')) {
                window.postMessage({ action: 'showSetup', data: { bankChoice: PREVIEW_BANKS, tutorialChoice: true } }, '*');
                return;
            }
            window.postMessage({
                action: 'setCharacters',
                data: {
                    enableCycleLocation: false,
                    startScreen: params.has('nostart') ? null : { title: 'Shift Rollespill', tagline: '', version: '', style: params.get('style') || 'center' },
                    characters: [
                        { exists: true, citizenid: 'ABC123', firstname: 'Ola', lastname: 'Nordmann', job: 'Politi', birthdate: '1990-04-12' },
                        { exists: true, citizenid: 'DEF456', firstname: 'Kari', lastname: 'Hansen', job: 'Sivilist', birthdate: '1996-11-02' },
                        { exists: false },
                        { exists: false },
                    ],
                },
            }, '*');
        }, 100);
    }
})();
