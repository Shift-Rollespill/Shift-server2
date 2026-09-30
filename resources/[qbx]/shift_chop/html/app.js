(function () {
    "use strict";
    var RES = "shift_chop";
    var INV = "nui://ox_inventory/web/images/";
    var $ = function (id) { return document.getElementById(id); };
    var state = null, page = "orders", receivedAt = Date.now(), message = "", busy = {};

    var CAR_SVG = '<svg viewBox="0 0 150 56"><path d="M8 40 L10 28 Q12 22 20 21 L44 19 L60 8 Q64 6 70 6 L112 6 Q120 6 124 12 L132 21 L140 23 Q146 25 146 31 L146 40 Z" fill="#dfe9f5" stroke="#0b2a55" stroke-width="1.5"/><path d="M62 10 L70 9 L96 9 L96 20 L50 20 Z M100 9 L112 9 Q118 9 121 14 L126 20 L100 20 Z" fill="#6b8fb8"/><circle cx="36" cy="42" r="10" fill="#1b2330" stroke="#dfe9f5" stroke-width="2"/><circle cx="120" cy="42" r="10" fill="#1b2330" stroke="#dfe9f5" stroke-width="2"/></svg>';
    var CAR_LINE = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M19 17h2v-4l-2-5H5L3 13v4h2"/><circle cx="7" cy="17" r="2"/><circle cx="17" cy="17" r="2"/><path d="M9 17h6"/></svg>';
    var BOX = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 8 12 3 3 8v8l9 5 9-5z"/><path d="m3 8 9 5 9-5"/><path d="M12 13v8"/></svg>';

    function esc(v) { return String(v == null ? "" : v).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;"); }
    function num(v) { return String(Math.floor(Number(v) || 0)).replace(/\B(?=(\d{3})+(?!\d))/g, " "); }
    function kr(v) { return "kr " + num(v); }
    function left(seconds) {
        var s = Math.max(0, Math.floor(seconds - (Date.now() - receivedAt) / 1000));
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60);
        return h > 0 ? h + "T " + ("0" + m).slice(-2) + "M" : m + "M";
    }
    function notify(text, kind) { if (window.FruitOS && FruitOS.notify) FruitOS.notify(text, kind); }
    function call(name, data) {
        return fetch("https://" + RES + "/" + name, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(data || {}) })
            .then(function (r) { return r.json(); }).catch(function () { return null; });
    }

    // Bilbilde: uz_AutoShot (egne bilder) -> FiveM sine bilder av GTA-biler -> tegning.
    function carImage(o) {
        var list = [];
        if (o.image) list.push("uz|" + o.image);
        list.push("docs|https://docs.fivem.net/vehicles/" + encodeURIComponent(o.model) + ".webp");
        var first = list.shift().split("|");
        return '<img class="' + first[0] + '" src="' + esc(first.slice(1).join("|")) + '" data-next="' + esc(list.join(",")) + '" alt="">';
    }
    document.addEventListener("error", function (e) {
        var img = e.target;
        if (!img || img.tagName !== "IMG") return;
        if (img.hasAttribute("data-hide")) { img.style.visibility = "hidden"; return; }
        if (!img.hasAttribute("data-next")) return;
        var next = img.getAttribute("data-next").split(",").filter(Boolean);
        if (!next.length) { img.outerHTML = CAR_SVG; return; }
        var first = next.shift().split("|");
        img.className = first[0];
        img.setAttribute("data-next", next.join(","));
        img.src = first.slice(1).join("|");
    }, true);

    // ------------------------------------------------------------------ Topp
    function renderHead() {
        $("title").innerHTML = esc(String(state.name || "Svartverkstedet").toUpperCase()) + " <i>—</i> DELELISTE";
        $("subtitle").textContent = "BILHOGGERI · " + String(state.place || "Lillestrøm").toUpperCase();
        var l = state.level || { level: 1, xp: 0, levelXp: 0 };
        var span = l.nextXp ? l.nextXp - l.levelXp : 1;
        var pct = l.nextXp ? Math.min(100, ((l.xp - l.levelXp) / span) * 100) : 100;
        $("levelBox").innerHTML = '<div class="row"><strong>NIVÅ ' + l.level + "</strong><span>" + num(l.xp) + (l.nextXp ? " / " + num(l.nextXp) : "") + " XP</span></div>" +
            '<div class="bar"><i style="width:' + pct + '%"></i></div>';
    }

    // ------------------------------------------------------------------ Oppdrag
    function orderCard(o) {
        var filled = o.state === "filled", claimed = o.state === "claimed";
        var rows = o.collect.map(function (c) {
            var done = c.have >= c.need;
            return '<div class="r' + (done ? " done" : "") + '"><span class="ic"><img src="parts/chop_' + esc(c.key) + '.png" alt=""></span>' +
                '<span class="lbl">' + esc(String(c.label).toUpperCase()) + '</span><span class="cnt">' + (done ? "✓ " : "") + c.have + "/" + c.need + "</span></div>";
        }).join("");
        var chopDone = o.chop.have >= 1;
        rows += '<div class="r' + (chopDone ? " done" : "") + '"><span class="ic">' + CAR_LINE + "</span>" +
            '<span class="lbl">HOGG EN ' + esc(String(o.label).toUpperCase()) + '</span><span class="cnt">' + (chopDone ? "✓ " : "") + (chopDone ? 1 : 0) + "/1</span></div>";

        var tiles = '<div class="rw cash"><img src="' + INV + 'money.png" alt="" data-hide><small>KONTANTER</small><span>' + kr(o.cash) + "</span></div>" +
            o.materials.map(function (m) {
                return '<div class="rw"><img src="' + INV + esc(m.key) + '.png" alt="" data-hide><small>' + esc(m.label) + "</small><span>×" + m.amount + "</span></div>";
            }).join("");

        var bottom;
        if (claimed) {
            bottom = '<div class="refill">BELØNNING HENTET · NYTT OPPDRAG OM ' + left(o.replaceIn || 0) + "</div>";
        } else {
            bottom = '<div class="payline"><em>utbetaling</em><strong>' + kr(o.cash) + '</strong></div><div class="rewards">' + tiles + "</div>" +
                (filled
                    ? '<button class="action claim" data-claim="' + o.id + '"' + (busy[o.id] ? " disabled" : "") + ">" + BOX + "HENT BELØNNING</button>"
                    : '<button class="action" data-give="' + o.id + '"' + (busy[o.id] ? " disabled" : "") + ">LEVER DELER</button>");
        }
        return '<div class="order">' +
            '<div class="o-head"><b>OPPDRAG NR. ' + o.number + "</b><small>" + (filled || claimed ? "ARKIVERT" : "UTLØPER OM " + left(o.expiresIn)) + "</small></div>" +
            (filled || claimed ? '<span class="stamp">FULLFØRT</span>' : "") +
            '<div class="car">' + carImage(o) + "</div>" +
            '<div class="model">-----&nbsp; ' + esc(String(o.label).toUpperCase()) + "</div>" +
            '<div class="reqs">' + rows + "</div>" + bottom + "</div>";
    }

    function renderOrders() {
        var orders = state.orders || [];
        $("main").innerHTML = '<div class="title"><h2>AKTIVE OPPDRAG</h2><span>DELER FRA ALLE NPC-BILER · HOGG BILEN TIL SLUTT</span></div>' +
            (message ? '<p class="error">' + esc(message) + "</p>" : "") +
            (orders.length ? '<div class="orders">' + orders.map(orderCard).join("") + "</div>" : '<div class="empty">INGEN OPPDRAG AKKURAT NÅ</div>');
        document.querySelectorAll("[data-give]").forEach(function (b) {
            b.addEventListener("click", function () { act("giveItems", Number(b.getAttribute("data-give"))); });
        });
        document.querySelectorAll("[data-claim]").forEach(function (b) {
            b.addEventListener("click", function () { act("claimOrder", Number(b.getAttribute("data-claim"))); });
        });
    }

    function act(name, id) {
        if (busy[id]) return;
        busy[id] = true;
        render();
        call(name, { id: id }).then(function (r) {
            busy[id] = false;
            if (!r) { render(); return; }
            message = "";
            if (r.ok) {
                if (name === "giveItems") notify(r.filled ? "Oppdraget er fullført" : r.given + " deler levert");
                else notify("Belønning hentet" + (r.levelUp ? " · nytt nivå " + r.level : ""));
            } else {
                notify(r.message || "Det gikk ikke", "error");
            }
            if (r.state) setState(r.state); else render();
        });
    }

    // ------------------------------------------------------------------ Steder
    function renderLocations() {
        var list = state.locations || [];
        $("main").innerHTML = '<div class="title"><h2>STEDER</h2><span>HVOR BILENE LEVERES OG HOGGES</span></div>' +
            '<div class="places">' + list.map(function (l) {
                var dist = l.distance == null ? "" : l.distance >= 1000 ? (l.distance / 1000).toFixed(1).replace(".", ",") + " KM UNNA" : l.distance + " M UNNA";
                return '<div class="place"><b>' + esc(String(l.label).toUpperCase()) + '</b><span class="area">-----&nbsp; ' + esc(String(l.area).toUpperCase()) + "</span>" +
                    '<div class="map"><i></i></div><p>' + esc(l.note || "") + '</p><span class="dist">' + dist + "</span>" +
                    '<button class="action" data-gps="' + l.index + '">SETT GPS</button></div>';
            }).join("") + "</div>";
        document.querySelectorAll("[data-gps]").forEach(function (b) {
            b.addEventListener("click", function () {
                call("setWaypoint", { index: Number(b.getAttribute("data-gps")) });
                notify("GPS satt til hoggeriet");
            });
        });
    }

    // ------------------------------------------------------------------ Flyt
    function render() {
        if (!state) return;
        var scroll = $("main").scrollTop;
        renderHead();
        document.querySelectorAll(".nav").forEach(function (n) { n.classList.toggle("active", n.getAttribute("data-page") === page); });
        if (page === "orders") renderOrders(); else renderLocations();
        $("main").scrollTop = scroll;
    }
    function go(p) { page = p; message = ""; $("main").scrollTop = 0; render(); }
    function setState(s) {
        if (!s || !s.orders) return;
        state = s;
        receivedAt = Date.now();
        render();
    }

    document.querySelectorAll(".nav").forEach(function (n) {
        n.addEventListener("click", function () { go(n.getAttribute("data-page")); });
    });

    // Tilskuere (står ved maskinen) får eierens tilstand herfra.
    window.addEventListener("message", function (e) {
        var m = e.data || {};
        if (m.action === "state" && m.payload) setState(m.payload);
    });

    function refresh() { call("getState").then(function (s) { if (s && s.orders) setState(s); }); }
    refresh();
    setInterval(refresh, 20000);
    // Nedtellingene oppdateres uten å hente alt på nytt.
    setInterval(function () { if (state && page === "orders") render(); }, 30000);

    // Forhåndsvisning i vanlig nettleser: ?preview=1
    window.__chopPreview = setState;
})();
