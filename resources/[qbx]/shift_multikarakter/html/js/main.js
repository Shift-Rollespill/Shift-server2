(function () {
    const resourceName = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'shift_multikarakter';

    async function fetchNui(name, data) {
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

    const HELP_SECTIONS = [
        {
            title: 'Telefon',
            body: 'Du får en telefon automatisk med det samme du oppretter en karakter -- ingen butikk eller kommando nødvendig.',
            icon: '<rect x="5" y="2" width="14" height="20" rx="2"/><line x1="12" y1="18" x2="12.01" y2="18"/>'
        },
        {
            title: 'Førerkort',
            body: 'Du starter med en midlertidig kjøretillatelse. For et ekte førerkort, oppsøk Statens vegvesen og bruk target for å åpne "Trafikkskole" -- ta teoriprøven, og deretter oppkjøring, for klassen du trenger (f.eks. klasse B).',
            icon: '<rect x="2" y="5" width="20" height="14" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/>'
        },
        {
            title: 'Jobb',
            body: 'De fleste jobber krever at en sjef ansetter deg via bossmenyen på jobbens kontor -- se etter target (øyet) der. Noen jobber, som bussjåfør, kan startes helt på egenhånd uten ansettelse.',
            icon: '<rect x="2" y="7" width="20" height="14" rx="2"/><path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"/>'
        },
        {
            title: 'Target (øyet)',
            body: 'Hold musen over noe interaktivt -- dører, NPCer, gjenstander -- så dukker det opp alternativer rundt en ring. Klikk på det du vil gjøre.',
            icon: '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>'
        },
        {
            title: 'Serverinnstillinger',
            body: 'Trykk I for å åpne innstillingsmenyen -- der styrer du HUD-plassering, kompass, kjøretøy-HUD og andre faste visningsvalg.',
            icon: '<line x1="4" y1="21" x2="4" y2="14"/><line x1="4" y1="10" x2="4" y2="3"/><line x1="12" y1="21" x2="12" y2="12"/><line x1="12" y1="8" x2="12" y2="3"/><line x1="20" y1="21" x2="20" y2="16"/><line x1="20" y1="12" x2="20" y2="3"/><line x1="1" y1="14" x2="7" y2="14"/><line x1="9" y1="8" x2="15" y2="8"/><line x1="17" y1="16" x2="23" y2="16"/>'
        },
        {
            title: 'Nyttige kommandoer',
            body: '/id -- viser server-ID-en din. /jobb -- viser jobben og graden din. /meg [tekst] -- beskriver hva karakteren din gjør. /fart [km/t] -- setter fartsbegrenser når du kjører (0 slår den av). /getup -- reiser deg hvis du sitter eller ligger.',
            icon: '<polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/>'
        },
    ];

    const MONTH_NAMES = ['januar', 'februar', 'mars', 'april', 'mai', 'juni', 'juli', 'august', 'september', 'oktober', 'november', 'desember'];

    // Translated to Norwegian from qbx_core's own data/nationalities.lua
    // list (same source/order as before, just localized). The ~180 common
    // nationalities are standard, well-known Norwegian demonyms -- high
    // confidence. A handful of genuinely obscure ones (Kittian and
    // Nevisian, Vincentian and Grenadinian, I-Kiribati, Ni-Vanuatu,
    // Wallisian, Motswana, Mosotho, Barbudans, Surinamer and similar) don't
    // have a single standard, commonly-used Norwegian form -- those are a
    // best-effort construction following normal Norwegian adjective
    // patterns, not verified against one canonical source, flagged here
    // rather than presented with false certainty.
    const NATIONALITIES = ['Afghansk', 'Albansk', 'Algerisk', 'Amerikansk', 'Andorransk', 'Angolansk', 'Antiguansk', 'Argentinsk', 'Armensk', 'Arubansk', 'Australsk', 'Østerriksk', 'Aserbajdsjansk', 'Bahamansk', 'Bahrainsk', 'Bangladeshisk', 'Barbadisk', 'Barbudansk', 'Hviterussisk', 'Belgisk', 'Belizisk', 'Beninsk', 'Bermudisk', 'Bhutansk', 'Boliviansk', 'Bosnisk', 'Brasiliansk', 'Britisk', 'Bruneisk', 'Bulgarsk', 'Burkinsk', 'Burmesisk', 'Burundisk', 'Kambodsjansk', 'Kamerunsk', 'Kanadisk', 'Kappverdisk', 'Caymansk', 'Sentralafrikansk', 'Tsjadisk', 'Chilensk', 'Kinesisk', 'Colombiansk', 'Komorisk', 'Kongolesisk', 'Costaricansk', 'Kroatisk', 'Cubansk', 'Curaçaosk', 'Kypriotisk', 'Tsjekkisk', 'Dansk', 'Djiboutisk', 'Dominikansk', 'Nederlandsk', 'Øst-timoresisk', 'Ecuadoriansk', 'Egyptisk', 'Emiratisk', 'Ekvatorialguineansk', 'Eritreisk', 'Estisk', 'Etiopisk', 'Fijiansk', 'Filippinsk', 'Finsk', 'Fransk', 'Gabonsk', 'Gambisk', 'Georgisk', 'Tysk', 'Ghanesisk', 'Gresk', 'Grenadisk', 'Guatemalansk', 'Guinea-Bissausk', 'Guineansk', 'Guyansk', 'Haitisk', 'Hercegovinsk', 'Honduransk', 'Ungarsk', 'Kiribatisk', 'Islandsk', 'Indisk', 'Indonesisk', 'Iransk', 'Irakisk', 'Irsk', 'Israelsk', 'Italiensk', 'Elfenbensk', 'Jamaicansk', 'Japansk', 'Jordansk', 'Kasakhstansk', 'Kenyansk', 'St. Kitts og Nevis-isk', 'Kuwaitisk', 'Kirgisisk', 'Laotisk', 'Latvisk', 'Libanesisk', 'Liberisk', 'Libysk', 'Liechtensteinsk', 'Litauisk', 'Luxembourgsk', 'Makedonsk', 'Madagassisk', 'Malawisk', 'Malaysisk', 'Maldivisk', 'Malisk', 'Maltesisk', 'Marshallesisk', 'Mauritansk', 'Mauritisk', 'Meksikansk', 'Mikronesisk', 'Moldovsk', 'Monegaskisk', 'Mongolsk', 'Montenegrinsk', 'Marokkansk', 'Lesothisk', 'Botswansk', 'Mosambikisk', 'Namibisk', 'Naurisk', 'Nepalsk', 'Newzealandsk', 'Nicaraguansk', 'Nigeriansk', 'Niueisk', 'Vanuatisk', 'Nord-marianisk', 'Nordkoreansk', 'Nordirsk', 'Norsk', 'Omansk', 'Pakistansk', 'Palausk', 'Palestinsk', 'Panamansk', 'Papuansk', 'Paraguayansk', 'Peruansk', 'Polsk', 'Portugisisk', 'Qatarsk', 'Rumensk', 'Russisk', 'Rwandisk', 'St. Lucisk', 'Salvadoransk', 'Samoansk', 'San Marinsk', 'Sao Tomeisk', 'Saudiarabisk', 'Skotsk', 'Senegalesisk', 'Serbisk', 'Seychellisk', 'Sierraleonsk', 'Singaporsk', 'Slovakisk', 'Slovensk', 'Salomonøysk', 'Somalisk', 'Sørafrikansk', 'Sørkoreansk', 'Sørsudansk', 'Spansk', 'Srilankesisk', 'Sudansk', 'Surinamsk', 'Swazisk', 'Svensk', 'Sveitsisk', 'Syrisk', 'Taiwansk', 'Tadsjikisk', 'Tanzaniansk', 'Thailandsk', 'Togolesisk', 'Tongansk', 'Trinidadisk', 'Tunisisk', 'Tyrkisk', 'Turkmensk', 'Tuvaluisk', 'Ugandisk', 'Ukrainsk', 'Uruguayansk', 'Usbekisk', 'Venezuelansk', 'Vietnamesisk', 'Vincentisk', 'Wallisisk', 'Walisisk', 'Jemenittisk', 'Zambisk', 'Zimbabwisk'];

    function parseBirthdate(birthdate) {
        if (!birthdate) return null;
        const parts = birthdate.split('-').map(Number);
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

    const app = document.getElementById('app');
    const spawnVeil = document.getElementById('spawn-veil');
    const helpPanel = document.getElementById('help-panel');
    const helpRail = document.getElementById('help-rail');
    const helpTitle = document.getElementById('help-title');
    const helpText = document.getElementById('help-text');
    const selectScreen = document.getElementById('select-screen');
    const createScreen = document.getElementById('create-screen');
    const charInfo = document.getElementById('char-info');
    const charName = document.getElementById('char-name');
    const charJob = document.getElementById('char-job');
    const charBirth = document.getElementById('char-birth');
    const slotBar = document.getElementById('slot-bar');
    const actionBar = document.getElementById('action-bar');
    const btnPlay = document.getElementById('btn-play');
    const btnDelete = document.getElementById('btn-delete');
    const deleteLabel = document.getElementById('delete-label');

    const hamburgerBtn = document.getElementById('hamburger-btn');
    const hamburgerDropdown = document.getElementById('hamburger-dropdown');
    const hamburgerRoot = document.getElementById('hamburger-root');
    const menuCycleLocation = document.getElementById('menu-cycle-location');
    const menuHelp = document.getElementById('menu-help');
    const menuTebex = document.getElementById('menu-tebex');
    const helpClose = document.getElementById('help-close');

    const btnCreateCancel = document.getElementById('btn-create-cancel');
    const btnCreateSubmit = document.getElementById('btn-create-submit');
    const createError = document.getElementById('create-error');
    const inputFirstname = document.getElementById('input-firstname');
    const inputLastname = document.getElementById('input-lastname');
    const inputNationality = document.getElementById('input-nationality');
    const nationalitySuggestions = document.getElementById('nationality-suggestions');
    const genderThumb = document.getElementById('gender-thumb');
    const genderMale = document.getElementById('gender-male');
    const genderFemale = document.getElementById('gender-female');

    let characters = [];
    let activeIndex = 0;
    let tebexUrl = '';
    let gender = 'male';
    let deleteConfirming = false;
    let armTimer = null;
    let previewWalkIn = true;

    const CONFIRM_WINDOW_MS = 5000;

    // ---------- help panel: icon rail + single active section ----------

    let activeHelpIndex = 0;

    HELP_SECTIONS.forEach((section, i) => {
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'help-rail-btn' + (i === 0 ? ' active' : '');
        btn.title = section.title;
        btn.innerHTML = `<svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${section.icon}</svg>`;
        btn.addEventListener('click', () => selectHelpSection(i));
        helpRail.appendChild(btn);
    });

    function selectHelpSection(i) {
        activeHelpIndex = i;
        [...helpRail.children].forEach((el, idx) => el.classList.toggle('active', idx === i));
        helpTitle.textContent = HELP_SECTIONS[i].title;
        helpText.textContent = HELP_SECTIONS[i].body;
    }

    selectHelpSection(0);

    // ---------- hamburger ----------

    hamburgerBtn.addEventListener('click', () => {
        const open = hamburgerBtn.classList.toggle('open');
        hamburgerDropdown.classList.toggle('hidden', !open);
    });

    document.addEventListener('mousedown', (e) => {
        if (!hamburgerRoot.contains(e.target)) {
            hamburgerBtn.classList.remove('open');
            hamburgerDropdown.classList.add('hidden');
        }
    });

    menuCycleLocation.addEventListener('click', () => {
        hamburgerBtn.classList.remove('open');
        hamburgerDropdown.classList.add('hidden');
        fetchNui('cycleLocation', {});
    });

    menuHelp.addEventListener('click', () => {
        hamburgerBtn.classList.remove('open');
        hamburgerDropdown.classList.add('hidden');
        helpPanel.classList.remove('hidden');
    });

    menuTebex.addEventListener('click', () => {
        hamburgerBtn.classList.remove('open');
        hamburgerDropdown.classList.add('hidden');
        window.open(tebexUrl, '_blank');
    });

    helpClose.addEventListener('click', () => {
        helpPanel.classList.add('hidden');
    });

    // ---------- character list ----------

    function activeSlot() {
        return characters[activeIndex];
    }

    function renderInfo() {
        const slot = activeSlot();
        if (slot && slot.exists) {
            charName.textContent = `${slot.firstname} ${slot.lastname}`;
            charJob.textContent = slot.job || 'Ingen jobb';
            const parsed = parseBirthdate(slot.birthdate);
            charBirth.textContent = parsed ? `${formatBirthdate(parsed)} · ${calcAge(parsed)} år` : '';
            charInfo.classList.remove('hidden');
            replayCharInfoAnimation();
        } else {
            charInfo.classList.add('hidden');
        }
    }

    // charInfo's slide-in animation is defined on its CSS class, which only
    // plays once on first mount -- restart it every time the info actually
    // changes (switching slots) by toggling the inline animation off/on
    // across a forced reflow.
    function replayCharInfoAnimation() {
        charInfo.style.animation = 'none';
        void charInfo.offsetWidth;
        charInfo.style.animation = '';
    }

    function renderSlots() {
        slotBar.innerHTML = '';
        const firstEmpty = characters.findIndex((c) => !c.exists);

        characters.forEach((slot, i) => {
            if (!slot.exists && i !== firstEmpty) return;

            const el = document.createElement('div');
            el.className = 'slot-circle' + (slot.exists ? '' : ' empty') + (i === activeIndex ? ' active' : '');
            el.textContent = slot.exists ? String(i + 1) : '+';
            el.addEventListener('click', () => selectSlot(i));
            slotBar.appendChild(el);
        });
    }

    function selectSlot(i) {
        activeIndex = i;
        const slot = activeSlot();

        renderSlots();
        resetDeleteButton();

        if (slot.exists) {
            actionBar.classList.remove('hidden');
            selectScreen.classList.remove('hidden');
            createScreen.classList.add('hidden');
            // Walk-in: name can show while the ped approaches. Snap: wait
            // until the ped is actually ready so the name doesn't land
            // first and the body pops in a beat later.
            if (previewWalkIn) {
                renderInfo();
                fetchNui('previewCharacter', { citizenid: slot.citizenid });
            } else {
                charInfo.classList.add('hidden');
                fetchNui('previewCharacter', { citizenid: slot.citizenid }).then(() => renderInfo());
            }
        } else {
            renderInfo();
            showCreateScreen();
        }
    }

    function resetDeleteButton() {
        deleteConfirming = false;
        clearTimeout(armTimer);
        btnDelete.classList.remove('confirming');
        deleteLabel.textContent = 'Slett';
    }

    btnPlay.addEventListener('click', () => {
        const slot = activeSlot();
        if (!slot || !slot.exists) return;
        // Hide straight away -- the server-side character load takes a
        // moment, and the UI used to sit there until it finished.
        app.classList.add('hidden');
        fetchNui('playCharacter', { citizenid: slot.citizenid });
    });

    // Two clicks to confirm -- a press-and-hold gesture turned out unreliable
    // (a normal double-click's mouseup fires well under the hold duration,
    // cancelling it before it ever completes, so deletion silently never
    // fired). First click arms it and grows the pill; a second real click
    // within the grace window actually deletes.
    btnDelete.addEventListener('click', () => {
        if (!deleteConfirming) {
            deleteConfirming = true;
            btnDelete.classList.add('confirming');
            deleteLabel.textContent = 'Sikker? Klikk igjen';
            clearTimeout(armTimer);
            armTimer = setTimeout(resetDeleteButton, CONFIRM_WINDOW_MS);
            return;
        }

        const slot = activeSlot();
        resetDeleteButton();
        if (slot && slot.exists) fetchNui('deleteCharacter', { citizenid: slot.citizenid });
    });

    // ---------- birthdate: typed dd.mm.åååå + custom calendar drill-down ----------

    const YEAR_MIN = 1900;
    const YEAR_MAX = 2006;
    const WEEKDAYS = ['Ma', 'Ti', 'On', 'To', 'Fr', 'Lø', 'Sø'];
    const MONTH_SHORT = ['Jan', 'Feb', 'Mar', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Des'];

    const dateFieldRoot = document.getElementById('date-field-root');
    const inputBirthdate = document.getElementById('input-birthdate');
    const dateIconBtn = document.getElementById('date-icon-btn');
    const calendarEl = document.getElementById('calendar-picker');

    let birthdateIso = '';
    let calendarOpen = false;
    let calendarView = 'days';
    let cursorYear = YEAR_MAX - 25;
    let cursorMonth = 0;

    function daysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate();
    }

    function firstWeekdayMonIndexed(year, month) {
        const jsDay = new Date(year, month, 1).getDay();
        return (jsDay + 6) % 7;
    }

    function isoToDisplay(iso) {
        const m = iso.match(/^(\d{4})-(\d{2})-(\d{2})$/);
        if (!m) return '';
        return `${m[3]}.${m[2]}.${m[1]}`;
    }

    function formatDigitsAsDisplay(digits) {
        const parts = [digits.slice(0, 2), digits.slice(2, 4), digits.slice(4, 8)].filter(Boolean);
        return parts.join('.');
    }

    function parseDisplayToIso(display) {
        const digits = display.replace(/\D/g, '');
        if (digits.length !== 8) return null;

        const day = Number(digits.slice(0, 2));
        const month = Number(digits.slice(2, 4));
        const year = Number(digits.slice(4, 8));

        if (month < 1 || month > 12) return null;
        if (year < YEAR_MIN || year > YEAR_MAX) return null;

        const maxDay = new Date(year, month, 0).getDate();
        if (day < 1 || day > maxDay) return null;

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

    inputBirthdate.addEventListener('focus', () => openCalendar());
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

    function selectDay(day, month, year) {
        const iso = `${year}-${String(month + 1).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
        setBirthdate(iso);
        inputBirthdate.value = isoToDisplay(iso);
        closeCalendar();
    }

    function renderCalendar() {
        calendarEl.innerHTML = '';

        const selectedYear = birthdateIso ? Number(birthdateIso.slice(0, 4)) : null;
        const selectedMonth = birthdateIso ? Number(birthdateIso.slice(5, 7)) - 1 : null;
        const selectedDay = birthdateIso ? Number(birthdateIso.slice(8, 10)) : null;

        if (calendarView === 'days') {
            const header = document.createElement('div');
            header.className = 'calendar-header';

            const prevBtn = document.createElement('button');
            prevBtn.type = 'button';
            prevBtn.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"/></svg>';
            prevBtn.addEventListener('click', () => stepMonth(-1));

            const title = document.createElement('button');
            title.type = 'button';
            title.className = 'calendar-title';
            title.textContent = `${MONTH_NAMES[cursorMonth][0].toUpperCase()}${MONTH_NAMES[cursorMonth].slice(1)} ${cursorYear}`;
            title.addEventListener('click', () => { calendarView = 'months'; renderCalendar(); });

            const nextBtn = document.createElement('button');
            nextBtn.type = 'button';
            nextBtn.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"/></svg>';
            nextBtn.addEventListener('click', () => stepMonth(1));

            header.append(prevBtn, title, nextBtn);
            calendarEl.appendChild(header);

            const weekdays = document.createElement('div');
            weekdays.className = 'calendar-weekdays';
            WEEKDAYS.forEach((d) => {
                const span = document.createElement('span');
                span.textContent = d;
                weekdays.appendChild(span);
            });
            calendarEl.appendChild(weekdays);

            const grid = document.createElement('div');
            grid.className = 'calendar-days';

            const prevMonth = cursorMonth === 0 ? 11 : cursorMonth - 1;
            const prevYear = cursorMonth === 0 ? cursorYear - 1 : cursorYear;
            const nextMonth = cursorMonth === 11 ? 0 : cursorMonth + 1;
            const nextYear = cursorMonth === 11 ? cursorYear + 1 : cursorYear;

            const offset = firstWeekdayMonIndexed(cursorYear, cursorMonth);
            const total = daysInMonth(cursorYear, cursorMonth);
            const prevTotal = daysInMonth(prevYear, prevMonth);

            const cells = [];
            for (let i = 0; i < offset; i++) {
                cells.push({ day: prevTotal - offset + 1 + i, month: prevMonth, year: prevYear, faded: true });
            }
            for (let d = 1; d <= total; d++) {
                cells.push({ day: d, month: cursorMonth, year: cursorYear, faded: false });
            }
            let trailingDay = 1;
            while (cells.length < 42) {
                cells.push({ day: trailingDay, month: nextMonth, year: nextYear, faded: true });
                trailingDay++;
            }

            cells.forEach((cell) => {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'calendar-day' + (cell.faded ? ' faded' : '') +
                    (selectedDay === cell.day && selectedMonth === cell.month && selectedYear === cell.year ? ' selected' : '');
                btn.textContent = String(cell.day);
                btn.addEventListener('click', () => {
                    if (cell.year < YEAR_MIN || cell.year > YEAR_MAX) return;
                    cursorMonth = cell.month;
                    cursorYear = cell.year;
                    selectDay(cell.day, cell.month, cell.year);
                });
                grid.appendChild(btn);
            });

            calendarEl.appendChild(grid);
        } else if (calendarView === 'months') {
            const header = document.createElement('div');
            header.className = 'calendar-header';

            const prevBtn = document.createElement('button');
            prevBtn.type = 'button';
            prevBtn.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"/></svg>';
            prevBtn.addEventListener('click', () => stepYear(-1));

            const title = document.createElement('button');
            title.type = 'button';
            title.className = 'calendar-title';
            title.textContent = String(cursorYear);
            title.addEventListener('click', () => { calendarView = 'years'; renderCalendar(); });

            const nextBtn = document.createElement('button');
            nextBtn.type = 'button';
            nextBtn.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"/></svg>';
            nextBtn.addEventListener('click', () => stepYear(1));

            header.append(prevBtn, title, nextBtn);
            calendarEl.appendChild(header);

            const grid = document.createElement('div');
            grid.className = 'calendar-grid-3col';
            MONTH_SHORT.forEach((m, i) => {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'calendar-cell' + (i === cursorMonth ? ' selected' : '');
                btn.textContent = m;
                btn.addEventListener('click', () => { cursorMonth = i; calendarView = 'days'; renderCalendar(); });
                grid.appendChild(btn);
            });
            calendarEl.appendChild(grid);
        } else {
            const header = document.createElement('div');
            header.className = 'calendar-header';
            const title = document.createElement('span');
            title.className = 'calendar-title static';
            title.textContent = `${YEAR_MIN} – ${YEAR_MAX}`;
            header.appendChild(title);
            calendarEl.appendChild(header);

            const grid = document.createElement('div');
            grid.className = 'calendar-grid-3col calendar-years';
            for (let y = YEAR_MAX; y >= YEAR_MIN; y--) {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'calendar-cell' + (y === cursorYear ? ' selected' : '');
                btn.textContent = String(y);
                btn.addEventListener('click', () => { cursorYear = y; calendarView = 'months'; renderCalendar(); });
                grid.appendChild(btn);
            }
            calendarEl.appendChild(grid);
        }
    }

    // ---------- create screen ----------

    function showCreateScreen() {
        selectScreen.classList.add('hidden');
        createScreen.classList.remove('hidden');
        createError.classList.add('hidden');

        // Always start a fresh create attempt on the base male freemode
        // model, looking at the camera, regardless of what was previewed
        // before -- matches the gender toggle's own default state below.
        gender = 'male';
        genderMale.classList.add('active');
        genderFemale.classList.remove('active');
        genderThumb.classList.remove('right');
        fetchNui('previewGender', { gender: 'male' });
        nationalitySelected = false;
        nationalitySuggestions.classList.add('hidden');
    }

    function showSelectScreen() {
        createScreen.classList.add('hidden');
        selectScreen.classList.remove('hidden');
        closeCalendar();
    }

    btnCreateCancel.addEventListener('click', () => {
        if (characters.some((c) => c.exists)) {
            showSelectScreen();
        }
    });

    function isValidName(value) {
        const trimmed = value.trim();
        return trimmed.length >= 2 && trimmed.length <= 16 && /^[A-Za-zÆØÅæøå'-]+$/.test(trimmed);
    }

    function updateCheck(id, valid) {
        document.getElementById(id).classList.toggle('hidden', !valid);
    }

    // Nationality must be a real pick from NATIONALITIES, not free text --
    // tracked separately from the input's raw text so that typing after a
    // valid pick (without re-selecting) correctly goes back to invalid.
    let nationalitySelected = false;

    function renderNationalitySuggestions() {
        const query = inputNationality.value.trim().toLowerCase();
        const matches = query ? NATIONALITIES.filter((n) => n.toLowerCase().includes(query)) : NATIONALITIES;

        nationalitySuggestions.innerHTML = '';

        if (matches.length === 0) {
            const empty = document.createElement('div');
            empty.className = 'combobox-empty';
            empty.textContent = 'Ingen treff';
            nationalitySuggestions.appendChild(empty);
        } else {
            matches.slice(0, 40).forEach((n) => {
                const el = document.createElement('div');
                el.className = 'combobox-suggestion';
                el.textContent = n;
                el.addEventListener('mousedown', (e) => {
                    // mousedown (not click) so this fires before the
                    // input's own blur hides the list.
                    e.preventDefault();
                    inputNationality.value = n;
                    nationalitySelected = true;
                    nationalitySuggestions.classList.add('hidden');
                    refreshValidation();
                });
                nationalitySuggestions.appendChild(el);
            });
        }

        nationalitySuggestions.classList.remove('hidden');
    }

    inputNationality.addEventListener('focus', renderNationalitySuggestions);
    inputNationality.addEventListener('input', () => {
        nationalitySelected = false;
        renderNationalitySuggestions();
        refreshValidation();
    });
    inputNationality.addEventListener('blur', () => {
        nationalitySuggestions.classList.add('hidden');
        // Typing the exact name of a real entry (case-insensitive) without
        // clicking it still counts, matching how a keyboard-only user would
        // reasonably expect this to work.
        if (!nationalitySelected) {
            const typed = inputNationality.value.trim().toLowerCase();
            nationalitySelected = NATIONALITIES.some((n) => n.toLowerCase() === typed);
        }
        refreshValidation();
    });

    function refreshValidation() {
        updateCheck('check-firstname', isValidName(inputFirstname.value));
        updateCheck('check-lastname', isValidName(inputLastname.value));
        updateCheck('check-nationality', nationalitySelected);
    }

    [inputFirstname, inputLastname].forEach((el) => {
        el.addEventListener('input', refreshValidation);
    });

    genderMale.addEventListener('click', () => {
        if (gender === 'male') return;
        gender = 'male';
        genderMale.classList.add('active');
        genderFemale.classList.remove('active');
        genderThumb.classList.remove('right');
        fetchNui('previewGender', { gender });
    });

    genderFemale.addEventListener('click', () => {
        if (gender === 'female') return;
        gender = 'female';
        genderFemale.classList.add('active');
        genderMale.classList.remove('active');
        genderThumb.classList.add('right');
        fetchNui('previewGender', { gender });
    });

    btnCreateSubmit.addEventListener('click', async () => {
        const firstname = inputFirstname.value.trim();
        const lastname = inputLastname.value.trim();
        const nationality = inputNationality.value.trim();

        if (!isValidName(firstname) || !isValidName(lastname) || !birthdateIso || !nationalitySelected) {
            createError.textContent = 'Fyll ut alle feltene riktig.';
            createError.classList.remove('hidden');
            return;
        }

        createError.classList.add('hidden');
        btnCreateSubmit.disabled = true;
        btnCreateSubmit.textContent = '...';

        const result = await fetchNui('createCharacter', { firstname, lastname, birthdate: birthdateIso, gender, nationality });

        if (result !== 'ok') {
            createError.textContent = 'Kunne ikke opprette karakter. Prøv igjen.';
            createError.classList.remove('hidden');
            btnCreateSubmit.disabled = false;
            btnCreateSubmit.textContent = 'Opprett karakter';
        }
        // On success the resource spawns the player directly and closes the
        // NUI itself -- nothing more to do here.
    });

    // ---------- NUI messages ----------

    window.addEventListener('message', (event) => {
        const { action, data } = event.data || {};

        if (action === 'setCharacters') {
            characters = data.characters;
            tebexUrl = data.tebexUrl || '';
            previewWalkIn = data.previewWalkIn !== false;
            menuCycleLocation.classList.toggle('hidden', data.enableCycleLocation === false);

            // Default to the last-played character (remembered server-side
            // via a resource KVP) if it's still in the list, otherwise the
            // first existing one.
            activeIndex = data.lastCitizenId
                ? characters.findIndex((c) => c.exists && c.citizenid === data.lastCitizenId)
                : -1;
            if (activeIndex === -1) activeIndex = characters.findIndex((c) => c.exists);
            if (activeIndex === -1) activeIndex = 0;

            app.classList.remove('hidden');
            helpPanel.classList.add('hidden');
            renderSlots();
            renderInfo();
            resetDeleteButton();

            if (characters.some((c) => c.exists)) {
                actionBar.classList.remove('hidden');
                showSelectScreen();
            } else {
                actionBar.classList.add('hidden');
                showCreateScreen();
            }
        }

        if (action === 'close') {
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

    if (!window.invokeNative && location.protocol !== 'https:') {
        setTimeout(() => {
            window.dispatchEvent(new MessageEvent('message', {
                data: {
                    action: 'setCharacters',
                    data: {
                        tebexUrl: 'https://your-store.tebex.io',
                        characters: [
                            { exists: true, citizenid: 'ABC123', firstname: 'Randolio', lastname: 'Dev', job: 'Sivilist', birthdate: '1990-04-12' },
                            { exists: false, slot: 2 },
                        ]
                    }
                }
            }));
        }, 300);
    }
})();
