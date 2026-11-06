(function () {
    "use strict";
    var RES = "shift_resepsjon";
    var $ = function (id) { return document.getElementById(id); };
    var state = { reports: [], interviews: [] }, page = "reports", selected = null, armed = null, armTimer = null;
    var draft = null, formMsg = null, saving = false;

    var ICON = {
        file: '<svg viewBox="0 0 24 24"><path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5M9 13h6M9 17h6"/></svg>',
        cal: '<svg viewBox="0 0 24 24"><rect x="4" y="5" width="16" height="15" rx="2"/><path d="M8 3v4M16 3v4M4 10h16"/></svg>',
        trash: '<svg viewBox="0 0 24 24"><path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/></svg>',
        x: '<svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6 6 18"/></svg>'
    };

    function esc(v) { return String(v == null ? "" : v).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;"); }
    function notify(text, kind) { if (window.FruitOS && FruitOS.notify) FruitOS.notify(text, kind); }
    function call(name, data) {
        return fetch("https://" + RES + "/" + name, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(data || {}) })
            .then(function (r) { return r.json(); }).catch(function () { return null; });
    }
    function pad(n) { return ("0" + n).slice(-2); }
    function today() { var d = new Date(); return pad(d.getDate()) + "." + pad(d.getMonth() + 1) + "." + d.getFullYear(); }
    function emptyDraft() { return { date: today(), startTime: "", endTime: "", location: "" }; }

    function load() {
        return call("getTerminal").then(function (res) {
            if (!res) return;
            state.reports = Array.isArray(res.reports) ? res.reports : [];
            state.interviews = Array.isArray(res.interviews) ? res.interviews : [];
            if (selected && !state.reports.some(function (r) { return r.id === selected; })) selected = null;
            render();
        });
    }

    // Slett krever to klikk: første klikk gjør knappen rød («Bekreft»), andre sletter.
    function arm(key) {
        armed = key;
        clearTimeout(armTimer);
        armTimer = setTimeout(function () { armed = null; render(); }, 3000);
        render();
    }

    // ------------------------------------------------------------------ Anmeldelser
    function renderReports() {
        var list = state.reports;
        var html = '<div class="head"><h1>Anmeldelser</h1><span>' + list.length + (list.length === 1 ? " anmeldelse" : " anmeldelser") + "</span></div>";
        if (!list.length) return html + '<div class="empty">Ingen anmeldelser er sendt inn.</div>';

        var report = selected && list.filter(function (r) { return r.id === selected; })[0];
        html += '<div class="split' + (report ? " open" : "") + '"><div class="list">';
        html += list.map(function (r) {
            return '<button class="row' + (report && r.id === report.id ? " active" : "") + '" data-report="' + r.id + '">' +
                '<span class="ico">' + ICON.file + '</span><span class="txt"><b>' + esc(r.name) + "</b><small>" + esc(r.location) + " · " + esc(r.timeplace) + "</small></span>" +
                (report ? "" : '<span class="when">' + esc(r.submittedAt) + "</span>") + "</button>";
        }).join("");
        html += "</div>";

        if (report) {
            var key = "report:" + report.id;
            html += '<section class="detail"><div class="top"><div><b>' + esc(report.name) + "</b><small>Innsendt " + esc(report.submittedAt) + "</small></div>" +
                '<button class="close" data-close>' + ICON.x + "</button></div>" +
                '<div class="body"><div class="facts">' +
                "<div><span>Telefon</span><p>" + esc(report.phone) + "</p></div>" +
                "<div><span>Tidspunkt</span><p>" + esc(report.timeplace) + "</p></div>" +
                "<div><span>Sted</span><p>" + esc(report.location) + "</p></div>" +
                "<div><span>Saksnr.</span><p>#" + esc(report.id) + "</p></div>" +
                '</div><div class="story"><span>Hendelsesforløp</span><p>' + esc(report.reason) + "</p></div></div>" +
                '<div class="actions"><button class="btn danger' + (armed === key ? " confirm" : "") + '" data-delete-report="' + report.id + '">' +
                ICON.trash + (armed === key ? "Bekreft sletting" : "Slett anmeldelse") + "</button></div></section>";
        }
        return html + "</div>";
    }

    // ------------------------------------------------------------------ Intervjuer
    function renderInterviews() {
        var list = state.interviews;
        var html = '<div class="head"><h1>Intervjutider</h1><span>' + list.length + " planlagt</span></div>";
        if (!list.length) return html + '<div class="empty">Ingen planlagte intervjuer.</div>';
        html += '<div class="list">' + list.map(function (i) {
            var key = "interview:" + i.id;
            return '<div class="row"><span class="ico">' + ICON.cal + '</span><span class="txt"><b>' + esc(i.date) + " · " + esc(i.time) + "</b><small>" + esc(i.location) + "</small></span>" +
                '<button class="btn danger' + (armed === key ? " confirm" : "") + '" data-delete-interview="' + i.id + '">' + ICON.trash + (armed === key ? "Bekreft" : "Slett") + "</button></div>";
        }).join("") + "</div>";
        return html;
    }

    function renderNewInterview() {
        draft = draft || emptyDraft();
        return '<div class="head"><h1>Nytt intervju</h1><span>Vises for alle i resepsjonen</span></div>' +
            '<div class="form">' +
            '<label>Dato<input id="fDate" value="' + esc(draft.date) + '" placeholder="DD.MM.ÅÅÅÅ"><span class="hint">DD.MM.ÅÅÅÅ</span></label>' +
            '<label>Sted<input id="fLocation" value="' + esc(draft.location) + '" placeholder="F.eks. Avhørsrom 1"></label>' +
            '<label>Starttid<input id="fStart" value="' + esc(draft.startTime) + '" placeholder="14:30"><span class="hint">TT:MM</span></label>' +
            '<label>Sluttid<input id="fEnd" value="' + esc(draft.endTime) + '" placeholder="15:00"><span class="hint">TT:MM</span></label>' +
            '<div class="foot"><button class="btn primary" id="fSave"' + (saving ? " disabled" : "") + ">" + (saving ? "Lagrer …" : "Legg til intervju") + "</button>" +
            (formMsg ? '<span class="msg ' + formMsg.kind + '">' + esc(formMsg.text) + "</span>" : "") + "</div></div>";
    }

    function readDraft() {
        if (page !== "newInterview" || !$("fDate")) return;
        draft = { date: $("fDate").value, startTime: $("fStart").value, endTime: $("fEnd").value, location: $("fLocation").value };
    }

    function render() {
        readDraft();
        $("reportCount").textContent = state.reports.length;
        $("interviewCount").textContent = state.interviews.length;
        document.querySelectorAll(".nav").forEach(function (b) { b.classList.toggle("active", b.getAttribute("data-page") === page); });
        $("main").innerHTML = page === "reports" ? renderReports() : page === "interviews" ? renderInterviews() : renderNewInterview();
    }

    function saveInterview() {
        readDraft();
        if (saving) return;
        saving = true; formMsg = null; render();
        call("addInterview", draft).then(function (res) {
            saving = false;
            if (res && res.ok) {
                notify(res.message || "Intervjuet ble lagt til.");
                draft = emptyDraft();
                formMsg = null;
                page = "interviews";
                load();
            } else {
                formMsg = { kind: "error", text: (res && res.message) || "Kunne ikke legge til intervjuet." };
                render();
            }
        });
    }

    document.addEventListener("click", function (e) {
        var t = e.target.closest("button");
        if (!t) return;
        if (t.hasAttribute("data-page")) {
            readDraft();
            page = t.getAttribute("data-page"); armed = null; formMsg = null;
            render();
        } else if (t.hasAttribute("data-report")) {
            selected = Number(t.getAttribute("data-report")); armed = null; render();
        } else if (t.hasAttribute("data-close")) {
            selected = null; armed = null; render();
        } else if (t.hasAttribute("data-delete-report") || t.hasAttribute("data-delete-interview")) {
            var isReport = t.hasAttribute("data-delete-report");
            var id = Number(t.getAttribute(isReport ? "data-delete-report" : "data-delete-interview"));
            var key = (isReport ? "report:" : "interview:") + id;
            if (armed !== key) { arm(key); return; }
            armed = null; clearTimeout(armTimer);
            call(isReport ? "deleteReport" : "deleteInterview", { id: id }).then(function (res) {
                notify((res && res.message) || "Kunne ikke slette.", res && res.ok ? "ok" : "error");
                if (isReport && res && res.ok) selected = null;
                load();
            });
        } else if (t.id === "fSave") {
            saveInterview();
        } else if (t.id === "refresh") {
            load();
        }
    });

    // Enter i skjemaet lagrer.
    document.addEventListener("keydown", function (e) {
        if (e.key === "Enter" && page === "newInterview" && e.target && e.target.tagName === "INPUT") saveInterview();
    });

    render();
    load();
})();
