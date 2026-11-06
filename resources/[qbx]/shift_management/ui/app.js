(function () {
  // FruitOS: menyen vises som app på en skjerm i spillet (iframe på nui://).
  const FRUITOS = document.documentElement.classList.contains('fruitos');
  // Shift: i FruitOS gir GetParentResourceName() 'shift_fruitos' (vinduet ligger inni
  // FruitOS), så kallene gikk til feil ressurs og menyen sa alltid «Ingen tilgang».
  const RESOURCE = FRUITOS ? 'shift_management'
    : (window.GetParentResourceName ? GetParentResourceName() : 'shift_management');
  const IS_GAME = typeof window.invokeNative === 'function' || (FRUITOS && location.protocol === 'nui:');

  const state = {
    job: null,
    isPolice: false,
    page: 'dashboard',
    dynamicItems: [],
    citizenid: null,
    allowedSections: [],
  };

  function nui(name, data) {
    return fetch(`https://${RESOURCE}/${name}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(data || {}),
    }).then((r) => r.json()).catch(() => null);
  }

  // ---------------------------------------------------------------- icons

  const ICONS = {
    dashboard: '<path d="M3 13h8V3H3v10zM13 21h8V11h-8v10zM13 3v6h8V3h-8zM3 21h8v-6H3v6z"/>',
    employees: '<rect x="3" y="4" width="18" height="14" rx="2"/><path d="M3 9h18"/><circle cx="8" cy="13.6" r="1.3"/>',
    applications: '<path d="M14 3v5h5"/><path d="M6 3h8l5 5v13a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2z"/><path d="M9 13h6M9 17h6"/>',
    transactions: '<path d="M7 10l5-5 5 5M7 14l5 5 5-5"/>',
    vehicles: '<path d="M3 13l1.5-4.5A2 2 0 0 1 6.4 7h11.2a2 2 0 0 1 1.9 1.5L21 13"/><rect x="3" y="13" width="18" height="6" rx="2"/><circle cx="7.5" cy="19" r="1.5"/><circle cx="16.5" cy="19" r="1.5"/>',
    settings: '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1-1.6 1.7 1.7 0 0 0-1.9.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.9 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1 1.7 1.7 0 0 0-.3-1.9l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.9.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.9-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.9V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z"/>',
    search: '<circle cx="11" cy="11" r="7"/><path d="M21 21l-4.3-4.3"/>',
    user: '<circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/>',
    door: '<path d="M5 21V4a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v17"/><path d="M3 21h18"/><circle cx="15" cy="12" r="1"/>',
    camera: '<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/>',
    target: '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/>',
    warn: '<path d="M12 3l10 18H2z"/><path d="M12 10v5M12 18v.5"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    accesscard: '<rect x="2" y="5" width="20" height="14" rx="2"/><circle cx="8" cy="12" r="2"/><path d="M13 10h6M13 14h4"/>',
  };

  const PAGES = [
    { id: 'dashboard', label: 'Dashboard', icon: 'dashboard' },
    { id: 'employees', label: 'Ansatte', icon: 'employees' },
    { id: 'applications', label: 'Jobbsøknader', icon: 'applications' },
    { id: 'transactions', label: 'Transaksjoner', icon: 'transactions' },
    { id: 'vehicles', label: 'Kjøretøy', icon: 'vehicles', policeOnly: true },
    // jobs-listen speiler Config.Departments i shift_accesscard - hold i sync om flere etater
    // legges til der (egen ressurs, kan ikke leses dynamisk herfra).
    { id: 'accesscard', label: 'Adgangskort', icon: 'accesscard', jobs: ['police', 'ambulance'] },
    { id: 'settings', label: 'Innstillinger', icon: 'settings' },
  ];

  const PAGE_META = {
    dashboard: ['Dashboard', 'Administrer bedriften og de ansatte, alt på ett sted.'],
    employees: ['Ansatte', 'Se og administrer alle ansatte i bedriften.'],
    applications: ['Jobbsøknader', 'Behandle innkommende jobbsøknader.'],
    transactions: ['Transaksjoner', 'Alle inn- og utbetalinger fra bedriftskontoen.'],
    vehicles: ['Kjøretøy', 'Administrer hvem som har tilgang til å kjøpe kjøretøy.'],
    accesscard: ['Adgangskort', 'Tjenestebevis, adgangskort og dørtilganger.'],
    settings: ['Innstillinger', 'Kunngjøringer og verktøy.'],
  };

  // ---------------------------------------------------------------- dom

  const el = {
    app: document.getElementById('app'),
    nav: document.getElementById('nav'),
    content: document.getElementById('content'),
    pageTitle: document.getElementById('page-title'),
    pageSubtitle: document.getElementById('page-subtitle'),
    userName: document.getElementById('user-name'),
    userRole: document.getElementById('user-role'),
    toasts: document.getElementById('toast-container'),
    modalRoot: document.getElementById('modal-root'),
    ddPortal: document.getElementById('dd-portal'),
    screen: document.querySelector('.laptop__screen'),
  };

  // I FruitOS lukkes menyen med vinduets egne knapper; knappen nederst i
  // sidemenyen åpner da Innstillinger i stedet for å logge ut.
  document.getElementById('btn-close').addEventListener('click', () => (FRUITOS ? goTo('settings') : closeApp()));
  // Escape lukker det øverste laget først: nedtrekk, så bekreftelse, så vindu, så menyen.
  document.addEventListener('keydown', (e) => {
    if (e.key !== 'Escape') return;
    const confirmBox = document.querySelector('.confirm-overlay');
    if (openDropdown) closeDropdown();
    else if (confirmBox) confirmBox.querySelector('#confirm-no').click();
    else if (el.modalRoot.querySelector('.modal-overlay')) closeModal();
    else if (!FRUITOS) closeApp();
  });

  window.addEventListener('message', (event) => {
    const data = event.data || {};
    if (data.action === 'open') openApp(data);
    else if (data.action === 'close') animateClose();
    else if (data.action === 'toast') toast(data.message, data.toastType);
    else if (data.action === 'job') updateHeader(data.job);
  });

  const CLOSE_ANIMATION_MS = 660; // matches .laptop.closing sin totale varighet i style.css

  let closeTimer = null;

  //  onDone kjøres etter at animasjonen er ferdig og #app er skjult.
  function animateClose(onDone) {
    if (el.app.classList.contains('hidden') || el.app.classList.contains('closing')) return;

    closeModal();
    closeDropdown();
    el.app.classList.add('closing');

    closeTimer = setTimeout(() => {
      el.app.classList.add('hidden');
      el.app.classList.remove('closing');
      closeTimer = null;
      if (onDone) onDone();
    }, CLOSE_ANIMATION_MS);
  }

  // Lukking spillveren startet med selv (Lua sender allerede 'close'-eventet) trenger ikke
  // sende det tilbake — men når brukeren lukker fra UI-et (X-knapp/Escape), varsler vi Lua.
  function closeApp() {
    // I FruitOS lukkes bare vinduet; 'close' til Lua ville tatt fokuset fra FruitOS.
    if (FRUITOS) { if (window.FruitOS) window.FruitOS.close(); return; }
    animateClose(() => nui('close'));
  }

  function openApp(data) {
    if (closeTimer) { clearTimeout(closeTimer); closeTimer = null; }
    el.app.classList.remove('closing');

    state.job = data.job || {};
    state.isPolice = !!data.isPolice;
    state.dynamicItems = data.dynamicItems || [];
    state.citizenid = data.citizenid || null;
    // Manglende rettigheter gir ingen sider før serveren har bekreftet tilgang.
    state.allowedSections = Array.isArray(data.allowedSections) ? data.allowedSections : [];
    el.userName.textContent = data.name || '-';
    updateHeader(state.job);
    el.app.classList.remove('hidden');
    renderNav();
    goTo(firstAllowedPage());
  }

  function updateHeader(job) {
    el.userRole.textContent = ((job && (job.label || job.name)) || '').toString().toUpperCase();
  }

  // ---------------------------------------------------------------- helpers

  function money(n) { return (Number(n) || 0).toLocaleString('nb-NO') + ' kr'; }

  function fmtDate(v) {
    if (!v) return '-';
    // Tallverdier kan komme som sekunder (Lua os.time()) ELLER millisekunder (TIMESTAMP-
    // kolonner via oxmysql). Sekund-epoker er ~10 siffer (<1e12), ms-epoker er ~13 siffer.
    const d = new Date(typeof v === 'number' && v < 1e12 ? v * 1000 : v);
    if (isNaN(d.getTime())) return String(v);
    return d.toLocaleDateString('nb-NO') + ' ' + d.toLocaleTimeString('nb-NO', { hour: '2-digit', minute: '2-digit' });
  }

  function calendarDate(value) {
    const date = new Date(`${value}T12:00:00`);
    return Number.isNaN(date.getTime()) ? String(value) : date.toLocaleDateString('nb-NO');
  }

  function fmtHours(seconds) {
    seconds = Number(seconds) || 0;
    const h = Math.floor(seconds / 3600);
    const m = Math.floor((seconds % 3600) / 60);
    return `${h}t ${m}m`;
  }

  function esc(s) {
    const d = document.createElement('div');
    d.textContent = s === null || s === undefined ? '' : String(s);
    return d.innerHTML;
  }

  function toast(message, type) {
    if (!message) return;
    const t = document.createElement('div');
    t.className = 'toast' + (type ? ' ' + type : '');
    t.textContent = message;
    el.toasts.appendChild(t);
    setTimeout(() => t.remove(), 4500);
  }

  function openModal(title, bodyHtml, footHtml, wide) {
    closeModal();
    const overlay = document.createElement('div');
    overlay.className = 'modal-overlay';
    overlay.addEventListener('click', (e) => { if (e.target === overlay) closeModal(); });
    overlay.innerHTML = `
      <div class="modal${wide ? ' modal--wide' : ''}">
        <div class="modal__head">
          <h3>${title}</h3>
          <button class="modal__close" data-close type="button">&times;</button>
        </div>
        <div class="modal__body">${bodyHtml}</div>
        ${footHtml ? `<div class="modal__foot">${footHtml}</div>` : ''}
      </div>`;
    overlay.querySelector('[data-close]').addEventListener('click', closeModal);
    el.modalRoot.appendChild(overlay);
    return overlay;
  }

  function closeModal() { el.modalRoot.innerHTML = ''; closeDropdown(); }

  // ---- Bekreftelsesdialog (Ja/Nei, ev. med påkrevd begrunnelse) ----
  // Egen overlay utenfor #modal-root slik at den kan vises OVER en allerede åpen modal
  // (f.eks. søknadsdetaljer) uten at closeModal() fjerner den ved et uhell.
  function confirmDialog({ title, message, confirmLabel = 'Ja', confirmClass = 'btn-primary', withReason = false, reasonLabel = 'Begrunnelse' }) {
    return new Promise((resolve) => {
      const overlay = document.createElement('div');
      overlay.className = 'modal-overlay confirm-overlay';
      overlay.style.zIndex = '2500';
      overlay.innerHTML = `
        <div class="modal" style="width:min(420px,100%);">
          <div class="modal__head"><h3>${esc(title)}</h3></div>
          <div class="modal__body">
            <p style="margin:0 0 ${withReason ? '12px' : '0'};font-size:12.5px;color:var(--text-dim);">${esc(message)}</p>
            ${withReason ? `<div class="field" style="margin:0;"><label>${esc(reasonLabel)}</label><textarea id="confirm-reason" placeholder="Skriv en begrunnelse..."></textarea></div>` : ''}
          </div>
          <div class="modal__foot">
            <button type="button" class="btn" id="confirm-no">Avbryt</button>
            <button type="button" class="btn ${confirmClass}" id="confirm-yes" ${withReason ? 'disabled' : ''}>${esc(confirmLabel)}</button>
          </div>
        </div>`;
      el.screen.appendChild(overlay);

      const finish = (result) => { overlay.remove(); resolve(result); };
      overlay.addEventListener('click', (e) => { if (e.target === overlay) finish(null); });
      overlay.querySelector('#confirm-no').addEventListener('click', () => finish(null));

      const yesBtn = overlay.querySelector('#confirm-yes');
      if (withReason) {
        const reasonInput = overlay.querySelector('#confirm-reason');
        reasonInput.addEventListener('input', () => { yesBtn.disabled = !reasonInput.value.trim(); });
        yesBtn.addEventListener('click', () => finish(reasonInput.value.trim() || null));
      } else {
        yesBtn.addEventListener('click', () => finish(true));
      }
    });
  }

  // ---- Egen temaet dropdown (native <select> kan ikke stiles fullt ut i CEF) ----
  // Menyen rendres i #dd-portal (utenfor modalens overflow:auto) og posisjoneres
  // manuelt under triggeren, slik at den aldri klippes og alltid vises i sin helhet.

  let openDropdown = null; // { id, items, onChange }

  function buildDropdown(id, items, selectedValue, placeholder) {
    const selected = items.find((i) => String(i.value) === String(selectedValue));
    return `
      <div class="dd" id="${id}" data-value="${selected ? esc(selected.value) : ''}">
        <button type="button" class="dd__trigger">
          <span class="dd__label">${selected ? esc(selected.label) : esc(placeholder || 'Velg...')}</span>
          <svg viewBox="0 0 24 24" class="icon dd__chevron"><path d="M6 9l6 6 6-6"/></svg>
        </button>
      </div>`;
  }

  function closeDropdown() {
    if (!openDropdown) return;
    const root = document.getElementById(openDropdown.id);
    if (root) root.classList.remove('open');
    el.ddPortal.innerHTML = '';
    openDropdown = null;
  }

  function positionDropdownMenu(root, menu) {
    const trigger = root.querySelector('.dd__trigger');
    const screenRect = el.screen.getBoundingClientRect();
    const triggerRect = trigger.getBoundingClientRect();
    const top = triggerRect.bottom - screenRect.top + 6;
    const left = triggerRect.left - screenRect.left;
    const maxLeft = screenRect.width - triggerRect.width - 8;
    menu.style.top = `${top}px`;
    menu.style.left = `${Math.max(4, Math.min(left, maxLeft))}px`;
    menu.style.width = `${triggerRect.width}px`;

    // Snu menyen oppover hvis den ellers ville gått utenfor skjermen nederst.
    const menuHeight = menu.offsetHeight;
    if (top + menuHeight > screenRect.height - 8) {
      menu.style.top = `${Math.max(4, triggerRect.top - screenRect.top - menuHeight - 6)}px`;
    }
  }

  function openDropdownMenu(id, items, onChange) {
    const root = document.getElementById(id);
    if (!root) return;

    document.querySelectorAll('.dd.open').forEach((d) => d.classList.remove('open'));
    root.classList.add('open');
    openDropdown = { id, items, onChange };

    const selectedValue = root.dataset.value;
    const menu = document.createElement('div');
    menu.className = 'dd__menu';
    menu.innerHTML = items.length
      ? items.map((i) => `<div class="dd__option${String(i.value) === String(selectedValue) ? ' active' : ''}" data-value="${esc(i.value)}">${esc(i.label)}</div>`).join('')
      : '<div class="dd__empty">Ingen valg tilgjengelig</div>';

    menu.querySelectorAll('.dd__option').forEach((opt) => {
      opt.addEventListener('click', (e) => {
        e.stopPropagation();
        root.dataset.value = opt.dataset.value;
        root.querySelector('.dd__label').textContent = opt.textContent;
        closeDropdown();
        if (onChange) onChange(opt.dataset.value, opt.textContent);
      });
    });

    el.ddPortal.innerHTML = '';
    el.ddPortal.appendChild(menu);
    positionDropdownMenu(root, menu);
  }

  function wireDropdown(id, items, onChange) {
    const root = document.getElementById(id);
    if (!root) return;
    root.querySelector('.dd__trigger').addEventListener('click', (e) => {
      e.stopPropagation();
      if (openDropdown && openDropdown.id === id) { closeDropdown(); return; }
      openDropdownMenu(id, items, onChange);
    });
  }

  function ddValue(id) {
    const root = document.getElementById(id);
    return root ? root.dataset.value : null;
  }

  document.addEventListener('click', closeDropdown);
  // capture:true fanger scroll på ethvert overflow-element, inkludert menyens EGEN
  // scrollbare liste — ekskluder den eksplisitt, ellers lukkes menyen idet man ruller i den.
  document.addEventListener('scroll', (e) => {
    if (openDropdown && e.target && e.target.closest && e.target.closest('.dd__menu')) return;
    closeDropdown();
  }, true);

  function toDateKey(d) {
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
  }

  function renderHeatmap(container, duty) {
    if (!container) return;
    const daily = duty?.daily || [];
    const map = new Map(daily.map(d => [d.date, Number(d.seconds) || 0]));
    const parse = key => new Date(`${key}T12:00:00`);
    const todayKey = duty?.currentDate || toDateKey(new Date());
    const today = parse(todayKey);
    const firstKey = duty?.employmentStart || daily.map(d => d.date).sort()[0] || todayKey;
    const first = parse(firstKey > todayKey ? todayKey : firstKey);
    const monday = date => { const d = new Date(date); d.setDate(d.getDate() - (d.getDay() + 6) % 7); return d; };
    const firstWeek = monday(first);
    const currentWeek = monday(today);
    const weekCount = Math.round((Date.UTC(currentWeek.getFullYear(), currentWeek.getMonth(), currentWeek.getDate()) - Date.UTC(firstWeek.getFullYear(), firstWeek.getMonth(), firstWeek.getDate())) / 604800000) + 1;
    const pageSize = 12;
    let lastWeek = weekCount - 1;
    const colors = ['var(--surface-alt)', 'rgba(0,180,200,.28)', 'rgba(0,180,200,.52)', 'rgba(0,180,200,.76)', 'var(--accent)'];
    function draw() {
      const startWeek = Math.max(0, lastWeek - pageSize + 1);
      const start = new Date(firstWeek); start.setDate(start.getDate() + startWeek * 7);
      const end = new Date(firstWeek); end.setDate(end.getDate() + lastWeek * 7 + 6);
      if (end > today) end.setTime(today.getTime());
      const visibleStart = start < first ? first : start;
      const columns = [];
      for (let week = startWeek; week <= lastWeek; week++) {
        const cells = [];
        for (let day = 0; day < 7; day++) {
          const date = new Date(firstWeek); date.setDate(date.getDate() + week * 7 + day);
          const key = toDateKey(date);
          if (date < first || date > today) { cells.push('<span class="heatmap__blank" aria-hidden="true"></span>'); continue; }
          const seconds = map.get(key) || 0;
          const level = seconds <= 0 ? 0 : seconds < 3600 ? 1 : seconds < 10800 ? 2 : seconds < 21600 ? 3 : 4;
          const label = `${date.toLocaleDateString('nb-NO', {weekday:'long', day:'numeric', month:'long', year:'numeric'})} · ${fmtHours(seconds)}${key === todayKey ? ' · I dag' : ''}`;
          cells.push(`<button type="button" class="heatmap__cell${key === todayKey ? ' heatmap__cell--today' : ''}" data-date="${key}" data-tooltip="${esc(label)}" aria-label="${esc(label)}" ${key === todayKey ? 'aria-current="date"' : ''} style="--cell-color:${colors[level]}"></button>`);
        }
        columns.push(`<div class="heatmap__week">${cells.join('')}</div>`);
      }
      container.innerHTML = `
        <div class="duty-calendar__head"><span>${esc(calendarDate(toDateKey(visibleStart)))} – ${esc(calendarDate(toDateKey(end)))}</span>
          <div class="btn-row"><button type="button" class="btn duty-calendar__nav" data-calendar="older" aria-label="Vis eldre uker" ${startWeek === 0 ? 'disabled' : ''}>‹</button><button type="button" class="btn duty-calendar__nav" data-calendar="today" ${lastWeek === weekCount-1 ? 'disabled' : ''}>I dag</button><button type="button" class="btn duty-calendar__nav" data-calendar="newer" aria-label="Vis nyere uker" ${lastWeek === weekCount-1 ? 'disabled' : ''}>›</button></div>
        </div>
        <div class="duty-calendar__body"><div class="heatmap__days" aria-hidden="true">${['Man','Tir','Ons','Tor','Fre','Lør','Søn'].map(d => `<span>${d}</span>`).join('')}</div><div class="heatmap">${columns.join('')}</div></div>
        <div class="heatmap__legend"><span>Mindre</span>${colors.map(c => `<span class="heatmap__key" style="background:${c}"></span>`).join('')}<span>Mer</span><span class="heatmap__today-key">I dag</span></div>
        <div class="heatmap-tooltip" role="tooltip" id="duty-day-tooltip" hidden></div>`;
      container.querySelector('[data-calendar="older"]').onclick = () => { lastWeek = Math.max(0, startWeek - 1); draw(); };
      container.querySelector('[data-calendar="newer"]').onclick = () => { lastWeek = Math.min(weekCount - 1, lastWeek + pageSize); draw(); };
      container.querySelector('[data-calendar="today"]').onclick = () => { lastWeek = weekCount - 1; draw(); };
      const tooltip = container.querySelector('.heatmap-tooltip');
      container.querySelectorAll('[data-tooltip]').forEach(cell => {
        const show = () => {
          tooltip.textContent = cell.dataset.tooltip;
          tooltip.hidden = false;
          cell.setAttribute('aria-describedby', 'duty-day-tooltip');
        };
        const hide = () => { tooltip.hidden = true; cell.removeAttribute('aria-describedby'); };
        cell.addEventListener('mouseenter', show);
        cell.addEventListener('mouseleave', hide);
        cell.addEventListener('focus', show);
        cell.addEventListener('blur', hide);
      });
    }
    draw();
  }

  // ---------------------------------------------------------------- nav

  // isBoss kan se en fane (jobb/politi-krav), MEN sjefen som apnet menyen for akkurat denne
  // ansatte kan i tillegg ha innskrenket hvilke faner de far bruke (state.allowedSections,
  // satt via Ansattdetaljer -> "Sjefsmeny-tilganger") - se server/sv_permissions.lua.
  function isSectionAllowed(pageId) {
    const meta = PAGES.find((p) => p.id === pageId);
    if (!meta) return state.allowedSections.includes(pageId);
    if (meta.policeOnly && !state.isPolice) return false;
    if (meta.jobs && !meta.jobs.includes(state.job && state.job.name)) return false;
    if (state.allowedSections && !state.allowedSections.includes(pageId)) return false;
    return true;
  }

  function firstAllowedPage() {
    const found = PAGES.find((p) => isSectionAllowed(p.id));
    return found ? found.id : null;
  }

  function renderNav() {
    el.nav.innerHTML = '';
    PAGES.forEach((p) => {
      if (!isSectionAllowed(p.id)) return;
      if (FRUITOS && p.id === 'settings') return; // ligger nederst i stedet for logg ut
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'nav-btn' + (state.page === p.id ? ' active' : '');
      btn.title = p.label;
      btn.innerHTML = `<svg viewBox="0 0 24 24" class="icon">${ICONS[p.icon]}</svg><span>${esc(p.label)}</span>`;
      btn.addEventListener('click', () => goTo(p.id));
      el.nav.appendChild(btn);
    });
    if (FRUITOS) {
      const bottom = document.getElementById('btn-close');
      bottom.hidden = !isSectionAllowed('settings');
      bottom.className = 'nav-btn' + (state.page === 'settings' ? ' active' : '');
      bottom.title = 'Innstillinger';
      bottom.innerHTML = `<svg viewBox="0 0 24 24" class="icon">${ICONS.settings}</svg><span>Innstillinger</span>`;
    }
  }

  // Hver navigasjon får et nytt nummer. En side som fortsatt venter på data når brukeren har
  // byttet fane, skal ikke tegne over den nye siden.
  let navSeq = 0;
  const stillOn = (page, seq) => state.page === page && seq === navSeq;

  function goTo(page) {
    if (!isSectionAllowed(page)) page = firstAllowedPage();
    navSeq++;
    if (!page) { el.content.innerHTML = '<div class="empty-state">Ingen tilgjengelige sider. Be ledelsen om tilgang.</div>'; return; }
    if (page !== 'accesscard') stopAcRefresh();
    state.page = page;
    renderNav();
    const meta = PAGE_META[page] || ['', ''];
    el.pageTitle.textContent = meta[0];
    el.pageSubtitle.textContent = meta[1];
    el.content.innerHTML = '<div class="spinner-wrap"><div class="spinner"></div></div>';
    (RENDERERS[page] || (() => {}))();
  }

  // ---------------------------------------------------------------- dashboard

  async function renderDashboard() {
    const seq = navSeq;
    const data = await nui('getDashboard');
    if (!stillOn('dashboard', seq)) return;
    if (!data) { el.content.innerHTML = '<div class="empty-state">Ingen tilgang.</div>'; return; }

    const chart = data.chart || [];
    const maxVal = Math.max(1, ...chart.map((d) => Math.max(d.deposits, d.withdrawals)));

    const eco = data.economy || {};
    const ecoBanner = eco.status === 'bankrupt'
      ? '<div class="eco-banner eco-banner--danger"><strong>Konkurs</strong><span>Bedriften er slått konkurs. Kontoen er frosset og ingen kan ansettes før staten (admin) gjenåpner den.</span></div>'
      : eco.status === 'insolvent'
        ? `<div class="eco-banner eco-banner--warning"><strong>Betalingsproblemer</strong><span>Bedriften har ikke penger til lønn. Sett inn minst ${money(eco.payroll)} innen ${eco.hoursLeft} timer, ellers blir den slått konkurs.</span></div>`
        : '';
    const paySub = eco.public
      ? 'Staten dekker lønn når kontoen er tom'
      : `Lønn per ${eco.payEvery || 30} min: ${money(eco.payroll)}`;

    el.content.innerHTML = `
      ${ecoBanner}
      <div class="stat-grid">
        <div class="stat-card"><div class="label">Totalt ansatte</div><div class="value">${data.totalEmployees}</div><div class="sub">Alle ansatte i bedriften</div></div>
        <div class="stat-card"><div class="label">Totalt grader</div><div class="value">${data.totalRanks}</div><div class="sub">Definerte stillingsgrader</div></div>
        <div class="stat-card"><div class="label">Jobbsøknader</div><div class="value">${data.pendingApplications}</div><div class="sub">Venter på behandling</div></div>
        <div class="stat-card"><div class="label">Bedriftssaldo</div><div class="value">${money(data.balance)}</div><div class="sub">${esc(paySub)}</div></div>
      </div>

      <div class="grid-2">
        <div class="stack">
          <div class="panel">
            <div class="panel__head">
              <div><h3>Innskudd vs Uttak</h3><p>Siste ${chart.length || 0} dager</p></div>
              <div class="chart__legend"><span><i style="background:var(--success)"></i>Innskudd</span><span><i style="background:var(--danger)"></i>Uttak</span></div>
            </div>
            <div class="chart">${chart.length ? chart.map((d) => renderChartCol(d, maxVal)).join('') : '<div class="empty-state">Ingen data enda.</div>'}</div>
          </div>

          <div class="panel">
            <div class="panel__head"><div><h3>Bedriftshandlinger</h3><p>Sett inn eller ta ut fra bedriftskontoen</p></div><span class="badge badge-green">Saldo ${money(data.balance)}</span></div>
            <div class="amount-row">
              ${[1000, 5000, 10000, 50000, 100000].map((a) => `<button type="button" class="btn amount-btn" data-amount="${a}">${money(a)}</button>`).join('')}
            </div>
            <div class="field"><input type="number" id="custom-amount" placeholder="Egendefinert beløp..." min="1" /></div>
            <div class="btn-row">
              <button type="button" class="btn btn-success btn-block" id="btn-deposit">Sett inn</button>
              <button type="button" class="btn btn-danger btn-block" id="btn-withdraw">Ta ut</button>
            </div>
          </div>
        </div>

        <div class="stack">
          <div class="panel">
            <div class="panel__head"><h3>Ansatte pålogget</h3></div>
            ${(data.employees || []).filter((e) => e.online).map((e) => `
              <div style="display:flex;align-items:center;justify-content:space-between;padding:7px 0;font-size:12.5px;">
                <span><span class="pill-dot online"></span>${esc(e.name)}</span>
                <span class="badge badge-gray">${esc((e.grade && e.grade.name) || '')}</span>
              </div>`).join('') || '<div class="empty-state">Ingen pålogget.</div>'}
          </div>

          <div class="panel">
            <div class="panel__head"><h3>Siste transaksjoner</h3></div>
            ${(data.recentTransactions || []).map((t) => `
              <div style="display:flex;justify-content:space-between;align-items:center;padding:7px 0;font-size:12px;border-bottom:1px solid var(--border);">
                <span class="badge ${t.type === 'deposit' ? 'badge-green' : 'badge-red'}">${t.type === 'deposit' ? 'Innskudd' : 'Uttak'}</span>
                <span>${money(t.amount)}</span>
              </div>`).join('') || '<div class="empty-state">Ingen transaksjoner.</div>'}
          </div>
        </div>
      </div>
    `;

    el.content.querySelectorAll('.amount-btn').forEach((b) => b.addEventListener('click', () => {
      document.getElementById('custom-amount').value = b.dataset.amount;
    }));
    document.getElementById('btn-deposit').disabled = !state.allowedSections.includes('transactions');
    document.getElementById('btn-withdraw').disabled = !state.allowedSections.includes('transactions');
    document.getElementById('btn-deposit').addEventListener('click', () => handleSocietyAction('depositSociety'));
    document.getElementById('btn-withdraw').addEventListener('click', () => handleSocietyAction('withdrawSociety'));
  }

  function renderChartCol(d, maxVal) {
    const depH = Math.round((d.deposits / maxVal) * 132);
    const witH = Math.round((d.withdrawals / maxVal) * 132);
    const date = new Date(d.day);
    const label = isNaN(date.getTime()) ? d.day : date.toLocaleDateString('nb-NO', { weekday: 'short' });
    return `
      <div class="chart__col">
        <div class="chart__bars">
          <div class="chart__bar chart__bar--dep" style="height:${Math.max(depH, 2)}px" title="Innskudd: ${money(d.deposits)}"></div>
          <div class="chart__bar chart__bar--wit" style="height:${Math.max(witH, 2)}px" title="Uttak: ${money(d.withdrawals)}"></div>
        </div>
        <div class="chart__label">${label}</div>
      </div>`;
  }

  async function handleSocietyAction(action) {
    const input = document.getElementById('custom-amount');
    const amount = Number(input.value);
    if (!amount || amount <= 0) { toast('Skriv inn et gyldig beløp.', 'error'); return; }
    const result = await nui(action, { amount });
    if (result && result.ok) { toast(result.message, 'success'); if (state.page === 'dashboard') renderDashboard(); }
    else toast((result && result.message) || 'Noe gikk galt.', 'error');
  }

  // ---------------------------------------------------------------- employees

  let employeesCache = [];

  async function renderEmployees() {
    const seq = navSeq;
    const employees = await nui('getEmployees');
    if (!stillOn('employees', seq)) return;
    employeesCache = employees || [];

    const total = employeesCache.length;
    const avgSalary = total ? Math.round(employeesCache.reduce((s, e) => s + (e.payment || 0), 0) / total) : 0;
    const citizenids = employeesCache.map((e) => e.citizenid);
    const avgSecondsPerDay = citizenids.length ? await nui('getDutyAverage', { citizenids }) : 0;
    if (!stillOn('employees', seq)) return;

    el.content.innerHTML = `
      <div class="stat-grid">
        <div class="stat-card"><div class="label">Totalt ansatte</div><div class="value">${total}</div><div class="sub">Alle ansatte i bedriften</div></div>
        <div class="stat-card"><div class="label">Pålogget nå</div><div class="value">${employeesCache.filter((e) => e.online).length}</div><div class="sub">På vakt nå</div></div>
        <div class="stat-card"><div class="label">Snitt arbeidstid</div><div class="value">${fmtHours(avgSecondsPerDay)}</div><div class="sub">Daglig snitt (14d)</div></div>
        <div class="stat-card"><div class="label">Snittlønn</div><div class="value">${money(avgSalary)}</div><div class="sub">Basert på grad</div></div>
      </div>

      <div class="panel">
        <div class="panel__head">
          <div class="search"><svg viewBox="0 0 24 24" class="icon" style="width:14px;height:14px;">${ICONS.search}</svg><input id="emp-search" placeholder="Søk etter ansatt..." /></div>
          <button type="button" class="btn btn-primary" id="btn-add-employee">+ Ansett spiller</button>
        </div>
        <div class="table-wrap">
          <table class="table">
            <thead><tr><th>Ansatt</th><th>Grad</th><th>Kjønn</th><th>Status</th></tr></thead>
            <tbody id="emp-rows"></tbody>
          </table>
        </div>
      </div>
    `;

    renderEmployeeRows(employeesCache);
    document.getElementById('emp-search').addEventListener('input', (e) => {
      const q = e.target.value.toLowerCase();
      renderEmployeeRows(employeesCache.filter((emp) => emp.name.toLowerCase().includes(q)));
    });
    document.getElementById('btn-add-employee').addEventListener('click', openAddEmployeeModal);
  }

  function renderEmployeeRows(list) {
    const tbody = document.getElementById('emp-rows');
    if (!list.length) { tbody.innerHTML = '<tr class="empty-row"><td colspan="4">Ingen ansatte funnet.</td></tr>'; return; }
    tbody.innerHTML = list.map((e) => `
      <tr class="clickable" data-cid="${esc(e.citizenid)}">
        <td>${esc(e.name)}</td>
        <td><span class="badge badge-cyan">${esc((e.grade && e.grade.name) || '-')}</span></td>
        <td>${e.gender === 1 ? 'Kvinne' : 'Mann'}</td>
        <td>${e.onduty ? '<span class="badge badge-green">På vakt</span>' : e.online ? '<span class="badge badge-gray">Pålogget · av vakt</span>' : '<span class="badge badge-red">Frakoblet</span>'}</td>
      </tr>`).join('');
    tbody.querySelectorAll('tr[data-cid]').forEach((row) => row.addEventListener('click', () => openEmployeeModal(row.dataset.cid)));
  }

  async function openAddEmployeeModal() {
    const seq = navSeq;
    const [nearby, grades] = await Promise.all([nui('getNearbyPlayers'), nui('getGrades')]);
    if (!stillOn('employees', seq)) return;

    const targetItems = (nearby || []).map((p) => ({ value: p.id, label: `${p.name} (${p.citizenid})` }));
    const gradeItems = (grades || []).map((g) => ({ value: g.level, label: `${g.name} (grad ${g.level})` }));

    const bodyHtml = `
      <div class="field">
        <label>Spiller i nærheten</label>
        ${buildDropdown('hire-target', targetItems, targetItems[0] && targetItems[0].value, 'Ingen spillere i nærheten')}
      </div>
      <div class="field">
        <label>Startgrad</label>
        ${buildDropdown('hire-grade', gradeItems, gradeItems[0] && gradeItems[0].value, 'Ingen grader tilgjengelig')}
      </div>
    `;
    const footHtml = '<button type="button" class="btn btn-primary" id="hire-confirm">Ansett</button>';
    openModal('Ansett spiller', bodyHtml, footHtml);
    wireDropdown('hire-target', targetItems);
    wireDropdown('hire-grade', gradeItems);

    document.getElementById('hire-confirm').addEventListener('click', async () => {
      const source = ddValue('hire-target');
      const grade = ddValue('hire-grade');
      if (!source) { toast('Ingen spiller valgt.', 'error'); return; }
      const result = await nui('hireEmployee', { source, grade });
      if (!result?.ok) { toast(result?.message || 'Endringen kunne ikke lagres.', 'error'); return; }
      toast('Ansatt lagt til.', 'success');
      closeModal();
      renderEmployees();
    });
  }

  async function openEmployeeModal(citizenid) {
    const emp = employeesCache.find((e) => e.citizenid === citizenid);
    if (!emp) return;

    const isSelf = !!state.citizenid && citizenid === state.citizenid;
    const canEdit = !isSelf && Number(emp.grade?.level) < Number(state.job?.grade?.level);
    const canDelegate = canEdit && state.allowedSections.includes('manage_access');
    const seq = navSeq;
    const [grades, duty, allowedSections] = await Promise.all([
      nui('getGrades'),
      nui('getDutyStats', { citizenid }),
      nui('getBossSections', { citizenid }),
    ]);
    if (!stillOn('employees', seq)) return;
    const gradeItems = (grades || []).map((g) => ({ value: g.level, label: `${g.name} (grad ${g.level})` }));
    const currentGrade = emp.grade ? emp.grade.level : null;
    const empSections = Array.isArray(allowedSections) ? allowedSections : [];

    // Samme faner som PAGES (minus policeOnly/jobs-begrensede som uansett aldri vises for denne
    // personen sin etat) - navngitt etter samme id-er som server/sv_permissions.lua forventer.
    const sectionToggles = [...PAGES, {id:'manage_access', label:'Delegere sjefsmenytilganger'}]
      .filter((p) => state.allowedSections.includes(p.id))
      .filter((p) => (!p.policeOnly || state.isPolice) && (!p.jobs || p.jobs.includes(state.job && state.job.name)))
      .map((p) => `
        <label class="access-toggle">${esc(p.label)}
          <span class="switch"><input type="checkbox" data-section="${esc(p.id)}" ${empSections.includes(p.id) ? 'checked' : ''}><span class="track"></span></span>
        </label>`).join('');

    const bodyHtml = `
      <div class="field-row">
        <div class="field"><label>Navn</label><div>${esc(emp.name)}</div></div>
        <div class="field"><label>Nåværende grad</label><div>${esc((emp.grade && emp.grade.name) || '-')}</div></div>
      </div>

      ${!canEdit ? '<div class="empty-state" style="margin:0 0 12px;">Du kan bare endre ansatte med lavere grad enn din egen.</div>' : `
      <div class="panel" style="margin:0 0 12px;">
        <div class="panel__head"><h3>Endre grad</h3></div>
        <div class="field-row">
          <div class="field" style="flex:1;margin-bottom:0;">
            ${buildDropdown('grade-select', gradeItems, currentGrade, 'Velg grad')}
          </div>
          <button type="button" class="btn btn-primary" id="btn-promote">Sett grad</button>
        </div>
      </div>

      <div class="panel" style="margin:0 0 12px;">
        <div class="panel__head"><h3>Bonus</h3></div>
        <div class="field-row">
          <div class="field" style="flex:1;margin-bottom:0;"><input type="number" id="bonus-amount" placeholder="Beløp" min="1" /></div>
          <button type="button" class="btn btn-warning" id="btn-bonus">Gi bonus</button>
        </div>
      </div>

      <div class="panel" style="margin:0 0 12px;${canDelegate ? '' : 'display:none;'}">
        <div class="panel__head"><div><h3>Sjefsmeny-tilganger</h3><p>Gi menytilgang uten å endre stillingsgrad. Ingen valg betyr ingen tilgang. Du kan bare delegere egne rettigheter.</p></div></div>
        <div class="access-grid">${sectionToggles}</div>
        <div class="btn-row" style="margin-top:10px;"><button type="button" class="btn btn-primary" id="btn-save-sections">Lagre tilganger</button></div>
      </div>`}

      <div class="panel" style="margin:0;">
        <div class="panel__head"><h3>Arbeidstid</h3></div>
        <div class="stat-grid" style="grid-template-columns:repeat(3,1fr);margin-bottom:10px;">
          <div class="stat-card"><div class="label">14 dager</div><div class="value">${fmtHours(duty && duty.last14Days)}</div></div>
          <div class="stat-card"><div class="label">30 dager</div><div class="value">${fmtHours(duty && duty.last30Days)}</div></div>
          <div class="stat-card"><div class="label">Totalt</div><div class="value">${fmtHours(duty && duty.totalAllTime)}</div></div>
        </div>
        ${!duty ? '<div class="empty-state">Arbeidstid kunne ikke hentes. Prøv igjen.</div>' : '<div id="duty-heatmap" class="duty-calendar"></div>'}
      </div>
    `;

    const footHtml = !canEdit ? '' : '<button type="button" class="btn btn-danger" id="btn-fire">Si opp ansatt</button>';
    openModal(`Ansattdetaljer — ${esc(emp.name)}`, bodyHtml, footHtml, true);
    renderHeatmap(document.getElementById('duty-heatmap'), duty);

    if (!canEdit) return;

    wireDropdown('grade-select', gradeItems);

    document.getElementById('btn-promote').addEventListener('click', async () => {
      const level = ddValue('grade-select');
      const match = gradeItems.find((g) => String(g.value) === String(level));
      const gradeName = match ? match.label.replace(/\s*\(grad \d+\)$/, '') : '';
      const result = await nui('promoteEmployee', { citizenid, grade: level, gradename: gradeName });
      if (!result?.ok) { toast(result?.message || 'Endringen kunne ikke lagres.', 'error'); return; }
      toast('Grad oppdatert.', 'success');
      closeModal();
      renderEmployees();
    });

    document.getElementById('btn-bonus').disabled = !state.allowedSections.includes('transactions');
    document.getElementById('btn-bonus').addEventListener('click', async () => {
      const amount = Number(document.getElementById('bonus-amount').value);
      if (!amount || amount <= 0) { toast('Skriv inn et gyldig beløp.', 'error'); return; }
      const result = await nui('giveBonus', { citizenid, amount });
      if (result && result.ok) toast(result.message, 'success');
      else toast((result && result.message) || 'Noe gikk galt.', 'error');
    });

    document.getElementById('btn-fire').addEventListener('click', async () => {
      const confirmed = await confirmDialog({title: 'Si opp ansatt', message: `Vil du si opp ${emp.name}? Jobb og sjefsmenytilganger fjernes.`, confirmClass: 'btn-danger'});
      if (!confirmed) return;
      const result = await nui('fireEmployee', { citizenid });
      if (!result?.ok) { toast(result?.message || 'Endringen kunne ikke lagres.', 'error'); return; }
      toast('Ansatt sagt opp.', 'success');
      closeModal();
      renderEmployees();
    });

    document.querySelector('[data-section="manage_access"]')?.addEventListener('change', (event) => {
      if (event.target.checked) document.querySelector('[data-section="employees"]').checked = true;
    });
    document.getElementById('btn-save-sections').addEventListener('click', async () => {
      const sections = Array.from(document.querySelectorAll('#modal-root input[data-section]:checked')).map((c) => c.dataset.section);
      const result = await nui('setBossSections', { citizenid, sections });
      if (!result?.ok) { toast(result?.message || 'Endringen kunne ikke lagres.', 'error'); return; }
      toast('Sjefsmeny-tilganger lagret.', 'success');
    });
  }

  // ---------------------------------------------------------------- applications

  let applicationsCache = [];
  let applicationsPage = 1;
  const APPLICATIONS_PAGE_SIZE = 8;

  function statusBadge(status) {
    const map = {
      pending: ['badge-yellow', 'Venter'],
      under_review: ['badge-cyan', 'Under vurdering'],
      approved: ['badge-green', 'Godkjent'],
      rejected: ['badge-red', 'Avslått'],
    };
    const entry = map[status] || ['badge-gray', status || '-'];
    return `<span class="badge ${entry[0]}">${entry[1]}</span>`;
  }

  async function renderApplications() {
    const seq = navSeq;
    const apps = await nui('getApplications');
    if (!stillOn('applications', seq)) return;
    applicationsCache = apps || [];
    applicationsPage = 1;
    renderApplicationsView();
  }

  function renderApplicationsView() {
    const counts = { pending: 0, under_review: 0, approved: 0, rejected: 0 };
    applicationsCache.forEach((a) => { counts[a.status] = (counts[a.status] || 0) + 1; });

    el.content.innerHTML = `
      <div class="stat-grid">
        <div class="stat-card"><div class="label">Totalt søknader</div><div class="value">${applicationsCache.length}</div></div>
        <div class="stat-card"><div class="label">Venter</div><div class="value">${counts.pending}</div></div>
        <div class="stat-card"><div class="label">Under vurdering</div><div class="value">${counts.under_review}</div></div>
        <div class="stat-card"><div class="label">Godkjent</div><div class="value">${counts.approved}</div></div>
        <div class="stat-card"><div class="label">Avslått</div><div class="value">${counts.rejected}</div></div>
      </div>

      <div class="panel">
        <div class="panel__head">
          <div class="search"><svg viewBox="0 0 24 24" class="icon" style="width:14px;height:14px;">${ICONS.search}</svg><input id="app-search" placeholder="Søk i søknader..." /></div>
        </div>
        <div class="table-wrap">
          <table class="table">
            <thead><tr><th>ID</th><th>Navn</th><th>Status</th><th>Behandlet av</th><th>Sendt inn</th></tr></thead>
            <tbody id="app-rows"></tbody>
          </table>
        </div>
        <div class="pagination" id="app-pagination"></div>
      </div>
    `;

    let filtered = applicationsCache;
    document.getElementById('app-search').addEventListener('input', (e) => {
      const q = e.target.value.toLowerCase();
      filtered = applicationsCache.filter((a) => (a.name || '').toLowerCase().includes(q));
      applicationsPage = 1;
      paintApplicationRows(filtered);
    });

    paintApplicationRows(filtered);
  }

  function paintApplicationRows(list) {
    const totalPages = Math.max(1, Math.ceil(list.length / APPLICATIONS_PAGE_SIZE));
    applicationsPage = Math.min(applicationsPage, totalPages);
    const start = (applicationsPage - 1) * APPLICATIONS_PAGE_SIZE;
    const pageItems = list.slice(start, start + APPLICATIONS_PAGE_SIZE);

    const tbody = document.getElementById('app-rows');
    tbody.innerHTML = pageItems.length ? pageItems.map((a) => `
      <tr class="clickable" data-id="${a.id}">
        <td>${a.id}</td>
        <td>${esc(a.name)}</td>
        <td>${statusBadge(a.status)}</td>
        <td>${esc(a.reviewed_by || '-')}</td>
        <td>${fmtDate(a.submitted_at)}</td>
      </tr>`).join('') : '<tr class="empty-row"><td colspan="5">Ingen søknader funnet.</td></tr>';

    tbody.querySelectorAll('tr[data-id]').forEach((row) => row.addEventListener('click', () => openApplicationModal(Number(row.dataset.id), list)));

    document.getElementById('app-pagination').innerHTML = `
      <button type="button" class="btn btn-sm" id="app-prev" ${applicationsPage <= 1 ? 'disabled' : ''}>‹</button>
      <span>Side ${applicationsPage} / ${totalPages}</span>
      <button type="button" class="btn btn-sm" id="app-next" ${applicationsPage >= totalPages ? 'disabled' : ''}>›</button>`;
    document.getElementById('app-prev').addEventListener('click', () => { applicationsPage--; paintApplicationRows(list); });
    document.getElementById('app-next').addEventListener('click', () => { applicationsPage++; paintApplicationRows(list); });
  }

  function openApplicationModal(id, list) {
    const app = list.find((a) => a.id === id);
    if (!app) return;

    const qa = Array.isArray(app.info) ? app.info : [];
    const bodyHtml = `
      <div class="field-row">
        <div class="field"><label>Navn</label><div>${esc(app.name)}</div></div>
        <div class="field"><label>Sendt inn</label><div>${fmtDate(app.submitted_at)}</div></div>
      </div>
      <div style="margin:14px 0 8px;font-size:11px;text-transform:uppercase;letter-spacing:.05em;color:var(--text-dim);">Søknadsspørsmål</div>
      ${qa.length ? qa.map((item) => `<div class="qa-item"><div class="q">${esc(item.question)}</div><div class="a">${esc(item.answer || '-')}</div></div>`).join('') : '<div class="empty-state">Ingen svar registrert.</div>'}
      <div class="field" style="margin-top:14px;">
        <label>Notater</label>
        <textarea id="app-notes">${esc(app.notes || '')}</textarea>
      </div>
    `;

    // Godkjent/avslått søknad er ferdigbehandlet og kan ikke endres videre (matcher
    // låsen på serveren i jobApp:server:setStatus).
    const finalized = app.status === 'approved' || app.status === 'rejected';

    const footHtml = `
      <button type="button" class="btn" id="app-save-notes">Lagre notat</button>
      ${finalized ? '' : `
      <button type="button" class="btn btn-success" id="app-approve">Godkjenn</button>
      <button type="button" class="btn btn-warning" id="app-review">Under vurdering</button>
      <button type="button" class="btn btn-danger" id="app-reject">Avslå</button>`}
    `;

    openModal(`Søknadsdetaljer ${statusBadge(app.status)}`, bodyHtml, footHtml, true);

    document.getElementById('app-save-notes').addEventListener('click', async () => {
      const notes = document.getElementById('app-notes').value;
      await nui('setApplicationNotes', { id, notes });
      app.notes = notes;
      toast('Notat lagret.', 'success');
    });

    if (finalized) return;

    const setStatus = async (status, reason) => {
      await nui('setApplicationStatus', { id, status, reason });
      app.status = status;
      toast('Status oppdatert.', 'success');
      closeModal();
      renderApplicationsView();
    };

    document.getElementById('app-approve').addEventListener('click', async () => {
      const confirmed = await confirmDialog({
        title: 'Godkjenn søknad',
        message: `Er du sikker på at du vil godkjenne søknaden fra ${app.name}? Søkeren blir varslet og innkalt til intervju.`,
        confirmLabel: 'Godkjenn',
        confirmClass: 'btn-success',
      });
      if (confirmed) setStatus('approved');
    });

    document.getElementById('app-review').addEventListener('click', () => setStatus('under_review'));

    document.getElementById('app-reject').addEventListener('click', async () => {
      const reason = await confirmDialog({
        title: 'Avslå søknad',
        message: `Skriv en begrunnelse for hvorfor søknaden fra ${app.name} avslås. Søkeren får denne begrunnelsen tilsendt.`,
        confirmLabel: 'Avslå',
        confirmClass: 'btn-danger',
        withReason: true,
        reasonLabel: 'Begrunnelse for avslag',
      });
      if (reason) setStatus('rejected', reason);
    });
  }

  // ---------------------------------------------------------------- transactions

  let txPage = 1;

  async function renderTransactions() {
    txPage = 1;
    await loadTransactionsPage();
  }

  async function loadTransactionsPage() {
    const seq = navSeq;
    const result = await nui('getTransactions', { page: txPage });
    if (!stillOn('transactions', seq)) return;
    if (!result) { el.content.innerHTML = '<div class="empty-state">Ingen tilgang.</div>'; return; }

    const totalPages = Math.max(1, Math.ceil(result.total / (result.pageSize || 10)));

    el.content.innerHTML = `
      <div class="panel">
        <div class="table-wrap">
          <table class="table">
            <thead><tr><th>ID</th><th>Type</th><th>Beløp</th><th>Dato</th><th>Notat</th></tr></thead>
            <tbody>
              ${result.transactions.length ? result.transactions.map((t) => `
                <tr>
                  <td>${t.id}</td>
                  <td>${t.type === 'deposit' ? '<span class="badge badge-green">Innskudd</span>' : '<span class="badge badge-red">Uttak</span>'}</td>
                  <td>${money(t.amount)}</td>
                  <td>${fmtDate(t.date)}</td>
                  <td>${esc(t.note || '-')}</td>
                </tr>`).join('') : '<tr class="empty-row"><td colspan="5">Ingen transaksjoner.</td></tr>'}
            </tbody>
          </table>
        </div>
        <div class="pagination">
          <span>Totalt ${result.total} transaksjoner</span>
          <button type="button" class="btn btn-sm" id="tx-prev" ${txPage <= 1 ? 'disabled' : ''}>‹</button>
          <span>Side ${txPage} / ${totalPages}</span>
          <button type="button" class="btn btn-sm" id="tx-next" ${txPage >= totalPages ? 'disabled' : ''}>›</button>
        </div>
      </div>
    `;

    document.getElementById('tx-prev').addEventListener('click', () => { txPage--; loadTransactionsPage(); });
    document.getElementById('tx-next').addEventListener('click', () => { txPage++; loadTransactionsPage(); });
  }

  // ---------------------------------------------------------------- vehicles (police only)
  // Master–detalj etter Figma «Shift Sjefsmeny – Kjøretøy redesign»: personell til venstre
  // (deg selv alltid øverst), tilganger til høyre med én felles Lagre/Angre.

  const VEH_SECTIONS = [
    { kind: 'categories', title: 'Kategorier', sub: 'Hvilke kategorier som kan kjøpes fra' },
    { kind: 'vehicles', title: 'Enkeltkjøretøy', sub: 'Tilgang uansett kategori' },
    { kind: 'departmentAdmins', title: 'Avdelingsadmin', sub: 'Admin-rettigheter for en avdeling' },
  ];

  async function renderVehicles() {
    const seq = navSeq;
    const [context, categories] = await Promise.all([nui('vehicleGetAccessContext'), nui('vehicleGetCategories')]);
    if (!stillOn('vehicles', seq)) return;

    if (!context || !context.isAdmin) {
      el.content.innerHTML = '<div class="empty-state">Du har ikke administratortilgang til kjøretøy-systemet.</div>';
      return;
    }

    if (!context.isFullAdmin) {
      el.content.innerHTML = '<div class="empty-state">Begrenset admintilgang. Fullstendig kjøretøy-administrasjon krever kjøretøy-tilgang i sjefsmenyen.</div>';
      return;
    }

    const options = {
      categories: (categories || []).map((c) => ({ key: c.key, label: c.label })),
      vehicles: (context.adminVehicles || []).map((v) => ({ key: v.vehicle, label: v.label })),
      departmentAdmins: Object.entries(context.departmentGroups || {}).map(([key, label]) => ({ key, label })),
    };
    const me = context.citizenid ? { citizenid: context.citizenid, name: context.name || context.citizenid, rank: context.rank, self: true } : null;
    const state = { results: [], selected: null, saved: null, draft: null, saving: false };

    el.content.innerHTML = `
      <div class="veh">
        <div class="panel veh__people">
          <div class="panel__head"><div><h3>Personell</h3><p>Velg deg selv eller en ansatt</p></div></div>
          <div class="search" style="max-width:100%;"><svg viewBox="0 0 24 24" class="icon">${ICONS.search}</svg><input id="veh-search" placeholder="Søk på navn eller citizenid …" /></div>
          <div class="veh__list" id="veh-list"></div>
        </div>
        <div class="panel veh__editor" id="veh-editor"></div>
      </div>
    `;
    const listBox = document.getElementById('veh-list');
    const editor = document.getElementById('veh-editor');

    const recordOf = (cid) => (context.records && context.records[cid]) || {};
    const grantCount = (cid) => {
      const r = recordOf(cid);
      return VEH_SECTIONS.reduce((n, { kind }) => n + Object.values(r[kind] || {}).filter((v) => v === true).length, 0);
    };
    const snapshot = (cid) => {
      const r = recordOf(cid);
      const out = {};
      VEH_SECTIONS.forEach(({ kind }) => {
        out[kind] = {};
        options[kind].forEach((o) => { out[kind][o.key] = !!(r[kind] && r[kind][o.key] === true); });
      });
      return out;
    };
    const changedKinds = () => VEH_SECTIONS.map((s) => s.kind)
      .filter((kind) => options[kind].some((o) => state.draft[kind][o.key] !== state.saved[kind][o.key]));
    const changeCount = () => VEH_SECTIONS.reduce((n, { kind }) => n + options[kind].filter((o) => state.draft[kind][o.key] !== state.saved[kind][o.key]).length, 0);

    const personRow = (p) => {
      const count = grantCount(p.citizenid);
      const badge = p.self ? '<span class="badge badge-cyan">Deg</span>'
        : p.locked ? '<span class="badge badge-gray">Låst</span>'
        : count ? `<span class="badge badge-gray">${count} ${count === 1 ? 'tilgang' : 'tilganger'}</span>` : '';
      const sub = [p.citizenid, p.rank].filter(Boolean).map(esc).join(' · ');
      const selected = state.selected && state.selected.citizenid === p.citizenid;
      const cls = ['veh-person', p.self ? 'is-self' : '', p.locked ? 'is-locked' : '', selected ? 'is-selected' : ''].filter(Boolean).join(' ');
      return `<div class="${cls}" data-cid="${esc(p.citizenid)}"${p.locked ? ' title="Du kan bare endre deg selv eller lavere rangerte ansatte."' : ''}>
        <span class="veh-person__avatar"><svg viewBox="0 0 24 24" class="icon">${ICONS.user}</svg></span>
        <span class="veh-person__text"><b>${esc(p.name)}</b><small>${sub}</small></span>${badge}</div>`;
    };

    const renderList = () => {
      const others = state.results.filter((r) => !me || r.citizenid !== me.citizenid);
      const query = document.getElementById('veh-search').value.trim();
      const results = query.length < 2
        ? '<div class="veh__hint">Søk etter en ansatt for å endre tilgangene deres.</div>'
        : `<div class="veh__group">Søkeresultat · ${others.length}</div>${others.length ? others.map(personRow).join('') : '<div class="veh__hint">Ingen treff.</div>'}`;
      listBox.innerHTML = `${me ? `<div class="veh__group">Deg selv</div>${personRow(me)}` : ''}${results}`;
      listBox.querySelectorAll('.veh-person:not(.is-locked)').forEach((row) => {
        row.addEventListener('click', () => {
          const cid = row.dataset.cid;
          select(me && cid === me.citizenid ? me : state.results.find((r) => r.citizenid === cid));
        });
      });
    };

    const renderEditor = () => {
      const p = state.selected;
      if (!p) {
        editor.innerHTML = '<div class="empty-state">Velg en person til venstre.</div>';
        return;
      }
      const dirty = changeCount();
      const canAct = dirty > 0 && !state.saving;
      editor.innerHTML = `
        <div class="veh-who">
          <div>
            <div class="veh-who__name"><h2>${esc(p.name)}</h2>${p.self ? '<span class="badge badge-cyan">Deg selv</span>' : ''}</div>
            <p>${[p.citizenid, p.rank].filter(Boolean).map(esc).join(' · ')}${p.self ? ' · Endringer gjelder neste gang du åpner kjøretøyutsalget' : ''}</p>
          </div>
          <div class="veh-who__actions">
            ${dirty ? `<span class="veh-dirty">${dirty} ${dirty === 1 ? 'ulagret endring' : 'ulagrede endringer'}</span>` : ''}
            <button type="button" class="btn" id="veh-undo" ${canAct ? '' : 'disabled'}>Angre</button>
            <button type="button" class="btn btn-primary" id="veh-save" ${canAct ? '' : 'disabled'}>${state.saving ? 'Lagrer …' : 'Lagre'}</button>
          </div>
        </div>
        ${VEH_SECTIONS.filter(({ kind }) => options[kind].length).map(({ kind, title, sub }) => {
          const on = options[kind].filter((o) => state.draft[kind][o.key]).length;
          return `<div class="veh-sec">
            <div class="veh-sec__head"><h4>${esc(title)}</h4><span class="badge badge-cyan">${on} / ${options[kind].length}</span><p>${esc(sub)}</p></div>
            <div class="access-grid">${options[kind].map((o) => {
              const checked = state.draft[kind][o.key];
              const changed = checked !== state.saved[kind][o.key];
              return `<label class="access-toggle${checked ? ' is-on' : ''}${changed ? ' is-changed' : ''}"><span class="access-toggle__label">${esc(o.label)}</span>
                <span class="switch"><input type="checkbox" data-kind="${kind}" data-key="${esc(o.key)}" ${checked ? 'checked' : ''}><span class="track"></span></span></label>`;
            }).join('')}</div>
          </div>`;
        }).join('')}
      `;

      editor.querySelectorAll('input[type=checkbox]').forEach((input) => {
        input.addEventListener('change', () => {
          state.draft[input.dataset.kind][input.dataset.key] = input.checked;
          renderEditor();
        });
      });
      document.getElementById('veh-undo').addEventListener('click', () => {
        state.draft = JSON.parse(JSON.stringify(state.saved));
        renderEditor();
      });
      document.getElementById('veh-save').addEventListener('click', save);
    };

    const select = (person) => {
      if (!person || state.saving) return;
      state.selected = person;
      state.saved = snapshot(person.citizenid);
      state.draft = JSON.parse(JSON.stringify(state.saved));
      renderList();
      renderEditor();
    };

    async function save() {
      const p = state.selected;
      const kinds = changedKinds();
      if (!p || !kinds.length || state.saving) return;
      state.saving = true;
      renderEditor();

      let failed = null;
      for (const kind of kinds) {
        const result = await nui('vehicleSaveAccess', { kind, target: p.citizenid, payload: state.draft[kind] });
        if (!result || !result.ok) { failed = (result && result.message) || 'Kunne ikke lagre tilgangene.'; break; }
        context.records = context.records || {};
        context.records[p.citizenid] = result.record || {};
        state.saved[kind] = JSON.parse(JSON.stringify(state.draft[kind]));
      }

      state.saving = false;
      toast(failed || (p.self ? 'Dine tilganger er lagret.' : `Tilgangene til ${p.name} er lagret.`), failed ? 'error' : 'success');
      renderList();
      renderEditor();
    }

    let searchTimer;
    document.getElementById('veh-search').addEventListener('input', (e) => {
      clearTimeout(searchTimer);
      const q = e.target.value.trim();
      searchTimer = setTimeout(async () => {
        state.results = q.length < 2 ? [] : ((await nui('vehicleSearchPlayers', { query: q })) || []);
        renderList();
      }, 250);
    });

    renderList();
    if (me) select(me); else renderEditor();
  }

  // ---------------------------------------------------------------- settings

  async function renderSettings() {
    el.content.innerHTML = `
      <div class="panel">
        <div class="panel__head"><div><h3>Kunngjøring</h3><p>Send en melding til alle pålogget i bedriften</p></div></div>
        <div class="field"><textarea id="announce-text" placeholder="Skriv en kunngjøring..." maxlength="250"></textarea></div>
        <button type="button" class="btn btn-primary" id="btn-announce">Send kunngjøring</button>
      </div>
    `;

    document.getElementById('btn-announce').addEventListener('click', async () => {
      const input = document.getElementById('announce-text');
      const message = input.value.trim();
      if (!message) { toast('Skriv en melding først.', 'error'); return; }
      await nui('announcement', { message });
      toast('Kunngjøring sendt.', 'success');
      input.value = '';
    });
  }

  // ---------------------------------------------------------------- access card
  // Bygget mot shift_accesscard sine server-callbacks via client/cl_accesscard.lua sin bro
  // (accesscard_* NUI-callbacks). Se den filen og shift_accesscard/client/dashboard.lua for
  // hvordan kallene faktisk naar shift_accesscard sin egen server.
  // Oppsett etter Figma «Shift Sjefsmeny – Kjøretøy redesign» (AK 01–04): Mitt kort, Ansatte,
  // Kortregister og Dører – de to siste som liste + detalj i stedet for modaler.

  const AC_STATUS_LABEL = { active: 'Aktivt', inactive: 'Deaktivert', expired: 'Utløpt' };
  const AC_STATUS_BADGE = { active: 'badge-green', inactive: 'badge-red', expired: 'badge-yellow' };
  const AC_REASONS = [
    ['LOST', 'Mistet'], ['STOLEN', 'Stjålet'], ['REPLACED', 'Erstattet'],
    ['EMPLOYMENT_TERMINATED', 'Sluttet i jobben'], ['DAMAGED', 'Ødelagt'],
    ['SECURITY_INCIDENT', 'Sikkerhetshendelse'], ['OTHER', 'Annet'],
  ];
  const AC_PERMISSION_LABELS = {evidence_room:'Bevisrom', armory:'Våpenlager', holding_cells:'Arrestceller', server_room:'Serverrom'};
  const AC_EVENT_LABELS = {access_granted:'Adgang godkjent', access_denied:'Adgang avvist', card_issued:'Kort utstedt', card_deactivated:'Kort deaktivert', card_reactivated:'Kort reaktivert', card_expired:'Kort utløpt', card_unit_changed:'Avdeling endret', card_permissions_changed:'Spesialtilganger endret', card_access_level_changed:'Tilgangsnivå endret', photo_taken:'Bilde oppdatert'};
  const AC_TABS = [
    { id: 'mine', label: 'Mitt kort', icon: 'accesscard' },
    { id: 'staff', label: 'Ansatte', icon: 'user', needs: 'canManage' },
    { id: 'register', label: 'Kortregister', icon: 'search', needs: 'canManage' },
    { id: 'doors', label: 'Dører', icon: 'door', needs: 'canAdminDoors' },
  ];

  let acTab = 'mine';
  let acContext = null;
  let acRefreshTimer = null;
  let acRegister = { results: [], selected: null };
  let acDoors = { list: [], selectedId: null, filter: '' };

  // Live-oppdatering: adgangskort/dør-data kan endres av andre (en annen supervisor utsteder et
  // kort, en dør konfigureres om) mens man selv star pa fanen. Pollen oppdaterer bare lister -
  // aldri et skjema man holder pa a fylle ut - og hopper over en tick hvis en dialog er apen.
  // Startes/restartes av renderAccessCard(), stoppes av goTo() nar man forlater siden.
  const AC_REFRESH_MS = 8000;

  function stopAcRefresh() {
    if (acRefreshTimer) { clearInterval(acRefreshTimer); acRefreshTimer = null; }
  }

  function startAcRefresh() {
    stopAcRefresh();
    acRefreshTimer = setInterval(() => {
      if (state.page !== 'accesscard') { stopAcRefresh(); return; }
      if (document.querySelector('.modal-overlay')) return;
      if (!document.getElementById('ac-panel')) return;

      if (acTab === 'mine') renderAcMyCards();
      else if (acTab === 'doors') refreshAcDoors();
    }, AC_REFRESH_MS);
  }

  // nui() svelger nettverksfeil stille (returnerer null) - uten dette faller enhver knapp i
  // Adgangskort-fanen tilbake til "ingenting skjer" istedenfor a fortelle brukeren hva som gikk
  // galt (brofeil mot shift_accesscard, NUI-kallet timet ut, e.l.).
  async function ac(fn, args) {
    const result = await nui('accesscard_call', { fn, args: args || [] });
    if (result === null || result === undefined) {
      return { ok: false, message: `Ingen svar fra shift_accesscard (${fn}). Sjekk at ressursen kjører og se F8/server-konsollen.` };
    }
    return result;
  }

  const acResultToast = (result) => toast((result && result.message) || 'Ingen svar.', result && result.ok ? 'success' : 'error');
  const acStatusBadge = (status) => `<span class="badge ${AC_STATUS_BADGE[status] || 'badge-gray'}">${esc(AC_STATUS_LABEL[status] || status)}</span>`;
  const acDept = (key) => (acContext.departments || []).find((d) => d.key === key);
  const acDeptLabel = (key) => (acDept(key) || {}).label || key;
  const acUnitLabel = (deptKey, unitKey) => {
    const unit = ((acDept(deptKey) || {}).units || []).find((u) => u.key === unitKey);
    return unit ? unit.label : unitKey;
  };
  const acPermLabel = (key) => AC_PERMISSION_LABELS[key] || key;
  const acIcon = (name) => `<svg viewBox="0 0 24 24" class="icon">${ICONS[name]}</svg>`;

  // Et nytt kort deaktiverer det gamle som «Erstattet», og det kan ikke reaktiveres.
  const confirmIssue = (who) => confirmDialog({
    title: 'Skriv ut nytt kort',
    message: `Skrive ut nytt adgangskort til ${who}? Et eventuelt aktivt kort blir deaktivert som «Erstattet» og kan ikke reaktiveres.`,
    confirmLabel: 'Skriv ut',
  });

  // Samme regel som ReactivateCard i shift_accesscard/server/cards.lua.
  const AC_NO_REACTIVATE = { REPLACED: 'erstattet av et nyere kort', EMPLOYMENT_TERMINATED: 'deaktivert fordi personen sluttet' };
  const acParseDate = (text) => {
    const m = String(text || '').match(/(\d+)\.(\d+)\.(\d+)(?: (\d+):(\d+))?/);
    return m ? new Date(+m[3], +m[2] - 1, +m[1], +(m[4] || 0), +(m[5] || 0)) : null;
  };
  const acWhyNotReactivatable = (card) => {
    if (card.status === 'expired') return 'utløpt';
    const expires = acParseDate(card.expiresAt);
    if (expires && expires <= new Date()) return 'utløpt';
    return AC_NO_REACTIVATE[card.deactivationReason] || null;
  };

  async function renderAccessCard() {
    const seq = navSeq;
    const context = (await ac('getMenuContext')) || {};
    if (!stillOn('accesscard', seq)) return;
    acContext = context;

    if (acContext.ok === false) {
      stopAcRefresh();
      el.content.innerHTML = `<div class="empty-state">${esc(acContext.message || 'Fikk ikke kontakt med adgangskort-systemet.')}</div>`;
      return;
    }

    if (!acContext.canIssue && !acContext.canManage && !acContext.canAdminDoors) {
      stopAcRefresh();
      el.content.innerHTML = '<div class="empty-state">Du har ikke tilstrekkelig grad til å bruke adgangskortsystemet ennå.</div>';
      return;
    }

    const tabs = AC_TABS.filter((t) => !t.needs || acContext[t.needs]);
    if (!tabs.find((t) => t.id === acTab)) acTab = 'mine';

    el.content.innerHTML = `
      <div class="ac-tabs">
        ${tabs.map((t) => `<button type="button" class="ac-tab${acTab === t.id ? ' active' : ''}" data-actab="${t.id}">${acIcon(t.icon)}${esc(t.label)}</button>`).join('')}
      </div>
      <div id="ac-panel" class="ac-body"></div>
    `;

    el.content.querySelectorAll('[data-actab]').forEach((btn) => {
      btn.addEventListener('click', () => { acTab = btn.dataset.actab; renderAccessCard(); });
    });

    const panel = document.getElementById('ac-panel');
    if (acTab === 'mine') renderAcMine(panel);
    else if (acTab === 'staff') renderAcStaff(panel);
    else if (acTab === 'register') renderAcRegister(panel);
    else if (acTab === 'doors') renderAcDoors(panel);

    startAcRefresh();
  }

  // ---- Mitt kort

  function renderAcMine(panel) {
    panel.innerHTML = `
      <div class="ac-split">
        <div class="panel ac-side">
          <div class="panel__head"><div><h3>Tjenestebevis</h3><p>Ditt aktive adgangskort</p></div></div>
          <div id="ac-cert"><div class="empty-state">Laster …</div></div>
          <div class="ac-actions">
            <button type="button" class="btn btn-primary" id="ac-cert-show" disabled>${acIcon('accesscard')}Vis fysisk</button>
            <button type="button" class="btn" id="ac-photo-self">${acIcon('camera')}Ta nytt bilde</button>
          </div>
          <p class="ac-hint">Nytt bilde brukes automatisk på neste kort som skrives ut.</p>
        </div>
        <div class="panel ac-main">
          <div class="panel__head"><div><h3>Mine kort</h3><p>Alle adgangskort som er utstedt til deg</p></div>
            ${acContext.canIssue ? '<button type="button" class="btn btn-primary" id="ac-issue-self">Skriv ut nytt kort</button>' : ''}</div>
          <div id="ac-my-cards" class="ac-list"><div class="empty-state">Laster …</div></div>
        </div>
      </div>
    `;

    document.getElementById('ac-cert-show').addEventListener('click', () => nui('accesscard_showCertificate'));
    document.getElementById('ac-photo-self').addEventListener('click', async () => {
      toast('Tar bilde …');
      acResultToast(await nui('accesscard_takePhotoSelf'));
    });
    const issueBtn = document.getElementById('ac-issue-self');
    if (issueBtn) issueBtn.addEventListener('click', async () => {
      if (!(await confirmIssue('deg selv'))) return;
      issueBtn.disabled = true;
      acResultToast(await ac('issueCard'));
      issueBtn.disabled = false;
      renderAcMine(panel);
    });

    renderAcMyCards();
  }

  async function renderAcMyCards() {
    const [cards, cert] = await Promise.all([ac('getMyCards'), ac('getServiceCertificate')]);
    const holder = document.getElementById('ac-my-cards');
    const certBox = document.getElementById('ac-cert');
    if (!holder || !certBox) return;
    const list = Array.isArray(cards) ? cards : [];

    holder.innerHTML = list.length ? list.map((c) => {
      const active = c.status === 'active';
      const when = c.status === 'inactive' && c.deactivationReason
        ? (AC_REASONS.find(([k]) => k === c.deactivationReason) || [null, c.deactivationReason])[1]
        : (c.expiresAt ? 'Gyldig til ' + c.expiresAt : 'Ikke tidsbegrenset');
      const sub = [c.departmentLabel, c.unitLabel, c.issuedAt && 'Utstedt ' + c.issuedAt, when].filter(Boolean).map(esc).join(' · ');
      return `<div class="ac-item"><span class="ac-item__icon${active ? ' is-active' : ''}">${acIcon('accesscard')}</span>
        <span class="ac-item__text"><b class="mono">${esc(c.serial)}</b><small>${sub}</small></span>${acStatusBadge(c.status)}</div>`;
    }).join('') : '<div class="empty-state">Ingen adgangskort ennå.</div>';

    const showBtn = document.getElementById('ac-cert-show');
    if (!cert || !cert.ok) {
      certBox.innerHTML = `<div class="ac-card is-empty"><div class="ac-card__top"><span class="ac-card__brand">${acIcon('accesscard')}Tjenestebevis</span></div>
        <div class="ac-card__none">${esc((cert && cert.message) || 'Fant ikke tjenestebevis.')}</div></div>`;
      if (showBtn) showBtn.disabled = true;
      return;
    }

    const c = cert.certificate;
    const card = list.find((x) => x.serial === c.serial) || {};
    const field = (label, value) => `<div class="ac-card__field"><span>${label}</span><b>${esc(value || '-')}</b></div>`;
    certBox.innerHTML = `
      <div class="ac-card">
        <div class="ac-card__top"><span class="ac-card__brand">${acIcon('accesscard')}${esc(c.departmentLabel || '')} · Tjenestebevis</span>${acStatusBadge('active')}</div>
        <div class="ac-card__mid">
          <div class="ac-card__photo">${c.photoUrl ? `<img src="${esc(c.photoUrl)}" alt="" />` : acIcon('user')}</div>
          <div class="ac-card__fields">
            ${field('Etternavn', c.lastName)}${field('Fornavn', c.firstName)}
            ${field('Født', c.birthdate || 'Ukjent')}${field('Avdeling', card.unitLabel || c.departmentLabel)}
            ${field('Utstedt', c.issuedAt)}${field('Gyldig til', c.expiresAt || 'Ikke tidsbegrenset')}
          </div>
        </div>
        <div class="ac-card__foot"><span class="mono">${esc(c.serial)}</span><span>${esc(card.rankLabel || (c.serviceNumber ? 'Tjenestenr. ' + c.serviceNumber : ''))}</span></div>
      </div>`;
    if (showBtn) showBtn.disabled = false;
  }

  // ---- Ansatte (ta bilde / skriv ut kort for andre)

  function renderAcStaff(panel) {
    panel.innerHTML = `
      <div class="ac-split ac-split--even">
        <div class="panel">
          <div class="panel__head"><div><h3>I nærheten</h3><p>Ta bilde av en ansatt til neste kort</p></div>
            <button type="button" class="btn btn-sm" id="ac-near-refresh">${acIcon('target')}Søk på nytt</button></div>
          <div id="ac-near" class="ac-list"><div class="empty-state">Søker …</div></div>
        </div>
        <div class="panel">
          <div class="panel__head"><div><h3>Pålogget i etaten</h3><p>Skriv ut adgangskort til en ansatt</p></div><span class="ac-count" id="ac-online-count"></span></div>
          <div id="ac-online" class="ac-list"><div class="empty-state">Laster …</div></div>
        </div>
      </div>
    `;

    const person = (name, sub, action) => `<div class="ac-item"><span class="ac-item__icon">${acIcon('user')}</span>
      <span class="ac-item__text"><b>${esc(name)}</b><small>${sub}</small></span>${action}</div>`;

    const loadNearby = async () => {
      const box = document.getElementById('ac-near');
      box.innerHTML = '<div class="empty-state">Søker …</div>';
      const employees = (await nui('accesscard_nearbyEmployees')) || [];
      if (!document.getElementById('ac-near')) return;
      box.innerHTML = employees.length ? employees.map((e) => person(e.name, [e.departmentLabel, e.rankLabel].filter(Boolean).map(esc).join(' · '),
        `<button type="button" class="btn btn-sm" data-photo="${Number(e.serverId)}">${acIcon('camera')}Ta bilde</button>`)).join('')
        : '<div class="empty-state">Ingen ansatte i nærheten.</div>';
      box.querySelectorAll('[data-photo]').forEach((b) => b.addEventListener('click', async () => {
        b.disabled = true;
        toast('Tar bilde …');
        acResultToast(await nui('accesscard_takePhotoNearby', { serverId: Number(b.dataset.photo) }));
        b.disabled = false;
      }));
    };

    const loadOnline = async () => {
      const employees = (await ac('getOnlineDepartmentEmployees', [acContext.department])) || [];
      const box = document.getElementById('ac-online');
      if (!box) return;
      const list = Array.isArray(employees) ? employees : [];
      document.getElementById('ac-online-count').textContent = `${list.length} pålogget`;
      box.innerHTML = list.length ? list.map((e) => person(e.name, esc(e.rankLabel || ''),
        `<button type="button" class="btn btn-sm" data-issue="${esc(e.citizenid)}">${acIcon('accesscard')}Skriv ut</button>`)).join('')
        : '<div class="empty-state">Ingen pålogget du kan skrive ut kort til.</div>';
      box.querySelectorAll('[data-issue]').forEach((b) => b.addEventListener('click', async () => {
        const person = list.find((e) => e.citizenid === b.dataset.issue);
        if (!(await confirmIssue(person ? person.name : 'den ansatte'))) return;
        b.disabled = true;
        acResultToast(await ac('issueCard', [b.dataset.issue]));
        b.disabled = false;
      }));
    };

    document.getElementById('ac-near-refresh').addEventListener('click', loadNearby);
    loadNearby();
    loadOnline();
  }

  // ---- Kortregister

  function renderAcRegister(panel) {
    panel.innerHTML = `
      <div class="ac-split">
        <div class="panel ac-side">
          <div class="panel__head"><div><h3>Kortregister</h3><p>Navn, citizenid eller serienummer</p></div></div>
          <div class="search" style="max-width:100%;">${acIcon('search')}<input type="text" id="ac-search-input" placeholder="Søk og trykk Enter …" /></div>
          <div id="ac-search-results" class="ac-list"></div>
          <div class="ac-lost">
            <div class="ac-lost__title">Meld kort mistet</div>
            <div class="ac-lost__row"><input type="text" id="ac-lost-serial" class="mono" placeholder="POL-…" /><button type="button" class="btn btn-warning" id="ac-lost-btn">Meld mistet</button></div>
          </div>
        </div>
        <div class="panel ac-main" id="ac-card-detail"></div>
      </div>
    `;

    const input = document.getElementById('ac-search-input');
    input.value = acRegister.query || '';
    const renderResults = () => {
      const box = document.getElementById('ac-search-results');
      if (!acRegister.query) { box.innerHTML = '<div class="ac-hint">Søk for å se kort.</div>'; return; }
      box.innerHTML = `<div class="ac-group">Treff · ${acRegister.results.length}</div>` + (acRegister.results.length ? acRegister.results.map((c) => `
        <div class="ac-item is-clickable${acRegister.selected === c.serial ? ' is-selected' : ''}" data-serial="${esc(c.serial)}">
          <span class="ac-item__text"><b class="mono">${esc(c.serial)}</b><small>${[c.fullName, c.unitLabel || c.departmentLabel].filter(Boolean).map(esc).join(' · ')}</small></span>${acStatusBadge(c.status)}</div>`).join('')
        : '<div class="ac-hint">Ingen treff.</div>');
      box.querySelectorAll('[data-serial]').forEach((row) => row.addEventListener('click', () => {
        acRegister.selected = row.dataset.serial;
        renderResults();
        renderAcCardDetail(renderResults);
      }));
    };

    const runSearch = async () => {
      acRegister.query = input.value.trim();
      acRegister.results = acRegister.query ? ((await ac('searchCards', [acRegister.query])) || []) : [];
      if (!Array.isArray(acRegister.results)) acRegister.results = [];
      if (!acRegister.results.find((c) => c.serial === acRegister.selected)) acRegister.selected = null;
      renderResults();
      renderAcCardDetail(renderResults);
    };
    input.addEventListener('keydown', (e) => { if (e.key === 'Enter') runSearch(); });

    document.getElementById('ac-lost-btn').addEventListener('click', async () => {
      const lost = document.getElementById('ac-lost-serial');
      const serial = lost.value.trim();
      if (!serial) { toast('Skriv inn et serienummer.', 'error'); return; }
      const result = await ac('deactivateCard', [serial, 'LOST']);
      acResultToast(result);
      if (result && result.ok) { lost.value = ''; if (acRegister.query) runSearch(); }
    });

    renderResults();
    renderAcCardDetail(renderResults);
  }

  function renderAcCardDetail(onChanged) {
    const box = document.getElementById('ac-card-detail');
    if (!box) return;
    const card = acRegister.results.find((c) => c.serial === acRegister.selected);
    if (!card) { box.innerHTML = '<div class="empty-state">Velg et kort til venstre.</div>'; return; }

    // "Avdeling" her er Kripos/Patrulje/osv. (kolonnen heter "unit" internt) - IKKE etaten
    // (politi/ambulanse), som er fast. Tilgangsnivaet endres bevisst ikke herfra.
    const unitItems = [{ value: '', label: 'Ingen' }]
      .concat(((acDept(card.department) || {}).units || []).map((u) => ({ value: u.key, label: u.label })));
    const reasonItems = AC_REASONS.map(([v, l]) => ({ value: v, label: l }));
    const saved = { unit: card.unit || '', perms: [...(card.permissions || [])].sort() };
    const draft = { unit: saved.unit, perms: [...saved.perms] };

    const render = () => {
      const dirty = (draft.unit !== saved.unit ? 1 : 0)
        + (acContext.knownPermissions || []).filter((p) => draft.perms.includes(p) !== saved.perms.includes(p)).length;
      const perms = acContext.knownPermissions || [];
      box.innerHTML = `
        <div class="ac-head">
          <div>
            <div class="ac-head__title"><h2 class="mono">${esc(card.serial)}</h2>${acStatusBadge(card.status)}</div>
            <p>${[card.fullName, card.ownerCitizenid, card.departmentLabel, card.rankLabel].filter(Boolean).map(esc).join(' · ')}</p>
          </div>
          <div class="ac-head__actions">
            ${dirty ? `<span class="veh-dirty">${dirty} ${dirty === 1 ? 'ulagret endring' : 'ulagrede endringer'}</span>` : ''}
            <button type="button" class="btn" id="ac-card-undo" ${dirty ? '' : 'disabled'}>Angre</button>
            <button type="button" class="btn btn-primary" id="ac-card-save" ${dirty ? '' : 'disabled'}>Lagre</button>
          </div>
        </div>
        <div class="ac-detail">
          <div class="ac-detail__main">
            <div class="field"><label>Avdeling</label>${buildDropdown('ac-card-unit', unitItems, draft.unit)}</div>
            <div class="ac-sec">
              <div class="veh-sec__head"><h4>Spesialtilganger</h4><span class="badge badge-cyan">${draft.perms.filter((p) => perms.includes(p)).length} / ${perms.length}</span></div>
              <div class="access-grid">${perms.length ? perms.map((p) => {
                const on = draft.perms.includes(p);
                return `<label class="access-toggle${on ? ' is-on' : ''}${on !== saved.perms.includes(p) ? ' is-changed' : ''}"><span class="access-toggle__label">${esc(acPermLabel(p))}</span>
                  <span class="switch"><input type="checkbox" value="${esc(p)}" ${on ? 'checked' : ''}><span class="track"></span></span></label>`;
              }).join('') : '<div class="ac-hint">Ingen spesialtilganger definert.</div>'}</div>
            </div>
            ${card.status === 'active' ? `
              <div class="ac-danger">
                <div class="ac-danger__title">Deaktiver kort</div>
                <div class="ac-danger__row">${buildDropdown('ac-card-reason', reasonItems, reasonItems[0].value)}<button type="button" class="btn btn-danger" id="ac-card-deactivate">Deaktiver</button></div>
              </div>` : `
              ${acWhyNotReactivatable(card)
                ? `<div class="ac-revive is-final"><span>Kortet er ${esc(acWhyNotReactivatable(card))} og kan ikke reaktiveres. Skriv ut et nytt kort under Ansatte.</span></div>`
                : `<div class="ac-revive"><span>Kortet er ${esc((AC_STATUS_LABEL[card.status] || card.status).toLowerCase())}.</span><button type="button" class="btn btn-success" id="ac-card-reactivate">Reaktiver</button></div>`}`}
          </div>
          <div class="ac-detail__side">
            <h4 class="ac-sec__title">Historikk</h4>
            <div id="ac-card-history" class="card-history">Laster …</div>
          </div>
        </div>
      `;

      wireDropdown('ac-card-unit', unitItems, (value) => { draft.unit = value || ''; render(); });
      box.querySelectorAll('.access-grid input[type=checkbox]').forEach((cb) => cb.addEventListener('change', () => {
        draft.perms = cb.checked ? [...draft.perms, cb.value] : draft.perms.filter((p) => p !== cb.value);
        render();
      }));
      document.getElementById('ac-card-undo').addEventListener('click', () => { draft.unit = saved.unit; draft.perms = [...saved.perms]; render(); });
      document.getElementById('ac-card-save').addEventListener('click', async () => {
        const calls = [];
        if (draft.unit !== saved.unit) calls.push(ac('setCardUnit', [card.serial, draft.unit]));
        if (draft.perms.slice().sort().join() !== saved.perms.join()) calls.push(ac('setCardPermissions', [card.serial, draft.perms]));
        const results = await Promise.all(calls);
        const failed = results.find((r) => !r || !r.ok);
        if (failed) { toast((failed && failed.message) || 'Noe feilet under lagring.', 'error'); return; }
        toast('Kortet er oppdatert.', 'success');
        card.unit = draft.unit;
        card.unitLabel = draft.unit ? acUnitLabel(card.department, draft.unit) : null;
        card.permissions = [...draft.perms];
        saved.unit = draft.unit;
        saved.perms = [...draft.perms].sort();
        onChanged();
        render();
      });

      if (card.status === 'active') {
        wireDropdown('ac-card-reason', reasonItems);
        document.getElementById('ac-card-deactivate').addEventListener('click', async () => {
          const reason = ddValue('ac-card-reason');
          const confirmed = await confirmDialog({ title: 'Deaktiver kort', message: `Deaktivere ${card.serial} (${(AC_REASONS.find(([k]) => k === reason) || [])[1] || reason})?`, confirmLabel: 'Deaktiver', confirmClass: 'btn-danger' });
          if (!confirmed) return;
          const result = await ac('deactivateCard', [card.serial, reason]);
          acResultToast(result);
          if (result && result.ok) { card.status = 'inactive'; card.deactivationReason = reason; onChanged(); render(); }
        });
      } else if (document.getElementById('ac-card-reactivate')) {
        document.getElementById('ac-card-reactivate').addEventListener('click', async () => {
          const confirmed = await confirmDialog({ title: 'Reaktiver kort', message: `Reaktivere ${card.serial}?`, confirmClass: 'btn-success' });
          if (!confirmed) return;
          const result = await ac('reactivateCard', [card.serial]);
          acResultToast(result);
          if (result && result.ok) { card.status = 'active'; onChanged(); render(); }
        });
      }

      ac('getCardHistory', [card.serial]).then((history) => {
        const histEl = document.getElementById('ac-card-history');
        if (!histEl) return;
        histEl.innerHTML = (Array.isArray(history) && history.length)
          ? history.map((h) => `<div class="card-history__row"><time>${esc(h.createdAt)}</time><span>${esc(AC_EVENT_LABELS[h.eventType] || h.eventType)}${h.reason ? ' · ' + esc((AC_REASONS.find(([key]) => key === h.reason) || [null, h.reason])[1]) : ''}</span></div>`).join('')
          : 'Ingen hendelser.';
      });
    };

    render();
  }

  // ---- Dører

  const acReqText = (r) => [
    r.min_unit ? 'Minimum ' + acUnitLabel(r.department, r.min_unit) : 'Alle avdelinger',
    r.required_permission ? 'Krever ' + acPermLabel(r.required_permission) : null,
  ].filter(Boolean).join(' · ');
  const acReqShort = (r) => [acDeptLabel(r.department), r.min_unit && 'min. ' + acUnitLabel(r.department, r.min_unit), r.required_permission && acPermLabel(r.required_permission)].filter(Boolean).join(' · ');

  async function renderAcDoors(panel) {
    if (!acContext.canAdminDoors) { panel.innerHTML = '<div class="empty-state">Bare administratorer kan endre dører.</div>'; return; }
    panel.innerHTML = `
      <div class="ac-split">
        <div class="panel ac-side">
          <div class="panel__head"><div><h3>Dører</h3><p>Fra ox_doorlock</p></div>
            <button type="button" class="btn btn-sm" id="ac-find-nearest">${acIcon('target')}Nærmeste</button></div>
          <div class="search" style="max-width:100%;">${acIcon('search')}<input type="text" id="ac-door-filter" placeholder="Søk på dør, etat, avdeling …" /></div>
          <div class="ac-group" id="ac-door-count"></div>
          <div id="ac-door-list" class="ac-list ac-list--scroll"><div class="empty-state">Laster dører …</div></div>
        </div>
        <div class="panel ac-main" id="ac-door-detail"></div>
      </div>
    `;

    const filter = document.getElementById('ac-door-filter');
    filter.value = acDoors.filter;
    filter.addEventListener('input', () => { acDoors.filter = filter.value; renderAcDoorList(); });
    document.getElementById('ac-find-nearest').addEventListener('click', async () => {
      const result = await ac('findNearestDoor');
      if (!result || !result.ok) { toast((result && result.message) || 'Fant ingen dør i nærheten.', 'error'); return; }
      const known = acDoors.list.find((d) => d.id === result.id);
      if (!known) acDoors.list.push({ id: result.id, name: result.name, existing: result.existing || [], hasConflict: result.hasConflict });
      acDoors.selectedId = result.id;
      acDoors.filter = '';
      filter.value = '';
      renderAcDoorList();
      renderAcDoorDetail();
    });

    await refreshAcDoors(true);
  }

  async function refreshAcDoors(full) {
    const doors = await ac('listAllDoors');
    if (!document.getElementById('ac-door-list')) return;
    const next = Array.isArray(doors) ? doors : [];
    // Pollen tegner ingenting på nytt når dørene er uendret - da blir scroll og valg stående.
    if (!full && JSON.stringify(next) === JSON.stringify(acDoors.list)) return;
    acDoors.list = next;
    if (!acDoors.list.find((d) => d.id === acDoors.selectedId)) acDoors.selectedId = acDoors.list[0] ? acDoors.list[0].id : null;
    renderAcDoorList();
    // Bare kravlisten oppdateres av pollen - skjemaet for nytt krav beholder det man har valgt.
    if (full || !document.getElementById('ac-door-reqs')) renderAcDoorDetail();
    else renderAcDoorReqs();
  }

  function renderAcDoorList() {
    const box = document.getElementById('ac-door-list');
    if (!box) return;
    // Søket treffer navn, dør-ID og kravene (etat/avdeling/spesialtilgang), alle ordene må passe.
    const words = acDoors.filter.trim().toLowerCase().split(/\s+/).filter(Boolean);
    const haystack = (d) => [d.name, '#' + d.id, d.existing.length ? d.existing.map(acReqShort).join(' ') : 'ingen krav', d.hasConflict ? 'omgår' : '']
      .join(' ').toLowerCase();
    const doors = acDoors.list.filter((d) => words.every((w) => haystack(d).includes(w)));
    const count = document.getElementById('ac-door-count');
    if (count) count.textContent = words.length ? `${doors.length} av ${acDoors.list.length}` : `${acDoors.list.length} dører`;
    // Bevar scroll både i listen og på siden når listen tegnes på nytt.
    const listTop = box.scrollTop;
    const pageTop = el.content.scrollTop;
    box.innerHTML = doors.length ? doors.map((d) => `
      <div class="ac-item is-clickable${d.id === acDoors.selectedId ? ' is-selected' : ''}" data-door-id="${d.id}">
        <span class="ac-item__icon${d.id === acDoors.selectedId ? ' is-active' : ''}">${acIcon('door')}</span>
        <span class="ac-item__text"><b>${esc(d.name || 'Dør #' + d.id)}</b><small>${d.existing.length ? esc(d.existing.map(acReqShort).join(' / ')) : 'Ingen krav'}</small></span>
        ${d.hasConflict ? '<span class="badge badge-red" title="Døren omgår kortsjekken i ox_doorlock">Omgår</span>' : ''}
      </div>`).join('') : `<div class="empty-state">${acDoors.list.length ? 'Ingen dører matcher søket.' : 'Ingen dører funnet i ox_doorlock.'}</div>`;
    box.scrollTop = listTop;
    el.content.scrollTop = pageTop;
    box.querySelectorAll('[data-door-id]').forEach((row) => row.addEventListener('click', () => {
      acDoors.selectedId = Number(row.dataset.doorId);
      renderAcDoorList();
      renderAcDoorDetail();
    }));
  }

  function renderAcDoorReqs() {
    const box = document.getElementById('ac-door-reqs');
    const door = acDoors.list.find((d) => d.id === acDoors.selectedId);
    if (!box || !door) return;
    document.getElementById('ac-door-req-count').textContent = door.existing.length;
    box.innerHTML = door.existing.length ? door.existing.map((r) => `
      <div class="ac-item"><span class="ac-item__icon is-active">${acIcon('accesscard')}</span>
        <span class="ac-item__text"><b>${esc(acDeptLabel(r.department))}</b><small>${esc(acReqText(r))}</small></span>
        <button type="button" class="btn btn-sm btn-danger" data-remove="${esc(r.department)}">Fjern</button></div>`).join('')
      : '<div class="ac-hint">Ingen krav – døren styres bare av ox_doorlock.</div>';
    box.querySelectorAll('[data-remove]').forEach((b) => b.addEventListener('click', async () => {
      const result = await ac('removeDoorRequirement', [door.id, b.dataset.remove]);
      acResultToast(result);
      if (result && result.ok) refreshAcDoors();
    }));
  }

  function renderAcDoorDetail() {
    const box = document.getElementById('ac-door-detail');
    if (!box) return;
    const door = acDoors.list.find((d) => d.id === acDoors.selectedId);
    if (!door) { box.innerHTML = '<div class="empty-state">Velg en dør til venstre.</div>'; return; }

    const deptItems = (acContext.departments || []).map((d) => ({ value: d.key, label: d.label }));
    const permItems = [{ value: '', label: 'Ingen' }].concat((acContext.knownPermissions || []).map((p) => ({ value: p, label: acPermLabel(p) })));
    // Rekkefolgen i units ER hierarkiet (forste = lavest, f.eks. "Patrulje") - et krav satt til
    // den forste enheten er derfor apent for ALLE enheter i etaten, se server/doorhook.lua.
    const unitItemsFor = (deptKey) => [{ value: '', label: 'Ingen (alle avdelinger)' }]
      .concat(((acDept(deptKey) || {}).units || []).map((u) => ({ value: u.key, label: u.label })));
    const initialDept = deptItems[0] && deptItems[0].value;

    box.innerHTML = `
      <div class="ac-head"><div class="ac-head__title"><h2>${esc(door.name || 'Dør')}</h2><span class="mono ac-faint">#${esc(door.id)}</span></div></div>
      ${door.hasConflict ? `<div class="ac-warning">${acIcon('warn')}<div><b>Døren omgår kortsjekken</b>
        <span>Characters/Groups/Items (eller Passcode) er satt i ox_doorlock – alle som matcher kommer inn uten kort, og kravene under blir virkningsløse. Tøm feltene med /doorlock.</span></div></div>` : ''}
      <div class="ac-sec">
        <div class="veh-sec__head"><h4>Krav</h4><span class="badge badge-cyan" id="ac-door-req-count">${door.existing.length}</span></div>
        <div id="ac-door-reqs" class="ac-list"></div>
      </div>
      <div class="ac-sec">
        <div class="veh-sec__head"><h4>Legg til / oppdater krav</h4></div>
        <p class="ac-hint">Ett krav per etat – et nytt krav for samme etat erstatter det gamle.</p>
        <div class="ac-form-row">
          <div class="field"><label>Etat</label>${buildDropdown('ac-door-dept', deptItems, initialDept)}</div>
          <div class="field" id="ac-door-unit-field"><label>Minimum avdeling</label>${buildDropdown('ac-door-unit', unitItemsFor(initialDept), '')}</div>
          <div class="field"><label>Spesialtilgang</label>${buildDropdown('ac-door-perm', permItems, '')}</div>
          <button type="button" class="btn btn-primary" id="ac-door-save">${acIcon('plus')}Legg til</button>
        </div>
      </div>
    `;

    renderAcDoorReqs();
    wireDropdown('ac-door-dept', deptItems, (newDept) => {
      const unitField = document.getElementById('ac-door-unit-field');
      unitField.innerHTML = `<label>Minimum avdeling</label>${buildDropdown('ac-door-unit', unitItemsFor(newDept), '')}`;
      wireDropdown('ac-door-unit', unitItemsFor(newDept));
    });
    wireDropdown('ac-door-unit', unitItemsFor(initialDept));
    wireDropdown('ac-door-perm', permItems);

    document.getElementById('ac-door-save').addEventListener('click', async () => {
      const result = await ac('setDoorRequirement', [door.id, ddValue('ac-door-dept'), ddValue('ac-door-unit') || '', ddValue('ac-door-perm') || '']);
      acResultToast(result);
      if (result && result.ok) refreshAcDoors();
    });
  }

  // ---------------------------------------------------------------- router

  const RENDERERS = {
    dashboard: renderDashboard,
    employees: renderEmployees,
    applications: renderApplications,
    transactions: renderTransactions,
    vehicles: renderVehicles,
    accesscard: renderAccessCard,
    settings: renderSettings,
  };

  // ---------------------------------------------------------------- dev preview harness
  // Kun aktiv utenfor FiveM sin CEF (f.eks. når filen åpnes i en vanlig nettleser for design-gjennomgang).

  if (FRUITOS && IS_GAME) {
    const blocked = (title, text) => {
      el.app.classList.remove('hidden');
      // Uten tilgang finnes det ikke noe navn/rolle å vise oppe til høyre.
      const user = document.querySelector('.main__user');
      if (user) user.style.display = 'none';
      el.content.innerHTML = `<div class="fruitos-blocked"><strong>${esc(title)}</strong><span>${esc(text)}</span></div>`;
    };
    if (window.FruitOS && window.FruitOS.mirror) {
      blocked('Sjefsmeny', 'I bruk av en annen.');
    } else {
      nui('fruitosOpen').then((data) => {
        if (data && Array.isArray(data.allowedSections) && data.allowedSections.length) openApp(data);
        else blocked('Ingen tilgang', 'Du har ikke tilgang til sjefsmenyen.');
      });
    }
  }

  if (!IS_GAME) {
    const MOCK = {
      getDashboard: () => ({
        totalEmployees: 6, totalRanks: 3, pendingApplications: 2, balance: 59990,
        economy: { public: false, status: 'insolvent', hoursLeft: 31, payroll: 7400, payEvery: 30 },
        employees: [
          { name: 'Mrr Groot', online: true, grade: { name: 'Sergeant' } },
          { name: 'Dark Joe', online: false, grade: { name: 'Officer' } },
        ],
        chart: [0, 1, 2, 3, 4, 5, 6].map((i) => ({ day: `2026-08-${20 + i}`, deposits: Math.random() * 500, withdrawals: Math.random() * 300 })),
        recentTransactions: [
          { type: 'withdraw', amount: 50 },
          { type: 'deposit', amount: 100 },
        ],
      }),
      getEmployees: () => ([
        { citizenid: 'ABC123', name: 'Mrr Groot', gender: 0, online: true, grade: { name: 'Sergeant', level: 2 }, payment: 1200 },
        { citizenid: 'DEF456', name: 'Sandy James', gender: 1, online: false, grade: { name: 'Con', level: 0 }, payment: 800 },
      ]),
      getDutyAverage: () => 3600 * 2.4,
      getGrades: () => ([{ level: 0, name: 'Con' }, { level: 1, name: 'Officer' }, { level: 2, name: 'Sergeant' }]),
      getBossSections: () => (['dashboard', 'employees', 'applications', 'transactions', 'vehicles', 'accesscard', 'settings']),
      setBossSections: () => 'ok',
      getDutyStats: () => {
        const daily = [];
        const today = new Date();
        for (let i = 0; i < 371; i++) {
          const d = new Date(today);
          d.setDate(d.getDate() - i);
          const roll = Math.random();
          const seconds = roll < 0.45 ? 0 : Math.round(roll * 8 * 3600);
          daily.push({ date: `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`, seconds });
        }
        return { last14Days: 41460, last30Days: 90000, totalAllTime: 500000, daily };
      },
      getNearbyPlayers: () => ([{ id: 1, name: 'Test Testsen', citizenid: 'XYZ999' }]),
      getApplications: () => ([
        { id: 22, name: 'Mrr Groot', status: 'pending', notes: '', submitted_at: new Date().toISOString(), info: [{ question: 'Telefonnummer', answer: '99999999' }, { question: 'Hvorfor vil du ha denne jobben?', answer: 'Fordi jeg vil.' }] },
        { id: 21, name: 'Sasw Sdas', status: 'rejected', reviewed_by: 'Mrr Groot', notes: 'Nope', submitted_at: new Date().toISOString(), info: [] },
      ]),
      getTransactions: () => ({ transactions: [{ id: 95, type: 'withdraw', amount: 50, date: new Date().toISOString(), note: 'TEST' }], total: 1, page: 1, pageSize: 10 }),
      vehicleGetAccessContext: () => ({
        isAdmin: true, isFullAdmin: true, citizenid: 'ABC123', name: 'Mrr Groot', rank: 'Politimester',
        adminVehicles: [{ vehicle: 'vsstreiters', label: 'Streiter Sivil' }, { vehicle: 'helapol', label: 'Helapol' }, { vehicle: 'xc90', label: 'Volvo XC90' }],
        departmentGroups: { phs: 'Politihøgskolen', kripos: 'Kripos' },
        records: { ABC123: { categories: { sivil: true } }, DEF456: { categories: { sivil: true, up: true }, vehicles: { helapol: true } } },
      }),
      vehicleGetCategories: () => ([{ key: 'sivil', label: 'Sivil' }, { key: 'hund', label: 'Hundepatrulje' }, { key: 'up', label: 'Utrykningspolitiet' }]),
      vehicleSearchPlayers: () => ([
        { citizenid: 'ABC123', name: 'Mrr Groot', rank: 'Politimester', self: true },
        { citizenid: 'DEF456', name: 'Kari Berg', rank: 'Politioverbetjent' },
        { citizenid: 'MNO345', name: 'Per Hansen', rank: 'Politimester', locked: true },
      ]),
      vehicleSaveAccess: (body) => ({ ok: true, message: 'OK (mock)', record: { [body.kind]: body.payload } }),
      accesscard_call: (body) => {
        const fn = body.fn;
        if (fn === 'getMenuContext') return {
          department: 'police', canIssue: true, canManage: true, canAdminDoors: true,
          knownPermissions: ['evidence_room', 'armory', 'holding_cells', 'server_room'],
          departments: [
            { key: 'police', label: 'Politiet', units: [{ key: 'patrulje', label: 'Patrulje' }, { key: 'kripos', label: 'Kripos' }, { key: 'patale', label: 'Påtale' }, { key: 'utrykningspolitiet', label: 'Utrykningspolitiet' }, { key: 'politihogskolen', label: 'Politihøgskolen' }, { key: 'direktoratet', label: 'Direktoratet' }] },
            { key: 'ambulance', label: 'Ambulansetjenesten', units: [{ key: 'ambulanse', label: 'Ambulanse' }] },
          ],
        };
        if (fn === 'getMyCards') return [
          { serial: 'POL-2026-048213', departmentLabel: 'Politiet', unitLabel: 'Kripos', rankLabel: 'Politioverbetjent', status: 'active', issuedAt: '13.11.2025', expiresAt: '28.12.2026' },
          { serial: 'POL-2025-771902', departmentLabel: 'Politiet', unitLabel: 'Patrulje', status: 'inactive', deactivationReason: 'REPLACED', issuedAt: '02.03.2025' },
        ];
        if (fn === 'issueCard') return { ok: true, message: 'Adgangskort POL-2026-991122 er skrevet ut.' };
        if (fn === 'getServiceCertificate') return { ok: true, certificate: { serial: 'POL-2026-048213', firstName: 'Ola', lastName: 'Nordmann', birthdate: '12.04.1990', departmentLabel: 'Politiet', issuedAt: '13.11.2015', expiresAt: '28.12.2026', photoUrl: '' } };
        if (fn === 'searchCards') return [{ serial: 'POL-2026-048213', fullName: 'Ola Nordmann', ownerCitizenid: 'ABC123', department: 'police', departmentLabel: 'Politiet', unit: 'kripos', status: 'active', permissions: ['evidence_room'] }];
        if (fn === 'getCardHistory') return [{ createdAt: '01.09.2026 12:00', eventType: 'card_issued' }, { createdAt: '02.09.2026 08:15', eventType: 'access_granted' }];
        if (fn === 'getOnlineDepartmentEmployees') return [{ citizenid: 'DEF456', name: 'Kari Berg', rankLabel: 'Betjent' }];
        if (fn === 'listAllDoors') return [
          { id: 1, name: 'MRPD - Bevisrom', existing: [{ department: 'police', min_unit: 'kripos', required_permission: 'evidence_room' }], hasConflict: false },
          { id: 2, name: 'MRPD - Baklager', existing: [], hasConflict: true },
          { id: 3, name: 'MRPD - Inngangsdør', existing: [{ department: 'police', min_unit: 'patrulje' }], hasConflict: false },
        ].concat(Array.from({ length: 18 }, (_, i) => ({ id: 10 + i, name: `Pillbox - Rom ${i + 1}`, existing: i % 3 ? [] : [{ department: 'ambulance' }], hasConflict: false })));
        if (fn === 'findNearestDoor') return { ok: true, id: 1, name: 'MRPD - Bevisrom', distance: 2.4, existing: [{ department: 'police', min_unit: 'kripos', required_permission: 'evidence_room' }], hasConflict: false };
        return { ok: true, message: 'OK (mock)' };
      },
      accesscard_takePhotoSelf: () => ({ ok: true, message: 'Bildet er lagret (mock).' }),
      accesscard_nearbyEmployees: () => ([{ serverId: 2, name: 'Kari Berg', departmentLabel: 'Politiet', rankLabel: 'Betjent' }]),
      accesscard_takePhotoNearby: () => ({ ok: true, message: 'Bilde lagret (mock).' }),
      accesscard_showCertificate: () => ({ ok: true }),
    };

    window.fetch = function (url, opts) {
      const name = String(url).split('/').pop();
      const fn = MOCK[name];
      const result = fn ? fn(opts && opts.body ? JSON.parse(opts.body) : {}) : (name === 'close' ? 'ok' : {});
      return Promise.resolve({ json: () => Promise.resolve(result) });
    };

    window.addEventListener('DOMContentLoaded', () => {
      openApp({
        job: { name: 'police', label: 'Politiet', isboss: true, grade: {level: 20} },
        allowedSections: [...PAGES.map(p => p.id), 'manage_access'],
        name: 'Mrr Groot',
        citizenid: 'ABC123',
        isPolice: true,
        dynamicItems: [],
      });
    });
  }
})();
