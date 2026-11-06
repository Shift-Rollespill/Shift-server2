(function () {
    "use strict";
    var RES = "shift_bilforhandler";
    var DOCS = "https://docs.fivem.net/vehicles/";
    var main = document.getElementById("main");
    var S = {
        state: null, page: "order", cart: [], filter: "all", q: "",
        sellKey: null, target: null, nearby: [], tradein: null, scanning: false,
        overview: null, range: "week", slot: 1, pickModel: null, pickColor: null,
        receivedAt: Date.now(), distance: null, confirmCancel: false, busy: false
    };
    var COLORS = [[0, "#0D1116", "Svart"], [111, "#F2F2F2", "Hvit"], [4, "#9DA3A8", "Sølv"], [70, "#1F6FE0", "Blå"], [27, "#C1121F", "Rød"], [53, "#2E8B3E", "Grønn"], [88, "#F5C518", "Gul"], [38, "#F07A1A", "Oransje"], [145, "#6B2FA0", "Lilla"]];
    var DAYS = ["S", "M", "T", "O", "T", "F", "L"];
    var WEEKDAYS = ["søn.", "man.", "tir.", "ons.", "tor.", "fre.", "lør."];

    // ------------------------------------------------------------ Hjelpere
    function esc(v) { return String(v == null ? "" : v).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;"); }
    function num(v) { return String(Math.floor(Number(v) || 0)).replace(/\B(?=(\d{3})+(?!\d))/g, " "); }
    function kr(v) { return num(v) + " kr"; }
    function notify(text, kind) { if (window.FruitOS && FruitOS.notify) FruitOS.notify(text, kind); }
    function call(name, data) {
        return fetch("https://" + RES + "/" + name, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(data || {}) })
            .then(function (r) { return r.json(); }).catch(function () { return null; });
    }
    function when(unix) {
        var d = new Date(unix * 1000), now = new Date();
        var hm = ("0" + d.getHours()).slice(-2) + ":" + ("0" + d.getMinutes()).slice(-2);
        var days = Math.round((new Date(now.getFullYear(), now.getMonth(), now.getDate()) - new Date(d.getFullYear(), d.getMonth(), d.getDate())) / 86400000);
        if (days === 0) return "i dag " + hm;
        if (days === 1) return "i går " + hm;
        return WEEKDAYS[d.getDay()] + " " + hm;
    }
    function initials(name) { return String(name || "?").split(" ").filter(Boolean).slice(0, 2).map(function (p) { return p[0]; }).join("").toUpperCase(); }
    function catLabel(id) {
        var c = (S.state.categories || []).filter(function (x) { return x.id === id; })[0];
        return c ? c.label : id;
    }

    // Bilde: kun fra Vehicle Studio. Uten bilde vises silhuett.
    function img(model, image) {
        if (!image) return window.CAR_SVG;
        return '<img loading="lazy" src="' + esc(image) + '" data-model="' + esc(model) + '" alt="">';
    }
    document.addEventListener("error", function (e) {
        var el = e.target;
        if (!el || el.tagName !== "IMG" || !el.hasAttribute("data-model")) return;
        var next = el.getAttribute("data-next");
        if (next) { el.removeAttribute("data-next"); el.src = next; return; }
        var model = el.getAttribute("data-model");
        el.outerHTML = window.CAR_SVG;
        call("imageMissing", { model: model });
    }, true);

    function arc(size, value, color, start, sweep, width) {
        // SVG-bue (value 0–100). start/sweep i grader, 0 = klokka 12.
        var r = (size - width) / 2, c = size / 2;
        function pt(a) { var rad = (a - 90) * Math.PI / 180; return [c + r * Math.cos(rad), c + r * Math.sin(rad)]; }
        function path(from, to) {
            var a = pt(from), b = pt(to), large = to - from > 180 ? 1 : 0;
            return "M" + a[0].toFixed(2) + " " + a[1].toFixed(2) + " A" + r + " " + r + " 0 " + large + " 1 " + b[0].toFixed(2) + " " + b[1].toFixed(2);
        }
        var end = start + sweep * Math.max(0.001, Math.min(1, value / 100));
        return '<svg width="' + size + '" height="' + size + '" viewBox="0 0 ' + size + " " + size + '">' +
            '<path d="' + path(start, start + sweep) + '" fill="none" stroke="rgba(255,255,255,.08)" stroke-width="' + width + '" stroke-linecap="round"/>' +
            '<path d="' + path(start, end) + '" fill="none" stroke="' + color + '" stroke-width="' + width + '" stroke-linecap="round"/></svg>';
    }

    function stockCount(model) {
        var n = 0;
        (S.state.stock || []).forEach(function (s) { if (!s.used && s.model === model) n = s.count; });
        return n;
    }
    function cartCounts() {
        var m = {};
        S.cart.forEach(function (x) { m[x] = (m[x] || 0) + 1; });
        return m;
    }
    function vehicle(model) {
        return (S.state.catalogue || []).filter(function (v) { return v.model === model; })[0];
    }

    // ------------------------------------------------------------ Topp
    function head(title, sub, right) {
        return '<header class="head"><div class="titles"><h1>' + esc(title) + '</h1><p>' + esc(sub) + "</p></div>" + (right || "") + "</header>";
    }
    function pills() {
        return '<span class="pill">' + icon("wallet", 14) + "Firmakonto <b>" + kr(S.state.balance) + "</b></span>" +
            '<span class="pill">' + icon("warehouse", 14) + "Lager <b>" + num(S.state.stockTotal) + "</b></span>";
    }

    // ------------------------------------------------------------ Bestill
    function filteredCatalogue() {
        var q = S.q.trim().toLowerCase();
        return (S.state.catalogue || []).filter(function (v) {
            if (S.filter !== "all" && v.category !== S.filter) return false;
            return !q || (v.name + " " + (v.brand || "")).toLowerCase().indexOf(q) !== -1;
        });
    }
    function gridHtml() {
        var counts = cartCounts();
        var list = filteredCatalogue();
        if (!list.length) return '<div class="empty">Ingen biler passer søket.</div>';
        return list.map(function (v) {
            var inCart = counts[v.model] || 0, stock = stockCount(v.model);
            return '<div class="vcard' + (inCart ? " sel" : "") + '" data-card="' + esc(v.model) + '">' +
                '<div class="shot">' + img(v.model, v.image) + '<span class="badge' + (stock ? "" : " out") + '">' + (stock ? stock + " på lager" : "Tomt") + "</span></div>" +
                '<div class="info"><div><b>' + esc(v.name) + "</b><small>" + esc((v.brand ? v.brand + " · " : "") + catLabel(v.category)) + '</small><span class="price">' + kr(v.import) + "</span></div>" +
                addButton(v.model, inCart) +
                '</div><div class="foot"><small>Innkjøp</small><span class="price-tag">' + kr(v.import) + "</span></div></div>";
        }).join("");
    }
    function addButton(model, inCart) {
        return inCart ? '<button class="round on" data-act="add" data-model="' + esc(model) + '">' + icon("check", 13, 2.5) + inCart + "</button>"
            : '<button class="round" data-act="add" data-model="' + esc(model) + '">' + icon("plus", 15, 2.2) + "</button>";
    }
    // Oppdaterer bare kortene som endret seg (ikke hele rutenettet med ~400 bilder).
    function refreshCards(models) {
        var counts = cartCounts();
        models.forEach(function (m) {
            var card = document.querySelector('[data-card="' + (window.CSS && CSS.escape ? CSS.escape(m) : m) + '"]');
            if (!card) return;
            var inCart = counts[m] || 0;
            card.classList.toggle("sel", inCart > 0);
            var btn = card.querySelector(".round");
            if (btn) btn.outerHTML = addButton(m, inCart);
        });
    }
    // Søk: skjuler/viser kortene som allerede finnes, så bildene ikke lastes på nytt.
    function applySearch() {
        var grid = document.getElementById("grid");
        if (!grid) return;
        if (!grid.querySelector("[data-card]")) { grid.innerHTML = gridHtml(); return; }
        var show = {};
        filteredCatalogue().forEach(function (v) { show[v.model] = true; });
        var any = false;
        grid.querySelectorAll("[data-card]").forEach(function (card) {
            var on = !!show[card.getAttribute("data-card")];
            card.hidden = !on;
            if (on) any = true;
        });
        var empty = grid.querySelector(".empty");
        if (!any && !empty) grid.insertAdjacentHTML("beforeend", '<div class="empty">Ingen biler passer søket.</div>');
        else if (any && empty) empty.remove();
    }
    function planHtml() {
        var slots = "";
        for (var d = 0; d < 2; d++) {
            slots += '<span class="label">' + (d === 0 ? "Øvre dekk" : "Nedre dekk") + '</span><div class="slots">';
            for (var i = 0; i < 3; i++) {
                var m = S.cart[d * 3 + i];
                var v = m && vehicle(m);
                slots += m ? '<div class="slot full">' + img(m, v && v.image) + "</div>" : '<div class="slot">' + icon("plus", 14) + "</div>";
            }
            slots += "</div>";
        }
        var counts = cartCounts(), total = 0, lines = "";
        Object.keys(counts).forEach(function (m) {
            var v = vehicle(m); if (!v) return;
            total += v.import * counts[m];
            lines += '<div class="cart-row"><div class="shot thumb">' + img(m, v.image) + "</div><div><b>" + esc(v.name) + "</b><small>" + kr(v.import * counts[m]) + "</small></div>" +
                '<div class="stepper"><button data-act="minus" data-model="' + esc(m) + '">' + icon("minus", 12) + "</button><b>" + counts[m] + '</b><button data-act="add" data-model="' + esc(m) + '">' + icon("plus", 12) + "</button></div></div>";
        });
        var after = S.state.balance - total;
        var disabled = !S.cart.length || after < 0 || S.busy;
        return '<h2 style="display:flex">Lasteplan<span class="num" style="margin-left:auto;font-size:15px;color:var(--acc-soft)">' + S.cart.length + '<span style="color:var(--dim);font-weight:500"> / ' + S.state.rules.maxCars + "</span></span></h2>" +
            '<div class="deck">' + slots + "</div>" +
            '<div class="cart scroll" style="max-height:132px">' + (lines || '<span class="muted">Legg til biler fra katalogen.</span>') + "</div>" +
            '<div class="note">' + icon("pin", 14) + "Hentes ved havna · " + S.state.rules.minutes + " min frist</div>" +
            '<div class="spacer"></div>' +
            '<div class="total"><div><small>Totalt innkjøp</small><span class="num">' + kr(total) + '</span></div><div class="right"><small>Saldo etter</small><br><span style="' + (after < 0 ? "color:var(--bad)" : "") + '">' + kr(after) + "</span></div></div>" +
            '<button class="btn primary" data-act="order"' + (disabled ? " disabled" : "") + ">" + (after < 0 ? "Ikke nok penger på firmakontoen" : "Bestill og start oppdrag " + icon("arrow", 15)) + "</button>";
    }
    function orderPage() {
        if (S.state.order) return missionPage();
        var cats = S.state.categories || [], counts = {}, total = 0;
        (S.state.catalogue || []).forEach(function (v) { counts[v.category] = (counts[v.category] || 0) + 1; total++; });
        var chips = '<button class="chip' + (S.filter === "all" ? " active" : "") + '" data-act="filter" data-id="all">Alle <small>' + total + "</small></button>" +
            cats.map(function (c) { return '<button class="chip' + (S.filter === c.id ? " active" : "") + '" data-act="filter" data-id="' + c.id + '">' + esc(c.label) + " <small>" + (counts[c.id] || 0) + "</small></button>"; }).join("");
        return head("Bestill kjøretøy", "Fyll hengeren med opptil " + S.state.rules.maxCars + " biler. Betales fra firmakontoen.",
            pills() + '<label class="search">' + icon("search", 14) + '<input id="q" placeholder="Søk modell eller merke" value="' + esc(S.q) + '"></label>') +
            '<div class="chips">' + chips + "</div>" +
            '<div class="row"><div class="grid scroll" id="grid">' + gridHtml() + '</div><div class="card panel" id="plan">' + planHtml() + "</div></div>";
    }

    // ------------------------------------------------------------ Importoppdrag
    var STEPS = [["truck", "Hent lastebilen", ""], ["pickup", "Kjør til havna", ""], ["hitch", "Koble på hengeren", ""], ["return", "Lever på lager", ""]];
    function stageIndex(o) {
        if (o.stage === "unload") return 4;
        return ["truck", "pickup", "hitch", "return"].indexOf(o.stage);
    }
    function secondsLeft() {
        var o = S.state.order; if (!o) return 0;
        return Math.max(0, Math.floor(o.secondsLeft - (Date.now() - S.receivedAt) / 1000));
    }
    function clock(s) { return Math.floor(s / 60) + ":" + ("0" + (s % 60)).slice(-2); }
    // Midtfeltet i importoppdraget: neste steg stort, og en reiselinje
    // PDM -> havna -> PDM med lastebilen på (ut fra avstanden til neste mål).
    var NEXT = {
        truck: ["truck", "Hent lastebilen", "Lastebilen står i bakgården bak butikken."],
        pickup: ["pin", "Kjør til havna", "Hengeren med bilene står klar på Elysian Island."],
        hitch: ["truck", "Koble på hengeren", "Rygg lastebilen inn under hengeren."],
        "return": ["nav", "Kjør tilbake", "Kjør inn i den blå sirkelen bak butikken og trykk E."],
        unload: ["car", "Kjør bilene av", "Bruk «Kjør av bil» på hengeren."],
        store: ["warehouse", "Inn i butikken", "Kjør hver bil inn i den blå sirkelen i butikken."]
    };
    function journeyPos(o) {
        // 0 = butikken, 0.5 = havna, 1 = tilbake ved butikken.
        var w = S.where, leg = null;
        if (w && w.shop && w.pickup) leg = Math.hypot(w.shop.x - w.pickup.x, w.shop.y - w.pickup.y);
        var part = leg && S.distance != null ? Math.max(0, Math.min(1, 1 - S.distance / leg)) : 0;
        if (o.stage === "truck") return 0;
        if (o.stage === "pickup") return 0.5 * part;
        if (o.stage === "hitch") return 0.5;
        if (o.stage === "return") return 0.5 + 0.5 * part;
        return 1;
    }
    function distText() {
        if (S.distance == null) return "…";
        return S.distance >= 1000 ? (S.distance / 1000).toFixed(1).replace(".", ",") + " km" : Math.round(S.distance) + " m";
    }
    function mapSvg() {
        var o = S.state.order;
        var stage = o.stage === "unload" && o.cargo === 0 ? "store" : o.stage;
        var n = NEXT[stage] || NEXT.truck;
        var pos = journeyPos(o);
        var showDist = stage === "truck" || stage === "pickup" || stage === "return";
        var short = esc(S.state.short.toUpperCase());
        return '<div class="journey">' +
            '<div class="jx-now"><div class="jx-icon">' + icon(n[0], 34) + '</div><div><small>Neste steg</small><h2>' + esc(n[1]) + '</h2><p>' + esc(n[2]) + "</p></div></div>" +
            (showDist ? '<div class="jx-dist"><span class="num" id="jdist">' + distText() + "</span><small>igjen</small></div>" : "") +
            '<div class="jx-track"><div class="jx-line"><i id="jfill" style="width:' + (pos * 100) + '%"></i></div>' +
            '<div class="jx-stop" style="left:0"><b class="' + (pos > 0 ? "done" : "on") + '"></b><span>' + short + "</span></div>" +
            '<div class="jx-stop" style="left:50%"><b class="' + (pos >= 0.5 ? "done" : pos > 0 ? "on" : "") + '"></b><span>HAVNA</span></div>' +
            '<div class="jx-stop" style="left:100%"><b class="' + (pos >= 1 ? "done" : pos > 0.5 ? "on" : "") + '"></b><span>' + short + "</span></div>" +
            '<div class="jx-truck" id="jtruck" style="left:' + (pos * 100) + '%">' + icon("truck", 22) + "</div></div>" +
            "</div>";
    }
    // Oppdaterer avstand og lastebilen på linja uten å tegne siden på nytt.
    function placeMap() {
        var o = S.state.order; if (!o) return;
        var pos = journeyPos(o);
        var d = main.querySelector("#jdist"); if (d) d.textContent = distText();
        var f = main.querySelector("#jfill"); if (f) f.style.width = pos * 100 + "%";
        var t = main.querySelector("#jtruck"); if (t) t.style.left = pos * 100 + "%";
    }
    function missionPage() {
        var o = S.state.order, idx = stageIndex(o);
        var steps = STEPS.map(function (s, i) {
            var st = i < idx ? "done" : i === idx ? "now" : "todo";
            return '<div class="step ' + st + '"><i>' + (st === "done" ? icon("check", 12, 3) : "") + "</i><div><b>" + s[1] + "</b>" + (s[0] === "unload" && st !== "todo" ? "<small>" + o.unloaded + " av " + o.models.length + " lastet av</small>" : s[0] === "store" && st !== "todo" ? "<small>" + o.stored + " av " + o.unloaded + " på lager</small>" : "") + "</div></div>";
        }).join("");
        var cargo = o.models.map(function (m, i) {
            var atHarbor = o.stage === "truck" || o.stage === "pickup" || o.stage === "hitch";
            var off = !atHarbor && i < o.unloaded;
            var status = atHarbor ? "ved havna" : off ? "kjørt av" : "på hengeren";
            return '<div class="cargo-row"><div class="shot thumb">' + img(m.model, m.image) + "</div>" + esc(m.name) + '<span class="' + (off ? "ok" : "") + '">' + status + "</span></div>";
        }).join("");
        var gpsTo = { truck: "", pickup: "pickup", hitch: "", "return": "delivery", unload: "store" }[o.stage];
        var s = secondsLeft();
        return head("Importoppdrag", "#" + o.id + " · " + o.models.length + " biler · " + kr(o.cost) + " · bestilt av " + o.owner, "") +
            '<div class="mission">' + mapSvg() +
            '<div class="float route"><span class="label">Steg</span><div class="steps">' + steps + "</div></div>" +
            '<div class="float cargo"><div class="hd"><b>Lasset</b><span>' + (o.stage === "unload" ? o.unloaded + " / " + o.models.length + " kjørt av" : o.models.length + " biler") + "</span></div>" + cargo +
            '<div class="divider"></div><div class="gauges"><div class="gauge"><div class="g">' + arc(58, o.truckHealth, o.truckHealth > 40 ? "var(--ok)" : "var(--bad)", 225, 270, 6) + "<b>" + o.truckHealth + '%</b></div><small>Lastebil</small></div>' +
            '<div class="gauge"><div class="g">' + arc(58, o.trailerHealth, o.trailerHealth > 40 ? "var(--ok)" : "var(--bad)", 225, 270, 6) + "<b>" + o.trailerHealth + "%</b></div><small>Henger</small></div></div></div>" +
            '<div class="float actions"><div class="g" style="width:52px;height:52px" data-ring>' + arc(52, s / (S.state.rules.minutes * 60) * 100, "var(--warn)", 0, 360, 5) + '</div><div class="clock"><small>TID IGJEN</small><span class="num" data-countdown>' + clock(s) + "</span></div>" +
            '<button class="btn danger" data-act="cancel">' + icon("x", 14) + (S.confirmCancel ? "Trykk igjen" : "Avbryt") + "</button></div>" +
            '<div class="float warnchip">Forlatt i 2 min eller ødelagt = lasset er tapt</div>' +
            "</div>";
    }

    // ------------------------------------------------------------ Lager
    function stockPage() {
        var list = S.state.stock || [];
        var nNew = 0, nUsed = 0;
        list.forEach(function (s) { if (s.used) nUsed++; else nNew += s.count; });
        var rows = list.map(function (s) {
            return '<div class="trow"><div class="car"><div class="shot thumb">' + img(s.model, s.image) + "</div><div><b>" + esc(s.name) + "</b><small>" + esc((s.brand ? s.brand + " · " : "") + catLabel(s.category) + (s.used && s.plate ? " · " + s.plate : "")) + "</small></div></div>" +
                "<div>" + (s.used ? '<span class="tag used">Brukt · ' + Math.round(((s.engine || 0) + (s.body || 0)) / 2) + " %</span>" : '<span class="tag">Ny</span>') + "</div>" +
                "<div>" + s.count + '</div><div class="right num">' + kr(s.price) + "</div></div>";
        }).join("");
        return head("Lager", "Alt som står klart for salg. Nye biler kommer inn med import, brukte med innbytte.", pills()) +
            '<div class="stat-row"><div class="card stat"><small>Biler på lager</small><span class="num">' + num(S.state.stockTotal) + '</span></div><div class="card stat"><small>Nye</small><span class="num">' + nNew +
            '</span></div><div class="card stat"><small>Brukte</small><span class="num">' + nUsed + '</span></div><div class="card stat"><small>Lagerverdi (utsalg)</small><span class="num">' + kr(S.state.stockValue) + "</span></div></div>" +
            '<div class="card table"><div class="thead"><span>KJØRETØY</span><span>TYPE</span><span>ANTALL</span><span class="right">PRIS</span></div><div class="scroll">' +
            (rows || '<div class="center-msg" style="padding:60px 0"><b>Lageret er tomt</b>Bestill biler under «Bestill».</div>') + "</div></div>";
    }

    // ------------------------------------------------------------ Salg
    function selectedStock() {
        var list = S.state.stock || [];
        var s = list.filter(function (x) { return x.key === S.sellKey; })[0];
        if (!s && list.length) { s = list[0]; S.sellKey = s.key; }
        return s;
    }
    function customersHtml() {
        if (!S.nearby.length) return '<div class="hint">Ingen kunder i nærheten. Kunden må stå ved deg i butikken.</div>';
        if (!S.nearby.some(function (c) { return c.id === S.target; })) S.target = S.nearby[0].id;
        return S.nearby.map(function (c) {
            var sel = c.id === S.target;
            return '<button class="customer' + (sel ? " sel" : "") + '" data-act="target" data-id="' + c.id + '"><span class="av">#' + c.id + "</span><div><b>Kunde</b><small>" + String(c.distance).replace(".", ",") + " m unna</small></div>" + (sel ? '<span class="ck">' + icon("check", 11, 3) + "</span>" : "") + "</button>";
        }).join("");
    }
    function sellPage() {
        var s = selectedStock();
        if (!s) return head("Selg kjøretøy", "Velg bil fra lageret og en kunde i butikken. Fast katalogpris.", pills()) +
            '<div class="center-msg"><b>Lageret er tomt</b>Bestill biler først, eller kjøp inn brukte biler under «Innbytte».</div>';
        var v = vehicle(s.model) || {};
        var commission = Math.floor(s.price * S.state.rules.commission / 100);
        // Bla mellom bilene på lageret med pilene på bildet.
        var list = S.state.stock || [], at = 0;
        list.forEach(function (x, i) { if (x.key === s.key) at = i; });
        var pager = list.length > 1 ? '<div class="pager"><button data-act="sellStep" data-id="-1">' + icon("arrow", 18, 2.4) + '</button><span>' + (at + 1) + " / " + list.length + '</span><button data-act="sellStep" data-id="1">' + icon("arrow", 18, 2.4) + "</button></div>" : "";
        return head("Selg kjøretøy", "Velg bil fra lageret og en kunde i butikken. Fast katalogpris.", '<span class="pill">' + icon("warehouse", 14) + "Lager <b>" + num(S.state.stockTotal) + "</b></span>") +
            '<div class="row"><div style="flex:1;display:flex;flex-direction:column;gap:12px;min-width:0">' +
            '<div class="hero"><div class="txt"><span class="kicker">' + esc((s.brand || "") + " · " + catLabel(s.category)) + "</span><h3>" + esc(s.name) + '</h3><span class="price">' + kr(s.price) + '</span><div class="tags">' +
            (s.used ? '<span class="warn">Brukt · ' + Math.round(((s.engine || 0) + (s.body || 0)) / 2) + " %</span>" : '<span class="ok">Ny</span>') + "<span>" + s.count + " på lager</span>" + (v.class ? "<span>Klasse " + esc(v.class) + "</span>" : "") + (v.seats ? "<span>" + v.seats + " seter</span>" : "") +
            '</div></div><div class="pic">' + img(s.model, s.image) + "</div>" + pager + "</div></div>" +
            '<div class="card panel"><h2>Kunde i nærheten</h2><div id="customers" style="display:flex;flex-direction:column;gap:6px">' + customersHtml() + "</div>" +
            '<div class="facts"><div>Pris<b>' + kr(s.price) + "</b></div><div>Din provisjon · " + S.state.rules.commission + ' %<b class="ok">+' + kr(commission) + "</b></div><div>Betaling<b>Kunden velger</b></div></div>" +
            '<div class="spacer"></div>' +
            '<button class="btn primary" data-act="sell"' + (S.busy ? " disabled" : "") + ">" + icon("handshake", 16) + "Send tilbud til kunden</button>" +
            '<button class="btn ghost" data-act="testDrive"' + (S.busy ? " disabled" : "") + ">" + icon("wheel", 16) + "Prøvekjøring · " + S.state.rules.testDrive + " s</button></div></div>";
    }

    // ------------------------------------------------------------ Innbytte
    function tradeinPage() {
        var t = S.tradein;
        var right = '<button class="pill" data-act="scan">' + icon("refresh", 14) + "Søk på nytt</button>";
        if (S.scanning && !t) return head("Innbytte", "Kjøp brukte biler fra kunder.", right) + '<div class="center-msg"><b>Ser etter bil …</b></div>';
        if (!t || !t.found) return head("Innbytte", "Kjøp brukte biler fra kunder. Tilbudet regnes ut fra nypris og skade.", right) +
            '<div class="center-msg">' + icon("car", 34, 1.6) + "<b>Ingen bil i innbyttesonen</b>Kunden kjører bilen inn i innbyttesonen og står ved den. Trykk så «Søk på nytt».</div>";
        var cond = Math.round((t.engine + t.body) / 2);
        var ownerChip = t.ownerNear ? '<span class="pill owner">' + icon("user", 14) + "Eier: kunde #" + t.owner + " · står ved bilen</span>"
            : '<span class="pill owner" style="color:var(--warn)">' + icon("user", 14) + (t.owner ? "Eieren må stå ved bilen" : "Eieren er ikke på") + "</span>";
        var gauge = function (label, v, sub) {
            return '<div class="card"><div class="g" style="position:relative;width:58px;height:58px">' + arc(58, v, v >= 70 ? "var(--ok)" : "var(--acc)", 225, 270, 6) + '<b style="position:absolute;left:0;right:0;top:20px;text-align:center;font-family:var(--num);font-size:14px">' + v + "%</b></div><div><b>" + label + "</b><small>" + sub + "</small></div></div>";
        };
        var deduction = t.max - t.offer;
        return head("Innbytte", "Kjøp brukte biler fra kunder. Tilbudet regnes ut fra nypris og skade.", '<span class="pill status" style="background:rgba(61,214,140,.12);color:var(--ok)">Bil funnet i innbyttesonen</span>' + right) +
            '<div class="row"><div style="flex:1;display:flex;flex-direction:column;gap:12px;min-width:0">' +
            '<div class="hero"><div class="txt"><span class="kicker">' + esc((t.brand || "") + " · " + catLabel(t.category)) + "</span><h3>" + esc(t.name) + '</h3><span class="plate">' + esc(t.plate) + "</span></div>" + ownerChip +
            '<div class="pic">' + img(t.model, t.image) + "</div></div>" +
            '<div class="cond">' + gauge("Motor", t.engine, t.engine >= 70 ? "God stand" : "Slitt") + gauge("Karosseri", t.body, t.body >= 70 ? "Pen" : "Bulker og riper") + "</div></div>" +
            '<div style="width:300px;flex:none;display:flex;flex-direction:column">' +
            '<div class="receipt"><h4>INNBYTTETILBUD</h4><div class="sub">' + esc(S.state.label) + '</div><div class="dash"></div>' +
            '<div class="ln"><span>Nypris</span><span>' + num(t.base) + '</span></div><div class="ln"><span>Maks ' + Math.round(t.max / t.base * 100) + ' %</span><span>' + num(t.max) + "</span></div>" +
            '<div class="ln neg"><span>Skadetrekk ' + (100 - cond) + " %</span><span>−" + num(deduction) + '</span></div><div class="dash"></div>' +
            '<div class="ln total"><span>TILBUD</span><span>' + kr(t.offer) + '</span></div><div class="dash"></div><div class="foot">Legges på lager som «brukt».</div></div><div class="zig"></div>' +
            '<div class="spacer"></div><div class="facts" style="margin:10px 0"><div>Firmakonto etter<b>' + kr(t.balance - t.offer) + "</b></div></div>" +
            '<div style="display:flex;gap:10px"><button class="btn ghost" style="padding:0 16px" data-act="scan">Avvis</button><button class="btn primary" style="flex:1" data-act="offerTradeIn"' + (!t.ownerNear || S.busy || t.balance < t.offer ? " disabled" : "") + ">" + icon("swap", 15) + "Send tilbud</button></div></div></div>";
    }

    // ------------------------------------------------------------ Showroom
    function showroomPage() {
        var slots = S.state.showroom || [];
        var slot = slots[S.slot - 1] || slots[0];
        if (!slot) return head("Showroom", "Ingen utstillingsplasser er satt opp.", "");
        if (S.pickModel == null) S.pickModel = slot.model;
        if (S.pickColor == null) S.pickColor = slot.color;
        var rotates = slot.rotates;
        var cards = slots.map(function (s) {
            return '<button class="plate-card' + (s.slot === slot.slot ? " sel" : "") + '" data-act="slot" data-id="' + s.slot + '"><span class="no">' + s.slot + '</span><span class="nm"><b>' + esc(s.name) + "</b><small>" + (s.rotates ? "Dreieskive" : "Utstilling") + '</small></span><span class="ring"></span><span class="pic">' + img(s.model, s.image) + "</span></button>";
        }).join("");
        var models = {};
        (S.state.stock || []).forEach(function (x) {
            var m = models[x.model] || (models[x.model] = { model: x.model, name: x.name, image: x.image, count: 0 });
            m.count += x.count;
        });
        var picks = Object.keys(models).map(function (k) {
            var m = models[k], sel = m.model === S.pickModel;
            return '<button class="pick' + (sel ? " sel" : "") + '" data-act="pick" data-model="' + esc(m.model) + '"><div class="shot thumb">' + img(m.model, m.image) + "</div><div><b>" + esc(m.name) + "</b><small>" + m.count + " på lager</small></div>" + (sel ? icon("check", 15, 2.5) : "") + "</button>";
        }).join("");
        var swatches = COLORS.map(function (c) { return '<button class="swatch' + (c[0] === S.pickColor ? " on" : "") + '" style="background:' + c[1] + '" title="' + c[2] + '" data-act="color" data-id="' + c[0] + '"></button>'; }).join("");
        var changed = S.pickModel !== slot.model || S.pickColor !== slot.color;
        return head("Showroom", "Velg bilene som står utstilt. Katalogskjermene står ved siden av.", '<span class="pill">' + icon("monitor", 14) + "Bare til visning</span>") +
            '<div class="row"><div class="plates">' + cards + "</div>" +
            '<div class="card panel"><h2 style="display:flex;align-items:center;gap:10px"><span class="no" style="width:28px;height:28px;border-radius:9px;background:var(--acc);color:var(--acc-ink);display:flex;align-items:center;justify-content:center;font:700 13px Inter">' + slot.slot + "</span>" + (rotates ? "Dreieskive " : "Plass ") + slot.slot + "</h2>" +
            '<span class="label">Velg fra lageret</span><div class="scroll" style="display:flex;flex-direction:column;gap:6px;max-height:210px">' + (picks || '<span class="muted">Ingen biler på lager.</span>') + "</div>" +
            '<span class="label">Farge</span><div class="swatches">' + swatches + "</div>" +
            '<div class="spacer"></div><div class="hint">Utstillingsbilen trekkes ikke fra lageret.</div>' +
            '<button class="btn primary" data-act="setShowroom"' + (!changed || S.busy || !models[S.pickModel] ? " disabled" : "") + ">" + icon("swap", 15) + "Sett på " + (rotates ? "skive " : "plass ") + slot.slot + "</button></div></div>";
    }

    // ------------------------------------------------------------ Oversikt
    function overviewPage() {
        var seg = '<div class="seg">' + [["day", "I dag"], ["week", "Uke"], ["month", "Måned"]].map(function (r) { return '<button class="' + (S.range === r[0] ? "on" : "") + '" data-act="range" data-id="' + r[0] + '">' + r[1] + "</button>"; }).join("") + "</div>";
        var o = S.overview;
        var top = head("Oversikt", "Salg, provisjon og bestillinger. Ansatte og lønn ligger i Sjefsmeny-appen.", seg);
        if (!o) return top + '<div class="center-msg"><b>Laster …</b></div>';
        if (!o.ok) return top + '<div class="center-msg"><b>Bare for sjefer</b></div>';
        var delta = o.previous > 0 ? Math.round((o.revenue - o.previous) / o.previous * 100) : null;
        var label = { day: "i dag", week: "denne uka", month: "denne måneden" }[S.range];
        var max = Math.max.apply(null, o.perDay.map(function (d) { return d.count; }).concat([1]));
        var bars = o.perDay.map(function (d, i) {
            return '<div class="col' + (i === o.perDay.length - 1 ? " today" : "") + '"><b>' + d.count + '</b><i style="height:' + Math.max(6, d.count / max * 100) + 'px"></i>' + DAYS[d.day] + "</div>";
        }).join("");
        var goalPct = Math.min(100, Math.round(o.goal.sold / Math.max(1, o.goal.target) * 100));
        var daysLeft = 7 - (o.goal.dayOfWeek || 7);
        var colors = ["var(--acc)", "#A78BFA", "var(--ok)", "var(--warn)"];
        var maxSold = o.sellers.length ? o.sellers[0].sold : 1;
        var sellers = o.sellers.map(function (s, i) {
            return '<div class="seller"><span class="av" style="background:rgba(255,255,255,.07);color:' + colors[i % 4] + '">' + initials(s.name) + '</span><div><div class="top">' + esc(s.name || "Ukjent") + "<span>" + s.sold + ' solgt</span></div><div class="bar"><i style="width:' + (s.sold / maxSold * 100) + "%;background:" + colors[i % 4] + '"></i></div><small>provisjon ' + kr(s.commission) + "</small></div></div>";
        }).join("") || '<span class="muted">Ingen salg i perioden.</span>';
        var recent = o.recent.map(function (r) {
            var trade = r.kind === "tradein";
            return '<div class="line"><div class="shot thumb">' + img(r.model, r.image) + "</div><div><b>" + esc(r.name) + (trade ? " (innbytte)" : r.kind === "sale_used" ? " (brukt)" : "") + "</b><small>" + esc((r.seller_name || "—").split(" ")[0]) + " · " + when(r.at) + '</small></div><span class="amt' + (trade ? " neg" : "") + '">' + (trade ? "−" : "") + num(r.price) + "</span></div>";
        }).join("") || '<span class="muted">Ingen salg ennå.</span>';
        var orders = o.orders.map(function (x) {
            var stack = x.models.map(function (m, i) { return '<span style="left:' + i * 18 + 'px">' + img(m.model, m.image) + "</span>"; }).join("");
            return '<div class="olog"><div class="stack" style="width:' + (18 + x.models.length * 18) + 'px">' + stack + "</div><div><b>" + esc(x.name) + "</b><small>" + x.count + " biler · " + when(x.at) + '</small></div><span class="amt">' + kr(x.cost) + "</span></div>";
        }).join("") || '<span class="muted">Ingen bestillinger ennå.</span>';
        return top +
            '<div class="band"><div class="rev"><small>Omsetning ' + label + '</small><span class="num">' + kr(o.revenue) + "</span>" +
            '<div class="delta">' + (delta == null ? "" : "<b" + (delta < 0 ? ' class="neg"' : "") + ">" + (delta < 0 ? "↓ " : "↑ ") + Math.abs(delta) + " %</b>mot forrige periode") + "</div>" +
            '<div class="kpis"><div><span class="num">' + o.sold + '</span><small>solgte biler</small></div><div><span class="num">' + kr(o.commission) + '</span><small>provisjon</small></div><div><span class="num">' + o.tradeins + "</span><small>innbytter</small></div></div></div>" +
            '<div class="bars"><small>Salg per dag</small><div class="cols">' + bars + "</div></div>" +
            '<div class="goal"><div class="semi">' + arc(150, goalPct, "var(--acc)", 270, 180, 14) + "<b>" + goalPct + " %</b></div><strong>Ukemål: " + o.goal.target + " biler</strong><small>" + Math.max(0, o.goal.target - o.goal.sold) + " igjen · " + daysLeft + " dager</small></div></div>" +
            '<div class="cols3"><div class="card"><h2>Toppselgere</h2>' + sellers + '</div><div class="card"><h2>Siste salg</h2>' + recent + '</div><div class="card"><h2>Bestillingslogg</h2>' + orders + "</div></div>";
    }

    // ------------------------------------------------------------ Tegning
    var PAGES = { order: orderPage, stock: stockPage, sell: sellPage, tradein: tradeinPage, showroom: showroomPage, overview: overviewPage };
    function render() {
        if (!S.state) return;
        if (S.page === "overview" && !S.state.me.isBoss) S.page = "order";
        document.querySelectorAll("#nav button").forEach(function (b) {
            b.classList.toggle("active", b.getAttribute("data-page") === S.page);
            if (b.hasAttribute("data-boss")) b.hidden = !S.state.me.isBoss;
        });
        var q = document.getElementById("q"), focused = q && document.activeElement === q, caret = q && q.selectionStart;
        main.innerHTML = PAGES[S.page]();
        if (focused) { var nq = document.getElementById("q"); if (nq) { nq.focus(); nq.setSelectionRange(caret, caret); } }
        placeMap();
    }
    function renderPart(id, html) { var el = document.getElementById(id); if (el) el.innerHTML = html; }
    function applyBrand() {
        document.documentElement.setAttribute("data-brand", S.state.brand === "r68" ? "r68" : "pdm");
        document.getElementById("logo").src = S.state.brand === "r68" ? "../img/logo_r68.png" : "../img/logo_pdm.png";
        var av = document.getElementById("avatar");
        av.textContent = initials(S.state.me.name);
        av.title = S.state.me.name + " · " + (S.state.me.gradeLabel || "");
    }

    function load(keepPage) {
        return call("getState").then(function (st) {
            if (!st || !st.ok) {
                main.innerHTML = '<div class="center-msg"><b>Ingen tilgang</b>Appen er for de ansatte hos forhandleren.</div>';
                return;
            }
            S.state = st;
            S.receivedAt = Date.now();
            // Rydd handlekurven for biler som ikke lenger selges.
            S.cart = S.cart.filter(function (m) { return !!vehicle(m); });
            applyBrand();
            if (!keepPage) S.page = "order";
            render();
            onPage();
        });
    }

    // ------------------------------------------------------------ Sideskifte
    var pollTimer = null;
    function onPage() {
        clearInterval(pollTimer);
        pollTimer = null;
        if (S.page === "sell") {
            var poll = function () { call("nearby").then(function (list) { S.nearby = Array.isArray(list) ? list : []; renderPart("customers", customersHtml()); }); };
            poll();
            pollTimer = setInterval(poll, 3000);
        } else if (S.page === "tradein") {
            scan();
        } else if (S.page === "overview") {
            S.overview = null;
            call("getOverview", { range: S.range }).then(function (o) { S.overview = o || { ok: false }; if (S.page === "overview") render(); });
        } else if (S.page === "order" && S.state.order) {
            var dist = function () { call("distance").then(function (d) { if (d && typeof d.meters === "number") { var first = S.distance == null; S.distance = d.meters; S.where = d; if (S.page === "order" && S.state.order) { if (first) render(); else placeMap(); } } }); };
            dist();
            pollTimer = setInterval(dist, 2500);
        }
    }
    function scan() {
        S.scanning = true;
        S.tradein = null;
        render();
        call("scanTradeIn").then(function (t) { S.scanning = false; S.tradein = t; if (S.page === "tradein") render(); });
    }

    document.getElementById("nav").addEventListener("click", function (e) {
        var b = e.target.closest("button[data-page]");
        if (!b || !S.state) return;
        S.page = b.getAttribute("data-page");
        S.confirmCancel = false;
        if (S.page === "showroom") { S.pickModel = null; S.pickColor = null; }
        render();
        onPage();
    });

    main.addEventListener("input", function (e) {
        if (e.target.id === "q") { S.q = e.target.value; applySearch(); }
    });

    function busy(p) {
        S.busy = true; render();
        return p.then(function (r) { S.busy = false; return r; }, function () { S.busy = false; });
    }

    main.addEventListener("click", function (e) {
        var el = e.target.closest("[data-act]");
        if (!el || !S.state) return;
        var act = el.getAttribute("data-act");
        var model = el.getAttribute("data-model"), id = el.getAttribute("data-id");
        if (act === "filter") { S.filter = id; render(); }
        else if (act === "add") {
            if (S.cart.length >= S.state.rules.maxCars) return notify("Hengeren har plass til " + S.state.rules.maxCars + " biler.", "error");
            S.cart.push(model); refreshCards([model]); renderPart("plan", planHtml());
        }
        else if (act === "minus") {
            var i = S.cart.lastIndexOf(model); if (i !== -1) S.cart.splice(i, 1);
            refreshCards([model]); renderPart("plan", planHtml());
        }
        else if (act === "order") {
            busy(call("order", { cart: S.cart })).then(function (r) {
                if (r && r.ok) { S.cart = []; notify("Bestilt! Lastebilen står klar ved butikken."); load(true); }
                else notify((r && r.error) || "Bestillingen feilet.", "error");
            });
        }
        else if (act === "gps") { call("setWaypoint", { to: el.getAttribute("data-to") }); }
        else if (act === "cancel") {
            if (!S.confirmCancel) { S.confirmCancel = true; render(); setTimeout(function () { if (S.confirmCancel) { S.confirmCancel = false; render(); } }, 4000); return; }
            S.confirmCancel = false;
            call("cancelOrder").then(function (r) { if (!r || !r.ok) notify((r && r.error) || "Kunne ikke avbryte.", "error"); load(true); });
        }
        else if (act === "sellStep") {
            var st = S.state.stock || [], cur = 0;
            st.forEach(function (x, i) { if (x.key === S.sellKey) cur = i; });
            if (st.length) { S.sellKey = st[(cur + Number(id) + st.length) % st.length].key; render(); renderPart("customers", customersHtml()); }
        }
        else if (act === "pickSell") { S.sellKey = el.getAttribute("data-key"); render(); renderPart("customers", customersHtml()); }
        else if (act === "target") { S.target = Number(id); renderPart("customers", customersHtml()); }
        else if (act === "sell" || act === "testDrive") {
            if (!S.target) return notify("Ingen kunde valgt.", "error");
            var s = selectedStock();
            var p = act === "sell" ? call("sell", { key: s.key, target: S.target }) : call("testDrive", { model: s.model, target: S.target });
            busy(p).then(function (r) {
                if (r && r.ok) notify(act === "sell" ? "Tilbudet er sendt til kunden." : "Kunden har fått spørsmål om prøvekjøring.");
                else notify((r && r.error) || "Det gikk ikke.", "error");
            });
        }
        else if (act === "scan") { scan(); }
        else if (act === "offerTradeIn") {
            busy(call("offerTradeIn", { plate: S.tradein.plate })).then(function (r) {
                if (r && r.ok) notify("Tilbudet er sendt til eieren."); else notify((r && r.error) || "Det gikk ikke.", "error");
            });
        }
        else if (act === "slot") { S.slot = Number(id); S.pickModel = null; S.pickColor = null; render(); }
        else if (act === "pick") { S.pickModel = model; render(); }
        else if (act === "color") { S.pickColor = Number(id); render(); }
        else if (act === "setShowroom") {
            busy(call("setShowroom", { slot: S.slot, model: S.pickModel, color: S.pickColor })).then(function (r) {
                if (r && r.ok) { S.state.showroom = r.showroom; S.pickModel = null; S.pickColor = null; render(); notify("Utstillingen er oppdatert."); }
                else notify((r && r.error) || "Det gikk ikke.", "error");
            });
        }
        else if (act === "range") {
            S.range = id; S.overview = null; render();
            call("getOverview", { range: S.range }).then(function (o) { S.overview = o || { ok: false }; if (S.page === "overview") render(); });
        }
    });

    // Nedtelling i importoppdraget.
    window.addEventListener("resize", function () { if (S.page === "order") placeMap(); });
    setInterval(function () {
        if (!S.state || !S.state.order || S.page !== "order") return;
        var s = secondsLeft();
        var el = main.querySelector("[data-countdown]");
        if (el) el.textContent = clock(s);
        var ring = main.querySelector("[data-ring]");
        if (ring && s % 5 === 0) ring.innerHTML = arc(52, s / (S.state.rules.minutes * 60) * 100, "var(--warn)", 0, 360, 5);
    }, 1000);

    // Meldinger fra Lua (SendAppMessage).
    window.addEventListener("message", function (e) {
        var m = e.data;
        if (!m || !m.action || (!S.state && m.action !== "state")) return;
        if (m.action === "refresh") load(true);
        else if (m.action === "state" && m.payload && m.payload.ok) {
            // Tilskuer ved maskinen: eieren sender tilstanden sin.
            S.state = m.payload; S.receivedAt = Date.now(); applyBrand(); render();
        }
        else if (m.action === "import") {
            var had = !!S.state.order;
            S.state.order = m.payload || null;
            S.receivedAt = Date.now();
            if (S.page === "order") { render(); if (had !== !!S.state.order) onPage(); }
        }
    });

    document.querySelectorAll("[data-icon]").forEach(function (el) { el.innerHTML = icon(el.getAttribute("data-icon"), 17); });
    load(false);
})();
