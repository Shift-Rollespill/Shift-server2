(function () {
    "use strict";

    var W = 1200, H = 600, MENU_H = 26;
    var resource = (location.search.match(/[?&]resource=([^&]+)/) || [])[1] || "shift_fruitos";
    var $ = function (id) { return document.getElementById(id); };
    var screenEl = $("screen");
    var cursor = $("cursor");

    // ------------------------------------------------------------------ Ikoner
    var LOGO = function (c) {
        return '<svg viewBox="0 0 512 512"><defs><clipPath id="k' + c.replace("#", "") + '"><rect x="0" y="0" width="512" height="232"/></clipPath></defs><g fill="' + c + '"><path d="M16 254 A240 240 0 0 0 496 254 Z"/><g clip-path="url(#k' + c.replace("#", "") + ')"><circle cx="162" cy="236" r="106"/><circle cx="364" cy="240" r="92"/></g><path d="M165 104 C 250 58 330 30 424 24 L 430 47 C 352 62 294 96 256 142 C 232 120 200 108 165 104 Z"/></g></svg>';
    };
    var STROKE = function (paths, color, width) {
        return '<svg viewBox="0 0 24 24" fill="none" stroke="' + (color || "currentColor") + '" stroke-width="' + (width || 2) + '" stroke-linecap="round" stroke-linejoin="round">' + paths + "</svg>";
    };
    var GLYPHS = {
        games: '<line x1="6" x2="10" y1="11" y2="11"/><line x1="8" x2="8" y1="9" y2="13"/><line x1="15" x2="15.01" y1="12" y2="12"/><line x1="18" x2="18.01" y1="10" y2="10"/><path d="M17.32 5H6.68a4 4 0 0 0-3.978 3.59c-.006.052-.01.101-.017.152C2.604 9.416 2 14.456 2 16a3 3 0 0 0 3 3c1 0 1.5-.5 2-1l1.414-1.414A2 2 0 0 1 9.828 16h4.344a2 2 0 0 1 1.414.586L17 18c.5.5 1 1 2 1a3 3 0 0 0 3-3c0-1.545-.604-6.584-.685-7.258-.007-.05-.011-.1-.017-.151A4 4 0 0 0 17.32 5z"/>',
        car: '<path d="M19 17h2c.6 0 1-.4 1-1v-3c0-.9-.7-1.7-1.5-1.9L18.4 6c-.3-.6-.9-1-1.6-1H7.2c-.7 0-1.3.4-1.6 1l-2.1 5.1C2.7 11.3 2 12.1 2 13v3c0 .6.4 1 1 1h2"/><circle cx="7" cy="17" r="2"/><circle cx="17" cy="17" r="2"/><path d="M9 17h6"/>',
        boss: '<path d="M16 20V4a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"/><rect width="20" height="14" x="2" y="6" rx="2"/>',
        trash: '<path d="M3 6h18"/><path d="M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6"/><path d="M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2"/><line x1="10" x2="10" y1="11" y2="17"/><line x1="14" x2="14" y1="11" y2="17"/>',
        settings: '<path d="M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z"/><circle cx="12" cy="12" r="3"/>',
        wrench: '<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>',
        app: '<rect width="7" height="7" x="3" y="3" rx="1"/><rect width="7" height="7" x="14" y="3" rx="1"/><rect width="7" height="7" x="14" y="14" rx="1"/><rect width="7" height="7" x="3" y="14" rx="1"/>',
        wifi: '<path d="M12 20h.01"/><path d="M2 8.82a15 15 0 0 1 20 0"/><path d="M5 12.859a10 10 0 0 1 14 0"/><path d="M8.5 16.429a5 5 0 0 1 7 0"/>',
        battery: '<rect width="16" height="10" x="2" y="7" rx="2"/><line x1="22" x2="22" y1="11" y2="13"/><line x1="6" x2="6" y1="11" y2="13"/><line x1="10" x2="10" y1="11" y2="13"/>',
        grid: '<rect width="7" height="7" x="3" y="3" rx="1"/><rect width="7" height="7" x="14" y="3" rx="1"/><rect width="7" height="7" x="14" y="14" rx="1"/><rect width="7" height="7" x="3" y="14" rx="1"/>',
        folder: '<path d="M20 20a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.9a2 2 0 0 1-1.69-.9L9.6 3.9A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2Z"/>'
    };
    var FOLDER_SVG = '<svg class="fold" viewBox="0 0 64 52"><path d="M4 8a4 4 0 0 1 4-4h16l6 6h26a4 4 0 0 1 4 4v30a4 4 0 0 1-4 4H8a4 4 0 0 1-4-4z" fill="#2f8ff0"/><path d="M4 16h56v28a4 4 0 0 1-4 4H8a4 4 0 0 1-4-4z" fill="#56aaff"/></svg>';
    var DOC_SVG = '<svg class="doc" viewBox="0 0 40 48"><path d="M4 2h22l10 10v32a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2z" fill="#fff" stroke="#c9ced6"/><path d="M26 2v10h10" fill="#e9ecf0" stroke="#c9ced6"/><path d="M9 20h20M9 26h20M9 32h14" stroke="#b5bcc6" stroke-width="2"/></svg>';

    var BUILTIN = {
        finder: { id: "finder", label: "Finder", color: ["#3fa9ff", "#1561d6"], glyph: "logo" },
        games: { id: "games", label: "Spill", color: ["#ffb23f", "#f5611d"], glyph: "games" },
        trash: { id: "trash", label: "Søppel", color: ["#f4f6f8", "#cfd5dc"], glyph: "trash", dark: true },
        settings: { id: "settings", label: "Innstillinger", color: ["#9aa3ad", "#5c6570"], glyph: "settings" }
    };
    // Spill-appen: arkadebiblioteket med alle spillene (apps/arcade).
    var ARCADE = { url: "apps/arcade/index.html?fruitos=1", width: 940, height: 540, designWidth: 940, designHeight: 520 };

    function tile(def, big) {
        var inner;
        if (def.num) inner = '<span class="num">' + def.num + "</span>";
        else if (def.glyph === "logo" || def.icon === "logo") inner = LOGO("#ffffff");
        else if (def.icon && /^(https?:|nui:|data:)/.test(def.icon)) inner = '<img src="' + def.icon + '" style="width:70%;height:70%;object-fit:contain">';
        else inner = STROKE(GLYPHS[def.glyph || def.icon] || GLYPHS.app, def.dark ? "#5d6570" : "#ffffff", def.dark ? 1.6 : 2);
        var c = def.color || ["#6aa8ff", "#2f5fd0"];
        return '<span class="tile' + (big ? " big" : "") + '" style="background:linear-gradient(180deg,' + c[0] + "," + c[1] + ')">' + inner + "</span>";
    }

    function esc(v) {
        return String(v == null ? "" : v).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
    }

    function post(name, data) {
        return fetch("https://" + resource + "/" + name, {
            method: "POST",
            headers: { "Content-Type": "application/json; charset=UTF-8" },
            body: JSON.stringify(data || {})
        }).catch(function () {});
    }

    // ------------------------------------------------------------------ Skalering
    // Bredden er alltid 1200 logiske px; høyden følger skjermens format (2:1 på
    // laptopen, 16:9 på PC-skjermen osv.), så ingenting strekkes eller får kanter.
    //
    // uv=u0,v0,u1,v1: skjermflaten på propen bruker bare den delen av teksturen
    // (f.eks. øverste høyre fjerdedel). Skrivebordet tegnes da bare der.
    var zoom = 1, offX = 0, offY = 0;
    // inset=top,right,bottom,left: andel av skjermflaten som er dekket av
    // rammen på modellen; skrivebordet holder seg innenfor (svart kant utenfor).
    var UV = ((location.search.match(/[?&]uv=([^&]+)/) || [])[1] || "0,0,1,1").split(",").map(Number);
    var INSET = ((location.search.match(/[?&]inset=([^&]+)/) || [])[1] || "0,0,0,0").split(",").map(Number);
    // gain/offset (prop.display): i spillet blir skjermen vist omtrent som
    // gain × farge + offset (lyset i rommet legges på og alt blir lysere og
    // grått). Vi gjør det motsatte på hele skrivebordet, så mørke flater blir
    // mørke igjen: farge / gain − offset / gain. CSS-filtrene kjøres på GPU-en.
    //
    // Kvelds-/nattdempingen (melding «light») legges inn i det samme filteret
    // (brightness ganges sammen), så hele skjermen bare filtreres én gang per
    // bilde i stedet for to ganger (to filtre oppå hverandre koster dobbelt).
    var filterK = 1, filterB = 1, lightLevel = 1, hasDisplayFilter = false;
    (function () {
        var gain = Number((location.search.match(/[?&]gain=([^&]+)/) || [])[1] || 1);
        var offset = Number(((location.search.match(/[?&]offset=([^&]+)/) || [])[1] || "0").split(",")[0]) / 255;
        if (!(gain > 0) || (gain === 1 && !offset)) return;
        // contrast(k) brightness(b) gir b·k·x + b·(1−k)/2; løs for helning 1/gain
        // og konstantledd −offset/gain.
        var slope = 1 / gain, icept = -offset / gain;
        filterK = 1 / (1 + 2 * icept / slope);
        filterB = slope / filterK;
        hasDisplayFilter = true;
    })();
    function applyFilter() {
        var b = filterB * lightLevel;
        var parts = [];
        if (hasDisplayFilter) parts.push("contrast(" + filterK.toFixed(4) + ")");
        if (Math.abs(b - 1) > 0.0005) parts.push("brightness(" + b.toFixed(4) + ")");
        document.documentElement.style.filter = parts.join(" ");
    }
    applyFilter();
    function fit() {
        var fullW = window.innerWidth || W, fullH = window.innerHeight || H;
        var areaW = fullW * (UV[2] - UV[0]), areaH = fullH * (UV[3] - UV[1]);
        offX = fullW * UV[0] + areaW * INSET[3];
        offY = fullH * UV[1] + areaH * INSET[0];
        var vw = areaW * (1 - INSET[1] - INSET[3]), vh = areaH * (1 - INSET[0] - INSET[2]);
        H = Math.max(480, Math.round(W * vh / vw));
        zoom = Math.min(vw / W, vh / H) || 1;
        screenEl.style.height = H + "px";
        screenEl.style.setProperty("--screen-h", H + "px");
        screenEl.style.zoom = String(zoom);
        // left/top skaleres med zoomen, derfor deles de på den.
        screenEl.style.left = (offX / zoom) + "px";
        screenEl.style.top = (offY / zoom) + "px";
    }
    window.addEventListener("resize", fit);
    fit();

    document.addEventListener("mousemove", function (e) {
        cursor.style.transform = "translate(" + ((e.clientX - offX) / zoom) + "px," + ((e.clientY - offY) / zoom) + "px)";
        if (drag) onDrag(e);
    });
    cursor.innerHTML = '<svg viewBox="0 0 22 30" width="16" height="22"><path d="M2 2v22l6-6 4 9 4-2-4-8.5h8.5z" fill="#fff" stroke="#061018" stroke-width="2" stroke-linejoin="round"/></svg>';

    // ------------------------------------------------------------------ Norsk tid
    // Europe/Oslo uten å stole på Intl-tidssoner i CEF: sommertid fra siste
    // søndag i mars 01:00 UTC til siste søndag i oktober 01:00 UTC.
    function lastSunday(year, month) {
        var d = new Date(Date.UTC(year, month + 1, 0));
        d.setUTCDate(d.getUTCDate() - d.getUTCDay());
        return d;
    }
    function osloNow() {
        var now = new Date();
        var y = now.getUTCFullYear();
        var start = lastSunday(y, 2); start.setUTCHours(1);
        var end = lastSunday(y, 9); end.setUTCHours(1);
        var offset = now >= start && now < end ? 2 : 1;
        return new Date(now.getTime() + offset * 3600000);
    }
    var DAYS = ["søn.", "man.", "tir.", "ons.", "tor.", "fre.", "lør."];
    var MONTHS = ["jan.", "feb.", "mar.", "apr.", "mai", "jun.", "jul.", "aug.", "sep.", "okt.", "nov.", "des."];
    function tick() {
        var d = osloNow();
        $("clock").textContent = DAYS[d.getUTCDay()] + " " + d.getUTCDate() + ". " + MONTHS[d.getUTCMonth()] + " " +
            ("0" + d.getUTCHours()).slice(-2) + ":" + ("0" + d.getUTCMinutes()).slice(-2);
    }
    setInterval(tick, 5000);
    tick();

    $("menuLogo").innerHTML = LOGO("currentColor".replace("currentColor", "#1b1f27"));
    $("iconWifi").innerHTML = STROKE(GLYPHS.wifi);
    $("iconBattery").innerHTML = STROKE(GLYPHS.battery);
    $("bootLogo").innerHTML = LOGO("#ffffff");

    // ------------------------------------------------------------------ Tilstand
    var state = { boot: null, windows: [], z: 10, prefs: { theme: "light", wallpaper: "bolge" } };
    var drag = null;

    // Speiling: tilskuere har en kopi av skrivebordet (boot.mirror). Der gjør
    // ingenting noe ekte (ingen lukk/innstillinger/app-kall); vinduene følger
    // eierens øyeblikksbilder, og mus/taster kommer fra eieren.
    function mirror() { return !!(state.boot && state.boot.mirror); }
    var watching = false, snapTimer = null;
    function snapshot() {
        var top = topWindow();
        return {
            prefs: { theme: state.prefs.theme, wallpaper: state.prefs.wallpaper },
            focused: top ? top.key : null,
            windows: state.windows.map(function (w) {
                return { key: w.key, recipe: w.recipe || null, left: w.el.style.left, top: w.el.style.top, width: w.el.style.width, height: w.el.style.height,
                    z: Number(w.el.style.zIndex) || 0, max: w.el.classList.contains("maximized"), min: w.el.classList.contains("minimized") };
            })
        };
    }
    // Eieren: send nytt øyeblikksbilde litt etter en endring (bare mens noen ser på).
    function changed() {
        if (!watching || mirror()) return;
        clearTimeout(snapTimer);
        snapTimer = setTimeout(function () { post("snapshot", snapshot()); }, 150);
    }


    function applyPrefs() {
        document.documentElement.setAttribute("data-theme", state.prefs.theme);
        $("wallpaper").className = "wallpaper wp-" + state.prefs.wallpaper;
        $("menuLogo").innerHTML = LOGO(state.prefs.theme === "dark" ? "#f2f4f7" : "#1b1f27");
        state.windows.forEach(function (w) { if (w.iframe) sendToApp(w, { fruitos: "theme", theme: state.prefs.theme }); });
    }

    // ------------------------------------------------------------------ Vinduer
    // Dokken vises ikke når vinduet øverst er i fullskjerm; den kommer
    // tilbake når vinduet minimeres, lukkes eller gjøres mindre igjen.
    function updateDock() {
        var top = topWindow();
        var away = !!(top && top.el.classList.contains("maximized"));
        $("dock").classList.toggle("away", away);
    }

    function focusWindow(w) {
        state.windows.forEach(function (o) { o.el.classList.toggle("focused", o === w); });
        if (!w) { updateDock(); return; }
        w.el.classList.remove("minimized");
        state.z += 1;
        w.el.style.zIndex = state.z;
        renderDock();
        updateDock();
        changed();
    }

    function topWindow() {
        var best = null;
        state.windows.forEach(function (w) {
            if (w.el.classList.contains("minimized")) return;
            if (!best || Number(w.el.style.zIndex) > Number(best.el.style.zIndex)) best = w;
        });
        return best;
    }

    function findWindow(key) {
        for (var i = 0; i < state.windows.length; i += 1) if (state.windows[i].key === key) return state.windows[i];
        return null;
    }

    function openWindow(opts) {
        var existing = findWindow(opts.key);
        if (existing) { focusWindow(existing); return existing; }

        var width = Math.min(opts.width || 640, W - 40);
        var height = Math.min(opts.height || 400, H - MENU_H - 90);
        var offset = (state.windows.length % 5) * 24;
        var el = document.createElement("div");
        el.className = "window";
        el.style.width = width + "px";
        el.style.height = height + "px";
        el.style.left = Math.max(10, Math.round((W - width) / 2) - 60 + offset) + "px";
        el.style.top = Math.max(MENU_H + 8, Math.round((H - 80 - height) / 2) + offset) + "px";
        el.innerHTML =
            '<div class="titlebar"><div class="lights"><button class="l-close"></button><button class="l-min"></button><button class="l-max"></button></div>' +
            '<div class="title">' + esc(opts.title) + '</div></div><div class="window-body"><div class="shield"></div></div>';
        $("windows").appendChild(el);

        var w = { key: opts.key, appId: opts.appId || null, title: opts.title, el: el, body: el.querySelector(".window-body"), iframe: null, loaded: false, queue: [], recipe: opts.recipe || null };
        state.windows.push(w);
        // Kiosk (maskinoppsettets autostart med kiosk = true): appen fyller hele
        // skjermen uten ramme, og lukkes den, går man fra maskinen.
        if (w.appId && state.boot && state.boot.kiosk === w.appId) {
            w.kiosk = true;
            el.classList.add("kiosk", "maximized");
        }

        if (opts.url) {
            var iframe = document.createElement("iframe");
            // fw/fh: designstørrelsen appen skaleres ut fra (se sdk/fruitos-app.js).
            var extra = "fw=" + (opts.designWidth || opts.width || 640) + "&fh=" + (opts.designHeight || opts.height || 400) + (mirror() ? "&mirror=1" : "");
            iframe.src = opts.url + (opts.url.indexOf("?") === -1 ? "?" : "&") + extra;
            iframe.addEventListener("load", function () {
                w.loaded = true;
                // Appen sier selv fra når den er tegnet (FruitOS.ready()); gjør
                // den ikke det, regnes den som klar litt etter at den er lastet.
                if (w.kiosk) setTimeout(function () { if (state.windows.indexOf(w) !== -1) kioskReady(); }, 1200);
                sendToApp(w, { fruitos: "theme", theme: state.prefs.theme });
                var q = w.queue; w.queue = [];
                q.forEach(function (m) { sendToApp(w, m); });
            });
            w.body.insertBefore(iframe, w.body.firstChild);
            w.iframe = iframe;
        } else if (opts.html) {
            var holder = document.createElement("div");
            holder.style.height = "100%";
            holder.innerHTML = opts.html;
            w.body.insertBefore(holder, w.body.firstChild);
            if (opts.onMount) opts.onMount(holder, w);
        }

        el.querySelector(".l-close").addEventListener("click", function (e) { e.stopPropagation(); closeWindow(w); });
        el.querySelector(".l-min").addEventListener("click", function (e) { e.stopPropagation(); el.classList.add("minimized"); el.classList.remove("focused"); focusWindow(topWindow()); changed(); });
        el.querySelector(".l-max").addEventListener("click", function (e) { e.stopPropagation(); el.classList.toggle("maximized"); updateDock(); changed(); });
        el.addEventListener("mousedown", function () { focusWindow(w); }, true);
        el.querySelector(".titlebar").addEventListener("mousedown", function (e) {
            if (e.target.closest(".lights") || el.classList.contains("maximized")) return;
            drag = { w: w, x: e.clientX, y: e.clientY, left: parseFloat(el.style.left), top: parseFloat(el.style.top) };
            screenEl.classList.add("dragging");
        });

        // Alle vinduer åpner som vanlige vinduer; grønn knapp gir fullskjerm.
        focusWindow(w);
        if (w.appId && !mirror()) post("appOpened", { app: w.appId, params: opts.params || {} });
        // Tilskuer: appdata som kom før vinduet fantes.
        if (w.appId && mirror() && appBuffer[w.appId]) {
            appBuffer[w.appId].forEach(function (m) { sendToApp(w, m); });
            delete appBuffer[w.appId];
        }
        return w;
    }

    function onDrag(e) {
        var el = drag.w.el;
        var left = drag.left + (e.clientX - drag.x) / zoom;
        var top = drag.top + (e.clientY - drag.y) / zoom;
        el.style.left = Math.max(-parseFloat(el.style.width) + 80, Math.min(W - 80, left)) + "px";
        el.style.top = Math.max(MENU_H, Math.min(H - 60, top)) + "px";
    }
    document.addEventListener("mouseup", function () {
        if (!drag) return;
        drag = null;
        screenEl.classList.remove("dragging");
        changed();
    });

    function closeWindow(w) {
        state.windows = state.windows.filter(function (o) { return o !== w; });
        w.el.parentNode.removeChild(w.el);
        if (w.appId && !mirror()) post("appClosed", { app: w.appId });
        if (w.kiosk && !mirror()) { post("close"); return; }
        changed();
        focusWindow(topWindow());
        renderDock();
    }

    function sendToApp(w, message) {
        if (!w.iframe) return;
        if (!w.loaded) { w.queue.push(message); return; }
        try { w.iframe.contentWindow.postMessage(message, "*"); } catch (err) {}
    }

    // ------------------------------------------------------------------ Apper
    function openApp(id) {
        closeMenus();
        if (id === "finder") return openFinder("apps");
        if (id === "trash") {
            return openWindow({ key: "trash", title: "Søppel", width: 480, height: 300, recipe: { t: "app", id: "trash" },
                html: '<div class="center-note">' + STROKE(GLYPHS.trash) + "<span>Søppelkassen er tom.</span></div>" });
        }
        if (id === "settings") return openSettings();
        if (id === "games") {
            return openWindow({ key: "games", title: "Spill", url: ARCADE.url, width: ARCADE.width, height: ARCADE.height, recipe: { t: "app", id: "games" },
                designWidth: ARCADE.designWidth, designHeight: ARCADE.designHeight });
        }
        var app = (state.boot.apps || []).filter(function (a) { return a.id === id; })[0];
        if (!app) return;
        // Ikke ansatt her: innlogging i stedet for appen (appen lastes aldri).
        if (app.locked || !app.url) return openLogin(app);
        return openWindow({ key: "app:" + app.id, appId: app.id, title: app.label, url: app.url, width: app.width, height: app.height, recipe: { t: "app", id: app.id },
            designWidth: app.designWidth, designHeight: app.designHeight, params: app.params });
    }

    // Innloggingen for apper man ikke har tilgang til. Den godtar aldri noe:
    // de som jobber der kommer rett inn i appen og ser den aldri. Vinduet er
    // like stort som appens eget, og fargene er appens (app.login).
    function loginStyle(app) {
        var t = app.login || {};
        var c = app.color || [];
        var vars = {
            "--lg-bg": t.background || "#0b0f16",
            "--lg-surface": t.surface || "#121822",
            "--lg-field": t.field || "#0f141c",
            "--lg-line": t.line || "#262d38",
            "--lg-accent": t.accent || c[0] || "#2f7cf6",
            "--lg-ink": t.accentText || "#ffffff",
            "--lg-text": t.text || "#ffffff",
            "--lg-muted": t.muted || "rgba(255, 255, 255, .58)"
        };
        return Object.keys(vars).map(function (k) { return k + ":" + String(vars[k]).replace(/[;"<>]/g, ""); }).join(";");
    }

    function openLogin(app) {
        return openWindow({
            key: "app:" + app.id,
            title: app.label,
            width: app.width,
            height: app.height,
            recipe: { t: "app", id: app.id },
            html: '<div class="login" style="' + loginStyle(app) + '"><div class="login-card">' + tile(app, true) +
                "<h2>" + esc(app.label) + "</h2><p>Logg inn med jobbkontoen din for å bruke " + esc(app.label) + ".</p>" +
                '<input class="login-user" placeholder="Brukernavn" spellcheck="false" autocomplete="off">' +
                '<input class="login-pass" type="password" placeholder="Passord" autocomplete="off">' +
                '<div class="login-error" hidden>Feil brukernavn eller passord.</div>' +
                '<button class="login-btn">Logg inn</button></div></div>',
            onMount: function (holder) {
                var card = holder.querySelector(".login-card");
                var btn = holder.querySelector(".login-btn");
                var error = holder.querySelector(".login-error");
                var pass = holder.querySelector(".login-pass");
                var busy = false;
                btn.addEventListener("click", function () {
                    if (busy) return;
                    busy = true;
                    btn.disabled = true;
                    btn.textContent = "Logger inn …";
                    error.hidden = true;
                    setTimeout(function () {
                        busy = false;
                        btn.disabled = false;
                        btn.textContent = "Logg inn";
                        error.hidden = false;
                        pass.value = "";
                        card.classList.remove("shake");
                        void card.offsetWidth;
                        card.classList.add("shake");
                    }, 900);
                });
                setTimeout(function () { var u = holder.querySelector(".login-user"); if (u) u.focus(); }, 50);
            }
        });
    }

    function openFinder(section) {
        var w = findWindow("finder");
        if (!w) {
            w = openWindow({ key: "finder", title: "Finder", width: 700, height: 420, recipe: { t: "finder", s: section },
                html: '<div class="finder"><div class="finder-side"></div><div class="finder-main"></div></div>' });
        } else {
            focusWindow(w);
        }
        renderFinder(w, section);
        return w;
    }

    function renderFinder(w, section) {
        if (w.recipe && w.recipe.s !== section) { w.recipe.s = section; changed(); }
        var side = w.body.querySelector(".finder-side");
        var main = w.body.querySelector(".finder-main");
        var folders = state.boot.folders || [];
        var html = "<h4>Favoritter</h4>" + '<button data-sec="apps" class="' + (section === "apps" ? "active" : "") + '">' + STROKE(GLYPHS.grid) + "Programmer</button>";
        if (folders.length) html += "<h4>Mapper</h4>";
        folders.forEach(function (f, i) {
            html += '<button data-sec="f' + i + '" class="' + (section === "f" + i ? "active" : "") + '">' + STROKE(GLYPHS.folder) + esc(f.name) + "</button>";
        });
        side.innerHTML = html;
        side.querySelectorAll("button").forEach(function (b) {
            b.addEventListener("click", function () { renderFinder(w, b.getAttribute("data-sec")); });
        });

        if (section === "apps") {
            var apps = [BUILTIN.games].concat(state.boot.apps || []).concat([BUILTIN.settings, BUILTIN.trash]);
            main.innerHTML = "<h2>Programmer</h2><div class='finder-grid'>" + apps.map(function (a) {
                return '<button class="finder-item" data-app="' + esc(a.id) + '">' + tile(a, true) + "<span>" + esc(a.label) + "</span></button>";
            }).join("") + "</div>";
            main.querySelectorAll("[data-app]").forEach(function (b) {
                b.addEventListener("click", function () { openApp(b.getAttribute("data-app")); });
            });
        } else {
            var folder = folders[Number(section.slice(1))] || { name: "", files: [] };
            var files = folder.files || [];
            main.innerHTML = "<h2>" + esc(folder.name) + "</h2>" + (files.length
                ? "<div class='finder-grid'>" + files.map(function (f, i) {
                    return '<button class="finder-item" data-file="' + i + '">' + DOC_SVG + "<span>" + esc(f.name) + "</span></button>";
                }).join("") + "</div>"
                : "<p class='finder-empty'>Mappen er tom.</p>");
            main.querySelectorAll("[data-file]").forEach(function (b) {
                b.addEventListener("click", function () { openDocument(folder, files[Number(b.getAttribute("data-file"))]); });
            });
        }
    }

    function openDocument(folder, file) {
        if (!file) return;
        return openWindow({ key: "doc:" + folder.name + "/" + file.name, title: file.name, width: 520, height: 380, recipe: { t: "doc", f: folder.name, n: file.name },
            html: '<div class="textview">' + esc(file.content || "") + "</div>" });
    }

    function openSettings() {
        var w = openWindow({ key: "settings", title: "Innstillinger", width: 560, height: 330, recipe: { t: "settings" }, html: '<div class="settings"></div>' });
        renderSettings(w);
        return w;
    }

    function renderSettings(w) {
        var box = w.body.querySelector(".settings");
        if (!box) return;
        var walls = (state.boot.wallpapers || ["bolge"]).map(function (name) {
            return '<button data-wall="' + esc(name) + '" class="' + (state.prefs.wallpaper === name ? "active" : "") + '"><span class="wallpaper wp-' + esc(name) + '"></span></button>';
        }).join("");
        box.innerHTML = "<h3>Utseende</h3><div class='seg'>" +
            '<button data-theme="light" class="' + (state.prefs.theme === "light" ? "active" : "") + '">Lyst</button>' +
            '<button data-theme="dark" class="' + (state.prefs.theme === "dark" ? "active" : "") + '">Mørkt</button></div>' +
            "<h3>Bakgrunn</h3><div class='walls'>" + walls + "</div>";
        box.querySelectorAll("[data-theme]").forEach(function (b) {
            b.addEventListener("click", function () { setPrefs({ theme: b.getAttribute("data-theme") }); renderSettings(w); });
        });
        box.querySelectorAll("[data-wall]").forEach(function (b) {
            b.addEventListener("click", function () { setPrefs({ wallpaper: b.getAttribute("data-wall") }); renderSettings(w); });
        });
    }

    function setPrefs(change) {
        if (change.theme) state.prefs.theme = change.theme;
        if (change.wallpaper) state.prefs.wallpaper = change.wallpaper;
        applyPrefs();
        if (!mirror()) post("setPrefs", state.prefs);
        changed();
    }

    function openAbout() {
        return openWindow({ key: "about", title: "Om denne maskinen", width: 380, height: 280, recipe: { t: "about" },
            html: '<div class="about">' + LOGO(state.prefs.theme === "dark" ? "#f2f4f7" : "#1b1f27") +
                "<strong>FruitOS</strong><span>" + esc(state.boot.machine.label) + "</span><span>Versjon 1.0</span></div>" });
    }

    // ------------------------------------------------------------------ Dock
    function dockItems() {
        return [BUILTIN.finder, BUILTIN.games].concat(state.boot ? state.boot.apps || [] : []).concat(["sep", BUILTIN.trash]);
    }

    function renderDock() {
        if (!state.boot) return;
        var running = {};
        state.windows.forEach(function (w) { running[w.appId || w.key] = true; });
        var dock = $("dock");
        dock.innerHTML = dockItems().map(function (item) {
            if (item === "sep") return '<span class="dock-sep"></span>';
            var isRunning = running[item.id] || running["app:" + item.id];
            return '<button class="dock-item' + (isRunning ? " running" : "") + '" data-dock="' + esc(item.id) + '"><span class="tip">' + esc(item.label) + "</span>" + tile(item) + '<span class="dot"></span></button>';
        }).join("");
        dock.querySelectorAll("[data-dock]").forEach(function (b) {
            b.addEventListener("click", function (e) { e.stopPropagation(); openApp(b.getAttribute("data-dock")); });
        });
    }

    // ------------------------------------------------------------------ Menyer
    var openMenu = null;
    function closeMenus() {
        $("dropdown").hidden = true;
        document.querySelectorAll(".menubar .item").forEach(function (i) { i.classList.remove("open"); });
        openMenu = null;
    }

    function menuItems(name) {
        var top = topWindow();
        if (name === "fruit") return [
            { label: "Om denne maskinen", run: openAbout },
            "-",
            { label: "Innstillinger …", run: openSettings },
            "-",
            { label: "Gå fra maskinen", run: function () { if (!mirror()) post("close"); } }
        ];
        if (name === "fil") return [
            { label: "Nytt Finder-vindu", run: function () { openFinder("apps"); } },
            { label: "Lukk vindu", run: top ? function () { closeWindow(top); } : null }
        ];
        if (name === "vindu") {
            var list = [
                { label: "Minimer", run: top ? function () { top.el.classList.add("minimized"); focusWindow(topWindow()); } : null },
                { label: "Zoom", run: top ? function () { top.el.classList.toggle("maximized"); updateDock(); } : null },
                "-"
            ];
            state.windows.forEach(function (w) { list.push({ label: w.title, run: function () { focusWindow(w); } }); });
            return list;
        }
        if (name === "hjelp") return [{ label: "FruitOS-hjelp", run: openHelp }];
        return [{ label: "Angre", run: null }, { label: "Gjør om", run: null }, "-", { label: "Kopier", run: null }, { label: "Lim inn", run: null }];
    }

    function openHelp() {
        return openWindow({ key: "help", title: "FruitOS-hjelp", width: 520, height: 320, recipe: { t: "help" }, html: '<div class="textview">Klikk på ikonene i dokken for å åpne programmer.\n\nFinder viser alle programmer og mappene på denne maskinen.\nSpill åpner arkaden med alle spillene.\nProgrammer for de som jobber her krever innlogging.\n\nTrykk Esc for å gå fra maskinen.</div>' });
    }

    document.querySelectorAll(".menubar .item").forEach(function (item) {
        item.addEventListener("click", function (e) {
            e.stopPropagation();
            var name = item.getAttribute("data-menu");
            if (openMenu === name) { closeMenus(); return; }
            closeMenus();
            openMenu = name;
            item.classList.add("open");
            var dd = $("dropdown");
            var entries = menuItems(name);
            dd.innerHTML = entries.map(function (m, i) {
                return m === "-" ? "<hr>" : '<button data-i="' + i + '"' + (m.run ? "" : " disabled") + ">" + esc(m.label) + "</button>";
            }).join("");
            dd.style.left = ((item.getBoundingClientRect().left - offX) / zoom) + "px";
            dd.hidden = false;
            dd.querySelectorAll("[data-i]").forEach(function (b) {
                b.addEventListener("click", function (ev) {
                    ev.stopPropagation();
                    var entry = entries[Number(b.getAttribute("data-i"))];
                    closeMenus();
                    if (entry && entry.run) entry.run();
                });
            });
        });
    });

    document.addEventListener("mousedown", function (e) {
        if (!e.target.closest(".dropdown") && !e.target.closest(".menubar")) closeMenus();
        if (!e.target.closest(".desk-icon")) document.querySelectorAll(".desk-icon.selected").forEach(function (d) { d.classList.remove("selected"); });
    });

    // ------------------------------------------------------------------ Skrivebord
    function renderDesktop() {
        var folders = state.boot.folders || [];
        $("deskIcons").innerHTML = folders.map(function (f, i) {
            return '<button class="desk-icon" data-folder="' + i + '">' + FOLDER_SVG + "<span>" + esc(f.name) + "</span></button>";
        }).join("");
        $("deskIcons").querySelectorAll("[data-folder]").forEach(function (b) {
            b.addEventListener("click", function () {
                if (b.classList.contains("selected")) { openFinder("f" + b.getAttribute("data-folder")); return; }
                document.querySelectorAll(".desk-icon.selected").forEach(function (d) { d.classList.remove("selected"); });
                b.classList.add("selected");
            });
        });
    }

    // ------------------------------------------------------------------ Speiling
    // Tilskuer: gjenskap eierens vinduer (samme vinduer, plass, rekkefølge).
    var appBuffer = {};
    function openRecipe(r) {
        if (!r) return null;
        if (r.t === "app") return openApp(r.id);
        if (r.t === "finder") return openFinder(r.s || "apps");
        if (r.t === "settings") return openSettings();
        if (r.t === "about") return openAbout();
        if (r.t === "help") return openHelp();
        if (r.t === "doc") {
            var folder = (state.boot.folders || []).filter(function (f) { return f.name === r.f; })[0];
            var file = folder && (folder.files || []).filter(function (f) { return f.name === r.n; })[0];
            return folder && file ? openDocument(folder, file) : null;
        }
        return null;
    }
    function applySnapshot(snap) {
        if (!snap || !Array.isArray(snap.windows)) return;
        if (snap.prefs) {
            state.prefs.theme = snap.prefs.theme === "dark" ? "dark" : "light";
            if (snap.prefs.wallpaper) state.prefs.wallpaper = String(snap.prefs.wallpaper);
            applyPrefs();
        }
        var keep = {};
        snap.windows.slice().sort(function (a, b) { return a.z - b.z; }).forEach(function (s) {
            keep[s.key] = true;
            var w = findWindow(s.key) || openRecipe(s.recipe);
            if (!w || w.key !== s.key) return;
            if (s.recipe && s.recipe.t === "finder" && w.recipe && w.recipe.s !== s.recipe.s) renderFinder(w, s.recipe.s);
            if (s.left) w.el.style.left = s.left;
            if (s.top) w.el.style.top = s.top;
            if (s.width) w.el.style.width = s.width;
            if (s.height) w.el.style.height = s.height;
            w.el.classList.toggle("maximized", !!s.max);
            w.el.classList.toggle("minimized", !!s.min);
            state.z += 1;
            w.el.style.zIndex = state.z;
        });
        state.windows.slice().forEach(function (w) { if (!keep[w.key]) closeWindow(w); });
        state.windows.forEach(function (w) { w.el.classList.toggle("focused", w.key === snap.focused); });
        closeMenus();
        renderDock();
        updateDock();
    }

    // ------------------------------------------------------------------ Varsler
    // Små varsler øverst til høyre (f.eks. «Deler levert» fra en app).
    function toast(text, kind) {
        var box = $("toasts");
        var el = document.createElement("div");
        el.className = "toast" + (kind === "error" ? " error" : "");
        el.innerHTML = '<span class="t-ic">' + STROKE(kind === "error" ? '<path d="M18 6 6 18"/><path d="m6 6 12 12"/>' : '<path d="M20 6 9 17l-5-5"/>', "#fff", 3) +
            "</span><span>" + esc(text) + "</span>";
        box.appendChild(el);
        while (box.children.length > 4) box.removeChild(box.firstChild);
        setTimeout(function () { el.classList.add("out"); }, 2800);
        setTimeout(function () { if (el.parentNode) el.parentNode.removeChild(el); }, 3200);
    }

    // ------------------------------------------------------------------ Tastatur
    function applyKeyToInput(input, k) {
        var start = input.selectionStart == null ? input.value.length : input.selectionStart;
        var end = input.selectionEnd == null ? start : input.selectionEnd;
        var v = input.value;
        if (k.key === "Backspace") {
            if (start !== end) { input.value = v.slice(0, start) + v.slice(end); }
            else if (start > 0) { input.value = v.slice(0, start - 1) + v.slice(end); start -= 1; }
        } else if (k.key === "ArrowLeft") { start = Math.max(0, start - 1); }
        else if (k.key === "ArrowRight") { start = Math.min(v.length, end + 1); }
        else if (k.key.length === 1 && !k.ctrl) { input.value = v.slice(0, start) + k.key + v.slice(end); start += 1; }
        else return;
        input.setSelectionRange(start, start);
        input.dispatchEvent(new Event("input", { bubbles: true }));
    }

    function handleKey(k) {
        if (!k || !k.key) return;
        var active = document.activeElement;
        if (k.key === "Escape") {
            if (!$("dropdown").hidden) { closeMenus(); return; }
            if (active && (active.tagName === "INPUT" || active.tagName === "TEXTAREA")) { active.blur(); return; }
            var top = topWindow();
            // Apper som styrer Esc selv (f.eks. Spill: tilbake til biblioteket).
            if (top && top.captureEsc) { sendToApp(top, { fruitos: "key", key: k.key, shift: k.shift, ctrl: k.ctrl }); return; }
            if (top && top.iframe) { sendToApp(top, { fruitos: "key", key: k.key, shift: k.shift, ctrl: k.ctrl }); }
            if (!mirror()) post("close");
            return;
        }
        if (active && active.tagName === "INPUT" && active.closest(".login")) {
            var form = active.closest(".login");
            if (k.key === "Enter") { form.querySelector(".login-btn").click(); return; }
            if (k.key === "Tab") { (active.classList.contains("login-user") ? form.querySelector(".login-pass") : form.querySelector(".login-user")).focus(); return; }
        }
        if (active && (active.tagName === "INPUT" || active.tagName === "TEXTAREA")) { applyKeyToInput(active, k); return; }
        var w = topWindow();
        if (w && w.iframe) sendToApp(w, { fruitos: "key", key: k.key, shift: k.shift, ctrl: k.ctrl });
    }

    // ------------------------------------------------------------------ Oppstart
    // Kiosk: sier fra til spillet når appen er tegnet, så skjermen byttes fra
    // ventebildet rett til appen (ikke til et tomt skrivebord først).
    var kioskSent = null;
    function kioskReady() {
        if (kioskSent === state.boot || mirror()) return;
        kioskSent = state.boot;
        requestAnimationFrame(function () { requestAnimationFrame(function () { post("kioskReady"); }); });
    }

    function boot(data, quiet) {
        state.boot = data;
        // Tilskuere får pekeren ~10 ganger i sekundet; den glir mellom punktene.
        document.body.classList.toggle("mirror", mirror());
        document.body.classList.toggle("kiosk", !!data.kiosk);
        state.windows.forEach(function (w) { if (w.el.parentNode) w.el.parentNode.removeChild(w.el); });
        state.windows = [];
        state.prefs.theme = data.theme === "dark" ? "dark" : "light";
        state.prefs.wallpaper = data.wallpaper || "bolge";
        closeMenus();
        applyPrefs();
        renderDesktop();
        renderDock();

        var b = $("boot");
        b.classList.remove("fade", "run");
        void b.offsetWidth;
        if (quiet) { b.classList.add("fade"); return; }

        // Maskiner/props kan starte en app automatisk (f.eks. bilkjøp i
        // fullskjerm på infotabletten), bare hvis appen finnes på maskinen.
        var auto = data.autostart;
        if (data.kiosk) {
            // Kiosk: ingen oppstartsanimasjon og ikke noe skrivebord å vise;
            // appen lastes med en gang (ventebildet står på skjermen så lenge).
            b.classList.add("fade");
            var kw = auto && auto.id ? openApp(auto.id) : null;
            if (kw && kw.el) { if (auto.fullscreen) kw.el.classList.add("maximized"); }
            // Ingen app-vindu (f.eks. innlogging): skjermen er klar nå.
            if (!kw || !kw.iframe) kioskReady();
            return;
        }
        b.classList.add("run");
        setTimeout(function () { b.classList.add("fade"); }, 1100);
        if (auto && auto.id) {
            setTimeout(function () {
                if (state.boot !== data) return;
                var w = openApp(auto.id);
                if (w && auto.fullscreen) { w.el.classList.add("maximized"); updateDock(); }
            }, 1150);
        }
    }

    function shutdown() {
        var b = $("boot");
        b.classList.remove("run", "fade");
        closeMenus();
    }

    window.addEventListener("message", function (event) {
        var m = event.data || {};
        // Meldinger fra app-iframes (f.eks. lukk-knapp i en app)
        if (m.fruitosApp && event.source) {
            var from = state.windows.filter(function (w) { return w.iframe && w.iframe.contentWindow === event.source; })[0];
            if (from && m.fruitosApp === "close") closeWindow(from);
            if (from && m.fruitosApp === "captureEscape") from.captureEsc = m.on === true;
            if (from && m.fruitosApp === "ready" && from.kiosk) kioskReady();
            if (from && m.fruitosApp === "notify" && m.text) toast(String(m.text).slice(0, 120), m.kind);
            if (from && m.fruitosApp === "cursor") {
                var frame = from.iframe;
                var scaleX = m.w ? frame.offsetWidth / m.w : 1;
                var scaleY = m.h ? frame.offsetHeight / m.h : 1;
                var left = from.el.offsetLeft + from.el.clientLeft + from.body.offsetLeft + frame.offsetLeft;
                var top = from.el.offsetTop + from.el.clientTop + from.body.offsetTop + frame.offsetTop;
                cursor.style.transform = "translate(" + (left + m.x * scaleX) + "px," + (top + m.y * scaleY) + "px)";
            }
            return;
        }
        if (m.type === "boot") { watching = false; appBuffer = {}; boot(m.data || {}, m.quiet === true); }
        else if (m.type === "snapshot") { if (mirror()) applySnapshot(m.data); }
        else if (m.type === "mirrorWatch") { watching = m.on === true; if (watching) post("snapshot", snapshot()); }
        else if (m.type === "shutdown") shutdown();
        else if (m.type === "light") {
            // Kveld/natt: hele skjermen (også apper og musepekeren) dempes litt.
            // Endres i små steg (2 %) uten overgang: en overgang tegnet hele
            // skjermen på nytt hver frame i flere sekunder.
            var l = Number(m.level);
            lightLevel = l > 0 && l < 1 ? l : 1;
            applyFilter();
        }
        else if (m.type === "key") handleKey(m.data);
        else if (m.type === "app") {
            var hit = false;
            state.windows.forEach(function (w) { if (w.appId === m.app) { sendToApp(w, m.data); hit = true; } });
            // Tilskuer: vinduet kommer kanskje med neste øyeblikksbilde.
            if (!hit && mirror()) {
                var list = appBuffer[m.app] || (appBuffer[m.app] = []);
                list.push(m.data);
                if (list.length > 5) list.shift();
            }
        }
    });

    post("osReady");

    // Forhåndsvisning i vanlig nettleser (uten FiveM): ?preview=1
    if (/[?&]preview=1/.test(location.search)) {
        boot({
            machine: { id: 1, label: "Politiet – Kontor" },
            theme: /dark/.test(location.search) ? "dark" : "light",
            wallpaper: "bolge",
            wallpapers: ["bolge", "natt", "solnedgang", "skog", "grafitt"],
            user: "Kari Nordmann",
            folders: [{ name: "Rutiner", files: [{ name: "Beslag.txt", content: "Rutine for beslag\n\n1. Registrer beslaget." }] }, { name: "Kontakter", files: [] }],
            apps: [
                { id: "bilkjop", label: "Bilkjøp", icon: "car", color: ["#27d3e6", "#008ea3"], locked: true, width: 980, height: 520,
                    login: { background: "#080c12", surface: "#0c1119", field: "#121924", line: "#262b33", accent: "#00b4c8", accentText: "#041014" } },
                { id: "sjefsmeny", label: "Sjefsmeny", icon: "boss", color: ["#8c7bff", "#5337d6"], url: "about:blank", width: 880, height: 452 }
            ]
        });
    }
})();
