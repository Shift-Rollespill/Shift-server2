var app = document.getElementById("app");
var duiCursor = document.getElementById("duiCursor");
var isDui = window.location.search.indexOf("dui=1") !== -1;
var resourceMatch = window.location.search.match(/[?&]resource=([^&]+)/);
var resourceName = typeof GetParentResourceName === "function"
    ? GetParentResourceName()
    : (resourceMatch ? decodeURIComponent(resourceMatch[1]) : "");

if (isDui) {
    document.documentElement.classList.add("dui");
    document.body.classList.add("dui");
}

document.addEventListener("mousemove", function (event) {
    if (!isDui || !duiCursor) return;
    duiCursor.style.transform = "translate3d(" + event.clientX + "px," + event.clientY + "px,0)";
});

var navButtons = document.querySelectorAll(".nav-link");
var pages = {
    vehicles: document.getElementById("vehiclesPage"),
    rentals: document.getElementById("rentalsPage"),
    history: document.getElementById("historyPage"),
    profile: document.getElementById("profilePage"),
    admin: document.getElementById("adminPage")
};
var pageTitle = document.getElementById("pageTitle");
var pageSubtitle = document.getElementById("pageSubtitle");
var categoryList = document.getElementById("categoryList");
var vehicleGrid = document.getElementById("vehicleGrid");
var gradeLabel = document.getElementById("gradeLabel");
var roleLabel = document.getElementById("roleLabel");
var balanceAmount = document.getElementById("balanceAmount");
var closeButton = document.getElementById("closeButton");
var confirmModal = document.getElementById("confirmModal");
var confirmTitle = document.getElementById("confirmTitle");
var confirmText = document.getElementById("confirmText");
var confirmPurchase = document.getElementById("confirmPurchase");
var cancelPurchase = document.getElementById("cancelPurchase");
var prevPage = document.getElementById("prevPage");
var nextPage = document.getElementById("nextPage");
var pageButtons = document.getElementById("pageButtons");
var pageInfo = document.getElementById("pageInfo");
var searchInput = document.getElementById("searchInput");
var filterButton = document.getElementById("filterButton");
var activeRentalCards = document.getElementById("activeRentalCards");
var rentalsTable = document.getElementById("rentalsTable");
var historyTable = document.getElementById("historyTable");
var historyStats = document.getElementById("historyStats");
var profileDetails = document.getElementById("profileDetails");
var profileStats = document.getElementById("profileStats");
var accessList = document.getElementById("accessList");
var paymentMethod = document.getElementById("paymentMethod");
var navAdmin = document.getElementById("navAdmin");
var adminTarget = document.getElementById("adminTarget");
var adminSuggestions = document.getElementById("adminSuggestions");
var adminAccessList = document.getElementById("adminAccessList");
var adminRecordsTable = document.getElementById("adminRecordsTable");
var saveAccessButton = document.getElementById("saveAccessButton");
var adminCount = document.getElementById("adminCount");
var accessCount = document.getElementById("accessCount");
var lastUpdated = document.getElementById("lastUpdated");
var adminSearch = document.getElementById("adminSearch");
var departmentAdminTarget = document.getElementById("departmentAdminTarget");
var departmentAdminSuggestions = document.getElementById("departmentAdminSuggestions");
var departmentAdminList = document.getElementById("departmentAdminList");
var saveDepartmentAdminButton = document.getElementById("saveDepartmentAdminButton");
var departmentAccessTarget = document.getElementById("departmentAccessTarget");
var departmentAccessSuggestions = document.getElementById("departmentAccessSuggestions");
var departmentAccessList = document.getElementById("departmentAccessList");
var saveDepartmentAccessButton = document.getElementById("saveDepartmentAccessButton");
var vehicleAccessTarget = document.getElementById("vehicleAccessTarget");
var vehicleAccessSuggestions = document.getElementById("vehicleAccessSuggestions");
var vehicleAccessList = document.getElementById("vehicleAccessList");
var saveVehicleAccessButton = document.getElementById("saveVehicleAccessButton");
var toastContainer = document.getElementById("toastContainer");
var brandTitle = document.querySelector(".brand h1");
var brandSubtitle = document.querySelector(".brand-copy p");
var selectedAdminCitizenid = "";
var selectedDepartmentAdminCitizenid = "";
var selectedDepartmentAccessCitizenid = "";
var selectedVehicleAccessCitizenid = "";
var adminSearchTimer = null;
var departmentAdminSearchTimer = null;
var departmentAccessSearchTimer = null;
var vehicleAccessSearchTimer = null;

var state = {
    pageName: "vehicles",
    vehicles: [],
    categories: [],
    activeRank: 0,
    pendingVehicle: null,
    page: 1,
    perPage: isDui ? 3 : 6,
    search: "",
    availableOnly: false,
    grade: 0,
    roleName: "Ukjent rolle",
    characterName: "Ukjent karakter",
    citizenid: "",
    balance: 0,
    paymentMethod: "bank",
    dealerName: "Kjøretøysenter",
    isAdmin: false,
    access: {},
    accessRecords: {},
    accessCategories: {},
    activeRentals: [],
    rentalHistory: [],
    isFullAdmin: false,
    adminDepartments: {},
    departmentGroups: {},
    adminVehicles: [],
    adminSearch: ""
};

var titles = {
    vehicles: ["Kjøretøy", "Velg et kjøretøy du ønsker å kjøpe eller leie."],
    rentals: ["Leie", "Oversikt over aktive leieavtaler og daglige trekk."],
    history: ["Historikk", "Tidligere leier, kostnader og leietid."],
    profile: ["Profil", "Brukerinformasjon, tilganger og betalingsmetode."],
    admin: ["Admin", "Administrer hvilke kjøretøykategorier enkeltspillere har tilgang til."]
};

var categoryMeta = {
    0: ["Politihøgskulen", "Tilgjengelig for gradering 0", "graduation-cap"],
    1: ["Ordenspatruljen", "Tilgjengelig for alle over gradering 0", "shield"],
    2: ["Sivil", "Tilgjengelig for gradering 1+", "user"],
    3: ["Innsatsleder", "Tilgjengelig for gradering 2+", "badge"],
    5: ["Spesialkjøretøy", "Tilgang styres av spesialenhet", "shield"]
};

function icon(name) {
    var attrs = "viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"";
    var paths = {
        car: "<path d=\"M19 17h2c.6 0 1-.4 1-1v-3c0-.9-.7-1.7-1.5-1.9L18.4 6c-.3-.6-.9-1-1.6-1H7.2c-.7 0-1.3.4-1.6 1l-2.1 5.1C2.7 11.3 2 12.1 2 13v3c0 .6.4 1 1 1h2\"/><circle cx=\"7\" cy=\"17\" r=\"2\"/><circle cx=\"17\" cy=\"17\" r=\"2\"/>",
        calendar: "<path d=\"M8 2v4\"/><path d=\"M16 2v4\"/><rect x=\"3\" y=\"4\" width=\"18\" height=\"18\" rx=\"2\"/><path d=\"M3 10h18\"/>",
        clock: "<circle cx=\"12\" cy=\"12\" r=\"10\"/><path d=\"M12 6v6l4 2\"/>",
        user: "<path d=\"M20 21a8 8 0 0 0-16 0\"/><circle cx=\"12\" cy=\"7\" r=\"4\"/>",
        wallet: "<path d=\"M20 7H5a2 2 0 0 0 0 4h15v8H5a3 3 0 0 1-3-3V7a3 3 0 0 1 3-3h15z\"/><path d=\"M16 13h2\"/>",
        search: "<circle cx=\"11\" cy=\"11\" r=\"8\"/><path d=\"m21 21-4.3-4.3\"/>",
        filter: "<path d=\"M22 3H2l8 9.5V20l4 2v-9.5z\"/>",
        users: "<path d=\"M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2\"/><circle cx=\"9\" cy=\"7\" r=\"4\"/><path d=\"M22 21v-2a4 4 0 0 0-3-3.87\"/><path d=\"M16 3.13a4 4 0 0 1 0 7.75\"/>",
        download: "<path d=\"M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4\"/><path d=\"M7 10l5 5 5-5\"/><path d=\"M12 15V3\"/>",
        check: "<path d=\"M20 6 9 17l-5-5\"/>",
        x: "<path d=\"M18 6 6 18\"/><path d=\"m6 6 12 12\"/>",
        shield: "<path d=\"M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10\"/>",
        "graduation-cap": "<path d=\"M22 10 12 5 2 10l10 5 10-5Z\"/><path d=\"M6 12v5c3 2 9 2 12 0v-5\"/>",
        badge: "<path d=\"m12 2 3 7 7 .5-5.3 4.6 1.7 7-6.4-3.7-6.4 3.7 1.7-7L2 9.5 9 9z\"/>"
    };
    return "<svg " + attrs + ">" + (paths[name] || paths.car) + "</svg>";
}

function nuiPost(name, data) {
    if (!data) data = {};
    if (!resourceName) return Promise.reject(new Error("Missing NUI resource name"));
    return fetch("https://" + resourceName + "/" + name, {
        method: "POST",
        headers: { "Content-Type": "application/json; charset=UTF-8" },
        body: JSON.stringify(data)
    });
}

function escapeHtml(value) {
    return String(value || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

function formatMoney(value) {
    return String(Math.floor(Number(value || 0))).replace(/\B(?=(\d{3})+(?!\d))/g, " ");
}

function formatDate(timestamp) {
    if (!timestamp) return "-";
    var date = new Date(Number(timestamp) * 1000);
    var day = ("0" + date.getDate()).slice(-2);
    var month = ("0" + (date.getMonth() + 1)).slice(-2);
    return day + "." + month + "." + date.getFullYear();
}

function rentalDays(rental) {
    var start = Number(rental.startedAt || 0);
    var end = Number(rental.endedAt || Math.floor(Date.now() / 1000));
    if (!start || end < start) return 1;
    return Math.max(1, Math.ceil((end - start) / 86400));
}

function setOpen(open) {
    app.style.display = open ? "block" : "none";
    app.classList.toggle("open", open);
    app.setAttribute("aria-hidden", open ? "false" : "true");
    if (duiCursor) duiCursor.style.display = open && isDui ? "block" : "none";
}

function closeShop() {
    setOpen(false);
    cancelConfirm();
    nuiPost("close");
}

function switchPage(pageName) {
    var i;
    if (pageName === "admin" && !state.isAdmin) return;

    state.pageName = pageName;
    for (i = 0; i < navButtons.length; i += 1) {
        navButtons[i].classList.toggle("active", navButtons[i].getAttribute("data-page") === pageName);
    }
    for (i in pages) {
        if (pages.hasOwnProperty(i)) pages[i].classList.toggle("active", i === pageName);
    }
    pageTitle.textContent = titles[pageName][0];
    pageSubtitle.textContent = titles[pageName][1];
}

function getCategoryInfo(category, index) {
    var fallback;
    if (category.key && String(category.key).indexOf("department_") === 0) {
        return [category.title || "Avdeling", "", "shield"];
    }
    fallback = categoryMeta[category.rank] || [category.title || ("Tilgang " + category.rank), "", "shield"];
    return [category.title || fallback[0], "", fallback[2]];
}

function filteredVehicles() {
    var vehicles = [];
    var query = state.search.toLowerCase();
    var i;
    var vehicle;
    var haystack;
    for (i = 0; i < state.vehicles.length; i += 1) {
        vehicle = state.vehicles[i];
        if (vehicle.rank !== state.activeRank) continue;
        if (state.availableOnly && vehicle.locked) continue;
        haystack = String(vehicle.label || "") + " " + String(vehicle.type || "") + " " + String(vehicle.vehicle || "");
        if (query && haystack.toLowerCase().indexOf(query) === -1) continue;
        vehicles.push(vehicle);
    }
    return vehicles;
}

function renderCategories() {
    var i;
    categoryList.innerHTML = "";
    for (i = 0; i < state.categories.length; i += 1) {
        (function(category, index) {
            var info = getCategoryInfo(category, index);
            var button = document.createElement("button");
            button.type = "button";
            button.className = "category" + (category.rank === state.activeRank ? " active" : "") + (category.locked ? " locked" : "");
            button.innerHTML = icon(info[2]) + "<strong>" + escapeHtml(info[0]) + "</strong>";
            button.addEventListener("click", function() {
                state.activeRank = category.rank;
                state.page = 1;
                renderVehicles();
                renderCategories();
            });
            categoryList.appendChild(button);
        }(state.categories[i], i));
    }
}

function vehicleTag(vehicle) {
    var label = String(vehicle.label || "").toLowerCase();
    if (vehicle.type && vehicle.type !== "Tjenestekjoretoy") return vehicle.type;
    if (label.indexOf("vito") !== -1) return "Varebil";
    if (label.indexOf("sivil") !== -1) return "Sivil";
    if (label.indexOf("v90") !== -1) return "Stasjonsvogn";
    return "SUV";
}

function seatCount(vehicle) {
    var label = String(vehicle.label || "").toLowerCase();
    if (label.indexOf("vito") !== -1 || label.indexOf("insurgent") !== -1) return 6;
    if (label.indexOf("r1250") !== -1) return 1;
    return 4;
}

function renderVehicles() {
    var vehicles = filteredVehicles();
    var pagesCount = Math.max(1, Math.ceil(vehicles.length / state.perPage));
    var start;
    var pageVehicles;
    var i;
    state.page = Math.min(state.page, pagesCount);
    start = (state.page - 1) * state.perPage;
    pageVehicles = vehicles.slice(start, start + state.perPage);
    vehicleGrid.innerHTML = "";
    for (i = 0; i < pageVehicles.length; i += 1) {
        (function(vehicle) {
            var tag = vehicleTag(vehicle);
            var card = document.createElement("article");
            card.className = "card";
            card.innerHTML =
                "<div class=\"image-wrap is-loading\"><span class=\"vehicle-tag\">" + escapeHtml(tag) + "</span><span class=\"image-source\">" + (vehicle.imageSource === "uz_AutoShot" ? "FOTO" : "KJØRETØY") + "</span><img loading=\"lazy\" src=\"" + escapeHtml(vehicle.image || "assets/police-vehicle.png") + "\" alt=\"Bilde av " + escapeHtml(vehicle.label) + "\"></div>" +
                "<div class=\"card-body\"><div class=\"vehicle-heading\"><h3 title=\"" + escapeHtml(vehicle.label) + "\">" + escapeHtml(vehicle.label) + "</h3><code>" + escapeHtml(vehicle.vehicle) + "</code></div>" +
                "<span class=\"seat-count\">" + icon("users") + escapeHtml(seatCount(vehicle)) + "</span>" +
                "<div class=\"card-row\"><span class=\"price\">" + formatMoney(vehicle.price) + "<small>" + (vehicle.mode === "rent" ? " kr / dag" : " kr") + "</small></span>" +
                "<button class=\"buy-button\" type=\"button\" " + (vehicle.locked ? "disabled" : "") + ">" + (vehicle.locked ? "Låst" : (vehicle.mode === "rent" ? "Lei kjøretøy" : "Kjøp kjøretøy")) + "</button></div></div>";
            var image = card.querySelector(".image-wrap img");
            image.addEventListener("load", function() { image.parentNode.classList.remove("is-loading"); });
            image.addEventListener("error", function() {
                image.parentNode.classList.remove("is-loading");
                if (image.getAttribute("src") !== "assets/police-vehicle.png") image.setAttribute("src", "assets/police-vehicle.png");
            });
            if (image.complete) image.parentNode.classList.remove("is-loading");
            card.querySelector(".buy-button").addEventListener("click", function() { openConfirm(vehicle); });
            vehicleGrid.appendChild(card);
        }(pageVehicles[i]));
    }
    renderPageButtons(pagesCount);
    pageInfo.textContent = vehicles.length ? "Viser " + (start + 1) + " - " + Math.min(start + pageVehicles.length, vehicles.length) + " av " + vehicles.length + " kjøretøy" : "Ingen kjøretøy funnet";
    prevPage.disabled = state.page <= 1;
    nextPage.disabled = state.page >= pagesCount;
}

function renderPageButtons(pagesCount) {
    var i;
    pageButtons.innerHTML = "";
    for (i = 1; i <= pagesCount; i += 1) {
        (function(page) {
            var button = document.createElement("button");
            button.type = "button";
            button.className = "page-button" + (page === state.page ? " active" : "");
            button.textContent = String(page);
            button.addEventListener("click", function() {
                state.page = page;
                renderVehicles();
            });
            pageButtons.appendChild(button);
        }(i));
    }
}

function renderRentals() {
    var i;
    var rental;
    activeRentalCards.innerHTML = "";
    rentalsTable.innerHTML = "";

    if (!state.activeRentals || state.activeRentals.length === 0) {
        activeRentalCards.innerHTML = "<div class=\"empty-state\">Personen har ingen aktive leiebiler.</div>";
        rentalsTable.innerHTML = "<tr><td colspan=\"5\">Ingen aktive leier.</td></tr>";
        return;
    }

    for (i = 0; i < state.activeRentals.length; i += 1) {
        rental = state.activeRentals[i];
        activeRentalCards.innerHTML += "<article class=\"rental-card\"><h3>" + escapeHtml(rental.label) + "</h3><p>" + escapeHtml(rental.type) + "</p><p>" + formatMoney(rental.price) + " kr / dag</p><p>Skilt: " + escapeHtml(rental.plate) + "</p><span class=\"status\">Aktiv</span></article>";
        rentalsTable.innerHTML += "<tr><td>" + escapeHtml(rental.label) + "</td><td>" + formatMoney(rental.price) + " kr / dag</td><td>" + formatDate(rental.startedAt) + "</td><td><span class=\"status\">Aktiv</span></td><td><button class=\"ghost-button end-rental\" type=\"button\" data-rental-id=\"" + escapeHtml(rental.id) + "\">Avslutt leie</button></td></tr>";
    }

    bindEndRentalButtons();
}

function renderHistory() {
    var i;
    var total = 0;
    var days = 0;
    var rental;
    var rentalTotal;
    historyTable.innerHTML = "";

    if (!state.rentalHistory || state.rentalHistory.length === 0) {
        historyTable.innerHTML = "<tr><td colspan=\"6\">Ingen tidligere leier.</td></tr>";
        historyStats.innerHTML = "<div class=\"panel\"><h3>Leieavtaler</h3><strong>0</strong></div><div class=\"panel\"><h3>Total kostnad</h3><strong>0 kr</strong></div><div class=\"panel\"><h3>Total leietid</h3><strong>0 dager</strong></div>";
        return;
    }

    for (i = 0; i < state.rentalHistory.length; i += 1) {
        rental = state.rentalHistory[i];
        rentalTotal = rentalDays(rental) * Number(rental.price || 0);
        days += rentalDays(rental);
        total += rentalTotal;
        historyTable.innerHTML += "<tr><td>" + escapeHtml(rental.label) + "</td><td>" + formatDate(rental.startedAt) + "</td><td>" + formatDate(rental.endedAt) + "</td><td>" + formatMoney(rental.price) + " kr</td><td>" + formatMoney(rentalTotal) + " kr</td><td><span class=\"status done\">Avsluttet</span></td></tr>";
    }

    historyStats.innerHTML = "<div class=\"panel\"><h3>Leieavtaler</h3><strong>" + state.rentalHistory.length + "</strong></div><div class=\"panel\"><h3>Total kostnad</h3><strong>" + formatMoney(total) + " kr</strong></div><div class=\"panel\"><h3>Total leietid</h3><strong>" + days + " dager</strong></div>";
}

function renderProfile() {
    var access = [];
    var key;
    var i;
    for (key in state.accessCategories) {
        if (state.accessCategories.hasOwnProperty(key) && state.accessCategories[key].assignable === true) {
            access.push([state.accessCategories[key].label || key, state.access[key] === true]);
        }
    }
    profileDetails.innerHTML = "<dt>Navn</dt><dd>" + escapeHtml(state.characterName) + "</dd><dt>Rolle</dt><dd>" + escapeHtml(state.roleName) + "</dd><dt>Bruker-ID</dt><dd>" + escapeHtml(state.citizenid || ("PHS-" + (1000 + state.grade))) + "</dd><dt>Status</dt><dd><span class=\"status\">Aktiv</span></dd>";
    profileStats.innerHTML = "<dt>Aktive leier</dt><dd>" + state.activeRentals.length + "</dd><dt>Tidligere leier</dt><dd>" + state.rentalHistory.length + "</dd><dt>Total kostnad</dt><dd>" + formatMoney(totalRentalCost()) + " kr</dd>";
    paymentMethod.textContent = state.paymentMethod === "cash" ? "Kontant" : "Bankkonto";
    accessList.innerHTML = "";
    for (i = 0; i < access.length; i += 1) {
        accessList.innerHTML += "<div class=\"access-row\"><span>" + access[i][0] + "</span><span class=\"" + (access[i][1] ? "ok" : "no") + "\">" + icon(access[i][1] ? "check" : "x") + "</span></div>";
    }
}

function totalRentalCost() {
    var total = 0;
    var i;
    for (i = 0; i < state.rentalHistory.length; i += 1) {
        total += rentalDays(state.rentalHistory[i]) * Number(state.rentalHistory[i].price || 0);
    }
    return total;
}

function formatAccessList(categories, labels) {
    var key;
    var values = [];
    categories = categories || {};

    for (key in categories) {
        if (categories.hasOwnProperty(key) && categories[key] && state.accessCategories[key] && state.accessCategories[key].assignable === true) {
            values.push(labels[key] || key);
        }
    }

    return values.length > 0 ? values.join(", ") : "Ingen";
}

function formatRecordAccess(record, labels) {
    var values = [];
    var key;
    var categoryText = formatAccessList(record.categories, labels);

    if (categoryText !== "Ingen") values.push(categoryText);

    for (key in record.departments || {}) {
        if (record.departments.hasOwnProperty(key) && record.departments[key]) {
            values.push((state.departmentGroups[key] && state.departmentGroups[key].label) || key);
        }
    }

    for (key in record.departmentAdmins || {}) {
        if (record.departmentAdmins.hasOwnProperty(key) && record.departmentAdmins[key]) {
            values.push("Admin: " + ((state.departmentGroups[key] && state.departmentGroups[key].label) || key));
        }
    }

    for (key in record.vehicles || {}) {
        if (record.vehicles.hasOwnProperty(key) && record.vehicles[key]) {
            values.push("Kjøretøy: " + key);
        }
    }

    return values.length > 0 ? values.join(", ") : "Ingen";
}

function renderAdmin() {
    var key;
    var recordKey;
    var labels = {};
    var count = 0;
    var latest = 0;
    var query = (state.adminSearch || "").toLowerCase();

    adminAccessList.innerHTML = "";
    adminRecordsTable.innerHTML = "";
    departmentAdminList.innerHTML = "";
    departmentAccessList.innerHTML = "";
    vehicleAccessList.innerHTML = "";

    for (key in state.accessCategories) {
        if (state.accessCategories.hasOwnProperty(key) && state.accessCategories[key].assignable === true) {
            labels[key] = state.accessCategories[key].label || key;
            adminAccessList.innerHTML += "<label class=\"access-row\"><span>" + escapeHtml(labels[key]) + "</span><input type=\"checkbox\" data-access-key=\"" + escapeHtml(key) + "\"></label>";
        }
    }

    for (key in state.departmentGroups) {
        if (state.departmentGroups.hasOwnProperty(key)) {
            if (state.isFullAdmin) {
                departmentAdminList.innerHTML += "<label class=\"access-row\"><span>" + escapeHtml(state.departmentGroups[key].label || key) + "</span><input type=\"checkbox\" data-department-admin-key=\"" + escapeHtml(key) + "\"></label>";
            }
            if (state.adminDepartments[key]) {
                departmentAccessList.innerHTML += "<label class=\"access-row\"><span>" + escapeHtml(state.departmentGroups[key].label || key) + "</span><input type=\"checkbox\" data-department-access-key=\"" + escapeHtml(key) + "\"></label>";
            }
        }
    }

    document.querySelector(".admin-panel").style.display = state.isFullAdmin ? "block" : "none";
    document.querySelector(".department-admin-panel").style.display = state.isFullAdmin && Object.keys(state.departmentGroups).length > 0 ? "block" : "none";
    document.querySelector(".department-access-panel").style.display = Object.keys(state.adminDepartments).length > 0 ? "block" : "none";
    document.querySelector(".admin-records").style.display = state.isFullAdmin ? "block" : "none";
    document.querySelector(".vehicle-access-panel").style.display = state.isFullAdmin ? "block" : "none";

    for (key = 0; key < state.adminVehicles.length; key += 1) {
        vehicleAccessList.innerHTML += "<label class=\"access-row\"><span>" + escapeHtml(state.adminVehicles[key].label) + "</span><input type=\"checkbox\" data-vehicle-access-key=\"" + escapeHtml(state.adminVehicles[key].vehicle) + "\"></label>";
    }

    for (recordKey in state.accessRecords) {
        if (state.accessRecords.hasOwnProperty(recordKey)) {
            if (query && recordKey.toLowerCase().indexOf(query) === -1) {
                continue;
            }
            count += 1;
            if (state.accessRecords[recordKey].updatedAt && state.accessRecords[recordKey].updatedAt > latest) {
                latest = state.accessRecords[recordKey].updatedAt;
            }
            adminRecordsTable.innerHTML += "<tr><td>" + escapeHtml(recordKey) + "</td><td>" + escapeHtml(formatRecordAccess(state.accessRecords[recordKey], labels)) + "</td></tr>";
        }
    }

    if (count === 0) {
        adminRecordsTable.innerHTML = "<tr><td colspan=\"2\">Ingen registrerte tilganger.</td></tr>";
    }

    adminCount.textContent = state.isAdmin ? "1" : "0";
    accessCount.textContent = String(count);
    lastUpdated.textContent = latest > 0 ? formatDateTime(latest) : "Ikke registrert";
}

function renderAdminSuggestions(results) {
    renderPlayerSuggestions(results, adminTarget, adminSuggestions, function(player) {
        selectedAdminCitizenid = player.citizenid;
        setCheckedValues(adminAccessList, "data-access-key", (state.accessRecords[player.citizenid] || {}).categories);
    });
}

function renderDepartmentAdminSuggestions(results) {
    renderPlayerSuggestions(results, departmentAdminTarget, departmentAdminSuggestions, function(player) {
        selectedDepartmentAdminCitizenid = player.citizenid;
        setCheckedValues(departmentAdminList, "data-department-admin-key", (state.accessRecords[player.citizenid] || {}).departmentAdmins);
    });
}

function renderDepartmentAccessSuggestions(results) {
    renderPlayerSuggestions(results, departmentAccessTarget, departmentAccessSuggestions, function(player) {
        selectedDepartmentAccessCitizenid = player.citizenid;
        setCheckedValues(departmentAccessList, "data-department-access-key", (state.accessRecords[player.citizenid] || {}).departments);
    });
}

function renderVehicleAccessSuggestions(results) {
    renderPlayerSuggestions(results, vehicleAccessTarget, vehicleAccessSuggestions, function(player) {
        selectedVehicleAccessCitizenid = player.citizenid;
        setCheckedValues(vehicleAccessList, "data-vehicle-access-key", (state.accessRecords[player.citizenid] || {}).vehicles);
    });
}

function setCheckedValues(container, attribute, values) {
    var boxes = container.querySelectorAll("input[" + attribute + "]");
    var i;
    values = values || {};

    for (i = 0; i < boxes.length; i += 1) {
        boxes[i].checked = values[boxes[i].getAttribute(attribute)] === true;
    }
}

function renderPlayerSuggestions(results, target, suggestions, onSelect) {
    var i;
    if (!suggestions || !target) return;

    suggestions.innerHTML = "";
    if (!results || results.length === 0) {
        suggestions.classList.remove("open");
        return;
    }

    for (i = 0; i < results.length; i += 1) {
        (function(player) {
            var button = document.createElement("button");
            button.type = "button";
            button.innerHTML = "<strong>" + escapeHtml(player.name) + "</strong><small>" + escapeHtml(player.citizenid) + "</small>";
            button.addEventListener("click", function() {
                onSelect(player);
                target.value = player.name + " (" + player.citizenid + ")";
                suggestions.classList.remove("open");
            });
            suggestions.appendChild(button);
        }(results[i]));
    }

    suggestions.classList.add("open");
}

function searchAdminPlayers(query, renderer) {
    var request = nuiPost("searchPlayers", { query: query });
    renderer = renderer || renderAdminSuggestions;
    if (!request || !request.then) {
        renderer([]);
        return;
    }

    request
        .then(function(response) {
            if (!response || !response.json) return [];
            return response.json();
        })
        .then(function(results) {
            renderer(results || []);
        })
        .catch(function() {
            renderer([]);
        });
}

function bindEndRentalButtons() {
    var buttons = document.querySelectorAll(".end-rental");
    var i;

    for (i = 0; i < buttons.length; i += 1) {
        buttons[i].addEventListener("click", function() {
            var rentalId = this.getAttribute("data-rental-id");
            var request = nuiPost("endRental", { id: rentalId });
            if (!request || !request.then) return;

            request
                .then(function(response) {
                    if (!response || !response.json) return null;
                    return response.json();
                })
                .then(function(result) {
                    if (!result) return;
                    state.activeRentals = result.activeRentals || [];
                    state.rentalHistory = result.rentalHistory || [];
                    renderRentals();
                    renderHistory();
                    renderProfile();
                });
        });
    }
}

function formatDateTime(timestamp) {
    var date = new Date(Number(timestamp) * 1000);
    var day = ("0" + date.getDate()).slice(-2);
    var month = ("0" + (date.getMonth() + 1)).slice(-2);
    var hours = ("0" + date.getHours()).slice(-2);
    var minutes = ("0" + date.getMinutes()).slice(-2);
    return day + "." + month + "." + date.getFullYear() + ", " + hours + ":" + minutes;
}

function renderAll() {
    renderCategories();
    renderVehicles();
    renderRentals();
    renderHistory();
    renderProfile();
    renderAdmin();
}

function openConfirm(vehicle) {
    if (vehicle.locked) return;
    state.pendingVehicle = vehicle;
    confirmTitle.textContent = vehicle.mode === "rent" ? "Bekreft leie" : "Bekreft kjøp";
    confirmText.textContent = vehicle.mode === "rent"
        ? "Vil du leie " + vehicle.label + " for " + formatMoney(vehicle.price) + " kr per dag?"
        : "Vil du kjøpe " + vehicle.label + " for " + formatMoney(vehicle.price) + " kr?";
    confirmPurchase.textContent = vehicle.mode === "rent" ? "Lei kjøretøy" : "Kjøp kjøretøy";
    confirmModal.classList.add("open");
    confirmModal.setAttribute("aria-hidden", "false");
}

function cancelConfirm() {
    state.pendingVehicle = null;
    confirmModal.classList.remove("open");
    confirmModal.setAttribute("aria-hidden", "true");
}

function confirmBuy() {
    if (!state.pendingVehicle) return;
    nuiPost("purchase", { vehicle: state.pendingVehicle.vehicle }).catch(function() {
        showToast("Kunne ikke kontakte kjøretøysystemet.", false);
    });
    cancelConfirm();
}

function showToast(message, success) {
    var toast = document.createElement("div");
    toast.className = "toast" + (success === false ? " error" : "");
    toast.textContent = message || "Takk for kjøpet.";
    toastContainer.appendChild(toast);
    window.setTimeout(function() {
        if (toast.parentNode) toast.parentNode.removeChild(toast);
    }, 3600);
}

function applyDuiKey(payload) {
    var target = document.activeElement;
    var key = payload.key || "";
    var start;
    var end;
    var value;

    if (!target || (target.tagName !== "INPUT" && target.tagName !== "TEXTAREA")) return;

    start = typeof target.selectionStart === "number" ? target.selectionStart : target.value.length;
    end = typeof target.selectionEnd === "number" ? target.selectionEnd : start;
    value = target.value || "";

    if (key === "Backspace") {
        if (start !== end) target.value = value.slice(0, start) + value.slice(end);
        else if (start > 0) target.value = value.slice(0, start - 1) + value.slice(end);
        start = start !== end ? start : Math.max(0, start - 1);
    } else if (key === "Delete") {
        target.value = start !== end ? value.slice(0, start) + value.slice(end) : value.slice(0, start) + value.slice(start + 1);
    } else if (key === "ArrowLeft") {
        start = Math.max(0, start - 1);
    } else if (key === "ArrowRight") {
        start = Math.min(value.length, end + 1);
    } else if (key === "Home") {
        start = 0;
    } else if (key === "End") {
        start = value.length;
    } else if (key.length === 1 && !payload.ctrlKey && !payload.altKey && !payload.metaKey) {
        target.value = value.slice(0, start) + key + value.slice(end);
        start += key.length;
    } else {
        return;
    }

    target.setSelectionRange(start, start);
    target.dispatchEvent(new Event("input", { bubbles: true }));
}

window.addEventListener("message", function(event) {
    var data = event.data || {};
    var payload = data.payload || {};
    var wasOpen = app.classList.contains("open");
    if (data.action === "close") {
        setOpen(false);
        return;
    }
    if (data.action === "toast") {
        showToast(payload.message, payload.success);
        return;
    }
    if (data.action === "key") {
        applyDuiKey(payload);
        return;
    }
    if (data.action !== "open") return;
    state.vehicles = payload.vehicles || [];
    state.categories = payload.categories || [];
    state.activeRank = state.categories.length > 0 ? state.categories[0].rank : 0;
    state.page = 1;
    state.search = "";
    state.availableOnly = false;
    state.grade = payload.grade || 0;
    state.roleName = payload.roleName || "Ukjent rolle";
    state.characterName = payload.characterName || "Ukjent karakter";
    state.citizenid = payload.citizenid || "";
    state.balance = payload.balance || 0;
    state.paymentMethod = payload.paymentMethod || "bank";
    state.dealerName = payload.dealerName || "Kjøretøysenter";
    state.isAdmin = payload.isAdmin === true;
    state.access = payload.access || {};
    state.accessRecords = payload.accessRecords || {};
    state.accessCategories = payload.accessCategories || {};
    state.activeRentals = payload.activeRentals || [];
    state.rentalHistory = payload.rentalHistory || [];
    state.isFullAdmin = payload.isFullAdmin === true;
    state.adminDepartments = payload.adminDepartments || {};
    state.departmentGroups = payload.departmentGroups || {};
    state.adminVehicles = payload.adminVehicles || [];
    searchInput.value = "";
    adminTarget.value = "";
    departmentAdminTarget.value = "";
    departmentAccessTarget.value = "";
    vehicleAccessTarget.value = "";
    selectedAdminCitizenid = "";
    selectedDepartmentAdminCitizenid = "";
    selectedDepartmentAccessCitizenid = "";
    selectedVehicleAccessCitizenid = "";
    renderAdminSuggestions([]);
    renderDepartmentAdminSuggestions([]);
    renderDepartmentAccessSuggestions([]);
    renderVehicleAccessSuggestions([]);
    filterButton.classList.remove("active");
    gradeLabel.textContent = state.roleName;
    roleLabel.textContent = state.characterName;
    balanceAmount.textContent = formatMoney(state.balance) + " kr";
    brandTitle.textContent = state.dealerName;
    brandSubtitle.textContent = payload.group && payload.group !== "public" ? "Avdeling: " + payload.group : "Operativ kjøretøyportal";
    navAdmin.style.display = "none";
    if (!wasOpen || !pages[state.pageName] || state.pageName === "admin") {
        switchPage("vehicles");
    } else {
        switchPage(state.pageName);
    }
    renderAll();
    setOpen(true);
});

document.getElementById("navVehicles").innerHTML = icon("car") + "<span>Kjøretøy</span>";
document.getElementById("navRentals").innerHTML = icon("calendar") + "<span>Leie</span>";
document.getElementById("navHistory").innerHTML = icon("clock") + "<span>Historikk</span>";
document.getElementById("navProfile").innerHTML = icon("user") + "<span>Profil</span>";
document.getElementById("navAdmin").innerHTML = icon("shield") + "<span>Admin</span>";
document.getElementById("walletIcon").innerHTML = icon("wallet");
document.getElementById("userIcon").innerHTML = icon("user");
document.getElementById("searchIcon").innerHTML = icon("search");
document.getElementById("adminUsersIcon").innerHTML = icon("user");
document.getElementById("adminShieldIcon").innerHTML = icon("shield");
document.getElementById("adminHistoryIcon").innerHTML = icon("clock");
document.getElementById("adminSearchIcon").innerHTML = icon("search");
filterButton.innerHTML = icon("filter") + "<span>Filter</span>";
document.getElementById("exportButton").innerHTML = icon("download") + "<span>Eksporter</span>";

nuiPost("ready", { dui: window.location.search.indexOf("dui=1") !== -1 });

for (var n = 0; n < navButtons.length; n += 1) {
    navButtons[n].addEventListener("click", function() { switchPage(this.getAttribute("data-page")); });
}

closeButton.addEventListener("click", closeShop);
cancelPurchase.addEventListener("click", cancelConfirm);
confirmPurchase.addEventListener("click", confirmBuy);
searchInput.addEventListener("input", function() { state.search = searchInput.value || ""; state.page = 1; renderVehicles(); });
filterButton.addEventListener("click", function() { state.availableOnly = !state.availableOnly; state.page = 1; filterButton.classList.toggle("active", state.availableOnly); renderVehicles(); });
saveAccessButton.addEventListener("click", function() {
    var boxes = adminAccessList.querySelectorAll("input[type=\"checkbox\"]");
    var categories = {};
    var i;

    for (i = 0; i < boxes.length; i += 1) {
        categories[boxes[i].getAttribute("data-access-key")] = boxes[i].checked;
    }

    nuiPost("saveAccess", { target: selectedAdminCitizenid || adminTarget.value, categories: categories });
});
saveDepartmentAdminButton.addEventListener("click", function() {
    var boxes = departmentAdminList.querySelectorAll("input[type=\"checkbox\"]");
    var departments = {};
    var i;

    for (i = 0; i < boxes.length; i += 1) {
        departments[boxes[i].getAttribute("data-department-admin-key")] = boxes[i].checked;
    }

    nuiPost("saveDepartmentAdmins", { target: selectedDepartmentAdminCitizenid || departmentAdminTarget.value, departments: departments });
});
saveDepartmentAccessButton.addEventListener("click", function() {
    var boxes = departmentAccessList.querySelectorAll("input[type=\"checkbox\"]");
    var departments = {};
    var i;

    for (i = 0; i < boxes.length; i += 1) {
        departments[boxes[i].getAttribute("data-department-access-key")] = boxes[i].checked;
    }

    nuiPost("saveDepartmentAccess", { target: selectedDepartmentAccessCitizenid || departmentAccessTarget.value, departments: departments });
});
saveVehicleAccessButton.addEventListener("click", function() {
    var boxes = vehicleAccessList.querySelectorAll("input[type=\"checkbox\"]");
    var vehicles = {};
    var i;

    for (i = 0; i < boxes.length; i += 1) {
        vehicles[boxes[i].getAttribute("data-vehicle-access-key")] = boxes[i].checked;
    }

    nuiPost("saveVehicleAccess", { target: selectedVehicleAccessCitizenid || vehicleAccessTarget.value, vehicles: vehicles });
});
adminTarget.addEventListener("input", function() {
    var value = adminTarget.value || "";
    selectedAdminCitizenid = "";
    clearTimeout(adminSearchTimer);

    if (value.length < 2) {
        renderAdminSuggestions([]);
        return;
    }

    adminSearchTimer = setTimeout(function() {
        searchAdminPlayers(value);
    }, 180);
});
departmentAdminTarget.addEventListener("input", function() {
    var value = departmentAdminTarget.value || "";
    selectedDepartmentAdminCitizenid = "";
    clearTimeout(departmentAdminSearchTimer);

    if (value.length < 2) {
        renderDepartmentAdminSuggestions([]);
        return;
    }

    departmentAdminSearchTimer = setTimeout(function() {
        searchAdminPlayers(value, renderDepartmentAdminSuggestions);
    }, 180);
});
departmentAccessTarget.addEventListener("input", function() {
    var value = departmentAccessTarget.value || "";
    selectedDepartmentAccessCitizenid = "";
    clearTimeout(departmentAccessSearchTimer);

    if (value.length < 2) {
        renderDepartmentAccessSuggestions([]);
        return;
    }

    departmentAccessSearchTimer = setTimeout(function() {
        searchAdminPlayers(value, renderDepartmentAccessSuggestions);
    }, 180);
});
vehicleAccessTarget.addEventListener("input", function() {
    var value = vehicleAccessTarget.value || "";
    selectedVehicleAccessCitizenid = "";
    clearTimeout(vehicleAccessSearchTimer);

    if (value.length < 2) {
        renderVehicleAccessSuggestions([]);
        return;
    }

    vehicleAccessSearchTimer = setTimeout(function() {
        searchAdminPlayers(value, renderVehicleAccessSuggestions);
    }, 180);
});
adminSearch.addEventListener("input", function() {
    state.adminSearch = adminSearch.value || "";
    renderAdmin();
});
prevPage.addEventListener("click", function() { state.page = Math.max(1, state.page - 1); renderVehicles(); });
nextPage.addEventListener("click", function() { state.page += 1; renderVehicles(); });
document.addEventListener("keydown", function(event) {
    if (!isDui && !app.classList.contains("open")) {
        nuiPost("duiKey", {
            key: event.key,
            ctrlKey: event.ctrlKey,
            altKey: event.altKey,
            metaKey: event.metaKey,
            shiftKey: event.shiftKey
        }).catch(function() {});
        event.preventDefault();
        return;
    }

    if (event.key === "Escape") {
        if (confirmModal.classList.contains("open")) cancelConfirm();
        else if (app.classList.contains("open")) closeShop();
    }
});
