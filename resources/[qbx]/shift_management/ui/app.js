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
  document.addEventListener('keydown', (e) => {
    if (e.key !== 'Escape') return;
    if (document.querySelector('.modal-overlay')) closeModal();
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
      overlay.className = 'modal-overlay';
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
    requestAnimationFrame(() => { if (container.isConnected) container.scrollIntoView({block:'nearest', inline:'nearest'}); });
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

  function goTo(page) {
    if (!isSectionAllowed(page)) page = firstAllowedPage();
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
    const data = await nui('getDashboard');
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
    if (result && result.ok) { toast(result.message, 'success'); renderDashboard(); }
    else toast((result && result.message) || 'Noe gikk galt.', 'error');
  }

  // ---------------------------------------------------------------- employees

  let employeesCache = [];

  async function renderEmployees() {
    const employees = await nui('getEmployees');
    employeesCache = employees || [];

    const total = employeesCache.length;
    const avgSalary = total ? Math.round(employeesCache.reduce((s, e) => s + (e.payment || 0), 0) / total) : 0;
    const citizenids = employeesCache.map((e) => e.citizenid);
    const avgSecondsPerDay = citizenids.length ? await nui('getDutyAverage', { citizenids }) : 0;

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
    const [nearby, grades] = await Promise.all([nui('getNearbyPlayers'), nui('getGrades')]);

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
    const [grades, duty, allowedSections] = await Promise.all([
      nui('getGrades'),
      nui('getDutyStats', { citizenid }),
      nui('getBossSections', { citizenid }),
    ]);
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
    const apps = await nui('getApplications');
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
    const result = await nui('getTransactions', { page: txPage });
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
    const [context, categories] = await Promise.all([nui('vehicleGetAccessContext'), nui('vehicleGetCategories')]);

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

  const AC_STATUS_LABEL = { active: 'Aktivt', inactive: 'Deaktivert', expired: 'Utløpt' };
  const AC_STATUS_BADGE = { active: 'badge-green', inactive: 'badge-red', expired: 'badge-yellow' };
  const AC_REASONS = [
    ['LOST', 'Mistet'], ['STOLEN', 'Stjålet'], ['REPLACED', 'Erstattet'],
    ['EMPLOYMENT_TERMINATED', 'Sluttet i jobben'], ['DAMAGED', 'Ødelagt'],
    ['SECURITY_INCIDENT', 'Sikkerhetshendelse'], ['OTHER', 'Annet'],
  ];

  let acTab = 'profile';
  let acContext = null;
  let acSearchResults = [];
  let acRefreshTimer = null;

  // Live-oppdatering: adgangskort/dør-data kan endres av andre (en annen supervisor utsteder et
  // kort, en dør konfigureres om) mens man selv star pa fanen - denne polleren fanger det opp uten
  // at man manuelt ma navigere vekk og tilbake. Hopper over en tick hvis en dialog star apen, slik
  // at man aldri mister ulagrede endringer under seg. Startes/restartes av renderAccessCard(),
  // stoppes av goTo() nar man forlater siden.
  const AC_REFRESH_MS = 8000;

  function stopAcRefresh() {
    if (acRefreshTimer) { clearInterval(acRefreshTimer); acRefreshTimer = null; }
  }

  function startAcRefresh() {
    stopAcRefresh();
    acRefreshTimer = setInterval(() => {
      if (state.page !== 'accesscard') { stopAcRefresh(); return; }
      if (document.querySelector('.modal-overlay')) return;

      const panel = document.getElementById('ac-panel');
      if (!panel) return;

      if (acTab === 'profile') renderAcMyCards();
      else if (acTab === 'doors') renderAcDoors(panel);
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

  async function renderAccessCard() {
    acContext = (await ac('getMenuContext')) || {};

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

    const tabs = [
      { id: 'profile', label: 'Min profil' },
      { id: 'certificate', label: 'Tjenestebevis' },
    ];
    if (acContext.canManage) {
      tabs.push({ id: 'manage', label: 'Administrer' });
    }
    if (acContext.canAdminDoors) {
      tabs.push({ id: 'doors', label: 'Dører' });
    }
    if (!tabs.find((t) => t.id === acTab)) acTab = 'profile';

    el.content.innerHTML = `
      <div class="ac-tabs">
        ${tabs.map((t) => `<button type="button" class="btn ac-tab${acTab === t.id ? ' active' : ''}" data-actab="${t.id}">${t.label}</button>`).join('')}
      </div>
      <div id="ac-panel"></div>
    `;

    el.content.querySelectorAll('[data-actab]').forEach((btn) => {
      btn.addEventListener('click', () => { acTab = btn.dataset.actab; renderAccessCard(); });
    });

    const panel = document.getElementById('ac-panel');
    if (acTab === 'profile') renderAcProfile(panel);
    else if (acTab === 'certificate') renderAcCertificate(panel);
    else if (acTab === 'manage') renderAcManage(panel);
    else if (acTab === 'doors') renderAcDoors(panel);

    startAcRefresh();
  }

  async function renderAcProfile(panel) {
    panel.innerHTML = `
      <div class="grid-2">
        <div class="stack">
          <div class="panel">
            <div class="panel__head"><div><h3>Ta bilde</h3><p>Brukes automatisk på neste kort som skrives ut.</p></div></div>
            <div class="btn-row">
              <button type="button" class="btn btn-primary btn-block" id="ac-photo-self">Ta bilde av meg selv</button>
              ${acContext.canManage ? '<button type="button" class="btn btn-block" id="ac-photo-nearby">Ta bilde av ansatt i nærheten</button>' : ''}
            </div>
            <div id="ac-photo-nearby-list"></div>
          </div>

          <div class="panel">
            <div class="panel__head"><h3>Skriv ut kort</h3></div>
            <div class="btn-row">
              ${acContext.canIssue ? '<button type="button" class="btn btn-primary btn-block" id="ac-issue-self">Skriv ut mitt kort</button>' : ''}
              ${acContext.canManage ? '<button type="button" class="btn btn-block" id="ac-issue-employee">Skriv ut kort til ansatt</button>' : ''}
            </div>
            <div id="ac-issue-employee-list"></div>
          </div>
        </div>

        <div class="panel">
          <div class="panel__head"><h3>Mine kort</h3></div>
          <div id="ac-my-cards"><div class="empty-state">Laster...</div></div>
        </div>
      </div>
    `;

    document.getElementById('ac-photo-self').addEventListener('click', async () => {
      toast('Tar bilde...');
      const result = await nui('accesscard_takePhotoSelf');
      toast(result && result.message, result && result.ok ? 'success' : 'error');
    });

    if (acContext.canManage) {
      document.getElementById('ac-photo-nearby').addEventListener('click', async () => {
        const listEl = document.getElementById('ac-photo-nearby-list');
        listEl.innerHTML = '<div class="empty-state">Søker...</div>';
        const employees = (await nui('accesscard_nearbyEmployees')) || [];
        listEl.innerHTML = employees.length ? employees.map((e) => `
          <div class="ac-row clickable" data-server-id="${e.serverId}">
            <span>${esc(e.name)}</span>
            <span class="badge badge-gray">${esc(e.departmentLabel)} · ${esc(e.rankLabel)}</span>
          </div>`).join('') : '<div class="empty-state">Ingen ansatte i nærheten.</div>';

        listEl.querySelectorAll('[data-server-id]').forEach((row) => {
          row.addEventListener('click', async () => {
            toast('Tar bilde...');
            const result = await nui('accesscard_takePhotoNearby', { serverId: Number(row.dataset.serverId) });
            toast(result && result.message, result && result.ok ? 'success' : 'error');
            listEl.innerHTML = '';
          });
        });
      });

      document.getElementById('ac-issue-employee').addEventListener('click', async () => {
        const listEl = document.getElementById('ac-issue-employee-list');
        listEl.innerHTML = '<div class="empty-state">Laster...</div>';
        const employees = (await ac('getOnlineDepartmentEmployees', [acContext.department])) || [];
        listEl.innerHTML = employees.length ? employees.map((e) => `
          <div class="ac-row clickable" data-cid="${esc(e.citizenid)}">
            <span>${esc(e.name)}</span>
            <span class="badge badge-gray">${esc(e.rankLabel)}</span>
          </div>`).join('') : '<div class="empty-state">Ingen pålogget.</div>';

        listEl.querySelectorAll('[data-cid]').forEach((row) => {
          row.addEventListener('click', async () => {
            const result = await ac('issueCard', [row.dataset.cid]);
            toast(result && result.message, result && result.ok ? 'success' : 'error');
            listEl.innerHTML = '';
            renderAcMyCards();
          });
        });
      });
    }

    if (acContext.canIssue) {
      document.getElementById('ac-issue-self').addEventListener('click', async () => {
        const result = await ac('issueCard');
        toast(result && result.message, result && result.ok ? 'success' : 'error');
        renderAcMyCards();
      });
    }

    renderAcMyCards();
  }

  async function renderAcMyCards() {
    const holder = document.getElementById('ac-my-cards');
    if (!holder) return;
    const cards = (await ac('getMyCards')) || [];
    holder.innerHTML = cards.length ? cards.map((c) => `
      <div style="display:flex;justify-content:space-between;align-items:center;padding:8px 0;border-bottom:1px solid var(--border-soft);font-size:12.5px;">
        <div>
          <div style="font-weight:700;">${esc(c.serial)}</div>
          <div style="color:var(--text-dim);font-size:11px;">${esc(c.departmentLabel)} · Utstedt ${esc(c.issuedAt || '?')}${c.expiresAt ? ' · Gyldig til ' + esc(c.expiresAt) : ''}</div>
        </div>
        <span class="badge ${AC_STATUS_BADGE[c.status] || 'badge-gray'}">${AC_STATUS_LABEL[c.status] || c.status}</span>
      </div>`).join('') : '<div class="empty-state">Ingen adgangskort ennå.</div>';
  }

  async function renderAcCertificate(panel) {
    panel.innerHTML = '<div class="empty-state">Laster...</div>';
    const result = await ac('getServiceCertificate');

    if (!result || !result.ok) {
      panel.innerHTML = `<div class="empty-state">${esc((result && result.message) || 'Fant ikke tjenestebevis.')}</div>`;
      return;
    }

    const cert = result.certificate;
    panel.innerHTML = `
      <div class="panel ac-cert-panel">
        <div class="ac-cert">
          <div class="ac-cert__photo">${cert.photoUrl ? `<img src="${esc(cert.photoUrl)}" alt="" />` : ''}</div>
          <div class="ac-cert__field"><span>Etternavn</span><b>${esc(cert.lastName || '-')}</b></div>
          <div class="ac-cert__field"><span>Fornavn</span><b>${esc(cert.firstName || '-')}</b></div>
          <div class="ac-cert__field"><span>Født</span><b>${esc(cert.birthdate || 'Ukjent')}</b></div>
          <div class="ac-cert__field"><span>Avdeling</span><b>${esc(cert.departmentLabel || '-')}</b></div>
          <div class="ac-cert__field"><span>Utstedt</span><b>${esc(cert.issuedAt || '-')}</b></div>
          <div class="ac-cert__field"><span>Gyldig til</span><b>${esc(cert.expiresAt || 'Ikke tidsbegrenset')}</b></div>
          <div class="ac-cert__serial">${esc(cert.serial)}</div>
        </div>
        <button type="button" class="btn btn-primary btn-block" id="ac-cert-show">Vis fysisk</button>
      </div>
    `;

    document.getElementById('ac-cert-show').addEventListener('click', () => nui('accesscard_showCertificate'));
  }

  async function renderAcManage(panel) {
    panel.innerHTML = `
      <div class="panel">
        <div class="panel__head"><div><h3>Søk etter kort</h3><p>Navn, citizenid eller serienummer.</p></div></div>
        <div class="search"><input type="text" id="ac-search-input" placeholder="Søk og trykk Enter..." /></div>
        <div class="table-wrap" style="margin-top:10px;">
          <table class="table">
            <thead><tr><th>Serienummer</th><th>Navn</th><th>Avdeling</th><th>Status</th></tr></thead>
            <tbody id="ac-search-results"><tr class="empty-row"><td colspan="4">Søk for å se resultater.</td></tr></tbody>
          </table>
        </div>
      </div>

      <div class="panel">
        <div class="panel__head"><h3>Meld kort mistet</h3><p>Deaktiverer raskt med årsak "Mistet".</p></div>
        <div class="field"><input type="text" id="ac-lost-serial" placeholder="Serienummer" /></div>
        <button type="button" class="btn btn-warning" id="ac-lost-btn">Meld mistet</button>
      </div>
    `;

    const runSearch = async () => {
      const query = document.getElementById('ac-search-input').value.trim();
      const tbody = document.getElementById('ac-search-results');
      if (!query) { tbody.innerHTML = '<tr class="empty-row"><td colspan="4">Søk for å se resultater.</td></tr>'; return; }

      acSearchResults = (await ac('searchCards', [query])) || [];
      tbody.innerHTML = acSearchResults.length ? acSearchResults.map((c) => `
        <tr class="clickable" data-serial="${esc(c.serial)}">
          <td>${esc(c.serial)}</td>
          <td>${esc(c.fullName)}</td>
          <td>${esc(c.departmentLabel)}</td>
          <td><span class="badge ${AC_STATUS_BADGE[c.status] || 'badge-gray'}">${AC_STATUS_LABEL[c.status] || c.status}</span></td>
        </tr>`).join('') : '<tr class="empty-row"><td colspan="4">Ingen treff.</td></tr>';

      tbody.querySelectorAll('[data-serial]').forEach((row) => {
        row.addEventListener('click', () => openAcCardModal(row.dataset.serial));
      });
    };

    document.getElementById('ac-search-input').addEventListener('keydown', (e) => { if (e.key === 'Enter') runSearch(); });

    document.getElementById('ac-lost-btn').addEventListener('click', async () => {
      const input = document.getElementById('ac-lost-serial');
      const serial = input.value.trim();
      if (!serial) { toast('Skriv inn et serienummer.', 'error'); return; }
      const result = await ac('deactivateCard', [serial, 'LOST']);
      toast(result && result.message, result && result.ok ? 'success' : 'error');
      input.value = '';
    });
  }

  const AC_PERMISSION_LABELS = {evidence_room:'Bevisrom', armory:'Våpenlager', holding_cells:'Arrestceller', server_room:'Serverrom'};
  const AC_EVENT_LABELS = {access_granted:'Adgang godkjent', access_denied:'Adgang avvist', card_issued:'Kort utstedt', card_deactivated:'Kort deaktivert', card_reactivated:'Kort reaktivert', card_expired:'Kort utløpt', card_unit_changed:'Avdeling endret', card_permissions_changed:'Spesialtilganger endret', card_access_level_changed:'Tilgangsnivå endret', photo_taken:'Bilde oppdatert'};

  function openAcCardModal(serial) {
    const card = acSearchResults.find((c) => c.serial === serial);
    if (!card) return;

    const departments = acContext.departments || [];
    const currentDept = departments.find((d) => d.key === card.department);

    // "Avdeling" her er Kripos/Patrulje/osv. (kolonnen heter fortsatt "unit" internt) - IKKE
    // etaten (politi/ambulanse), som er fast og ikke lenger kan endres fra denne modalen.
    // Tilgangsnivaet er bevisst fjernet fra denne visningen (ba om a bli fjernet) - kortet
    // beholder sitt eksisterende niva i databasen (settes til 1 ved utstedelse), det er bare
    // ikke lenger noe man endrer herfra.
    const unitItems = [{ value: '', label: 'Ingen' }]
      .concat(((currentDept && currentDept.units) || []).map((u) => ({ value: u.key, label: u.label })));

    // access-grid/.switch (samme komponent som brukes for kjoretoy-tilganger) i stedet for rene
    // <input type=checkbox> - native avkrysningsbokser rendres feil (driver diagonalt utover) inni
    // laptop-skjermens 3D-vippe-transform (perspective/rotateX), et kjent CEF/Chromium-avvik for
    // native skjemakontroller i en 3D-transformert forelder. .switch skjuler selve
    // checkbox-inputen (opacity/0-storrelse) og tegner det synlige "true/false"-toggle-uttrykket
    // med rene CSS-pseudo-elementer, som ikke har dette problemet.
    const permToggles = (acContext.knownPermissions || []).map((p) => `
      <label class="access-toggle"><span class="access-toggle__label">${esc(AC_PERMISSION_LABELS[p] || p)}</span>
        <span class="switch"><input type="checkbox" value="${esc(p)}" ${card.permissions && card.permissions.includes(p) ? 'checked' : ''}><span class="track"></span></span>
      </label>`).join('');

    const body = `
      <div class="field"><label>Eier</label><div>${esc(card.fullName)} (${esc(card.ownerCitizenid)})</div></div>
      <div class="field-row">
        <div class="field"><label>Status</label><div><span class="badge ${AC_STATUS_BADGE[card.status] || 'badge-gray'}">${AC_STATUS_LABEL[card.status] || card.status}</span></div></div>
        <div class="field"><label>Etat</label><div>${esc(card.departmentLabel)}</div></div>
      </div>
      <div class="field"><label>Avdeling</label>${buildDropdown('ac-modal-unit', unitItems, card.unit || '')}</div>
      <div class="field"><label>Spesialtilganger</label><div class="access-grid card-permissions">${permToggles || '<div class="empty-state">Ingen definert.</div>'}</div></div>
      <div class="field"><label>Historikk</label><div id="ac-modal-history" class="card-history">Laster...</div></div>
    `;

    const foot = `
      <button type="button" class="btn btn-primary" id="ac-modal-save">Lagre</button>
      ${card.status === 'active'
        ? '<button type="button" class="btn btn-danger" id="ac-modal-deactivate">Deaktiver</button>'
        : '<button type="button" class="btn btn-success" id="ac-modal-reactivate">Reaktiver</button>'}
    `;

    const overlay = openModal(card.serial, body, foot, true);
    wireDropdown('ac-modal-unit', unitItems);

    // Én samlet lagreknapp i stedet for én per felt - avdeling og tilganger lagres sammen.
    overlay.querySelector('#ac-modal-save').addEventListener('click', async () => {
      const unit = ddValue('ac-modal-unit') || '';
      const selectedPerms = Array.from(overlay.querySelectorAll('input[type=checkbox]:checked')).map((c) => c.value);

      const [unitResult, permsResult] = await Promise.all([
        ac('setCardUnit', [card.serial, unit]),
        ac('setCardPermissions', [card.serial, selectedPerms]),
      ]);

      const allOk = unitResult && unitResult.ok && permsResult && permsResult.ok;
      if (allOk) {
        toast('Kortet er oppdatert.', 'success');
        card.unit = unit;
        card.permissions = selectedPerms;
      } else {
        const failMsg = [unitResult, permsResult].find((r) => r && !r.ok);
        toast((failMsg && failMsg.message) || 'Noe feilet under lagring.', 'error');
      }
    });

    if (card.status === 'active') {
      overlay.querySelector('#ac-modal-deactivate').addEventListener('click', () => {
        const reasonItems = AC_REASONS.map(([v, l]) => ({ value: v, label: l }));
        const reasonBody = `<div class="field"><label>Årsak</label>${buildDropdown('ac-deactivate-reason', reasonItems, reasonItems[0] && reasonItems[0].value)}</div>`;
        const reasonFoot = '<button type="button" class="btn" id="ac-deactivate-cancel">Avbryt</button><button type="button" class="btn btn-danger" id="ac-deactivate-confirm">Deaktiver</button>';
        const reasonOverlay = openModal('Deaktiver ' + card.serial, reasonBody, reasonFoot);
        wireDropdown('ac-deactivate-reason', reasonItems);

        reasonOverlay.querySelector('#ac-deactivate-cancel').addEventListener('click', closeModal);
        reasonOverlay.querySelector('#ac-deactivate-confirm').addEventListener('click', async () => {
          const reason = ddValue('ac-deactivate-reason');
          const result = await ac('deactivateCard', [card.serial, reason]);
          toast(result && result.message, result && result.ok ? 'success' : 'error');
          closeModal();
        });
      });
    } else {
      overlay.querySelector('#ac-modal-reactivate').addEventListener('click', async () => {
        const confirmed = await confirmDialog({ title: 'Reaktiver kort', message: `Reaktivere ${card.serial}?`, confirmClass: 'btn-success' });
        if (!confirmed) return;
        const result = await ac('reactivateCard', [card.serial]);
        toast(result && result.message, result && result.ok ? 'success' : 'error');
        closeModal();
      });
    }

    ac('getCardHistory', [card.serial]).then((history) => {
      const histEl = document.getElementById('ac-modal-history');
      if (!histEl) return;
      histEl.innerHTML = (history && history.length)
        ? history.map((h) => `<div class="card-history__row"><time>${esc(h.createdAt)}</time><span>${esc(AC_EVENT_LABELS[h.eventType] || h.eventType)}${h.reason ? ' · ' + esc((AC_REASONS.find(([key]) => key === h.reason) || [null,h.reason])[1]) : ''}</span></div>`).join('')
        : 'Ingen hendelser.';
    });
  }

  async function renderAcDoors(panel) {
    if (!acContext.canAdminDoors) { panel.innerHTML = '<div class="empty-state">Bare administratorer kan endre dører.</div>'; return; }
    panel.innerHTML = '<div class="empty-state">Laster dører...</div>';
    const doors = (await ac('listAllDoors')) || [];

    panel.innerHTML = `
      <div class="panel">
        <div class="panel__head">
          <div><h3>Dører</h3><p>Klikk en dør for å legge til eller fjerne adgangskort-krav.</p></div>
          <button type="button" class="btn" id="ac-find-nearest">Finn nærmeste dør</button>
        </div>
        <div class="table-wrap">
          <table class="table">
            <thead><tr><th>Dør</th><th>Krav</th><th></th></tr></thead>
            <tbody>
              ${doors.length ? doors.map((d) => `
                <tr class="clickable" data-door-id="${d.id}">
                  <td>${esc(d.name)}</td>
                  <td>${d.existing.length ? d.existing.map((r) => `<span class="badge badge-cyan">${esc(r.department)}${r.min_unit ? ' · min. ' + esc(r.min_unit) : ''}${r.required_permission ? ' · ' + esc(r.required_permission) : ''}</span>`).join(' ') : '<span class="badge badge-gray">Ingen</span>'}</td>
                  <td>${d.hasConflict ? '<span class="badge badge-red" title="Døren har characters/groups/items satt i ox_doorlock - ALLE som matcher det (f.eks. hele politiet) kommer inn uten kort, uansett hva som står over">⚠ Omgår kortsjekk</span>' : ''}</td>
                </tr>`).join('') : '<tr class="empty-row"><td colspan="3">Ingen dører funnet i ox_doorlock.</td></tr>'}
            </tbody>
          </table>
        </div>
      </div>
    `;

    panel.querySelectorAll('[data-door-id]').forEach((row) => {
      row.addEventListener('click', () => {
        const door = doors.find((d) => String(d.id) === row.dataset.doorId);
        if (door) openAcDoorModal(door);
      });
    });

    document.getElementById('ac-find-nearest').addEventListener('click', async () => {
      const result = await ac('findNearestDoor');
      if (!result || !result.ok) { toast((result && result.message) || 'Fant ingen dør i nærheten.', 'error'); return; }
      openAcDoorModal(result);
    });
  }

  function openAcDoorModal(door) {
    const deptItems = (acContext.departments || []).map((d) => ({ value: d.key, label: d.label }));
    const permItems = [{ value: '', label: 'Ingen spesialtilgang' }]
      .concat((acContext.knownPermissions || []).map((p) => ({ value: p, label: p })));

    // Rekkefolgen i units ER hierarkiet (forste = lavest, f.eks. "Patrulje") - et krav satt til
    // den forste enheten er derfor apent for ALLE enheter i etaten, se server/doorhook.lua.
    function unitItemsFor(deptKey) {
      const dept = (acContext.departments || []).find((d) => d.key === deptKey);
      const units = (dept && dept.units) || [];
      return [{ value: '', label: 'Ingen (alle avdelinger)' }].concat(units.map((u) => ({ value: u.key, label: u.label })));
    }

    const existingHtml = (door.existing || []).length ? door.existing.map((r) => `
      <div class="ac-row">
        <span>${esc(r.department)}${r.min_unit ? ' · min. ' + esc(r.min_unit) : ''}${r.required_permission ? ' · ' + esc(r.required_permission) : ''}</span>
        <button type="button" class="btn btn-danger" data-remove-btn="${esc(r.department)}">Fjern</button>
      </div>`).join('') : '<div class="empty-state">Ingen krav satt.</div>';

    const initialDept = deptItems[0] && deptItems[0].value;

    const body = `
      ${door.hasConflict ? '<div style="background:var(--danger-soft);border:1px solid rgba(255,0,78,0.4);border-radius:8px;padding:10px 12px;margin-bottom:12px;color:var(--danger);font-size:12px;line-height:1.5;"><b>⚠ Denne døren har characters/groups/items satt i selve ox_doorlock.</b><br>Det betyr at ALLE som matcher den regelen (f.eks. hele politiet, uansett kort) kommer rett inn - kravene under blir da virkningsløse. Åpne /doorlock på denne døren og tøm feltene Characters/Groups/Items (og Passcode om satt) for at kortsjekken skal bety noe.</div>' : ''}
      <div class="field"><label>Eksisterende krav</label>${existingHtml}</div>
      <div class="field"><label>Etat</label>${buildDropdown('ac-door-dept', deptItems, initialDept)}</div>
      <div class="field"><label>Minimum avdeling</label>${buildDropdown('ac-door-unit', unitItemsFor(initialDept), '')}</div>
      <div class="field"><label>Krevd spesialtilgang</label>${buildDropdown('ac-door-perm', permItems, '')}</div>
    `;

    const foot = '<button type="button" class="btn btn-primary" id="ac-door-save">Legg til/oppdater</button>';

    const overlay = openModal(door.name || ('Dør #' + door.id), body, foot, true);
    wireDropdown('ac-door-dept', deptItems, (newDept) => {
      const unitField = overlay.querySelector('#ac-door-unit');
      if (!unitField) return;
      unitField.outerHTML = buildDropdown('ac-door-unit', unitItemsFor(newDept), '');
      wireDropdown('ac-door-unit', unitItemsFor(newDept));
    });
    wireDropdown('ac-door-unit', unitItemsFor(initialDept));
    wireDropdown('ac-door-perm', permItems);

    overlay.querySelectorAll('[data-remove-btn]').forEach((btn) => {
      btn.addEventListener('click', async () => {
        const result = await ac('removeDoorRequirement', [door.id, btn.dataset.removeBtn]);
        toast(result && result.message, result && result.ok ? 'success' : 'error');
        closeModal();
        renderAccessCard();
      });
    });

    overlay.querySelector('#ac-door-save').addEventListener('click', async () => {
      const department = ddValue('ac-door-dept');
      const minUnit = ddValue('ac-door-unit') || '';
      const permission = ddValue('ac-door-perm');
      const result = await ac('setDoorRequirement', [door.id, department, minUnit, permission]);
      toast(result && result.message, result && result.ok ? 'success' : 'error');
      closeModal();
      renderAccessCard();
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
        if (fn === 'getMyCards') return [{ serial: 'POL-2026-048213', departmentLabel: 'Politiet', status: 'active', issuedAt: '13.11.2015', expiresAt: '28.12.2026' }];
        if (fn === 'issueCard') return { ok: true, message: 'Adgangskort POL-2026-991122 er skrevet ut.' };
        if (fn === 'getServiceCertificate') return { ok: true, certificate: { serial: 'POL-2026-048213', firstName: 'Ola', lastName: 'Nordmann', birthdate: '12.04.1990', departmentLabel: 'Politiet', issuedAt: '13.11.2015', expiresAt: '28.12.2026', photoUrl: '' } };
        if (fn === 'searchCards') return [{ serial: 'POL-2026-048213', fullName: 'Ola Nordmann', ownerCitizenid: 'ABC123', department: 'police', departmentLabel: 'Politiet', unit: 'kripos', status: 'active', permissions: ['evidence_room'] }];
        if (fn === 'getCardHistory') return [{ createdAt: '01.09.2026 12:00', eventType: 'card_issued' }, { createdAt: '02.09.2026 08:15', eventType: 'access_granted' }];
        if (fn === 'getOnlineDepartmentEmployees') return [{ citizenid: 'DEF456', name: 'Kari Berg', rankLabel: 'Betjent' }];
        if (fn === 'listAllDoors') return [
          { id: 1, name: 'MRPD - Bevisrom', existing: [{ department: 'police', min_unit: 'kripos', required_permission: 'evidence_room' }], hasConflict: false },
          { id: 2, name: 'MRPD - Baklager', existing: [], hasConflict: true },
          { id: 3, name: 'MRPD - Inngangsdør', existing: [{ department: 'police', min_unit: 'patrulje' }], hasConflict: false },
        ];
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
