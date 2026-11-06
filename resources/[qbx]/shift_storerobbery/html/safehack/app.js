/* Tresor Service – safehack på PC-en i butikken (shift_storerobbery).
 * PC-en er koblet til safens elektroniske lås. I servicemodus testes firesifrede koder,
 * og låsen svarer per siffer: riktig plass / feil plass / ikke i koden.
 * Koden finnes bare på serveren; appen viser bare og sender tester.
 */
(function () {
    "use strict";

    var RESOURCE = (location.hostname && location.hostname !== "localhost" && location.hostname.indexOf(".") === -1)
        ? location.hostname : "shift_storerobbery";
    var $ = function (id) { return document.getElementById(id); };
    var LENGTH = 4;

    // ---------------------------------------------------------------- hjelpere
    function post(name, data) {
        return fetch("https://" + RESOURCE + "/" + name, {
            method: "POST",
            headers: { "Content-Type": "application/json; charset=UTF-8" },
            body: JSON.stringify(data || {})
        }).then(function (r) { return r.json(); }).catch(function () { return { error: "net" }; });
    }

    var view = "intro";
    function show(id) {
        view = id;
        ["intro", "msg", "crack", "done", "alarm"].forEach(function (v) { $(v).classList.toggle("hidden", v !== id); });
        document.body.classList.toggle("alarm", id === "alarm");
        renderKeys();
    }

    function message(title, text, opts) {
        opts = opts || {};
        $("msgTitle").textContent = title;
        $("msgText").textContent = text || "";
        $("msg").querySelector(".band").classList.toggle("alarm", !!opts.alarm);
        var btn = $("msgBtn");
        btn.classList.toggle("hidden", !opts.button);
        btn.textContent = opts.button || "";
        btn.onclick = opts.onButton || null;
        show("msg");
    }

    // Fyller hele skjermen uansett format: minst 1000 × 600 designpiksler,
    // og den lengste siden vokser (bred laptop 2:1, PC-skjerm 4:3 eller 16:9).
    function fit() {
        var W = window.innerWidth, H = window.innerHeight;
        if (!(W > 0 && H > 0)) return;
        // Minst 1000 designpiksler bredt (1200 på brede skjermer), så alt blir større på 4:3
        var s = Math.min(W / 1000, H / 600);
        var screen = $("screen");
        screen.style.width = (W / s) + "px";
        screen.style.height = (H / s) + "px";
        screen.style.transform = "scale(" + s + ")";
        screen.style.left = "0px";
        screen.style.top = "0px";
    }
    // FruitOS endrer vindusstørrelsen når appen går til fullskjerm, og resize kommer
    // ikke alltid etterpå i DUI. Mål derfor på nytt jevnlig (billig) i tillegg.
    var lastSize = "";
    function refit() {
        var size = window.innerWidth + "x" + window.innerHeight;
        if (size !== lastSize) { lastSize = size; fit(); }
    }
    window.addEventListener("resize", fit);
    window.addEventListener("load", fit);
    document.addEventListener("fruitos:zoom", fit);
    setInterval(refit, 500);
    fit();

    function clock() {
        var d = new Date();
        $("clock").textContent = ("0" + d.getHours()).slice(-2) + ":" + ("0" + d.getMinutes()).slice(-2) + ":" + ("0" + d.getSeconds()).slice(-2);
    }
    setInterval(clock, 1000);
    clock();

    // Statusprikken blinker ved å bytte en klasse (billigere enn en uendelig CSS-animasjon)
    setInterval(function () { document.body.classList.toggle("blink"); }, 800);

    function setLink(on, text) {
        $("link").textContent = text;
        document.querySelector(".status .dot").classList.toggle("off", !on);
    }

    function renderKeys() {
        var k = function (key, text) { return '<span class="k">' + key + "</span> " + text; };
        var sep = " <i>/</i> ";
        var parts;
        if (view === "crack") parts = [k("0–9", "TAST"), k("ENTER", "TEST KODE"), k("BACKSPACE", "SLETT"), k("ESC", "GÅ FRA")];
        else if (view === "intro") parts = [k("ENTER", "KOBLE TIL"), k("ESC", "GÅ FRA")];
        else parts = [k("ESC", "GÅ FRA")];
        $("keys").innerHTML = parts.join(sep);
    }

    // ---------------------------------------------------------------- tilstand
    var st = {
        maxGuesses: 6, guesses: 6,
        history: [],      // { code, result: [hit|near|miss] }
        input: "",
        busy: false,
        deadline: 0, timeLimit: 90, timerId: null,
        known: {}         // siffer -> hit | near | miss (beste kunnskap)
    };

    function rank(s) { return s === "hit" ? 3 : s === "near" ? 2 : s === "miss" ? 1 : 0; }

    function learn(code, result) {
        for (var i = 0; i < LENGTH; i++) {
            var d = code.charAt(i), r = result[i];
            if (rank(r) > rank(st.known[d])) st.known[d] = r;
        }
    }

    function log(text, cls) {
        var row = document.createElement("div");
        if (cls) row.className = cls;
        row.textContent = text;
        var box = $("log");
        box.appendChild(row);
        while (box.children.length > 9) box.removeChild(box.firstChild);
    }

    function verdict(result) {
        var hit = 0, near = 0;
        result.forEach(function (r) { if (r === "hit") hit++; else if (r === "near") near++; });
        return hit + " RIKTIG / " + near + " FEIL PLASS";
    }

    // ---------------------------------------------------------------- tegning
    function renderBoard() {
        var html = "";
        for (var row = 0; row < st.maxGuesses; row++) {
            var h = st.history[row];
            var current = !h && row === st.history.length;
            html += '<div class="row' + (current ? " current" : "") + '" data-row="' + row + '">';
            html += '<span class="no">TEST ' + (row + 1) + "</span>";
            for (var i = 0; i < LENGTH; i++) {
                if (h) {
                    html += '<span class="cell ' + h.result[i] + '">' + h.code.charAt(i) + "</span>";
                } else if (current) {
                    var ch = st.input.charAt(i);
                    var cls = ch ? "typed" : "";
                    if (i === st.input.length) cls += " cursor";
                    html += '<span class="cell ' + cls + '">' + (ch || "") + "</span>";
                } else {
                    html += '<span class="cell"></span>';
                }
            }
            html += '<span class="verdict">' + (h ? verdict(h.result) : "") + "</span>";
            html += "</div>";
        }
        $("rows").innerHTML = html;
        $("guessCount").textContent = st.history.length + " / " + st.maxGuesses;
    }

    function renderPad() {
        var html = "";
        "1234567890".split("").forEach(function (d) {
            html += '<div class="key ' + (st.known[d] || "") + '" data-digit="' + d + '">' + d + "</div>";
        });
        html += '<div class="key del" data-act="del">SLETT</div>';
        html += '<div class="key test" data-act="test">TEST KODE</div>';
        $("pad").innerHTML = html;
    }

    $("pad").addEventListener("click", function (e) {
        var el = e.target.closest(".key");
        if (!el) return;
        if (el.dataset.digit) type(el.dataset.digit);
        else if (el.dataset.act === "del") erase();
        else if (el.dataset.act === "test") submit();
    });

    // ---------------------------------------------------------------- tid
    function stopTimer() { if (st.timerId) { clearInterval(st.timerId); st.timerId = null; } }

    function startTimer(seconds, limit) {
        stopTimer();
        st.timeLimit = limit || st.timeLimit;
        st.deadline = Date.now() + seconds * 1000;
        var tickTimer = function () {
            var left = Math.max(0, Math.ceil((st.deadline - Date.now()) / 1000));
            $("timeLeft").textContent = left + " S";
            var fill = $("timerFill");
            fill.style.width = (100 * left / st.timeLimit) + "%";
            fill.classList.toggle("low", left <= 15);
            if (left <= 0) {
                stopTimer();
                expire();
            }
        };
        tickTimer();
        st.timerId = setInterval(tickTimer, 250);
    }

    // ---------------------------------------------------------------- handlinger
    function type(d) {
        if (view !== "crack" || st.busy || st.input.length >= LENGTH) return;
        st.input += d;
        renderBoard();
    }

    function erase() {
        if (view !== "crack" || st.busy || !st.input.length) return;
        st.input = st.input.slice(0, -1);
        renderBoard();
    }

    function shakeCurrent() {
        var row = document.querySelector(".row.current");
        if (!row) return;
        row.classList.remove("shake");
        void row.offsetWidth;
        row.classList.add("shake");
    }

    function submit() {
        if (view !== "crack" || st.busy) return;
        if (st.input.length < LENGTH) { shakeCurrent(); return; }
        var code = st.input;
        st.busy = true;
        post("safeGuess", { code: code }).then(function (res) {
            st.busy = false;
            if (handleError(res)) return;
            if (res.solved) return solved(res);
            if (res.result) {
                st.history.push({ code: code, result: res.result });
                learn(code, res.result);
                st.input = "";
                renderBoard();
                renderPad();
                log("TEST " + code + "  ›  " + verdict(res.result), res.correct ? "ok" : "bad");
            }
            if (res.correct) return solved(res);
            if (res.failed) return failed(res);
            if (typeof res.guesses === "number") st.guesses = res.guesses;
        });
    }

    function expire() {
        if (view !== "crack") return;
        st.busy = true;
        post("safeExpire").then(function (res) {
            st.busy = false;
            if (handleError(res)) return;
            if (res.failed) return failed(res);
            if (typeof res.timeLeft === "number") startTimer(res.timeLeft, res.timeLimit);
        });
    }

    function handleError(res) {
        if (!res || !res.error) return false;
        stopTimer();
        if (res.error === "locked") { locked(res.seconds, res.failsLeft); return true; }
        if (res.error === "inactive") {
            setLink(false, "INGEN TILGANG");
            message("INGEN TILGANG", "Safen er ikke i servicemodus. Tøm kassa først, så åpnes systemet.");
        } else if (res.error === "distance") {
            message("FOR LANGT UNNA", "Du må sitte ved PC-en for å bruke systemet.");
        } else if (res.error === "nosession") {
            message("TILKOBLINGEN BLE BRUTT", "Koble til safen på nytt.", { button: "KOBLE TIL", onButton: connect });
        } else if (res.error === "net") {
            setLink(false, "INGEN FORBINDELSE");
            message("INGEN FORBINDELSE", "Fikk ikke kontakt med safen.", { button: "PRØV IGJEN", onButton: connect });
        } else {
            message("FEIL", "Noe gikk galt. Prøv igjen.", { button: "PRØV IGJEN", onButton: connect });
        }
        return true;
    }

    function locked(seconds, failsLeft) {
        stopTimer();
        setLink(false, "SAFE LÅST");
        var left = Math.max(1, seconds || 1);
        var extra = typeof failsLeft === "number"
            ? (failsLeft === 1 ? " Neste mislykkede tilkobling utløser alarmen." : " " + failsLeft + " tilkoblinger igjen før alarmen går.")
            : "";
        var update = function () {
            message("SAFEN ER LÅST", "Prøv igjen om " + left + " s." + extra);
        };
        update();
        var id = setInterval(function () {
            left -= 1;
            if (left <= 0) {
                clearInterval(id);
                setLink(true, "SAFE TILKOBLET");
                if (typeof failsLeft === "number") $("introFails").textContent = failsLeft;
                show("intro");
                return;
            }
            if (view === "msg") update(); else clearInterval(id);
        }, 1000);
    }

    function failed(res) {
        stopTimer();
        var title = res.timeout ? "TIDEN GIKK UT" : "INGEN TESTER IGJEN";
        log(res.timeout ? "TIDSAVBRUDD – TILKOBLING AVVIST" : "FOR MANGE FEIL – TILKOBLING AVVIST", "err");
        setTimeout(function () {
            if (res.final) {
                breachMode = "locked";
                setTimeout(showAlarm, 4000); // sperreskjermen, samme som ventebildet
                setLink(false, "ALARM");
                message("ALARMEN ER UTLØST", "Safen sperret servicemodus. Ranet har mislyktes.", { alarm: true });
                return;
            }
            message(title, "Safen avviste tilkoblingen.");
            setTimeout(function () { locked(res.seconds, res.failsLeft); }, 1400);
        }, 900);
    }

    function solved(res) {
        stopTimer();
        var code = String(res.code || "");
        var html = "";
        for (var i = 0; i < code.length; i++) html += '<span class="cell hit">' + code.charAt(i) + "</span>";
        setTimeout(function () {
            $("finalCode").innerHTML = html;
            setLink(true, "KODE FUNNET");
            show("done");
            printed(res.printed);
        }, res.result ? 700 : 0);
    }

    function printed(ok) {
        $("printText").textContent = ok
            ? "Servicelappen er skrevet ut. Åpne den i inventaret og gå til safen."
            : "Skriveren fikk ikke levert lappen. Frigjør plass i inventaret og skriv ut på nytt.";
        $("printBtn").classList.toggle("hidden", !!ok);
    }

    $("printBtn").addEventListener("click", function () {
        $("printText").textContent = "Skriver ut servicelapp …";
        post("safePrint").then(function (res) {
            if (handleError(res)) return;
            printed(res.printed);
        });
    });

    function connect() {
        if (st.busy) return;
        st.busy = true;
        message("KOBLER TIL", "Starter servicemodus på safens lås …");
        post("safeStart").then(function (res) {
            st.busy = false;
            if (handleError(res)) return;
            if (res.solved) return solved(res);
            if (res.failed) return failed(res);
            st.maxGuesses = res.maxGuesses || 6;
            st.guesses = res.guesses;
            st.history = [];
            st.known = {};
            st.input = "";
            $("log").innerHTML = "";
            log("TILKOBLET – SERVICEMODUS AKTIV", "ok");
            (Array.isArray(res.history) ? res.history : []).forEach(function (h) {
                st.history.push(h);
                learn(h.code, h.result);
                log("TEST " + h.code + "  ›  " + verdict(h.result), "bad");
            });
            if (typeof res.failsLeft === "number") $("introFails").textContent = res.failsLeft;
            setLink(true, "SAFE TILKOBLET");
            renderBoard();
            renderPad();
            show("crack");
            startTimer(res.timeLeft, res.timeLimit);
        });
    }

    $("startBtn").addEventListener("click", connect);

    // ---------------------------------------------------------------- tastatur
    // FruitOS sender tastetrykk inn som keydown på document.
    document.addEventListener("keydown", function (e) {
        var key = e.key;
        if (view === "intro" && key === "Enter") return connect();
        if (view !== "crack") return;
        if (/^[0-9]$/.test(key)) type(key);
        else if (key === "Backspace") erase();
        else if (key === "Enter") submit();
    });

    // ---------------------------------------------------------------- start
    // Er koden allerede knekt i denne butikken, vises alarmen med en gang.
    // (Raneren som ikke fikk ut lappen, får utskriften i stedet.)
    // Nøyaktig samme skjerm som ventebildet i alarmmodus (idle.html?alarm=1).
    // FruitOS-parametrene (fruitos, fw, fh) beholdes, så musepekeren og skaleringen virker.
    var light = 1, breachMode = null;
    // Demp skjermen om kvelden/natta (ellers gløder den i spillet)
    function setLight(level) {
        light = typeof level === "number" && level > 0 && level <= 1 ? level : 1;
        $("screen").style.filter = light < 1 ? "brightness(" + light + ")" : "";
    }

    function showAlarm() {
        stopTimer();
        var mode = breachMode === "locked" ? "locked" : "1";
        var q = (location.search ? location.search + "&alarm=" + mode : "?alarm=" + mode) + "&light=" + light;
        location.replace("idle.html" + q);
    }

    renderBoard();
    renderPad();
    show("intro");
    post("safeStatus").then(function (res) {
        if (!res || res.error) return;
        setLight(res.light);
        if (res.needPrint) return solved({ code: res.code, printed: false });
        breachMode = res.breached;
        if (res.breached && view === "intro") showAlarm();
    });
})();
