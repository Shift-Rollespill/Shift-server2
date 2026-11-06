/* FruitOS app-SDK. Inkluder i appens HTML:
 *   <script src="nui://shift_fruitos/html/sdk/fruitos-app.js"></script>
 *
 * Gir appen:
 *   FruitOS.active   – true når appen kjører inni FruitOS
 *   FruitOS.mirror   – true i en tilskuers kopi (spillere som står ved en
 *                      maskin i bruk). Alle NUI-kall blir stumme her; appen
 *                      viser bare data som kommer via SendAppMessage.
 *   FruitOS.params   – query-parametre fra maskinoppsettet (f.eks. dealer)
 *   FruitOS.theme    – "light" | "dark" (oppdateres live, html[data-theme])
 *   FruitOS.close()  – lukker appens vindu
 *   FruitOS.captureEscape(true) – Esc går til appen i stedet for å gå fra
 *                      maskinen (appen bestemmer selv hva Esc gjør)
 *   FruitOS.notify(tekst, "error"?) – varsel øverst til høyre på skrivebordet
 *   FruitOS.ready()  – appen er tegnet (kiosk viser ventebildet til da)
 *   FruitOS.zoom     – hvor mye appen er skalert (se under)
 * Tastetrykk sendes inn automatisk: til fokusert tekstfelt, ellers som
 * vanlig keydown-hendelse på document (f.eks. piltaster i spill).
 *
 * Skalering: appen tegnes som om vinduet var designstørrelsen (fw × fh, satt
 * av FruitOS ut fra appens registrering) og zoomes i takt med vinduet, så
 * tekst og alt annet blir større i fullskjerm og mindre i et lite vindu.
 * Apper som skalerer seg selv setter <html data-fruitos-scale="self">.
 */
(function () {
    "use strict";
    var params = {};
    location.search.replace(/^\?/, "").split("&").forEach(function (pair) {
        if (!pair) return;
        var i = pair.indexOf("=");
        var key = decodeURIComponent(i === -1 ? pair : pair.slice(0, i));
        params[key] = i === -1 ? "" : decodeURIComponent(pair.slice(i + 1));
    });

    var FruitOS = window.FruitOS = {
        active: params.fruitos === "1",
        mirror: params.mirror === "1",
        params: params,
        theme: "light",
        close: function () { if (window.parent !== window) window.parent.postMessage({ fruitosApp: "close" }, "*"); },
        captureEscape: function (on) { if (window.parent !== window) window.parent.postMessage({ fruitosApp: "captureEscape", on: on !== false }, "*"); },
        notify: function (text, kind) { if (window.parent !== window) window.parent.postMessage({ fruitosApp: "notify", text: String(text || ""), kind: kind || "ok" }, "*"); },
        // Appen er ferdig tegnet (brukes i kiosk: skjermen byttes fra ventebildet da).
        ready: function () { if (window.parent !== window) window.parent.postMessage({ fruitosApp: "ready" }, "*"); }
    };

    FruitOS.zoom = 1;
    if (FruitOS.active) document.documentElement.classList.add("fruitos");

    // FiveM (Chromium 103) sender ikke skrivebordets zoom videre inn i
    // app-vinduene: der er vinduet like mange CSS-piksler bredt som på selve
    // skjermen, og innholdet ble bitte lite. Nyere Chromium gjør det selv, og
    // da blir zoomen her omtrent 1.
    var designW = Number(params.fw), designH = Number(params.fh);
    if (FruitOS.active && designW > 0 && designH > 0) {
        var fitToWindow = function () {
            if (document.documentElement.getAttribute("data-fruitos-scale") === "self") return;
            var z = Math.min(window.innerWidth / designW, window.innerHeight / designH);
            if (!(z > 0)) return;
            FruitOS.zoom = Math.round(z * 1000) / 1000;
            document.documentElement.style.zoom = String(FruitOS.zoom);
            document.dispatchEvent(new CustomEvent("fruitos:zoom", { detail: FruitOS.zoom }));
        };
        window.addEventListener("resize", fitToWindow);
        fitToWindow();
    }
    if (FruitOS.mirror) {
        document.documentElement.classList.add("fruitos-mirror");
        // Tilskuerens kopi får eierens klikk og taster. Den må aldri gjøre
        // noe på egen klient (kjøp, levering osv.), så NUI-kall svarer tomt.
        var realFetch = window.fetch.bind(window);
        window.fetch = function (url, options) {
            if (typeof url === "string" && /^https:\/\/[^/.]+\//.test(url)) {
                return Promise.resolve(new Response("{}", { status: 200, headers: { "Content-Type": "application/json" } }));
            }
            return realFetch(url, options);
        };
    }

    // Musebevegelser inne i appen når ikke skrivebordet, så FruitOS-pekeren
    // ville stått stille over app-vinduer. Meld posisjonen opp én gang per frame.
    if (FruitOS.active && window.parent !== window) {
        var pendingMove = null;
        document.addEventListener("mousemove", function (e) {
            if (!pendingMove) {
                requestAnimationFrame(function () {
                    window.parent.postMessage({ fruitosApp: "cursor", x: pendingMove.x, y: pendingMove.y, w: window.innerWidth, h: window.innerHeight }, "*");
                    pendingMove = null;
                });
            }
            pendingMove = { x: e.clientX, y: e.clientY };
        }, true);
    }

    function typeInto(input, k) {
        var start = input.selectionStart == null ? input.value.length : input.selectionStart;
        var end = input.selectionEnd == null ? start : input.selectionEnd;
        var v = input.value;
        if (k.key === "Backspace") {
            if (start !== end) input.value = v.slice(0, start) + v.slice(end);
            else if (start > 0) { input.value = v.slice(0, start - 1) + v.slice(end); start -= 1; }
        } else if (k.key === "ArrowLeft") start = Math.max(0, start - 1);
        else if (k.key === "ArrowRight") start = Math.min(v.length, end + 1);
        else if (k.key === "Enter" && input.tagName === "TEXTAREA") { input.value = v.slice(0, start) + "\n" + v.slice(end); start += 1; }
        else if (k.key === "Enter") { input.dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true })); return; }
        else if (k.key.length === 1 && !k.ctrl) { input.value = v.slice(0, start) + k.key + v.slice(end); start += 1; }
        else return;
        try { input.setSelectionRange(start, start); } catch (e) {}
        input.dispatchEvent(new Event("input", { bubbles: true }));
    }

    window.addEventListener("message", function (event) {
        var m = event.data || {};
        if (m.fruitos === "theme") {
            FruitOS.theme = m.theme === "dark" ? "dark" : "light";
            document.documentElement.setAttribute("data-theme", FruitOS.theme);
            document.dispatchEvent(new CustomEvent("fruitos:theme", { detail: FruitOS.theme }));
        } else if (m.fruitos === "key") {
            var active = document.activeElement;
            if (active && (active.tagName === "INPUT" || active.tagName === "TEXTAREA") && m.key !== "Escape") {
                typeInto(active, m);
            } else {
                document.dispatchEvent(new KeyboardEvent("keydown", { key: m.key, shiftKey: !!m.shift, ctrlKey: !!m.ctrl, bubbles: true }));
            }
        }
    });
})();
