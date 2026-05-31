const appResource = globalThis.resourceName || (typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'shift_lienlink');
const fetchNui = globalThis.fetchNui || ((event, data) => fetch(`https://${appResource}/${event}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(data || {})
}).then((response) => response.json()));

const state = {
    me: null,
    permissions: {},
    company: null,
    isLienLink: false,
    catalog: [],
    orders: [],
    history: [],
    dashboard: null,
    cart: {},
    expandedItem: null,
    deliveryFilter: 'all',
    deliverySearch: '',
    activeTab: 'dashboard'
};

const appShell = document.getElementById('appShell');

const titles = {
    dashboard: ['Dashboard', 'Oversikt over din aktivitet'],
    orders: ['Leveranser', 'Oversikt over aktive leveranser'],
    shop: ['Varer', 'Velg varer bedriften trenger.'],
    history: ['Tidligere', 'Tidligere bestillinger fra bedriften.'],
    prices: ['Priser', 'Juster prisene LienLink bruker i appen.'],
    management: ['Tilganger', 'Endre hvem som kan bruke appen.'],
    customers: ['Kunder', 'Oversikt over dine kunder'],
    reports: ['Rapporter', 'Analyser og innsikt']
};

function kr(value) {
    return `${Number(value || 0).toLocaleString('nb-NO')} kr`;
}

function krPrefix(value) {
    return `kr ${Number(value || 0).toLocaleString('nb-NO')}`;
}

function escapeHtml(value) {
    return String(value || '')
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#039;');
}

function statusLabel(status) {
    return {
        pending: 'Venter',
        accepted: 'Pa vei',
        delivered: 'Levert'
    }[status] || status;
}

function deliveryIcon(status) {
    return {
        pending: '...',
        accepted: 'LB',
        delivered: 'OK'
    }[status] || '...';
}

function groupByCategory(items) {
    return items.reduce((groups, item) => {
        const category = item.category || 'Varer';
        groups[category] = groups[category] || [];
        groups[category].push(item);
        return groups;
    }, {});
}

function showMessage(text, target) {
    const el = document.createElement('div');
    el.className = 'notice';
    el.textContent = text;
    target.replaceChildren(el);
}

function initialsFromName(name) {
    return String(name || 'LienLink')
        .split(/\s+/)
        .filter(Boolean)
        .slice(0, 2)
        .map((part) => part[0])
        .join('')
        .toUpperCase() || 'LL';
}

function setCompanyImage(company) {
    const button = document.getElementById('refreshBtn');
    const image = document.getElementById('companyImage');
    const initials = document.getElementById('companyInitials');
    const name = company?.name || 'LienLink';

    initials.textContent = initialsFromName(name);
    button.classList.toggle('has-image', Boolean(company?.image));

    if (company?.image) {
        image.src = company.image;
        image.alt = name;
        image.onerror = () => {
            button.classList.remove('has-image');
            image.removeAttribute('src');
        };
    } else {
        image.removeAttribute('src');
        image.alt = '';
        image.onerror = null;
    }
}

async function api(event, data) {
    const result = globalThis.fetchNui
        ? await globalThis.fetchNui(event, data || {}, appResource)
        : await fetchNui(event, data || {});

    if (result && result.message && !result.ok) {
        globalThis.setPopUp?.({
            title: 'LienLink',
            description: result.message,
            buttons: [{ title: 'OK' }]
        });
    }

    return result;
}

function setTab(tab) {
    state.activeTab = tab;

    document.querySelectorAll('.tab').forEach((button) => {
        button.classList.toggle('active', button.dataset.tab === tab);
    });

    document.querySelectorAll('.page').forEach((page) => {
        page.classList.toggle('active', page.id === tab);
    });

    const title = [...titles[tab]];

    if (state.isLienLink && tab === 'prices') {
        title[0] = 'Varer';
        title[1] = 'Administrer priser og vareutvalg';
    }

    if (!state.isLienLink && tab === 'orders') {
        title[0] = 'Mine bestillinger';
        title[1] = 'Aktive bestillinger fra bedriften';
    }

    document.getElementById('pageTitle').textContent = title[0];
    document.getElementById('pageSubtitle').textContent = title[1];

    if (tab === 'dashboard') loadDashboard();
    if (tab === 'management') loadEmployees();
    if (tab === 'history') loadHistory();
    if (tab === 'orders') loadOrders();
    if (tab === 'customers') loadCustomers();
    if (tab === 'reports') loadReports();
}

function dashboardIcon(tone) {
    const icons = {
        green: '<path d="M4 17l5-5 4 4 7-8M15 8h5v5" />',
        blue: '<path d="M5 12l4 4L19 6" />',
        red: '<path d="M6 6l12 12M18 6L6 18" />',
        yellow: '<path d="M12 7v5l3 2M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0z" />',
        purple: '<path d="M6 9h12l-1 11H7L6 9zM9 9V7a3 3 0 0 1 6 0v2" />'
    };

    return `<svg viewBox="0 0 24 24" aria-hidden="true">${icons[tone] || icons.blue}</svg>`;
}

function renderDashboardChart(chart) {
    if (!chart?.hasData) {
        return `<div class="chart-empty">${escapeHtml(chart?.emptyText || 'Ingen data a vise enda.')}</div>`;
    }

    const points = chart.series || [];
    const max = Math.max(1, ...points.map((point) => Number(point.value) || 0));
    const width = 900;
    const height = 300;
    const padX = 54;
    const padY = 28;
    const step = points.length > 1 ? (width - padX * 2) / (points.length - 1) : 0;
    const coords = points.map((point, index) => {
        const x = padX + step * index;
        const y = height - padY - ((Number(point.value) || 0) / max) * (height - padY * 2);
        return { x, y, label: point.label, value: point.value };
    });
    const line = coords.map((point) => `${point.x},${point.y}`).join(' ');
    const area = `${padX},${height - padY} ${line} ${width - padX},${height - padY}`;
    const yTicks = [0, 0.25, 0.5, 0.75, 1].map((ratio) => {
        const y = height - padY - ratio * (height - padY * 2);
        const value = Math.round(max * ratio);
        return `<g><line x1="${padX}" y1="${y}" x2="${width - padX}" y2="${y}" /><text x="10" y="${y + 4}">${kr(value)}</text></g>`;
    }).join('');
    const xLabels = coords.filter((_, index) => index % 5 === 0 || index === coords.length - 1).map((point) => (
        `<text class="x-label" x="${point.x}" y="${height - 4}">${escapeHtml(point.label)}</text>`
    )).join('');

    return `
        <svg class="chart-svg" viewBox="0 0 ${width} ${height}" preserveAspectRatio="none" aria-hidden="true">
            <defs>
                <linearGradient id="chartFill" x1="0" x2="0" y1="0" y2="1">
                    <stop offset="0%" stop-color="#2d93ff" stop-opacity="0.42" />
                    <stop offset="100%" stop-color="#2d93ff" stop-opacity="0.04" />
                </linearGradient>
            </defs>
            <g class="grid-lines">${yTicks}</g>
            <polygon points="${area}" />
            <polyline points="${line}" />
            <g class="chart-dots">${coords.map((point) => `<circle cx="${point.x}" cy="${point.y}" r="4" />`).join('')}</g>
            <g class="chart-labels">${xLabels}</g>
        </svg>
    `;
}

function renderDashboard() {
    const view = document.getElementById('dashboardView');
    const dashboard = state.dashboard;

    if (!dashboard?.ok) {
        showMessage(dashboard?.message || 'Kunne ikke hente dashboard.', view);
        return;
    }

    const cards = dashboard.cards || [];
    const activeOrders = dashboard.activeOrders || [];
    const activeOrderRows = activeOrders.length ? activeOrders.map((order) => `
        <article class="delivery-row">
            <span class="status-dot ${order.status}">${order.status === 'accepted' ? 'OK' : '...'}</span>
            <div>
                <h3>#${order.id} ${escapeHtml(order.companyName)}</h3>
                <p class="meta">${escapeHtml(order.acceptedBy ? `Tatt av ${order.acceptedBy}` : 'Venter pa LienLink')}</p>
            </div>
            <span class="status ${order.status}">${statusLabel(order.status)}</span>
            <strong>${kr(order.total)}</strong>
        </article>
    `).join('') : '<div class="notice">Ingen aktive bestillinger akkurat na.</div>';

    view.innerHTML = `
        <div class="dashboard-cards ${dashboard.isLienLink ? 'lienlink-cards' : 'company-cards'}">
            ${cards.map((card) => `
                <article class="stat-card ${card.tone || 'blue'}">
                    <div>
                        <span>${escapeHtml(card.label)}</span>
                        <strong>${card.format === 'money' ? krPrefix(card.value) : Number(card.value || 0).toLocaleString('nb-NO')}</strong>
                        <p>Siste 30 dager</p>
                    </div>
                    <div class="stat-icon">${dashboardIcon(card.tone)}</div>
                </article>
            `).join('')}
        </div>
        <section class="chart-panel">
            <div class="chart-header">
                <h3>${escapeHtml(dashboard.chart?.title || 'Siste 30 dager')}</h3>
                <button class="ghost" type="button">Siste 30 dager</button>
            </div>
            ${renderDashboardChart(dashboard.chart)}
        </section>
        ${dashboard.isLienLink ? '' : `
            <section class="recent-panel">
                <div class="chart-header">
                    <h3>Aktive bestillinger</h3>
                    <button class="ghost" type="button" data-action="open-deliveries">Se alle</button>
                </div>
                <div class="delivery-list">${activeOrderRows}</div>
            </section>
        `}
    `;

    view.querySelector('[data-action="open-deliveries"]')?.addEventListener('click', () => setTab('orders'));
}

function renderCatalog() {
    const list = document.getElementById('catalogList');

    if (!state.catalog.length) {
        showMessage('Ingen varer er satt opp for denne bedriften.', list);
        return;
    }

    const groups = groupByCategory(state.catalog);

    list.replaceChildren(...Object.entries(groups).map(([category, items]) => {
        const section = document.createElement('section');
        section.className = 'category-section';
        section.innerHTML = `
            <div class="category-header">
                <span>${category}</span>
                <span>${items.length} varer</span>
            </div>
            <div class="catalog-grid"></div>
        `;

        const grid = section.querySelector('.catalog-grid');

        grid.replaceChildren(...items.map((item) => {
            const qty = state.cart[item.item] || 0;
            const expanded = state.expandedItem === item.item;
            const contents = Array.isArray(item.contents) ? item.contents : [];
            const card = document.createElement('article');
            card.className = `catalog-card ${expanded ? 'expanded' : ''}`;
            card.innerHTML = `
                <div class="catalog-main">
                    <div class="catalog-media">
                        <img src="${item.image || ''}" alt="${escapeHtml(item.label)}">
                        <span>${initialsFromName(item.label)}</span>
                    </div>
                    <div class="catalog-info">
                        <div class="row">
                            <div>
                                <h3>${escapeHtml(item.label)}</h3>
                                <p class="meta">${escapeHtml(item.item)}</p>
                            </div>
                            <strong>${kr(item.price)}</strong>
                        </div>
                        <div class="row">
                            <button class="expand-button" type="button" data-action="expand" aria-expanded="${expanded}">
                                <span>${expanded ? 'Skjul innhold' : 'Vis innhold'}</span>
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 9l6 6 6-6" /></svg>
                            </button>
                            <div class="qty">
                                <button type="button" data-action="dec">-</button>
                                <strong>${qty}</strong>
                                <button type="button" data-action="inc">+</button>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="catalog-details ${expanded ? 'open' : ''}">
                    <div class="contents-list">
                        ${contents.length ? contents.map((content) => `
                            <div>
                                <span>${escapeHtml(content.item)}</span>
                                <strong>${Number(content.count || 0).toLocaleString('nb-NO')} stk</strong>
                            </div>
                        `).join('') : '<p class="meta">Ingen innholdsliste satt opp.</p>'}
                    </div>
                </div>
            `;

            const image = card.querySelector('img');
            image.addEventListener('error', () => {
                if (item.fallbackImage && image.dataset.fallback !== '1') {
                    image.dataset.fallback = '1';
                    image.src = item.fallbackImage;
                    return;
                }

                image.removeAttribute('src');
                card.querySelector('.catalog-media').classList.add('missing-image');
            });

            card.querySelector('[data-action="expand"]').addEventListener('click', () => {
                state.expandedItem = expanded ? null : item.item;
                renderCatalog();
            });

            card.querySelector('[data-action="dec"]').addEventListener('click', () => {
                state.cart[item.item] = Math.max(0, qty - 1);
                if (state.cart[item.item] === 0) delete state.cart[item.item];
                renderCatalog();
                renderCart();
            });

            card.querySelector('[data-action="inc"]').addEventListener('click', () => {
                state.cart[item.item] = Math.min(50, qty + 1);
                renderCatalog();
                renderCart();
            });

            return card;
        }));

        return section;
    }));
}

function renderCart() {
    const list = document.getElementById('cartList');
    const lines = Object.entries(state.cart)
        .map(([itemName, quantity]) => ({ ...state.catalog.find((item) => item.item === itemName), quantity }))
        .filter((item) => item.item && item.quantity > 0);

    if (!lines.length) {
        list.className = 'cart-empty';
        list.textContent = 'Ingen varer valgt.';
        document.getElementById('cartTotal').textContent = kr(0);
        return;
    }

    list.className = '';
    list.replaceChildren(...lines.map((line) => {
        const el = document.createElement('div');
        el.className = 'cart-line';
        el.innerHTML = `<span>${line.quantity} x ${line.label}</span><strong>${kr(line.quantity * line.price)}</strong>`;
        return el;
    }));

    document.getElementById('cartTotal').textContent = kr(lines.reduce((sum, line) => sum + line.quantity * line.price, 0));
}

function renderOrders() {
    const list = document.getElementById('ordersList');
    const title = state.isLienLink ? 'Leveranser' : 'Mine bestillinger';
    const subtitle = state.isLienLink ? 'Oversikt over alle leveranser' : 'Aktive bestillinger fra bedriften';
    const filters = state.isLienLink ? [
        ['all', 'Alle'],
        ['pending', 'Planlagte'],
        ['accepted', 'Pa vei'],
        ['delivered', 'Levert']
    ] : [
        ['all', 'Alle aktive'],
        ['pending', 'Venter'],
        ['accepted', 'Pa vei']
    ];
    const query = state.deliverySearch.trim().toLowerCase();
    const filteredOrders = state.orders.filter((order) => {
        const matchesFilter = state.deliveryFilter === 'all' || order.status === state.deliveryFilter;
        const haystack = `${order.id} ${order.companyName || ''} ${order.address || ''} ${order.orderedBy || ''} ${order.acceptedBy || ''}`.toLowerCase();
        return matchesFilter && (!query || haystack.includes(query));
    });

    if (!state.orders.length) {
        const el = document.createElement('div');
        el.className = 'center-empty';
        el.textContent = state.isLienLink ? 'Ingen leveranser' : 'Ingen aktive bestillinger';
        list.replaceChildren(el);
        return;
    }

    const shell = document.createElement('div');
    shell.className = 'deliveries-view';
    shell.innerHTML = `
        <div class="subheader">
            <div>
                <h3>${title}</h3>
                <p class="meta">${subtitle}</p>
            </div>
        </div>
        <div class="delivery-tabs">
            ${filters.map(([value, label]) => `<button class="${state.deliveryFilter === value ? 'active' : ''}" type="button" data-filter="${value}">${label}</button>`).join('')}
        </div>
        <div class="delivery-tools">
            <label class="search-box">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M10.5 18a7.5 7.5 0 1 1 5.3-12.8A7.5 7.5 0 0 1 10.5 18zM16 16l4 4" /></svg>
                <input id="deliverySearch" type="search" value="${escapeHtml(state.deliverySearch)}" placeholder="${state.isLienLink ? 'Sok etter leveranse, kunde eller ordre...' : 'Sok i dine bestillinger...'}">
            </label>
        </div>
        <div class="delivery-table"></div>
    `;

    const table = shell.querySelector('.delivery-table');

    if (!filteredOrders.length) {
        table.innerHTML = `<div class="center-empty compact">${state.isLienLink ? 'Ingen leveranser matcher filteret' : 'Ingen aktive bestillinger'}</div>`;
    } else {
        table.replaceChildren(...filteredOrders.map((order) => {
            const row = document.createElement('article');
            row.className = 'delivery-table-row';
        const itemHtml = (order.items || []).map((item) => `<span class="pill">${item.quantity} x ${item.label}</span>`).join('');
        const actions = [];

        if (state.permissions.canHandleOrders && order.status === 'pending') {
            actions.push('<button class="primary" data-action="accept">Aksepter</button>');
        }

        if (state.permissions.canHandleOrders && order.status === 'accepted') {
            actions.push('<button class="secondary" data-action="gps">GPS</button>');
            if (order.invoiceSentAt) {
                actions.push('<button class="primary" data-action="complete">Bekreft levert</button>');
            } else {
                actions.push('<button class="primary" data-action="invoice">Send faktura</button>');
                actions.push('<button class="secondary" disabled>Bekreft levert</button>');
            }
        }

        if (state.permissions.canHandleOrders && order.status === 'delivered') {
            actions.push('<button class="secondary" disabled>Levert</button>');
        }

            row.innerHTML = `
            <div class="delivery-status-icon ${order.status}">${deliveryIcon(order.status)}</div>
            <div class="delivery-main">
                <strong>#${order.id}</strong>
                <h3>${escapeHtml(order.companyName)}</h3>
                <p class="meta">${escapeHtml(order.address || '')}</p>
                <div class="delivery-details">
                    <div class="items">${itemHtml}</div>
                    ${order.notes ? `<p>${escapeHtml(order.notes)}</p>` : ''}
                </div>
            </div>
            <div class="delivery-side">
                <span class="status ${order.status}">${statusLabel(order.status)}</span>
                <span class="meta">${order.acceptedBy ? `Tatt av ${escapeHtml(order.acceptedBy)}` : 'Ikke tatt'}</span>
                <strong>${kr(order.total)}</strong>
                ${actions.length ? `<div class="row-actions">${actions.join('')}</div>` : ''}
            </div>
        `;

            row.querySelector('[data-action="accept"]')?.addEventListener('click', async () => {
                const result = await api('acceptOrder', { id: order.id });
                if (result?.ok) await loadOrders();
            });

            row.querySelector('[data-action="gps"]')?.addEventListener('click', async () => {
                await api('setWaypoint', order);
            });

            row.querySelector('[data-action="complete"]')?.addEventListener('click', async () => {
                const result = await api('completeOrder', { id: order.id });
                if (result?.ok) await loadOrders();
            });

            row.querySelector('[data-action="invoice"]')?.addEventListener('click', async () => {
                const result = await api('sendInvoice', { id: order.id });
                if (result?.ok) await loadOrders();
            });

            return row;
        }));
    }

    shell.querySelectorAll('[data-filter]').forEach((button) => {
        button.addEventListener('click', () => {
            state.deliveryFilter = button.dataset.filter;
            renderOrders();
        });
    });

    shell.querySelector('#deliverySearch').addEventListener('input', (event) => {
        const position = event.target.selectionStart || event.target.value.length;
        state.deliverySearch = event.target.value;
        renderOrders();
        const input = document.getElementById('deliverySearch');
        input?.focus();
        input?.setSelectionRange(position, position);
    });

    list.replaceChildren(shell);
}

function renderOrderCards() {
    const list = document.getElementById('ordersList');

    list.replaceChildren(...state.orders.map((order) => {
        const card = document.createElement('article');
        card.className = 'card';
        const itemHtml = (order.items || []).map((item) => `<span class="pill">${item.quantity} x ${item.label}</span>`).join('');
        const actions = [];

        if (state.permissions.canHandleOrders && order.status === 'pending') {
            actions.push('<button class="primary" data-action="accept">Aksepter</button>');
        }

        if (state.permissions.canHandleOrders && order.status === 'accepted') {
            actions.push('<button class="secondary" data-action="gps">GPS</button>');
            if (order.invoiceSentAt) {
                actions.push('<button class="primary" data-action="complete">Bekreft levert</button>');
            } else {
                actions.push('<button class="primary" data-action="invoice">Send faktura</button>');
                actions.push('<button class="secondary" disabled>Bekreft levert</button>');
            }
        }

        if (state.permissions.canHandleOrders && order.status === 'delivered') {
            actions.push('<button class="secondary" disabled>Levert</button>');
        }

        card.innerHTML = `
            <div class="row">
                <div>
                    <h3>#${order.id} ${order.companyName}</h3>
                    <p class="meta">${order.address} | Bestilt av ${order.orderedBy || 'Ukjent'} | ${order.createdAt || ''}</p>
                </div>
                <span class="status ${order.status}">${statusLabel(order.status)}</span>
            </div>
            <div class="items">${itemHtml}</div>
            <div class="row">
                <strong>${kr(order.total)}</strong>
                <span class="meta">${order.invoiceSentAt ? `Faktura sendt av ${order.invoiceSentBy || 'LienLink'}` : (order.acceptedBy ? `Fraktes av ${order.acceptedBy}` : '')}</span>
            </div>
            ${order.notes ? `<p>${order.notes}</p>` : ''}
            <div class="actions">${actions.join('')}</div>
        `;

        card.querySelector('[data-action="accept"]')?.addEventListener('click', async () => {
            const result = await api('acceptOrder', { id: order.id });
            if (result?.ok) await loadOrders();
        });

        card.querySelector('[data-action="gps"]')?.addEventListener('click', async () => {
            await api('setWaypoint', order);
        });

        card.querySelector('[data-action="complete"]')?.addEventListener('click', async () => {
            const result = await api('completeOrder', { id: order.id });
            if (result?.ok) await loadOrders();
        });

        card.querySelector('[data-action="invoice"]')?.addEventListener('click', async () => {
            const result = await api('sendInvoice', { id: order.id });
            if (result?.ok) await loadOrders();
        });

        return card;
    }));
}

function renderPrices() {
    const list = document.getElementById('priceList');

    list.replaceChildren(...state.catalog.map((item) => {
        const card = document.createElement('article');
        card.className = 'card';
        card.innerHTML = `
            <div class="row">
                <div>
                    <h3>${item.label}</h3>
                    <p class="meta">${item.item}</p>
                </div>
                <label>
                    Pris
                    <input type="number" min="0" max="1000000" value="${item.price}" ${state.permissions.canManagePrices ? '' : 'disabled'}>
                </label>
            </div>
            <div class="actions">
                ${state.permissions.canManagePrices ? '<button class="primary" type="button">Lagre pris</button>' : '<span class="meta">Kun eier eller valgt person kan endre pris.</span>'}
            </div>
        `;

        card.querySelector('button')?.addEventListener('click', async () => {
            const price = Number(card.querySelector('input').value);
            const result = await api('updatePrice', { item: item.item, price });

            if (result?.ok) {
                state.catalog = result.catalog || state.catalog;
                renderPrices();
                renderCatalog();
                renderCart();
            }
        });

        return card;
    }));
}

function renderHistory() {
    const list = document.getElementById('historyList');

    if (!state.history.length) {
        const el = document.createElement('div');
        el.className = 'center-empty';
        el.textContent = 'Ingen tidligere bestillinger';
        list.replaceChildren(el);
        return;
    }

    list.replaceChildren(...state.history.map((order) => {
        const card = document.createElement('article');
        card.className = 'card';
        const itemHtml = (order.items || []).map((item) => `<span class="pill">${item.quantity} x ${item.label}</span>`).join('');

        card.innerHTML = `
            <div class="row">
                <div>
                    <h3>#${order.id} ${order.companyName}</h3>
                    <p class="meta">${order.createdAt || ''} | Levert av ${order.acceptedBy || 'ukjent'}</p>
                </div>
                <strong>${kr(order.total)}</strong>
            </div>
            <div class="items">${itemHtml}</div>
            <div class="actions">
                <button class="primary" type="button">Bestill igjen</button>
            </div>
        `;

        card.querySelector('button').addEventListener('click', () => {
            state.cart = {};

            for (const item of order.items || []) {
                if (state.catalog.some((catalogItem) => catalogItem.item === item.item)) {
                    state.cart[item.item] = item.quantity;
                }
            }

            renderCatalog();
            renderCart();
            setTab('shop');
        });

        return card;
    }));
}

function renderCustomers() {
    const view = document.getElementById('customersView');
    const allOrders = [...state.orders, ...state.history];
    const customerMap = new Map();

    for (const order of allOrders) {
        const key = order.companyJob || order.companyName;
        const customer = customerMap.get(key) || {
            name: order.companyName || 'Ukjent kunde',
            address: order.address || '',
            total: 0,
            deliveries: 0,
            active: 0,
            lastOrder: order.createdAt || ''
        };

        customer.total += Number(order.total) || 0;
        customer.deliveries += order.status === 'delivered' ? 1 : 0;
        customer.active += order.status !== 'delivered' ? 1 : 0;
        customer.lastOrder = order.createdAt || customer.lastOrder;
        customerMap.set(key, customer);
    }

    const customers = [...customerMap.values()];

    if (!customers.length) {
        showMessage('Ingen kunder er registrert enda.', view);
        return;
    }

    view.replaceChildren(...customers.map((customer) => {
        const card = document.createElement('article');
        card.className = 'customer-row';
        card.innerHTML = `
            <div class="avatar">${initialsFromName(customer.name)}</div>
            <div>
                <h3>${escapeHtml(customer.name)}</h3>
                <p class="meta">${escapeHtml(customer.address)}</p>
            </div>
            <div class="customer-stat">
                <span>${customer.deliveries} leveranser</span>
                <strong>${kr(customer.total)}</strong>
            </div>
            <div class="customer-stat">
                <span>${customer.active} aktive</span>
                <strong>${escapeHtml(customer.lastOrder || '-')}</strong>
            </div>
        `;
        return card;
    }));
}

function renderReports() {
    const view = document.getElementById('reportsView');

    if (!state.dashboard?.ok) {
        showMessage('Kunne ikke hente rapportdata.', view);
        return;
    }

    const cards = state.dashboard.cards || [];
    const total = cards.find((card) => card.format === 'money')?.value || 0;
    const deliveries = cards.find((card) => String(card.label).toLowerCase().includes('gjennomfort'))?.value || 0;
    const average = deliveries > 0 ? Math.round(total / deliveries) : 0;

    view.innerHTML = `
        <section class="report-section">
            <h3>Oversikt</h3>
            <div class="report-stats">
                <article class="report-stat">
                    <span>Omsetning</span>
                    <strong>${krPrefix(total)}</strong>
                    <p class="positive">+ 12,5%</p>
                </article>
                <article class="report-stat">
                    <span>Antall leveranser</span>
                    <strong>${Number(deliveries).toLocaleString('nb-NO')}</strong>
                    <p class="positive">+ 8,1%</p>
                </article>
                <article class="report-stat">
                    <span>Snitt per levering</span>
                    <strong>${krPrefix(average)}</strong>
                    <p class="positive">+ 4,3%</p>
                </article>
            </div>
        </section>
        <section class="chart-panel">
            <div class="chart-header">
                <h3>Omsetning over tid</h3>
                <button class="ghost" type="button">Siste 30 dager</button>
            </div>
            ${renderDashboardChart(state.dashboard.chart)}
        </section>
    `;
}

function applyNavigation() {
    document.querySelector('[data-tab="dashboard"]').hidden = false;
    document.querySelector('[data-tab="orders"]').hidden = !state.isLienLink && !state.company;
    document.querySelector('[data-tab="prices"]').hidden = !state.isLienLink;
    document.querySelector('[data-tab="history"]').hidden = state.isLienLink;
    document.querySelector('[data-tab="management"]').hidden = !state.permissions.canManageCompany;
    document.querySelector('[data-tab="shop"]').hidden = state.isLienLink || !state.company;
    document.querySelector('[data-tab="customers"]').hidden = !state.isLienLink;
    document.querySelector('[data-tab="reports"]').hidden = !state.isLienLink;

    document.querySelector('[data-tab="orders"] span').textContent = state.isLienLink ? 'Leveranser' : 'Mine bestillinger';
    document.querySelector('[data-tab="prices"] span').textContent = state.isLienLink ? 'Varer' : 'Priser';

    const activeButton = document.querySelector(`.tab[data-tab="${state.activeTab}"]`);

    if (!activeButton || activeButton.hidden) {
        setTab('dashboard');
    } else {
        setTab(state.activeTab);
    }
}

function updateOrderButton() {
    const button = document.querySelector('#orderForm button[type="submit"]');
    if (!button) return;

    button.disabled = !state.permissions.canOrder;
    button.textContent = state.permissions.canOrder ? 'Send bestilling' : 'Mangler bestillingstilgang';
}

async function loadEmployees() {
    const list = document.getElementById('employeeList');
    const result = await api('listEmployees');

    if (!result?.ok) {
        showMessage(result?.message || 'Kunne ikke hente ansatte.', list);
        return;
    }

    if (!result.employees.length) {
        showMessage('Ingen ansatte funnet.', list);
        return;
    }

    list.replaceChildren(...result.employees.map((employee) => {
        const card = document.createElement('article');
        card.className = 'card';
        const checked = result.lienlink ? employee.canManagePrices : employee.canOrder;
        const label = result.lienlink ? 'Kan endre priser' : 'Kan bestille varer';

        card.innerHTML = `
            <div class="row">
                <div>
                    <h3>${employee.name}</h3>
                    <p class="meta">${employee.grade || 'Ansatt'} | ${employee.citizenid}</p>
                </div>
                <label>
                    ${label}
                    <input type="checkbox" ${checked ? 'checked' : ''}>
                </label>
            </div>
        `;

        card.querySelector('input').addEventListener('change', async (event) => {
            await api('updateEmployeePermission', {
                citizenid: employee.citizenid,
                canOrder: !result.lienlink && event.target.checked,
                canManagePrices: result.lienlink && event.target.checked
            });
        });

        return card;
    }));
}

async function loadOrders() {
    const result = await api('listOrders', state.isLienLink ? {} : { scope: 'active' });

    if (result?.ok) {
        state.orders = result.orders || [];
        renderOrders();
    }
}

async function loadHistory() {
    const result = await api('listOrders', { scope: 'history' });

    if (result?.ok) {
        state.history = result.orders || [];
        renderHistory();
    }
}

async function loadCustomers() {
    const active = await api('listOrders', { scope: 'active' });
    const history = await api('listOrders', { scope: 'history' });

    if (active?.ok) state.orders = active.orders || [];
    if (history?.ok) state.history = history.orders || [];

    renderCustomers();
}

async function loadDashboard() {
    const result = await api('getDashboard');

    if (result?.ok) {
        state.dashboard = result;
    } else {
        state.dashboard = result || { ok: false };
    }

    renderDashboard();
}

async function loadReports() {
    await loadDashboard();
    renderReports();
}

async function bootstrap() {
    const result = await api('getBootstrap');

    if (!result?.ok) {
        document.querySelector('.content').innerHTML = `<div class="notice">${result?.message || 'Kunne ikke laste appen.'}</div>`;
        return;
    }

    state.me = result.me;
    state.company = result.company;
    state.isLienLink = result.isLienLink || false;
    state.permissions = result.permissions || {};
    state.catalog = result.catalog || [];
    state.dashboard = null;

    document.getElementById('userLine').textContent = `${state.me.jobLabel || state.me.job} | ${state.me.name}`;
    setCompanyImage(state.company);

    renderCatalog();
    renderCart();
    renderPrices();
    updateOrderButton();
    applyNavigation();
}

document.querySelectorAll('.tab').forEach((button) => {
    button.addEventListener('click', () => setTab(button.dataset.tab));
});

document.getElementById('collapseBtn').addEventListener('click', () => {
    appShell.classList.toggle('nav-collapsed');
});

document.getElementById('refreshBtn').addEventListener('click', async () => {
    await bootstrap();
    if (state.activeTab === 'management') await loadEmployees();
    if (state.activeTab === 'history') await loadHistory();
    if (state.activeTab === 'orders') await loadOrders();
    if (state.activeTab === 'customers') await loadCustomers();
    if (state.activeTab === 'reports') await loadReports();
});

document.getElementById('orderForm').addEventListener('submit', async (event) => {
    event.preventDefault();

    if (!state.permissions.canOrder) {
        globalThis.setPopUp?.({
            title: 'Ingen tilgang',
            description: 'En leder ma gi deg tilgang til a sende bestillinger.',
            buttons: [{ title: 'OK' }]
        });
        return;
    }

    const items = Object.entries(state.cart).map(([item, quantity]) => ({ item, quantity }));
    const result = await api('createOrder', {
        items,
        notes: document.getElementById('notes').value
    });

    if (result?.ok) {
        state.cart = {};
        document.getElementById('notes').value = '';
        renderCatalog();
        renderCart();
        await loadHistory();
        setTab('history');
    }
});

bootstrap();

let scrollCloseQueued = false;

document.addEventListener('scroll', () => {
    if (!state.expandedItem || scrollCloseQueued) return;

    scrollCloseQueued = true;
    requestAnimationFrame(() => {
        state.expandedItem = null;
        renderCatalog();
        scrollCloseQueued = false;
    });
}, true);
