(function () {
    "use strict";

    var BASE_W = 1200;
    var BASE_H = 600;

    // NB: inne i FruitOS gir GetParentResourceName() «shift_fruitos» (vinduet
    // ligger i skrivebordets DUI), så NUI-kallene gikk til feil ressurs og appen
    // ble stående tom. Navnet tas derfor fra adressen (?resource=), ellers fast.
    var resourceMatch = window.location.search.match(/[?&]resource=([^&]+)/);
    var resourceName = resourceMatch ? decodeURIComponent(resourceMatch[1]) : "shift_bilkjop";

    var $ = function (id) { return document.getElementById(id); };
    var app = $("app");
    var shell = $("shell");

    // Appen kjører i et FruitOS-vindu: vinduet har egen lukkeknapp og FruitOS
    // tegner musepekeren.
    var inFruitOS = !!(window.FruitOS && window.FruitOS.active);

    // ---------------------------------------------------------------- Ikoner
    // Lucide-baserte SVG-er (MIT). Alle bruker currentColor.
    var ICONS = {
        car: '<path d="M19 17h2c.6 0 1-.4 1-1v-3c0-.9-.7-1.7-1.5-1.9L18.4 6c-.3-.6-.9-1-1.6-1H7.2c-.7 0-1.3.4-1.6 1l-2.1 5.1C2.7 11.3 2 12.1 2 13v3c0 .6.4 1 1 1h2"/><circle cx="7" cy="17" r="2"/><circle cx="17" cy="17" r="2"/><path d="M9 17h6"/>',
        key: '<circle cx="7.5" cy="15.5" r="5.5"/><path d="m21 2-9.6 9.6"/><path d="m15.5 7.5 3 3L22 7l-3-3"/>',
        history: '<path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/><path d="M12 7v5l4 2"/>',
        user: '<circle cx="12" cy="8" r="5"/><path d="M20 21a8 8 0 0 0-16 0"/>',
        wallet: '<path d="M19 7V4a1 1 0 0 0-1-1H5a2 2 0 0 0 0 4h15a1 1 0 0 1 1 1v4h-3a2 2 0 0 0 0 4h3a1 1 0 0 0 1-1v-2a1 1 0 0 0-1-1"/><path d="M3 5v14a2 2 0 0 0 2 2h15a1 1 0 0 0 1-1v-4"/>',
        search: '<circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>',
        x: '<path d="M18 6 6 18"/><path d="m6 6 12 12"/>',
        check: '<path d="M20 6 9 17l-5-5"/>',
        info: '<circle cx="12" cy="12" r="10"/><path d="M12 16v-4"/><path d="M12 8h.01"/>',
        alert: '<circle cx="12" cy="12" r="10"/><path d="M12 8v4"/><path d="M12 16h.01"/>',
        arrow: '<path d="M5 12h14"/><path d="m12 5 7 7-7 7"/>',
        shield: '<path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/>',
        cap: '<path d="M21.42 10.92a1 1 0 0 0-.02-1.84L12.83 5.2a2 2 0 0 0-1.66 0L2.6 9.08a1 1 0 0 0 0 1.83l8.57 3.91a2 2 0 0 0 1.66 0z"/><path d="M22 10v6"/><path d="M6 12.5V16a6 3 0 0 0 12 0v-3.5"/>',
        radio: '<path d="M4.9 19.1C1 15.2 1 8.8 4.9 4.9"/><path d="M7.8 16.2c-2.3-2.3-2.3-6.1 0-8.5"/><circle cx="12" cy="12" r="2"/><path d="M16.2 7.8c2.3 2.3 2.3 6.1 0 8.5"/><path d="M19.1 4.9C23 8.8 23 15.1 19.1 19"/>',
        siren: '<path d="M7 18v-6a5 5 0 1 1 10 0v6"/><path d="M5 21a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-1a2 2 0 0 0-2-2H7a2 2 0 0 0-2 2z"/><path d="M21 12h1"/><path d="M18.5 4.5 18 5"/><path d="M2 12h1"/><path d="M12 2v1"/><path d="m4.93 4.93.71.71"/>',
        dog: '<path d="M11.25 16.25h1.5L12 17z"/><path d="M16 14v.5"/><path d="M4.42 11.247A13.152 13.152 0 0 0 4 14.556C4 18.728 7.582 21 12 21s8-2.272 8-6.444a11.702 11.702 0 0 0-.493-3.309"/><path d="M8 14v.5"/><path d="M8.5 8.5c-.384 1.05-1.083 2.028-2.344 2.5-1.931.722-3.576-.297-3.656-1-.113-.994 1.177-6.53 4-7 1.923-.321 3.651.845 3.651 2.235A7.497 7.497 0 0 1 14 5.277c0-1.39 1.844-2.598 3.767-2.277 2.823.47 4.113 6.006 4 7-.08.703-1.725 1.722-3.656 1-1.261-.472-1.855-1.45-2.239-2.5"/>',
        clock: '<circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/>',
        eye: '<path d="M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0"/><circle cx="12" cy="12" r="3"/>',
        briefcase: '<path d="M16 20V4a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"/><rect width="20" height="14" x="2" y="6" rx="2"/>',
        warehouse: '<path d="M18 21V10a1 1 0 0 0-1-1H7a1 1 0 0 0-1 1v11"/><path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 1.132-1.803l7.95-3.974a2 2 0 0 1 1.837 0l7.948 3.974A2 2 0 0 1 22 8z"/><path d="M6 13h12"/><path d="M6 17h12"/>',
        tag: '<path d="M12.586 2.586A2 2 0 0 0 11.172 2H4a2 2 0 0 0-2 2v7.172a2 2 0 0 0 .586 1.414l8.704 8.704a2.426 2.426 0 0 0 3.42 0l6.58-6.58a2.426 2.426 0 0 0 0-3.42z"/><circle cx="7.5" cy="7.5" r=".5"/>',
        calendar: '<path d="M8 2v4"/><path d="M16 2v4"/><rect width="18" height="18" x="3" y="4" rx="2"/><path d="M3 10h18"/>',
        image: '<rect width="18" height="18" x="3" y="3" rx="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-3.1-3.1a2 2 0 0 0-2.8 0L6 21"/>',
        list: '<path d="M3 12h.01"/><path d="M3 18h.01"/><path d="M3 6h.01"/><path d="M8 12h13"/><path d="M8 18h13"/><path d="M8 6h13"/>'
    };

    // Tilgangsnøkler i Config.Permissions -> ikon.
    var CATEGORY_ICONS = {
        phs: "cap",
        ot: "shield",
        sivil: "eye",
        classic: "clock",
        hund: "dog",
        innsatsleder: "radio",
        spesial: "siren",
        ansatt: "briefcase"
    };

    function icon(name) {
        return '<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (ICONS[name] || ICONS.car) + "</svg>";
    }

    function hydrateIcons(root) {
        var nodes = (root || document).querySelectorAll("[data-icon]");
        for (var i = 0; i < nodes.length; i += 1) {
            if (!nodes[i].firstElementChild) nodes[i].innerHTML = icon(nodes[i].getAttribute("data-icon"));
        }
    }


    // ---------------------------------------------------------------- Hjelpere
    function esc(value) {
        return String(value == null ? "" : value)
            .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;").replace(/'/g, "&#39;");
    }

    function money(value) {
        var n = Math.floor(Number(value) || 0);
        var sign = n < 0 ? "−" : "";
        return sign + String(Math.abs(n)).replace(/\B(?=(\d{3})+(?!\d))/g, " ") + " kr";
    }

    function date(ts) {
        if (!ts) return "–";
        var d = new Date(Number(ts) * 1000);
        return ("0" + d.getDate()).slice(-2) + "." + ("0" + (d.getMonth() + 1)).slice(-2) + "." + d.getFullYear();
    }

    function rentalDays(rental) {
        var start = Number(rental.startedAt) || 0;
        var end = Number(rental.endedAt) || Math.floor(Date.now() / 1000);
        if (!start || end < start) return 1;
        return Math.max(1, Math.ceil((end - start) / 86400));
    }

    function plural(n, one, many) { return n + " " + (n === 1 ? one : many); }

    function nuiPost(name, data) {
        if (!resourceName) return Promise.reject(new Error("Mangler ressursnavn"));
        return fetch("https://" + resourceName + "/" + name, {
            method: "POST",
            headers: { "Content-Type": "application/json; charset=UTF-8" },
            body: JSON.stringify(data || {})
        });
    }

    function realType(vehicle) {
        var t = vehicle.type;
        if (!t || /^tjenestekj/i.test(t)) return "";
        return t;
    }

    // Bilder fra uz_AutoShot (CDN) har fast innramming; manuelle bilder i
    // html/assets vises uendret.
    function shotClass(url) {
        return /^https?:/i.test(url || "") ? ' class="shot"' : "";
    }

    function thumbHtml(vehicle) {
        if (vehicle && vehicle.image) {
            return '<img' + shotClass(vehicle.image) + ' src="' + esc(vehicle.image) + '" alt="" loading="lazy" data-fallback="1">';
        }
        return icon("image");
    }

    // Bilder som ikke laster (f.eks. CDN nede) byttes med plassholder i stedet
    // for et ødelagt bilde.
    document.addEventListener("error", function (event) {
        var img = event.target;
        if (!img || img.tagName !== "IMG" || !img.getAttribute("data-fallback")) return;
        var parent = img.parentNode;
        if (!parent) return;
        if (parent.classList.contains("hero")) {
            img.outerHTML = placeholderHtml();
        } else {
            img.outerHTML = icon("image");
        }
    }, true);

    function placeholderHtml() {
        return '<div class="placeholder">' + icon("car") + "<span>Bilde kommer</span></div>";
    }

    // ---------------------------------------------------------------- Skalering
    // Tegner 1200×600 logisk og zoomer til vinduet (FruitOS-appen skalerer seg
    // selv: html[data-fruitos-scale="self"]). Zoom (ikke transform: scale) gjør
    // at Chromium rasteriserer tekst i full oppløsning. Har vinduet et annet
    // forhold enn 2:1, fylles hele vinduet i stedet for å få kanter.
    var zoom = 1;
    function fit() {
        var w = window.innerWidth || BASE_W;
        var h = window.innerHeight || BASE_H;
        zoom = Math.max(0.5, Math.round(Math.min(w / BASE_W, h / BASE_H) * 1000) / 1000);
        shell.style.zoom = String(zoom);
        shell.style.width = Math.floor(w / zoom) + "px";
        shell.style.height = Math.floor(h / zoom) + "px";
    }
    window.addEventListener("resize", fit);
    fit();

    // ---------------------------------------------------------------- Tilstand
    var state = {
        page: "vehicles",
        vehicles: [],
        categories: [],
        category: null,
        selected: null,
        confirming: false,
        busy: false,
        search: "",
        balance: 0,
        paymentMethod: "bank",
        garage: "",
        dealerName: "Kjøretøysenter",
        characterName: "Ukjent karakter",
        roleName: "Ukjent rolle",
        citizenid: "",
        activeRentals: [],
        rentalHistory: [],
        armedRental: null,
        // Gratis lånebiler: { available: {modell: n}, max: {modell: n}, active: [...], perPlayer }
        loans: { available: {}, max: {}, active: [], perPlayer: 1 },
        borrowing: false,
        // Flåten (felles tjenestebiler): { boss, balance, counts: {modell: n}, prices: {modell: kr}, label }
        fleet: null,
        fleetBuy: false
    };

    var PAGES = {
        vehicles: ["Kjøretøy", "Velg et kjøretøy for å se detaljer."],
        rentals: ["Leieavtaler", "Aktive leieavtaler trekkes daglig fra kontoen."],
        history: ["Historikk", "Avsluttede leieavtaler og hva de kostet."],
        profile: ["Profil", "Dine opplysninger og kjøretøytilganger."]
    };

    function isRent(vehicle) { return vehicle && vehicle.mode === "rent"; }
    function loanMax(vehicle) { return vehicle && Number(state.loans.max[vehicle.vehicle]) || 0; }

    function currentCategory() {
        for (var i = 0; i < state.categories.length; i += 1) {
            if (state.categories[i].key === state.category) return state.categories[i];
        }
        return state.categories[0] || null;
    }

    function visibleVehicles() {
        var q = state.search.trim().toLowerCase();
        var cat = currentCategory();
        var out = [];
        for (var i = 0; i < state.vehicles.length; i += 1) {
            var v = state.vehicles[i];
            if (q) {
                var hay = (v.label + " " + v.vehicle + " " + (v.type || "")).toLowerCase();
                if (hay.indexOf(q) === -1) continue;
            } else if (cat && v.perms !== cat.key && v.rank !== cat.rank) {
                continue;
            }
            out.push(v);
        }
        return out;
    }

    function findVehicle(model) {
        for (var i = 0; i < state.vehicles.length; i += 1) {
            if (state.vehicles[i].vehicle === model) return state.vehicles[i];
        }
        return null;
    }

    function categoryFor(vehicle) {
        for (var i = 0; i < state.categories.length; i += 1) {
            if (state.categories[i].key === vehicle.perms || state.categories[i].rank === vehicle.rank) return state.categories[i];
        }
        return null;
    }

    // ---------------------------------------------------------------- Rendering
    function switchPage(page) {
        if (!PAGES[page]) page = "vehicles";
        state.page = page;
        state.confirming = false;
        state.armedRental = null;
        var items = document.querySelectorAll(".nav-item");
        for (var i = 0; i < items.length; i += 1) {
            items[i].classList.toggle("active", items[i].getAttribute("data-page") === page);
        }
        for (var key in PAGES) {
            if (PAGES.hasOwnProperty(key)) $("page-" + key).classList.toggle("active", key === page);
        }
        $("pageTitle").textContent = PAGES[page][0];
        $("pageSubtitle").textContent = PAGES[page][1];
        $("searchBox").style.visibility = page === "vehicles" ? "visible" : "hidden";
        render();
    }

    function renderChrome() {
        $("brandTitle").textContent = state.dealerName;
        $("balanceAmount").textContent = money(state.balance);
        $("walletLabel").textContent = state.paymentMethod === "cash" ? "Kontanter" : "Bankkonto";
        $("characterName").textContent = state.characterName;
        $("roleName").textContent = state.roleName;
        var badge = $("rentalBadge");
        var count = state.activeRentals.length + state.loans.active.length;
        badge.hidden = count === 0;
        badge.textContent = String(count);
    }

    function renderTabs() {
        var html = "";
        var searching = state.search.trim() !== "";
        for (var i = 0; i < state.categories.length; i += 1) {
            var c = state.categories[i];
            var active = !searching && c.key === (currentCategory() || {}).key;
            html += '<button class="tab' + (active ? " active" : "") + '" type="button" role="tab" data-category="' + esc(c.key) + '">' +
                icon(CATEGORY_ICONS[c.key] || "shield") +
                "<span>" + esc(c.title) + '</span><span class="count">' + (c.count || 0) + "</span></button>";
        }
        $("categoryTabs").innerHTML = html;
    }

    function renderList() {
        var list = visibleVehicles();
        var el = $("vehicleList");

        if (state.categories.length === 0) {
            el.innerHTML = '<div class="empty">' + icon("key") + "<strong>Ingen tilganger ennå</strong>Du har ikke tilgang til noen kjøretøy her. Ta kontakt med en leder.</div>";
            $("listHint").textContent = "";
            return list;
        }
        if (list.length === 0) {
            el.innerHTML = '<div class="empty">' + icon("search") + "<strong>Ingen treff</strong>Prøv et annet søkeord.</div>";
            $("listHint").textContent = "";
            return list;
        }

        var html = "";
        for (var i = 0; i < list.length; i += 1) {
            var v = list[i];
            var active = state.selected === v.vehicle;
            html += '<button class="row' + (active ? " active" : "") + '" type="button" data-vehicle="' + esc(v.vehicle) + '">' +
                '<span class="thumb">' + thumbHtml(v) + "</span>" +
                '<span class="row-copy"><strong>' + esc(v.label) + "</strong><small>" + esc(v.vehicle) + "</small></span>" +
                '<span class="row-price">' + money(v.price) + (isRent(v) ? "<small> /dag</small>" : "") + "</span></button>";
        }
        el.innerHTML = html;
        $("listHint").textContent = plural(list.length, "kjøretøy", "kjøretøy") + (list.length > 6 ? " · rull for flere" : "");
        return list;
    }

    function renderDetail(list) {
        var el = $("detail");
        var v = findVehicle(state.selected);
        var inList = false;
        for (var i = 0; i < list.length; i += 1) if (list[i] === v) inList = true;
        if (!v || !inList) {
            v = list[0] || null;
            state.selected = v ? v.vehicle : null;
            state.confirming = false;
            if (v) {
                var row = $("vehicleList").querySelector('[data-vehicle="' + v.vehicle.replace(/"/g, "") + '"]');
                if (row) row.classList.add("active");
            }
        }

        el.classList.toggle("is-empty", !v);
        el.classList.toggle("confirming", !!v && state.confirming);
        if (!v) {
            el.innerHTML = '<div class="empty" style="border:0">' + icon("car") + "<strong>Ingen kjøretøy valgt</strong></div>";
            return;
        }

        var cat = categoryFor(v);
        var rent = isRent(v);
        var type = realType(v);
        var after = state.balance - Number(v.price || 0);
        var affordable = after >= 0;

        var hero = '<div class="hero">' +
            (type ? '<span class="chip">' + icon("car") + esc(type) + "</span>" : "") +
            (v.image ? '<img' + shotClass(v.image) + ' src="' + esc(v.image) + '" alt="' + esc(v.label) + '" data-fallback="1">' : placeholderHtml()) +
            "</div>";

        var head = '<div class="detail-head"><div><span class="eyebrow">' + esc(cat ? cat.title : "") + "</span><h2>" + esc(v.label) + "</h2></div>" +
            '<div class="price-block"><small>' + (rent ? "Leie per dag" : "Engangspris") + "</small><strong>" + money(v.price) + "</strong></div></div>";

        var facts = '<div class="facts">' +
            fact("warehouse", "Leveres til", state.garage || "Garasjen din") +
            fact("tag", "Modellkode", v.vehicle.toUpperCase()) +
            fact(rent ? "calendar" : "wallet", rent ? "Betaling" : "Betales med", rent ? "Trekkes daglig" : (state.paymentMethod === "cash" ? "Kontanter" : "Bankkonto")) +
            "</div>";

        var action;
        var fleetPrice = state.fleet && state.fleet.boss && state.fleet.prices ? Number(state.fleet.prices[v.vehicle]) || 0 : 0;
        if (state.confirming && state.fleetBuy) {
            action = '<div class="confirm"><p>' + icon("info") + "<span>" +
                money(fleetPrice) + " trekkes fra etatens konto. Bilen blir en felles tjenestebil i " + esc(state.fleet.label || "garasjen") + ".</span></p>" +
                '<div class="actions"><button class="btn btn-ghost" type="button" data-action="cancel"' + (state.busy ? " disabled" : "") + ">Avbryt</button>" +
                '<button class="btn btn-primary" type="button" data-action="confirm-fleet"' + (state.busy ? " disabled" : "") + ">" +
                (state.busy ? '<span class="spinner"></span>Behandler…' : icon("check") + "Bekreft · " + money(fleetPrice)) +
                "</button></div></div>";
            facts = "";
        } else if (state.confirming && state.borrowing) {
            action = '<div class="confirm"><p>' + icon("info") + "<span>" +
                "Lånebilen er gratis og leveres til " + esc(state.garage || "garasjen din") + ". Parker den i garasjen når du er ferdig, så går den tilbake hit.</span></p>" +
                '<div class="actions"><button class="btn btn-ghost" type="button" data-action="cancel"' + (state.busy ? " disabled" : "") + ">Avbryt</button>" +
                '<button class="btn btn-primary" type="button" data-action="confirm-borrow"' + (state.busy ? " disabled" : "") + ">" +
                (state.busy ? '<span class="spinner"></span>Behandler…' : icon("check") + "Bekreft lån") +
                "</button></div></div>";
            facts = "";
        } else if (state.confirming) {
            action = '<div class="confirm"><p>' + icon("info") + "<span>" +
                (rent
                    ? money(v.price) + " trekkes nå og deretter hver dag til du avslutter leien."
                    : money(v.price) + " trekkes fra " + (state.paymentMethod === "cash" ? "kontantene dine" : "bankkontoen din") + ".") +
                " Kjøretøyet leveres til " + esc(state.garage || "garasjen din") + ".</span></p>" +
                '<div class="actions"><button class="btn btn-ghost" type="button" data-action="cancel"' + (state.busy ? " disabled" : "") + ">Avbryt</button>" +
                '<button class="btn btn-primary" type="button" data-action="confirm"' + (state.busy ? " disabled" : "") + ">" +
                (state.busy ? '<span class="spinner"></span>Behandler…' : icon("check") + (rent ? "Bekreft leie · " : "Bekreft kjøp · ") + money(v.price)) +
                "</button></div></div>";
            facts = "";
        } else {
            var maxLoans = loanMax(v);
            var loanButton = "";
            if (maxLoans > 0) {
                var free = Number(state.loans.available[v.vehicle]) || 0;
                var hasLoan = state.loans.active.length >= (Number(state.loans.perPlayer) || 1);
                loanButton = '<button class="btn btn-loan" type="button" data-action="borrow"' + (free > 0 && !hasLoan && !v.locked ? "" : " disabled") + ">" +
                    (hasLoan ? "Du har en lånebil" : free > 0 ? "Lån gratis · " + free + " av " + maxLoans + " ledige" : "Alle er utlånt") + "</button>";
            }
            if (fleetPrice > 0) {
                var owned = Number(state.fleet.counts && state.fleet.counts[v.vehicle]) || 0;
                var canBuy = state.fleet.balance == null || Number(state.fleet.balance) >= fleetPrice;
                action = '<div class="fleet-row"><span><strong>Flåten: ' + owned + " av denne i garasjen</strong>" +
                    "<small>Betales fra etatens konto" + (state.fleet.balance != null ? " · " + money(state.fleet.balance) : "") + "</small></span>" +
                    '<button class="btn btn-fleet" type="button" data-action="buy-fleet"' + (canBuy ? "" : " disabled") + ">" +
                    (canBuy ? "Kjøp til flåten · " + money(fleetPrice) : "Ikke nok på etatens konto") + "</button></div>";
            } else {
                action = "";
            }
            action += '<div class="detail-action"><div class="balance"><small>' + (rent ? "Saldo etter første trekk" : "Saldo etter kjøp") + "</small>" +
                '<strong class="' + (affordable ? "" : "negative") + '">' + money(after) + "</strong></div>" + loanButton +
                '<button class="btn btn-primary" type="button" data-action="buy"' + (affordable && !v.locked ? "" : " disabled") + ">" +
                (v.locked ? "Låst" : !affordable ? "Ikke nok penger" : (rent ? "Lei kjøretøy" : "Kjøp kjøretøy") + icon("arrow")) +
                "</button></div>";
        }

        el.innerHTML = hero + head + facts + action;
    }

    function fact(ic, label, value) {
        return '<div class="fact">' + icon(ic) + "<span><small>" + esc(label) + "</small><strong>" + esc(value) + "</strong></span></div>";
    }

    function renderVehicles() {
        renderTabs();
        renderDetail(renderList());
    }

    function renderRentals() {
        var el = $("rentalList");
        if (state.activeRentals.length === 0 && state.loans.active.length === 0) {
            el.innerHTML = '<div class="empty">' + icon("key") + "<strong>Ingen aktive leieavtaler</strong>Kjøretøy du leier vises her.</div>";
            return;
        }
        var html = "";
        for (var i = 0; i < state.activeRentals.length; i += 1) {
            var r = state.activeRentals[i];
            var days = rentalDays(r);
            var v = findVehicle(r.vehicle) || {};
            var armed = String(state.armedRental) === String(r.id);
            html += '<div class="rental"><span class="thumb">' + thumbHtml(v) + "</span>" +
                '<span class="rental-copy"><strong>' + esc(r.label) + "</strong>" +
                "<small>Skilt " + esc(r.plate || "–") + " · Startet " + date(r.startedAt) + " · " + plural(days, "dag", "dager") + "</small></span>" +
                '<span class="status">Aktiv</span>' +
                '<span class="rental-price"><strong>' + money(r.price) + " / dag</strong><small>Ca. betalt hittil " + money(days * Number(r.price || 0)) + "</small></span>" +
                '<button class="btn btn-danger' + (armed ? " armed" : "") + '" type="button" data-end-rental="' + esc(r.id) + '">' +
                (armed ? "Klikk igjen for å avslutte" : "Avslutt leie") + "</button></div>";
        }
        for (var j = 0; j < state.loans.active.length; j += 1) {
            var loan = state.loans.active[j];
            var lv = findVehicle(loan.vehicle) || {};
            html += '<div class="rental"><span class="thumb">' + thumbHtml(lv) + "</span>" +
                '<span class="rental-copy"><strong>' + esc(loan.label) + " · lånebil</strong>" +
                "<small>Skilt " + esc(loan.plate || "–") + " · Lånt " + date(loan.startedAt) + "</small></span>" +
                '<span class="status loan">Lånebil</span>' +
                '<span class="rental-price"><strong>Gratis</strong><small>Leveres i garasjen</small></span></div>';
        }
        el.innerHTML = html;
    }

    function renderHistory() {
        var rows = state.rentalHistory;
        var total = 0;
        var days = 0;
        var html = "";
        for (var i = 0; i < rows.length; i += 1) {
            var r = rows[i];
            var d = rentalDays(r);
            days += d;
            total += d * Number(r.price || 0);
            html += "<tr><td><strong>" + esc(r.label) + "</strong></td><td>" + esc(r.plate || "–") + "</td><td>" + date(r.startedAt) + " – " + date(r.endedAt) + "</td>" +
                '<td class="num">' + money(r.price) + '</td><td class="num"><strong>' + money(d * Number(r.price || 0)) + "</strong></td></tr>";
        }
        $("historyTable").innerHTML = html || '<tr><td class="empty-cell" colspan="5">Ingen avsluttede leieavtaler ennå.</td></tr>';
        $("historyStats").innerHTML =
            stat("Avsluttede leier", String(rows.length)) +
            stat("Total kostnad", money(total)) +
            stat("Total leietid", plural(days, "dag", "dager"));
    }

    function stat(label, value) {
        return '<div class="stat"><small>' + esc(label) + "</small><strong>" + esc(value) + "</strong></div>";
    }

    function renderProfile() {
        $("profileDetails").innerHTML =
            "<dt>Navn</dt><dd>" + esc(state.characterName) + "</dd>" +
            "<dt>Stilling</dt><dd>" + esc(state.roleName) + "</dd>" +
            "<dt>Citizen-ID</dt><dd>" + esc(state.citizenid || "–") + "</dd>" +
            "<dt>Betaling</dt><dd>" + (state.paymentMethod === "cash" ? "Kontanter" : "Bankkonto") + "</dd>" +
            "<dt>Aktive leier</dt><dd>" + state.activeRentals.length + "</dd>";

        var html = "";
        for (var i = 0; i < state.categories.length; i += 1) {
            var c = state.categories[i];
            html += '<div class="access">' + icon(CATEGORY_ICONS[c.key] || "shield") + "<span>" + esc(c.title) + "</span><small>" +
                plural(c.count || 0, "kjøretøy", "kjøretøy") + " · " + (c.mode === "rent" ? "leie" : "kjøp") + "</small></div>";
        }
        $("accessList").innerHTML = html || '<div class="empty">Ingen tilganger registrert.</div>';
    }

    function render() {
        renderChrome();
        if (state.page === "vehicles") renderVehicles();
        else if (state.page === "rentals") renderRentals();
        else if (state.page === "history") renderHistory();
        else if (state.page === "profile") renderProfile();
    }

    // ---------------------------------------------------------------- Handlinger
    function setOpen(open) {
        app.classList.toggle("open", open);
        app.setAttribute("aria-hidden", open ? "false" : "true");
        if (open) { fit(); hideStatus(); }
    }

    // ---------------------------------------------------------------- Lasting
    // I FruitOS vises en lasteindikator («Vent litt …») til dataene kommer.
    // Kommer de ikke, spør appen på nytt i stillhet hvert 8. sekund.
    var RETRY_MS = 8000;
    var readyTimer = null;

    function hideStatus() {
        clearTimeout(readyTimer);
        $("status").hidden = true;
    }

    function requestData() {
        clearTimeout(readyTimer);
        if (inFruitOS && !app.classList.contains("open")) {
            $("status").hidden = false;
            readyTimer = setTimeout(requestData, RETRY_MS);
        }
        nuiPost("ready", {
            fruitos: inFruitOS,
            dealer: inFruitOS ? (window.FruitOS.params.dealer || "") : undefined
        }).catch(function () {});
    }

    function closeShop() {
        if (inFruitOS) { window.FruitOS.close(); return; }
        setOpen(false);
        state.confirming = false;
    }

    function toast(message, success) {
        var t = document.createElement("div");
        t.className = "toast" + (success === false ? " error" : "");
        t.innerHTML = icon(success === false ? "alert" : "check") + "<span>" + esc(message || "Fullført.") + "</span>";
        $("toastContainer").appendChild(t);
        setTimeout(function () { if (t.parentNode) t.parentNode.removeChild(t); }, 4000);
    }

    function confirmPurchase(endpoint) {
        var v = findVehicle(state.selected);
        if (!v || state.busy) return;
        state.busy = true;
        renderVehicles();
        nuiPost(endpoint || "purchase", { vehicle: v.vehicle }).catch(function () {
            state.busy = false;
            toast("Kunne ikke kontakte kjøretøysystemet.", false);
            renderVehicles();
        });
        // Sikkerhetsnett dersom svaret aldri kommer.
        setTimeout(function () {
            if (!state.busy) return;
            state.busy = false;
            state.confirming = false;
            render();
        }, 10000);
    }

    function endRental(id) {
        if (String(state.armedRental) !== String(id)) {
            state.armedRental = id;
            renderRentals();
            return;
        }
        state.armedRental = null;
        nuiPost("endRental", { id: id })
            .then(function (res) { return res && res.json ? res.json() : null; })
            .then(function (result) {
                if (!result) return;
                state.activeRentals = result.activeRentals || [];
                state.rentalHistory = result.rentalHistory || [];
                toast(result.ok ? "Leieavtalen er avsluttet." : "Kunne ikke avslutte leieavtalen.", !!result.ok);
                render();
            })
            .catch(function () { toast("Kunne ikke avslutte leieavtalen.", false); });
    }

    document.addEventListener("click", function (event) {
        var t = event.target.closest ? event.target.closest("button") : null;
        if (!t || t.disabled) return;

        if (t.classList.contains("nav-item")) return switchPage(t.getAttribute("data-page"));
        if (t.id === "closeButton") return closeShop();

        var cat = t.getAttribute("data-category");
        if (cat) {
            state.category = cat;
            state.search = "";
            $("searchInput").value = "";
            state.selected = null;
            state.confirming = false;
            $("vehicleList").scrollTop = 0;
            return renderVehicles();
        }

        var model = t.getAttribute("data-vehicle");
        if (model) {
            if (state.busy) return;
            state.selected = model;
            state.confirming = false;
            return renderVehicles();
        }

        var action = t.getAttribute("data-action");
        if (action === "buy") { state.confirming = true; state.borrowing = false; state.fleetBuy = false; return renderVehicles(); }
        if (action === "borrow") { state.confirming = true; state.borrowing = true; state.fleetBuy = false; return renderVehicles(); }
        if (action === "buy-fleet") { state.confirming = true; state.borrowing = false; state.fleetBuy = true; return renderVehicles(); }
        if (action === "cancel") { state.confirming = false; state.borrowing = false; state.fleetBuy = false; return renderVehicles(); }
        if (action === "confirm-fleet") return confirmPurchase("buyFleet");
        if (action === "confirm") return confirmPurchase();
        if (action === "confirm-borrow") return confirmPurchase("borrow");

        var rentalId = t.getAttribute("data-end-rental");
        if (rentalId) return endRental(rentalId);
    });

    $("searchInput").addEventListener("input", function () {
        state.search = this.value || "";
        state.confirming = false;
        renderVehicles();
    });

    document.addEventListener("keydown", function (event) {
        if (event.key !== "Escape" || !app.classList.contains("open")) return;
        if (state.confirming && !state.busy) {
            state.confirming = false;
            renderVehicles();
        } else {
            closeShop();
        }
    });

    // ---------------------------------------------------------------- Meldinger
    window.addEventListener("message", function (event) {
        var data = event.data || {};
        var p = data.payload || {};

        if (data.action === "close") { setOpen(false); state.busy = false; state.confirming = false; return; }
        // Feil (f.eks. ingen tilgang) vises som varsel av klienten; da er det
        // ingen vits å spørre på nytt.
        if (data.action === "error") {
            if (app.classList.contains("open")) toast(p.message, false);
            else clearTimeout(readyTimer);
            return;
        }
        if (data.action === "toast") {
            toast(p.message, p.success);
            if (state.busy) {
                state.busy = false;
                if (p.success) state.confirming = false;
                render();
            }
            return;
        }
        if (data.action !== "open") return;

        var wasOpen = app.classList.contains("open");
        state.vehicles = p.vehicles || [];
        state.categories = p.categories || [];
        state.balance = Number(p.balance) || 0;
        state.paymentMethod = p.paymentMethod || "bank";
        state.garage = p.garage || "";
        state.dealerName = p.dealerName || "Kjøretøysenter";
        state.characterName = p.characterName || "Ukjent karakter";
        state.roleName = p.roleName || "Ukjent rolle";
        state.citizenid = p.citizenid || "";
        state.activeRentals = p.activeRentals || [];
        state.rentalHistory = p.rentalHistory || [];
        var loans = p.loans || {};
        state.loans = { available: loans.available || {}, max: loans.max || {}, active: loans.active || [], perPlayer: loans.perPlayer || 1 };
        state.fleet = p.fleet || null;
        state.busy = false;
        state.confirming = false;
        state.borrowing = false;
        state.fleetBuy = false;
        state.armedRental = null;

        // Ved gjenåpning etter et kjøp beholdes side, kategori og valg.
        if (!wasOpen) {
            state.page = "vehicles";
            state.search = "";
            $("searchInput").value = "";
            state.category = state.categories[0] ? state.categories[0].key : null;
            state.selected = null;
        } else if (!currentCategory() || currentCategory().key !== state.category) {
            state.category = state.categories[0] ? state.categories[0].key : null;
        }

        setOpen(true);
        switchPage(state.page);
    });

    hydrateIcons();
    requestData();
})();
