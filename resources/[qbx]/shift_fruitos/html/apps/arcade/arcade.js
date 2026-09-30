(function () {
    "use strict";
    var GAMES = window.ArcadeGames || [];
    var $ = function (id) { return document.getElementById(id); };

    function svg(paths, width) {
        return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="' + (width || 2) + '" stroke-linecap="round" stroke-linejoin="round">' + paths + "</svg>";
    }
    var ICONS = {
        pad: '<line x1="6" x2="10" y1="12" y2="12"/><line x1="8" x2="8" y1="10" y2="14"/><line x1="15" x2="15.01" y1="13" y2="13"/><line x1="18" x2="18.01" y1="11" y2="11"/><rect width="20" height="12" x="2" y="6" rx="2"/>',
        arrow: '<path d="M5 12h14"/><path d="m13 6 6 6-6 6"/>',
        close: '<path d="M18 6 6 18"/><path d="m6 6 12 12"/>',
        nav: '<path d="M12 2v20"/><path d="M2 12h20"/><path d="m9 5 3-3 3 3"/><path d="m9 19 3 3 3-3"/><path d="m5 9-3 3 3 3"/><path d="m19 9 3 3-3 3"/>',
        enter: '<path d="M20 5v7a2 2 0 0 1-2 2H5"/><path d="m9 10-4 4 4 4"/>'
    };
    function esc(v) { return String(v == null ? "" : v).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;"); }
    function num(v) { return String(Math.floor(Number(v) || 0)).replace(/\B(?=(\d{3})+(?!\d))/g, " "); }
    function keycap(k) {
        if (k === "NAV") return svg(ICONS.nav, 2.2);
        if (k === "ENTER") return svg(ICONS.enter, 2.4);
        return esc(k);
    }
    function hints(list) {
        return list.map(function (h) {
            return '<span class="hint"><span class="key">' + keycap(h[0]) + "</span>" + esc(h[1]) + "</span>";
        }).join('<span class="sep"></span>');
    }
    function post(name, data) {
        return fetch("https://shift_fruitos/" + name, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(data || {}) })
            .then(function (r) { return r.json(); }).catch(function () { return []; });
    }

    // Tilskuer (står ved maskinen): ser biblioteket, men spillene kjører bare
    // hos den som sitter der (tilfeldighetene ville blitt ulike).
    var MIRROR = !!(window.FruitOS && FruitOS.mirror);

    // Esc styres her (tilbake til spillene / lukk vinduet) i stedet for å gå fra maskinen.
    if (window.FruitOS && FruitOS.captureEscape) FruitOS.captureEscape(true);

    // ------------------------------------------------------------------ Bibliotek
    var view = "library", selected = 0;
    var COLS = 3;

    $("libIcon").innerHTML = svg(ICONS.pad);
    $("libHints").innerHTML = hints([["NAV", "Naviger"], ["ENTER", "Velg"], ["ESC", "Tilbake"]]);
    $("back").innerHTML = svg(ICONS.close, 2.4);

    function renderLibrary() {
        $("cards").innerHTML = GAMES.map(function (g, i) {
            return '<button class="card' + (i === selected ? " selected" : "") + '" data-i="' + i + '">' +
                '<span class="icon">' + svg(g.icon) + '</span><span class="arrow">' + svg(ICONS.arrow) + "</span>" +
                "<span><b>" + esc(g.title) + "</b><small>" + esc(g.subtitle) + "</small></span></button>";
        }).join("");
        $("cards").querySelectorAll(".card").forEach(function (card) {
            var i = Number(card.getAttribute("data-i"));
            card.addEventListener("mouseenter", function () { select(i); });
            card.addEventListener("click", function () { openGame(i); });
        });
    }
    function select(i) {
        selected = (i + GAMES.length) % GAMES.length;
        $("cards").querySelectorAll(".card").forEach(function (card, j) { card.classList.toggle("selected", j === selected); });
    }
    function showLibrary() {
        stopLoop();
        view = "library";
        current = null; inst = null;
        $("game").hidden = true;
        $("library").hidden = false;
        select(selected);
    }

    // ------------------------------------------------------------------ Spill
    var current = null, inst = null, runState = "idle", score = 0, time = 0;
    var raf = null, last = 0;
    var canvas = $("canvas"), ctx = canvas.getContext("2d");
    var fitInfo = { cw: 1, ch: 1, ratio: 1, scale: 1, ox: 0, oy: 0 };

    var api = {
        addScore: function (n) { score += n; },
        end: function () { finishRun(); }
    };

    // Verdenen skaleres til spillflaten og midtstilles (svarte kanter rundt).
    function fit() {
        if (!current) return;
        var stage = $("stage");
        var cw = Math.max(1, stage.clientWidth), ch = Math.max(1, stage.clientHeight);
        var ratio = (window.devicePixelRatio || 1) * ((window.FruitOS && FruitOS.zoom) || 1);
        canvas.width = Math.round(cw * ratio);
        canvas.height = Math.round(ch * ratio);
        var w = current.world;
        var scale = Math.min(cw / w.w, ch / w.h);
        fitInfo = { cw: cw, ch: ch, ratio: ratio, scale: scale, ox: (cw - w.w * scale) / 2, oy: (ch - w.h * scale) / 2 };
        draw();
    }
    window.addEventListener("resize", fit);
    document.addEventListener("fruitos:zoom", fit);

    function draw() {
        if (!inst) return;
        var f = fitInfo;
        ctx.setTransform(1, 0, 0, 1, 0, 0);
        ctx.fillStyle = "#000";
        ctx.fillRect(0, 0, canvas.width, canvas.height);
        ctx.setTransform(f.ratio * f.scale, 0, 0, f.ratio * f.scale, f.ratio * f.ox, f.ratio * f.oy);
        ctx.save();
        ctx.beginPath(); ctx.rect(0, 0, current.world.w, current.world.h); ctx.clip();
        inst.draw(ctx);
        ctx.restore();
    }

    function hud() {
        var t = Math.floor(time);
        $("time").textContent = Math.floor(t / 60) + ":" + ("0" + (t % 60)).slice(-2);
        $("score").textContent = num(score);
    }

    // Løkka går bare mens en runde pågår.
    function loop(ts) {
        var dt = Math.min(0.05, Math.max(0, (ts - last) / 1000));
        last = ts;
        if (runState === "running") {
            time += dt;
            inst.update(dt);
        }
        draw();
        hud();
        raf = runState === "running" ? requestAnimationFrame(loop) : null;
    }
    function stopLoop() {
        if (raf) cancelAnimationFrame(raf);
        raf = null;
    }

    function renderTop(list) {
        list = Array.isArray(list) ? list : [];
        $("top").innerHTML = list.length ? list.slice(0, 10).map(function (r, i) {
            return "<li><span>" + (i + 1) + ". " + esc(r.name) + "</span><em>" + num(r.score) + "</em></li>";
        }).join("") : '<li class="empty">Ingen poeng ennå</li>';
    }

    function showOverlay(finished) {
        $("ovTitle").textContent = finished ? "Runde ferdig" : current.title;
        $("ovText").textContent = MIRROR ? "Spilles av den som sitter ved maskinen." : current.info;
        $("startBtn").hidden = MIRROR;
        $("ovResult").hidden = !finished;
        $("ovResult").textContent = finished ? "Du fikk " + num(score) + " poeng" : "";
        $("overlay").hidden = false;
        $("gameHints").innerHTML = MIRROR ? "" : hints(current.hints.idle.concat([["ESC", "Tilbake til spill"]]));
    }

    function openGame(i) {
        current = GAMES[i];
        if (!current) return;
        selected = i;
        view = "game";
        $("library").hidden = true;
        $("game").hidden = false;
        $("gameIcon").innerHTML = svg(current.icon);
        $("gameIcon").style.background = current.tint[0];
        $("gameIcon").style.color = current.tint[1];
        $("gameTitle").textContent = current.title;
        $("gameSub").textContent = current.subtitle;
        inst = current.create(api);
        runState = "idle"; score = 0; time = 0;
        hud();
        showOverlay(false);
        renderTop([]);
        post("getScores", { game: current.id }).then(renderTop);
        fit();
    }

    function startRun() {
        if (!inst || MIRROR) return;
        inst.start();
        score = 0; time = 0;
        runState = "running";
        $("overlay").hidden = true;
        $("gameHints").innerHTML = hints(current.hints.run.concat([["ESC", "Tilbake til spill"]]));
        last = performance.now();
        if (!raf) raf = requestAnimationFrame(loop);
    }

    function finishRun() {
        if (runState !== "running") return;
        runState = "over";
        var game = current, final = Math.floor(score);
        showOverlay(true);
        if (final > 0) post("submitScore", { game: game.id, score: final }).then(function (list) { if (current === game) renderTop(list); });
    }

    $("startBtn").addEventListener("click", startRun);
    $("back").addEventListener("click", showLibrary);

    function toWorld(e) {
        var rect = canvas.getBoundingClientRect();
        var cx = (e.clientX - rect.left) / (rect.width || 1) * fitInfo.cw;
        var cy = (e.clientY - rect.top) / (rect.height || 1) * fitInfo.ch;
        return { x: (cx - fitInfo.ox) / fitInfo.scale, y: (cy - fitInfo.oy) / fitInfo.scale };
    }
    canvas.addEventListener("mousedown", function (e) {
        if (runState !== "running" || !inst.pointer) return;
        var p = toWorld(e);
        inst.pointer("down", p.x, p.y);
    });
    canvas.addEventListener("mousemove", function (e) {
        if (runState !== "running" || !inst.pointer) return;
        var p = toWorld(e);
        inst.pointer("move", p.x, p.y);
    });

    // ------------------------------------------------------------------ Tastatur
    document.addEventListener("keydown", function (e) {
        var k = e.key;
        if (view === "library") {
            if (k === "ArrowRight" || k === "d" || k === "D") select(selected + 1);
            else if (k === "ArrowLeft" || k === "a" || k === "A") select(selected - 1);
            else if (k === "ArrowDown" || k === "s" || k === "S") select(Math.min(GAMES.length - 1, selected + COLS));
            else if (k === "ArrowUp" || k === "w" || k === "W") select(Math.max(0, selected - COLS));
            else if (k === "Enter" || k === " ") openGame(selected);
            else if (k === "Escape" && window.FruitOS) FruitOS.close();
            return;
        }
        if (k === "Escape") { showLibrary(); return; }
        if (runState !== "running") {
            if (k === " " || k === "Enter") { startRun(); return; }
            // Slange og 2048 starter også på piltastene.
            if (current.startOnKey && current.startOnKey(k)) { startRun(); if (inst.key) inst.key(k); draw(); }
            return;
        }
        if (inst.key) inst.key(k);
        if (!raf) draw();
    });

    renderLibrary();
    showLibrary();
})();
