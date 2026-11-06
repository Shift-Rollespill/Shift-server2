(function () {
    "use strict";

    // Ressursnavnet for NUI-kallene (garasjen er ui_page i shift_bilkjop).
    var RESOURCE = "shift_bilkjop";
    var $ = function (id) { return document.getElementById(id); };
    var root = $("garage");
    var TABS = ["all", "mine", "fleet"];

    var state = { open: false, tab: "all", search: "", vehicles: [], selected: null, info: null, busy: false };

    var FLAG = '<svg viewBox="0 0 22 16"><rect width="22" height="16" fill="#BA0C2F"/><path d="M6 0h4v16H6zM0 6h22v4H0z" fill="#fff"/><path d="M7 0h2v16H7zM0 7h22v2H0z" fill="#00205B"/></svg>';
    var CAR = '<svg class="car" viewBox="0 0 24 24"><path d="M19 17h2c.6 0 1-.4 1-1v-3c0-.9-.7-1.7-1.5-1.9L18.4 6c-.3-.6-.9-1-1.6-1H7.2c-.7 0-1.3.4-1.6 1l-2.1 5.1C2.7 11.3 2 12.1 2 13v3c0 .6.4 1 1 1h2"/><circle cx="7" cy="17" r="2"/><circle cx="17" cy="17" r="2"/><path d="M9 17h6"/></svg>';

    function esc(v) {
        return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) {
            return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c];
        });
    }

    function post(name, data) {
        return fetch("https://" + RESOURCE + "/" + name, {
            method: "POST",
            headers: { "Content-Type": "application/json; charset=UTF-8" },
            body: JSON.stringify(data || {})
        }).then(function (res) { return res.json(); }).catch(function () { return null; });
    }

    function key(v) { return v.kind + ":" + v.id; }
    function isMine(v) { return v.kind === "own" || (v.kind === "fleet" && v.mine); }
    function inTab(v, tab) { return tab === "all" || (tab === "mine" ? isMine(v) : v.kind === "fleet"); }

    function matches(v) {
        var q = state.search.trim().toLowerCase();
        if (!q) return true;
        return (v.label + " " + v.plate + " " + v.vehicle).toLowerCase().indexOf(q) !== -1;
    }

    function dateText(ts) {
        if (!ts) return "–";
        var d = new Date(ts * 1000);
        var pad = function (n) { return n < 10 ? "0" + n : n; };
        return pad(d.getDate()) + "." + pad(d.getMonth() + 1) + " kl. " + pad(d.getHours()) + ":" + pad(d.getMinutes());
    }

    function statusText(v) {
        if (v.status === "inne") return "Inne";
        if (v.kind === "own") return "Ute av garasjen";
        return "Ute · " + (v.mine ? "deg" : (v.takenBy || "ukjent"));
    }

    function card(v) {
        var k = key(v);
        var out = v.status !== "inne";
        var tag = v.kind === "own" ? '<span class="c-tag">' + esc(v.tag) + "</span>" : "";
        var img = v.image ? '<img src="' + esc(v.image) + '" alt="" onerror="this.remove()">' : CAR;
        var body;

        if (state.info === k) {
            body = '<div class="c-info">' +
                "<div><small>Type</small><b>" + (v.kind === "fleet" ? "Felles tjenestebil" : esc(v.tag)) + "</b></div>" +
                "<div><small>Modell</small><b>" + esc(v.vehicle.toUpperCase()) + "</b></div>" +
                (v.kind === "fleet" && out ? "<div><small>Tatt ut</small><b>" + dateText(v.takenAt) + "</b></div>" : "") +
                "<div><small>Status</small><b>" + esc(statusText(v)) + "</b></div>" +
                '<button class="c-btn ghost" type="button" data-back="' + esc(k) + '" style="width:auto;height:28px;margin-top:4px">Tilbake</button>' +
                "</div>";
        } else if (out) {
            var note = v.kind === "fleet" && v.mine ? "Parker den her for å levere" : (v.kind === "fleet" ? "Ikke tilgjengelig" : "Står ute");
            body = img + '<span class="note">' + note + "</span>";
        } else {
            body = img + '<div class="c-actions">' +
                '<button class="c-btn primary" type="button" data-take="' + esc(k) + '"' + (v.allowed && !state.busy ? "" : " disabled") + ">" +
                (state.busy && state.selected === k ? "Henter…" : v.allowed ? "Ta ut kjøretøy" : "Ingen tilgang") + "</button>" +
                '<button class="c-btn ghost" type="button" data-info="' + esc(k) + '">Informasjon</button></div>';
        }

        return '<article class="card' + (out ? " out" : "") + (state.selected === k ? " selected" : "") + '" data-key="' + esc(k) + '">' +
            '<div class="c-top"><div class="c-name"><strong>' + esc(v.label) + "</strong>" +
            '<span class="c-status">' + esc(statusText(v)) + " " + tag + "</span></div>" +
            '<span class="plate"><span class="eu">' + FLAG + "<i>N</i></span><span>" + esc(v.plate) + "</span></span></div>" +
            '<div class="c-img">' + body + "</div>" +
            '<div class="c-stats"><span>Drivstoff<b>' + v.fuel + ' %</b></span><span>Motor<b>' + v.engine + ' %</b></span><span>Karosseri<b>' + v.body + " %</b></span></div>" +
            "</article>";
    }

    function render() {
        TABS.forEach(function (tab) {
            var n = state.vehicles.filter(function (v) { return inTab(v, tab); }).length;
            document.querySelector('[data-count="' + tab + '"]').textContent = n;
            document.querySelector('[data-tab="' + tab + '"]').classList.toggle("active", state.tab === tab);
        });

        var list = state.vehicles.filter(function (v) { return inTab(v, state.tab) && matches(v); });
        list.sort(function (a, b) {
            if (isMine(a) !== isMine(b)) return isMine(a) ? -1 : 1;
            if ((a.status === "inne") !== (b.status === "inne")) return a.status === "inne" ? -1 : 1;
            return a.label.localeCompare(b.label, "no");
        });
        $("gGrid").innerHTML = list.length ? list.map(card).join("") : '<div class="g-empty">Ingen kjøretøy her.</div>';

        var fleet = state.vehicles.filter(function (v) { return v.kind === "fleet"; });
        var inside = fleet.filter(function (v) { return v.status === "inne"; }).length;
        $("gFoot").textContent = "Kjør inn og parker for å levere bilen tilbake.  ·  " + inside + " av " + fleet.length + " tjenestebiler inne";
    }

    function toast(message) {
        var old = root.querySelector(".g-toast");
        if (old) old.remove();
        var t = document.createElement("div");
        t.className = "g-toast";
        t.textContent = message;
        root.appendChild(t);
        setTimeout(function () { t.remove(); }, 3500);
    }

    function find(k) {
        for (var i = 0; i < state.vehicles.length; i += 1) if (key(state.vehicles[i]) === k) return state.vehicles[i];
    }

    function close() {
        if (!state.open) return;
        state.open = false;
        root.hidden = true;
        post("garage:close");
    }

    function takeOut(k) {
        var v = find(k);
        if (!v || state.busy) return;
        state.busy = true;
        state.selected = k;
        render();
        post("garage:takeOut", { kind: v.kind, id: v.id }).then(function (res) {
            state.busy = false;
            if (!res || !res.ok) {
                toast((res && res.message) || "Kunne ikke ta ut kjøretøyet.");
                render();
            }
        });
    }

    document.addEventListener("click", function (e) {
        var t = e.target.closest("button, .card");
        if (!t) return;
        if (t.id === "gClose") return close();
        if (t.dataset.tab) { state.tab = t.dataset.tab; return render(); }
        if (t.dataset.take) return takeOut(t.dataset.take);
        if (t.dataset.info) { state.info = t.dataset.info; return render(); }
        if (t.dataset.back) { state.info = null; return render(); }
        if (t.classList.contains("card")) { state.selected = t.dataset.key; render(); }
    });

    $("gSearch").addEventListener("input", function () { state.search = this.value || ""; render(); });

    document.addEventListener("keydown", function (e) {
        if (!state.open) return;
        if (e.key === "Escape") return close();
        if (document.activeElement === $("gSearch")) return;
        var i = TABS.indexOf(state.tab);
        if (e.key === "q" || e.key === "Q") { state.tab = TABS[(i + TABS.length - 1) % TABS.length]; render(); }
        if (e.key === "e" || e.key === "E") { state.tab = TABS[(i + 1) % TABS.length]; render(); }
    });

    window.addEventListener("message", function (e) {
        var data = e.data || {};
        if (data.action === "garage:close") { state.open = false; root.hidden = true; return; }
        if (data.action !== "garage:open") return;
        var p = data.payload || {};
        state.vehicles = p.vehicles || [];
        state.selected = null;
        state.info = null;
        state.busy = false;
        state.search = "";
        $("gSearch").value = "";
        $("gSubtitle").textContent = (p.label || "Garasje") + (p.subtitle ? " · " + p.subtitle.toLowerCase() : "");
        state.open = true;
        root.hidden = false;
        render();
    });
})();
