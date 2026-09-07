(function () {
  const RESOURCE = window.GetParentResourceName ? GetParentResourceName() : 'shift_management';
  const IS_GAME = typeof window.invokeNative === 'function';

  const state = {
    job: null,
    isPolice: false,
    page: 'dashboard',
    dynamicItems: [],
    citizenid: null,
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
    settings: ['Innstillinger', 'Hurtighandlinger og verktøy.'],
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

  document.getElementById('btn-close').addEventListener('click', closeApp);
  document.addEventListener('keydown', (e) => {
    if (e.key !== 'Escape') return;
    if (document.querySelector('.modal-overlay')) closeModal();
    else closeApp();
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
    animateClose(() => nui('close'));
  }

  function openApp(data) {
    if (closeTimer) { clearTimeout(closeTimer); closeTimer = null; }
    el.app.classList.remove('closing');

    state.job = data.job || {};
    state.isPolice = !!data.isPolice;
    state.dynamicItems = data.dynamicItems || [];
    state.citizenid = data.citizenid || null;
    el.userName.textContent = data.name || '-';
    updateHeader(state.job);
    el.app.classList.remove('hidden');
    renderNav();
    goTo('dashboard');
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

  function renderHeatmap(container, daily, legendEl) {
    const map = {};
    (daily || []).forEach((d) => { map[d.date] = d.seconds; });

    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const start = new Date(today);
    start.setDate(start.getDate() - 370);
    start.setDate(start.getDate() - ((start.getDay() + 6) % 7));

    const cells = [];
    const cursor = new Date(start);
    while (cursor <= today) {
      const key = toDateKey(cursor);
      cells.push({ date: key, seconds: map[key] || 0 });
      cursor.setDate(cursor.getDate() + 1);
    }

    const colors = ['var(--surface-alt)', 'rgba(0,180,200,.28)', 'rgba(0,180,200,.52)', 'rgba(0,180,200,.76)', 'var(--accent)'];
    container.innerHTML = cells.map((c) => {
      const level = c.seconds <= 0 ? 0 : c.seconds < 3600 ? 1 : c.seconds < 3 * 3600 ? 2 : c.seconds < 6 * 3600 ? 3 : 4;
      return `<div class="heatmap__cell" style="background:${colors[level]}" title="${c.date}: ${fmtHours(c.seconds)}"></div>`;
    }).join('');

    if (legendEl) {
      legendEl.innerHTML = `<span>Mindre aktivitet</span>${colors.map((c) => `<div class="heatmap__cell" style="background:${c}"></div>`).join('')}<span>Mer aktivitet</span>`;
    }
  }

  // ---------------------------------------------------------------- nav

  function renderNav() {
    el.nav.innerHTML = '';
    PAGES.forEach((p) => {
      if (p.policeOnly && !state.isPolice) return;
      if (p.jobs && !p.jobs.includes(state.job && state.job.name)) return;
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'nav-btn' + (state.page === p.id ? ' active' : '');
      btn.title = p.label;
      btn.innerHTML = `<svg viewBox="0 0 24 24" class="icon">${ICONS[p.icon]}</svg>`;
      btn.addEventListener('click', () => goTo(p.id));
      el.nav.appendChild(btn);
    });
  }

  function goTo(page) {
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

    el.content.innerHTML = `
      <div class="stat-grid">
        <div class="stat-card"><div class="label">Totalt ansatte</div><div class="value">${data.totalEmployees}</div><div class="sub">Alle ansatte i bedriften</div></div>
        <div class="stat-card"><div class="label">Totalt grader</div><div class="value">${data.totalRanks}</div><div class="sub">Definerte stillingsgrader</div></div>
        <div class="stat-card"><div class="label">Jobbsøknader</div><div class="value">${data.pendingApplications}</div><div class="sub">Venter på behandling</div></div>
        <div class="stat-card"><div class="label">Bedriftssaldo</div><div class="value">${money(data.balance)}</div><div class="sub">Tilgjengelige midler</div></div>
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
          <button type="button" class="btn btn-primary" id="btn-add-employee">+ Legg til ansatt</button>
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
        <td>${e.online ? '<span class="badge badge-green">På vakt</span>' : '<span class="badge badge-red">Av vakt</span>'}</td>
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
    openModal('Legg til ansatt', bodyHtml, footHtml);
    wireDropdown('hire-target', targetItems);
    wireDropdown('hire-grade', gradeItems);

    document.getElementById('hire-confirm').addEventListener('click', async () => {
      const source = ddValue('hire-target');
      const grade = ddValue('hire-grade');
      if (!source) { toast('Ingen spiller valgt.', 'error'); return; }
      await nui('hireEmployee', { source, grade });
      toast('Ansatt lagt til.', 'success');
      closeModal();
      renderEmployees();
    });
  }

  async function openEmployeeModal(citizenid) {
    const emp = employeesCache.find((e) => e.citizenid === citizenid);
    if (!emp) return;

    const isSelf = !!state.citizenid && citizenid === state.citizenid;
    const [grades, duty] = await Promise.all([nui('getGrades'), nui('getDutyStats', { citizenid })]);
    const gradeItems = (grades || []).map((g) => ({ value: g.level, label: `${g.name} (grad ${g.level})` }));
    const currentGrade = emp.grade ? emp.grade.level : null;

    const bodyHtml = `
      <div class="field-row">
        <div class="field"><label>Navn</label><div>${esc(emp.name)}</div></div>
        <div class="field"><label>Nåværende grad</label><div>${esc((emp.grade && emp.grade.name) || '-')}</div></div>
      </div>

      ${isSelf ? '<div class="empty-state" style="margin:0 0 12px;">Du kan ikke forfremme deg selv, gi deg selv bonus eller si opp deg selv.</div>' : `
      <div class="panel" style="margin:0 0 12px;">
        <div class="panel__head"><h3>Forfremme</h3></div>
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
      </div>`}

      <div class="panel" style="margin:0;">
        <div class="panel__head"><h3>Arbeidstid</h3></div>
        <div class="stat-grid" style="grid-template-columns:repeat(3,1fr);margin-bottom:10px;">
          <div class="stat-card"><div class="label">14 dager</div><div class="value">${fmtHours(duty && duty.last14Days)}</div></div>
          <div class="stat-card"><div class="label">30 dager</div><div class="value">${fmtHours(duty && duty.last30Days)}</div></div>
          <div class="stat-card"><div class="label">Totalt</div><div class="value">${fmtHours(duty && duty.totalAllTime)}</div></div>
        </div>
        <div class="heatmap-wrap"><div class="heatmap" id="duty-heatmap"></div></div>
        <div class="heatmap__legend"></div>
      </div>
    `;

    const footHtml = isSelf ? '' : '<button type="button" class="btn btn-danger" id="btn-fire">Si opp ansatt</button>';
    openModal(`Ansattdetaljer — ${esc(emp.name)}`, bodyHtml, footHtml, true);
    renderHeatmap(document.getElementById('duty-heatmap'), (duty && duty.daily) || [], document.querySelector('.heatmap__legend'));

    if (isSelf) return;

    wireDropdown('grade-select', gradeItems);

    document.getElementById('btn-promote').addEventListener('click', async () => {
      const level = ddValue('grade-select');
      const match = gradeItems.find((g) => String(g.value) === String(level));
      const gradeName = match ? match.label.replace(/\s*\(grad \d+\)$/, '') : '';
      await nui('promoteEmployee', { citizenid, grade: level, gradename: gradeName });
      toast('Grad oppdatert.', 'success');
      closeModal();
      renderEmployees();
    });

    document.getElementById('btn-bonus').addEventListener('click', async () => {
      const amount = Number(document.getElementById('bonus-amount').value);
      if (!amount || amount <= 0) { toast('Skriv inn et gyldig beløp.', 'error'); return; }
      const result = await nui('giveBonus', { citizenid, amount });
      if (result && result.ok) toast(result.message, 'success');
      else toast((result && result.message) || 'Noe gikk galt.', 'error');
    });

    document.getElementById('btn-fire').addEventListener('click', async () => {
      await nui('fireEmployee', { citizenid });
      toast('Ansatt sagt opp.', 'success');
      closeModal();
      renderEmployees();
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

  async function renderVehicles() {
    const [context, categories] = await Promise.all([nui('vehicleGetAccessContext'), nui('vehicleGetCategories')]);

    if (!context || !context.isAdmin) {
      el.content.innerHTML = '<div class="empty-state">Du har ikke administratortilgang til kjøretøy-systemet.</div>';
      return;
    }

    if (!context.isFullAdmin) {
      el.content.innerHTML = '<div class="empty-state">Begrenset admintilgang. Fullstendig kjøretøy-administrasjon krever politimester-grad.</div>';
      return;
    }

    el.content.innerHTML = `
      <div class="panel">
        <div class="panel__head"><div><h3>Søk etter spiller</h3><p>Søk på navn eller citizenid for å administrere tilgang</p></div></div>
        <div class="search" style="max-width:100%;"><svg viewBox="0 0 24 24" class="icon" style="width:14px;height:14px;">${ICONS.search}</svg><input id="veh-search" placeholder="Søk etter spiller (min. 2 tegn)..." /></div>
        <div id="veh-results" style="margin-top:10px;"></div>
      </div>
      <div id="veh-editor"></div>
    `;

    let searchTimer;
    document.getElementById('veh-search').addEventListener('input', (e) => {
      clearTimeout(searchTimer);
      const q = e.target.value;
      searchTimer = setTimeout(async () => {
        if (q.length < 2) { document.getElementById('veh-results').innerHTML = ''; return; }
        const results = await nui('vehicleSearchPlayers', { query: q });
        renderVehicleSearchResults(results || [], categories || [], context);
      }, 250);
    });
  }

  function renderVehicleSearchResults(results, categories, context) {
    const box = document.getElementById('veh-results');
    if (!results.length) { box.innerHTML = '<div class="empty-state">Ingen treff.</div>'; return; }
    box.innerHTML = results.map((r) => `<div class="btn" style="display:block;margin-bottom:6px;text-align:left;cursor:pointer;" data-cid="${esc(r.citizenid)}" data-name="${esc(r.name)}">${esc(r.name)} <span style="color:var(--text-dim)">(${esc(r.citizenid)})</span></div>`).join('');
    box.querySelectorAll('[data-cid]').forEach((row) => {
      row.addEventListener('click', () => renderVehicleEditor(row.dataset.cid, row.dataset.name, categories, context));
    });
  }

  function renderVehicleEditor(citizenid, label, categories, context) {
    const record = (context.records && context.records[citizenid]) || {};
    const currentCategories = record.categories || {};
    const currentVehicles = record.vehicles || {};
    const departmentEntries = Object.entries(context.departmentGroups || {});
    const currentDepartmentAdmins = record.departmentAdmins || {};

    const box = document.getElementById('veh-editor');
    box.innerHTML = `
      <div class="panel">
        <div class="panel__head"><div><h3>Kategori-tilgang — ${esc(label)}</h3><p>Hvilke kjøretøy-kategorier spilleren kan kjøpe fra</p></div>
          <button type="button" class="btn btn-primary" id="veh-save-categories">Lagre</button></div>
        <div class="access-grid" id="veh-cat-grid">
          ${categories.length ? categories.map((c) => `
            <label class="access-toggle">${esc(c.label)}
              <span class="switch"><input type="checkbox" data-key="${esc(c.key)}" ${currentCategories[c.key] ? 'checked' : ''}><span class="track"></span></span>
            </label>`).join('') : '<div class="empty-state">Ingen tildelbare kategorier konfigurert.</div>'}
        </div>
      </div>

      ${context.adminVehicles && context.adminVehicles.length ? `
      <div class="panel">
        <div class="panel__head"><div><h3>Kjøretøy-spesifikk tilgang</h3><p>Gi tilgang til enkeltkjøretøy uansett kategori</p></div>
          <button type="button" class="btn btn-primary" id="veh-save-vehicles">Lagre</button></div>
        <div class="access-grid" id="veh-vehicle-grid">
          ${context.adminVehicles.map((v) => `
            <label class="access-toggle">${esc(v.label)}
              <span class="switch"><input type="checkbox" data-key="${esc(v.vehicle)}" ${currentVehicles[v.vehicle] ? 'checked' : ''}><span class="track"></span></span>
            </label>`).join('')}
        </div>
      </div>` : ''}

      ${departmentEntries.length ? `
      <div class="panel">
        <div class="panel__head"><div><h3>Avdelingsadmin</h3><p>Gi denne spilleren admin-rettigheter for en avdeling</p></div>
          <button type="button" class="btn btn-primary" id="veh-save-depts">Lagre</button></div>
        <div class="access-grid" id="veh-dept-grid">
          ${departmentEntries.map(([key, deptLabel]) => `
            <label class="access-toggle">${esc(deptLabel)}
              <span class="switch"><input type="checkbox" data-key="${esc(key)}" ${currentDepartmentAdmins[key] ? 'checked' : ''}><span class="track"></span></span>
            </label>`).join('')}
        </div>
      </div>` : ''}
    `;

    const collectChecked = (gridId) => {
      const result = {};
      box.querySelectorAll(`#${gridId} input[type=checkbox]`).forEach((input) => { result[input.dataset.key] = input.checked; });
      return result;
    };

    const catBtn = document.getElementById('veh-save-categories');
    if (catBtn) catBtn.addEventListener('click', async () => {
      await nui('vehicleSavePlayerAccess', { target: citizenid, categories: collectChecked('veh-cat-grid') });
      toast('Kategori-tilgang lagret.', 'success');
    });

    const vehBtn = document.getElementById('veh-save-vehicles');
    if (vehBtn) vehBtn.addEventListener('click', async () => {
      await nui('vehicleSaveVehicleAccess', { target: citizenid, vehicles: collectChecked('veh-vehicle-grid') });
      toast('Kjøretøy-tilgang lagret.', 'success');
    });

    const deptBtn = document.getElementById('veh-save-depts');
    if (deptBtn) deptBtn.addEventListener('click', async () => {
      await nui('vehicleSaveDepartmentAdmins', { target: citizenid, departments: collectChecked('veh-dept-grid') });
      toast('Avdelingsadmin lagret.', 'success');
    });
  }

  // ---------------------------------------------------------------- settings

  async function renderSettings() {
    el.content.innerHTML = `
      <div class="panel">
        <div class="panel__head"><h3>Hurtighandlinger</h3></div>
        <div class="btn-row">
          <button type="button" class="btn" id="btn-stash">Åpne bedriftslager</button>
          <button type="button" class="btn" id="btn-wardrobe">Garderobe</button>
          ${state.dynamicItems.map((item, i) => `<button type="button" class="btn" data-dyn="${i}">${esc(item.label)}</button>`).join('')}
        </div>
      </div>

      <div class="panel">
        <div class="panel__head"><div><h3>Kunngjøring</h3><p>Send en melding til alle pålogget i bedriften</p></div></div>
        <div class="field"><textarea id="announce-text" placeholder="Skriv en kunngjøring..." maxlength="250"></textarea></div>
        <button type="button" class="btn btn-primary" id="btn-announce">Send kunngjøring</button>
      </div>
    `;

    document.getElementById('btn-stash').addEventListener('click', () => nui('openStash'));
    document.getElementById('btn-wardrobe').addEventListener('click', () => nui('openWardrobe'));
    el.content.querySelectorAll('[data-dyn]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const item = state.dynamicItems[Number(btn.dataset.dyn)];
        nui('triggerDynamicItem', { event: item.event, args: item.args, isServer: item.isServer });
      });
    });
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

    if (!acContext.canIssue && !acContext.canManage) {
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

  function openAcCardModal(serial) {
    const card = acSearchResults.find((c) => c.serial === serial);
    if (!card) return;

    const departments = acContext.departments || [];
    const currentDept = departments.find((d) => d.key === card.department);

    const levelItems = (acContext.accessLevels || []).map((l) => ({ value: l.level, label: `${l.level} - ${l.label}` }));

    // "Avdeling" her er Kripos/Patrulje/osv. (kolonnen heter fortsatt "unit" internt) - IKKE
    // etaten (politi/ambulanse), som er fast og ikke lenger kan endres fra denne modalen.
    const unitItems = [{ value: '', label: 'Ingen' }]
      .concat(((currentDept && currentDept.units) || []).map((u) => ({ value: u.key, label: u.label })));

    // access-grid/.switch (samme komponent som brukes for kjoretoy-tilganger) i stedet for rene
    // <input type=checkbox> - native avkrysningsbokser rendres feil (driver diagonalt utover) inni
    // laptop-skjermens 3D-vippe-transform (perspective/rotateX), et kjent CEF/Chromium-avvik for
    // native skjemakontroller i en 3D-transformert forelder. .switch skjuler selve
    // checkbox-inputen (opacity/0-storrelse) og tegner det synlige "true/false"-toggle-uttrykket
    // med rene CSS-pseudo-elementer, som ikke har dette problemet.
    const permToggles = (acContext.knownPermissions || []).map((p) => `
      <label class="access-toggle">${esc(p)}
        <span class="switch"><input type="checkbox" value="${esc(p)}" ${card.permissions && card.permissions.includes(p) ? 'checked' : ''}><span class="track"></span></span>
      </label>`).join('');

    const body = `
      <div class="field"><label>Eier</label><div>${esc(card.fullName)} (${esc(card.ownerCitizenid)})</div></div>
      <div class="field-row">
        <div class="field"><label>Status</label><div><span class="badge ${AC_STATUS_BADGE[card.status] || 'badge-gray'}">${AC_STATUS_LABEL[card.status] || card.status}</span></div></div>
        <div class="field"><label>Etat</label><div>${esc(card.departmentLabel)}</div></div>
      </div>
      <div class="field-row">
        <div class="field"><label>Tilgangsnivå</label>${buildDropdown('ac-modal-level', levelItems, card.accessLevel)}</div>
        <div class="field"><label>Avdeling</label>${buildDropdown('ac-modal-unit', unitItems, card.unit || '')}</div>
      </div>
      <div class="field"><label>Spesialtilganger</label><div class="access-grid">${permToggles || '<div class="empty-state">Ingen definert.</div>'}</div></div>
      <div class="field"><label>Historikk</label><div id="ac-modal-history" style="max-height:120px;overflow-y:auto;font-size:11px;color:var(--text-dim);">Laster...</div></div>
    `;

    const foot = `
      <button type="button" class="btn btn-primary" id="ac-modal-save">Lagre</button>
      ${card.status === 'active'
        ? '<button type="button" class="btn btn-danger" id="ac-modal-deactivate">Deaktiver</button>'
        : '<button type="button" class="btn btn-success" id="ac-modal-reactivate">Reaktiver</button>'}
    `;

    const overlay = openModal(card.serial, body, foot, true);
    wireDropdown('ac-modal-level', levelItems);
    wireDropdown('ac-modal-unit', unitItems);

    // Én samlet lagreknapp i stedet for én per felt - nivå, avdeling og tilganger lagres sammen.
    overlay.querySelector('#ac-modal-save').addEventListener('click', async () => {
      const level = Number(ddValue('ac-modal-level'));
      const unit = ddValue('ac-modal-unit') || '';
      const selectedPerms = Array.from(overlay.querySelectorAll('input[type=checkbox]:checked')).map((c) => c.value);

      const [levelResult, unitResult, permsResult] = await Promise.all([
        ac('setCardAccessLevel', [card.serial, level]),
        ac('setCardUnit', [card.serial, unit]),
        ac('setCardPermissions', [card.serial, selectedPerms]),
      ]);

      const allOk = levelResult && levelResult.ok && unitResult && unitResult.ok && permsResult && permsResult.ok;
      if (allOk) {
        toast('Kortet er oppdatert.', 'success');
        card.accessLevel = level;
        card.unit = unit;
        card.permissions = selectedPerms;
      } else {
        const failMsg = [levelResult, unitResult, permsResult].find((r) => r && !r.ok);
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
        ? history.map((h) => `<div>${esc(h.createdAt)} - ${esc(h.eventType)}${h.reason ? ' (' + esc(h.reason) + ')' : ''}</div>`).join('')
        : 'Ingen hendelser.';
    });
  }

  async function renderAcDoors(panel) {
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
                  <td>${d.existing.length ? d.existing.map((r) => `<span class="badge badge-cyan">${esc(r.department)} · ${r.min_access_level}</span>`).join(' ') : '<span class="badge badge-gray">Ingen</span>'}</td>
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
    const levelItems = (acContext.accessLevels || []).map((l) => ({ value: l.level, label: `${l.level} - ${l.label}` }));
    const permItems = [{ value: '', label: 'Ingen (kun nivå)' }]
      .concat((acContext.knownPermissions || []).map((p) => ({ value: p, label: p })));

    const existingHtml = (door.existing || []).length ? door.existing.map((r) => `
      <div class="ac-row">
        <span>${esc(r.department)} · nivå ${r.min_access_level}${r.required_permission ? ' · ' + esc(r.required_permission) : ''}</span>
        <button type="button" class="btn btn-danger" data-remove-btn="${esc(r.department)}">Fjern</button>
      </div>`).join('') : '<div class="empty-state">Ingen krav satt.</div>';

    const body = `
      ${door.hasConflict ? '<div style="background:var(--danger-soft);border:1px solid rgba(255,0,78,0.4);border-radius:8px;padding:10px 12px;margin-bottom:12px;color:var(--danger);font-size:12px;line-height:1.5;"><b>⚠ Denne døren har characters/groups/items satt i selve ox_doorlock.</b><br>Det betyr at ALLE som matcher den regelen (f.eks. hele politiet, uansett kort) kommer rett inn - kravene under blir da virkningsløse. Åpne /doorlock på denne døren og tøm feltene Characters/Groups/Items (og Passcode om satt) for at kortsjekken skal bety noe.</div>' : ''}
      <div class="field"><label>Eksisterende krav</label>${existingHtml}</div>
      <div class="field-row">
        <div class="field"><label>Etat</label>${buildDropdown('ac-door-dept', deptItems, deptItems[0] && deptItems[0].value)}</div>
        <div class="field"><label>Minimum nivå</label>${buildDropdown('ac-door-level', levelItems, levelItems[0] && levelItems[0].value)}</div>
      </div>
      <div class="field"><label>Krevd spesialtilgang</label>${buildDropdown('ac-door-perm', permItems, '')}</div>
    `;

    const foot = '<button type="button" class="btn btn-primary" id="ac-door-save">Legg til/oppdater</button>';

    const overlay = openModal(door.name || ('Dør #' + door.id), body, foot, true);
    wireDropdown('ac-door-dept', deptItems);
    wireDropdown('ac-door-level', levelItems);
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
      const level = Number(ddValue('ac-door-level'));
      const permission = ddValue('ac-door-perm');
      const result = await ac('setDoorRequirement', [door.id, department, level, permission]);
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

  if (!IS_GAME) {
    const MOCK = {
      getDashboard: () => ({
        totalEmployees: 6, totalRanks: 3, pendingApplications: 2, balance: 59990,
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
      vehicleGetAccessContext: () => ({ isAdmin: true, isFullAdmin: true, adminVehicles: [{ vehicle: 'vsstreiters', label: 'Streiter Sivil' }], departmentGroups: {}, records: {} }),
      vehicleGetCategories: () => ([{ key: 'sivil', label: 'Sivil' }, { key: 'hund', label: 'Hundepatrulje' }]),
      vehicleSearchPlayers: () => ([{ citizenid: 'ABC123', name: 'Mrr Groot' }]),
      accesscard_call: (body) => {
        const fn = body.fn;
        if (fn === 'getMenuContext') return {
          department: 'police', canIssue: true, canManage: true,
          accessLevels: [{ level: 1, label: 'Standard' }, { level: 2, label: 'Supervisor' }, { level: 3, label: 'Ledelse' }],
          knownPermissions: ['evidence_room', 'armory', 'holding_cells', 'server_room'],
          departments: [
            { key: 'police', label: 'Politiet', units: [{ key: 'patrulje', label: 'Patrulje' }, { key: 'kripos', label: 'Kripos' }, { key: 'patale', label: 'Påtale' }, { key: 'utrykningspolitiet', label: 'Utrykningspolitiet' }, { key: 'politihogskolen', label: 'Politihøgskolen' }] },
            { key: 'ambulance', label: 'Ambulansetjenesten', units: [{ key: 'ambulanse', label: 'Ambulanse' }] },
          ],
        };
        if (fn === 'getMyCards') return [{ serial: 'POL-2026-048213', departmentLabel: 'Politiet', status: 'active', issuedAt: '13.11.2015', expiresAt: '28.12.2026' }];
        if (fn === 'issueCard') return { ok: true, message: 'Adgangskort POL-2026-991122 er skrevet ut.' };
        if (fn === 'getServiceCertificate') return { ok: true, certificate: { serial: 'POL-2026-048213', firstName: 'Ola', lastName: 'Nordmann', birthdate: '12.04.1990', departmentLabel: 'Politiet', issuedAt: '13.11.2015', expiresAt: '28.12.2026', photoUrl: '' } };
        if (fn === 'searchCards') return [{ serial: 'POL-2026-048213', fullName: 'Ola Nordmann', ownerCitizenid: 'ABC123', department: 'police', departmentLabel: 'Politiet', unit: 'kripos', status: 'active', accessLevel: 2, permissions: ['evidence_room'] }];
        if (fn === 'getCardHistory') return [{ createdAt: '01.09.2026 12:00', eventType: 'card_issued' }, { createdAt: '02.09.2026 08:15', eventType: 'access_granted' }];
        if (fn === 'getOnlineDepartmentEmployees') return [{ citizenid: 'DEF456', name: 'Kari Berg', rankLabel: 'Betjent' }];
        if (fn === 'listAllDoors') return [
          { id: 1, name: 'MRPD - Bevisrom', existing: [{ department: 'police', min_access_level: 2 }], hasConflict: false },
          { id: 2, name: 'MRPD - Baklager', existing: [], hasConflict: true },
        ];
        if (fn === 'findNearestDoor') return { ok: true, id: 1, name: 'MRPD - Bevisrom', distance: 2.4, existing: [{ department: 'police', min_access_level: 2 }], hasConflict: false };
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
        job: { name: 'police', label: 'Politiet', isboss: true },
        name: 'Mrr Groot',
        citizenid: 'ABC123',
        isPolice: true,
        dynamicItems: [],
      });
    });
  }
})();
