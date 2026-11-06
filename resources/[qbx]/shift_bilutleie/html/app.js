(function () {
    "use strict";
    var RES = "shift_bilutleie";
    var COLS = 3;
    var state = {
        vehicles: [], list: [], maxDays: 7, query: "", index: -1,   // -1 = ingen valgt før piltastene brukes
        selected: null, days: 1, busy: false, payment: "bank",
        balance: { bank: 0, cash: 0 }, rentals: [],
        text: {}, priceFormat: "%s kr"
    };
    var $ = function (id) { return document.getElementById(id); };

    var CAR_ICON = '<svg class="placeholder" viewBox="0 0 24 24"><path d="M19 17h2c.6 0 1-.4 1-1v-3c0-.9-.7-1.7-1.5-1.9L18.4 6c-.3-.6-.9-1-1.6-1H7.2c-.7 0-1.3.4-1.6 1l-2.1 5.1C2.7 11.3 2 12.1 2 13v3c0 .6.4 1 1 1h2"/><circle cx="7" cy="17" r="2"/><circle cx="17" cy="17" r="2"/><path d="M9 17h6"/></svg>';

    function t(key, fallback) { return state.text[key] || fallback; }
    function esc(s) { return String(s == null ? "" : s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
    function money(n) { return state.priceFormat.replace("%s", Number(n || 0).toLocaleString("nb-NO")); }
    function priceTag(v) { return esc(money(v.price)) + "<small>" + esc(t("perDay", "/døgn")) + "</small>"; }
    function image(v) {
        if (!v.image) return CAR_ICON;
        return '<img src="' + esc(v.image) + '" alt="" onerror="this.outerHTML=window.__carIcon">';
    }
    window.__carIcon = CAR_ICON;

    function post(name, body) {
        return fetch("https://" + RES + "/" + name, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(body || {})
        }).then(function (r) { return r.json(); }).catch(function () { return null; });
    }

    function applyText() {
        document.querySelectorAll("[data-text]").forEach(function (el) {
            var value = state.text[el.getAttribute("data-text")];
            if (value) el.textContent = value;
        });
        $("search").placeholder = t("search", "Søk");
    }

    function render() {
        var q = state.query.trim().toLowerCase();
        state.list = state.vehicles.filter(function (v) {
            return !q || v.label.toLowerCase().indexOf(q) !== -1 || v.model.toLowerCase().indexOf(q) !== -1;
        });
        state.index = Math.min(state.index, state.list.length - 1);
        $("grid").innerHTML = state.list.map(function (v, i) {
            return '<article class="card' + (i === state.index ? " selected" : "") + '" data-i="' + i + '">' +
                '<div class="card-head"><strong>' + esc(v.label) + '</strong><span class="tag">' + priceTag(v) + '</span></div>' +
                '<div class="card-image">' + image(v) + '</div>' +
                '<button class="card-foot" type="button" data-i="' + i + '">' + esc(t("rent", "Lei nå")) + '</button>' +
                '</article>';
        }).join("");
        $("status").textContent = state.vehicles.length && !state.list.length ? t("empty", "Ingen kjøretøy passer søket.") : "";
    }

    function select(i) {
        if (!state.list.length) return;
        state.index = Math.max(0, Math.min(state.list.length - 1, i));
        document.querySelectorAll(".card").forEach(function (el) {
            el.classList.toggle("selected", Number(el.getAttribute("data-i")) === state.index);
        });
        var card = document.querySelector(".card.selected");
        if (card) card.scrollIntoView({ block: "nearest" });
    }

    // Kiosk: sier fra til FruitOS når listen (med bildene) er tegnet, så
    // tabletten bytter fra ventebildet rett til ferdig katalog.
    var readySent = false;
    function signalReady() {
        if (readySent) return;
        readySent = true;
        if (window.FruitOS && FruitOS.ready) FruitOS.ready();
    }
    function readyWhenImagesLoaded() {
        if (readySent) return;
        var imgs = Array.prototype.slice.call(document.querySelectorAll("#grid img"));
        var left = imgs.filter(function (img) { return !img.complete; }).length;
        if (!left) { signalReady(); return; }
        var done = function () { if (--left <= 0) signalReady(); };
        imgs.forEach(function (img) {
            if (img.complete) return;
            img.addEventListener("load", done, { once: true });
            img.addEventListener("error", done, { once: true });
        });
        // Trege bilder skal ikke holde igjen hele katalogen.
        setTimeout(signalReady, 700);
    }

    function setData(data) {
        if (!data || data.ok === false) {
            $("status").textContent = (data && data.message) || "Fikk ikke kontakt med utleien.";
            signalReady();
            return;
        }
        state.vehicles = data.vehicles || [];
        state.maxDays = data.maxDays || 7;
        state.text = data.text || {};
        state.priceFormat = data.priceFormat || "%s kr";
        state.balance = data.balance || { bank: 0, cash: 0 };
        state.rentals = data.rentals || [];
        renderMine();
        if (data.brand) $("brand").textContent = data.brand;
        $("brandSub").textContent = data.brandSub || "";
        applyText();
        render();
        readyWhenImagesLoaded();
    }

    // ---------------------------------------------------------------- Mine leiebiler
    function timeLeft(sec) {
        sec = Math.max(0, sec | 0);
        var d = Math.floor(sec / 86400), h = Math.floor(sec % 86400 / 3600), m = Math.floor(sec % 3600 / 60);
        if (d > 0) return d + " d " + h + " t";
        if (h > 0) return h + " t " + m + " min";
        return m + " min";
    }
    var tickTimer = null;
    function renderMine() {
        var r = state.rentals[0];
        var el = $("mine");
        if (!r) { el.hidden = true; el.innerHTML = ""; return; }
        el.hidden = false;
        el.innerHTML = '<span class="label">' + esc(t("myRentals", "Mine leiebiler")) + '</span>' +
            '<span class="what">' + esc(r.label) + ' · ' + esc(r.plate) +
            '<small>' + esc(timeLeft(r.expiresIn)) + ' ' + esc(t("left", "igjen")) + '</small></span>' +
            '<span class="mine-note" id="mineNote"></span>' +
            (r.where === "garage" ? '<span class="mine-where">' + esc(t("inGarage", "I garasjen")) + '</span>'
                : r.where === "impound" ? '<span class="mine-where">' + esc(t("impounded", "Tauet inn")) + '</span>'
                : r.present ? '<button type="button" class="ghost" data-act="locate">' + esc(t("locate", "Vis på kart")) + '</button>'
                : '<button type="button" data-act="retrieve">' + esc(t("fetch", "Hent bilen")) + '</button>');
        // Nedtellingen går lokalt; serveren er fasit.
        clearInterval(tickTimer);
        var started = Date.now(), base = r.expiresIn;
        tickTimer = setInterval(function () {
            var small = el.querySelector(".what small");
            if (small) small.textContent = timeLeft(base - (Date.now() - started) / 1000) + " " + t("left", "igjen");
        }, 30000);
    }

    $("mine").addEventListener("click", function (e) {
        var btn = e.target.closest("[data-act]");
        var r = state.rentals[0];
        if (!btn || !r || state.busy) return;
        state.busy = true;
        post(btn.getAttribute("data-act"), { id: r.id }).then(function (res) {
            state.busy = false;
            var note = $("mineNote");
            if (note) note.textContent = (res && res.message) || "";
            if (res && res.ok && btn.getAttribute("data-act") === "retrieve") post("getData").then(setData);
        });
    });

    // ---------------------------------------------------------------- Leie
    function updateModal() {
        var v = state.selected;
        if (!v) return;
        var rent = v.price * state.days, deposit = v.deposit || 0, total = rent + deposit;
        $("days").textContent = state.days;
        $("rentCost").textContent = money(rent);
        $("depositCost").textContent = money(deposit);
        $("total").textContent = money(total);
        $("balBank").textContent = money(state.balance.bank);
        $("balCash").textContent = money(state.balance.cash);
        document.querySelectorAll("[data-pay]").forEach(function (b) {
            var kind = b.getAttribute("data-pay");
            b.classList.toggle("active", kind === state.payment);
            b.classList.toggle("short", (state.balance[kind] || 0) < total);
        });
        $("dayMinus").disabled = state.days <= 1;
        $("dayPlus").disabled = state.days >= state.maxDays;
    }

    $("pay").addEventListener("click", function (e) {
        var b = e.target.closest("[data-pay]");
        if (!b) return;
        state.payment = b.getAttribute("data-pay");
        updateModal();
    });

    function openModal(v) {
        if (!v) return;
        state.selected = v;
        state.days = 1;
        $("mName").textContent = v.label;
        $("mPrice").innerHTML = priceTag(v);
        $("mImage").innerHTML = image(v);
        $("mMessage").textContent = "";
        $("mMessage").className = "message";
        $("confirm").disabled = false;
        $("modal").hidden = false;
        updateModal();
        if (window.FruitOS) FruitOS.captureEscape(true);
    }

    function closeModal() {
        state.selected = null;
        $("modal").hidden = true;
        if (window.FruitOS) FruitOS.captureEscape(false);
    }

    function confirmRent() {
        var v = state.selected;
        if (!v || state.busy) return;
        state.busy = true;
        $("confirm").disabled = true;
        post("rent", { model: v.model, days: state.days, payment: state.payment }).then(function (res) {
            state.busy = false;
            var ok = res && res.ok;
            $("mMessage").textContent = (res && res.message) || (ok ? "Bilen er klar." : "Noe gikk galt.");
            $("mMessage").className = "message" + (ok ? " ok" : "");
            if (!ok) { $("confirm").disabled = false; return; }
            post("getData").then(setData);
            // Ferdig: gå fra tabletten, så man kan gå til bilen (GPS-en er satt).
            setTimeout(function () { closeModal(); if (window.FruitOS && FruitOS.active) FruitOS.close(); }, 2200);
        });
    }

    // ---------------------------------------------------------------- Input
    $("grid").addEventListener("click", function (e) {
        var card = e.target.closest("[data-i]");
        if (!card) return;
        var i = Number(card.getAttribute("data-i"));
        select(i);
        if (e.target.closest(".card-foot")) openModal(state.list[i]);
    });
    $("search").addEventListener("input", function (e) { state.query = e.target.value; state.index = -1; render(); });
    $("dayMinus").addEventListener("click", function () { state.days = Math.max(1, state.days - 1); updateModal(); });
    $("dayPlus").addEventListener("click", function () { state.days = Math.min(state.maxDays, state.days + 1); updateModal(); });
    $("cancel").addEventListener("click", closeModal);
    $("confirm").addEventListener("click", confirmRent);
    $("modal").addEventListener("click", function (e) { if (e.target === $("modal")) closeModal(); });

    // Piltaster flytter, Enter velger, Esc lukker (Esc uten åpent vindu går fra tabletten).
    document.addEventListener("keydown", function (e) {
        var modalOpen = !$("modal").hidden;
        if (e.key === "Escape") { if (modalOpen) closeModal(); return; }
        if (modalOpen) {
            if (e.key === "ArrowDown") $("dayMinus").click();
            else if (e.key === "ArrowUp") $("dayPlus").click();
            else if (e.key === "ArrowLeft" || e.key === "ArrowRight") { state.payment = state.payment === "bank" ? "cash" : "bank"; updateModal(); }
            else if (e.key === "Enter") confirmRent();
            return;
        }
        if (state.index < 0 && /^Arrow/.test(e.key)) { select(0); return; }
        if (e.key === "ArrowLeft") select(state.index - 1);
        else if (e.key === "ArrowRight") select(state.index + 1);
        else if (e.key === "ArrowUp") select(state.index - COLS);
        else if (e.key === "ArrowDown") select(state.index + COLS);
        else if (e.key === "Enter" && state.index >= 0) openModal(state.list[state.index]);
    });

    // Ø/ø: skriften gir Ø et stort mellomrom etter seg i spillet (FiveM sin
    // nettleser), selv med rettede skriftfiler. Vi tegner derfor O/o med en
    // skråstrek over i stedet, så avstanden blir som for en vanlig O.
    var SKIP = { SCRIPT: 1, STYLE: 1, INPUT: 1, TEXTAREA: 1 };
    function fixOslash(root) {
        var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null);
        var nodes = [], n;
        while ((n = walker.nextNode())) {
            if (/[Øø]/.test(n.nodeValue) && n.parentNode && !SKIP[n.parentNode.nodeName] && !n.parentNode.closest(".nw")) nodes.push(n);
        }
        nodes.forEach(function (node) {
            var upper = getComputedStyle(node.parentNode).textTransform === "uppercase";
            var frag = document.createDocumentFragment();
            node.nodeValue.split(/(\S*[Øø]\S*)/).forEach(function (word) {
                if (!word) return;
                if (!/[Øø]/.test(word)) { frag.appendChild(document.createTextNode(word)); return; }
                // Hele ordet holdes samlet, ellers kan linjen brytes ved Ø-en.
                var wrap = document.createElement("span");
                wrap.className = "nw";
                word.split(/([Øø])/).forEach(function (part) {
                    if (part === "Ø" || part === "ø") {
                        var span = document.createElement("span");
                        span.className = "oslash" + (part === "ø" && !upper ? " lc" : "");
                        span.textContent = part === "Ø" ? "O" : "o";
                        wrap.appendChild(span);
                    } else if (part) wrap.appendChild(document.createTextNode(part));
                });
                frag.appendChild(wrap);
            });
            node.parentNode.replaceChild(frag, node);
        });
    }
    // Bare de delene som faktisk ble endret gås gjennom (ikke hele siden).
    var observer = new MutationObserver(function (records) {
        observer.disconnect();
        var seen = [];
        records.forEach(function (r) {
            var el = r.target.nodeType === 1 ? r.target : r.target.parentNode;
            if (el && el.isConnected && seen.indexOf(el) === -1) seen.push(el);
        });
        seen.forEach(function (el) { fixOslash(el); });
        observer.observe(document.body, { childList: true, subtree: true, characterData: true });
    });
    fixOslash(document.body);
    observer.observe(document.body, { childList: true, subtree: true, characterData: true });

    // Tilskuere får listen fra den som bruker tabletten (SendAppMessage).
    window.addEventListener("message", function (event) {
        var m = event.data || {};
        if (m.action === "data") setData(m.payload);
    });

    if (!(window.FruitOS && FruitOS.mirror)) post("getData").then(setData);
})();
