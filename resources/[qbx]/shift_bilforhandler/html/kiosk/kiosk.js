(function () {
    "use strict";
    var params = new URLSearchParams(location.search);
    var W = Number(params.get("w")) || 1280, H = Number(params.get("h")) || 720;
    var uv = (params.get("uv") || "0,0,1,1").split(",").map(Number);
    var $ = function (id) { return document.getElementById(id); };
    var DOCS = "https://docs.fivem.net/vehicles/";
    var DESC = {
        muscle: "V8, bakhjulstrekk og null unnskyldninger.", offroad: "Bygget for grus, gjørme og lange dager på Route 68.",
        classics: "Krom, stil og historie. De lager dem ikke sånn lenger.", motorcycles: "To hjul og hele Blaine County foran deg.",
        compacts: "Liten, lettkjørt og billig i drift."
    };

    // Siden er like stor som teksturen; katalogen legges i utsnittet (uv) og skaleres dit.
    var page = $("page"), screen = $("screen"), k = $("k");
    page.style.width = W + "px"; page.style.height = H + "px";
    var sx = uv[0] * W, sy = uv[1] * H, sw = (uv[2] - uv[0]) * W, sh = (uv[3] - uv[1]) * H;
    screen.style.left = sx + "px"; screen.style.top = sy + "px"; screen.style.width = sw + "px"; screen.style.height = sh + "px";
    var scale = Math.min(sw / 1280, sh / 720);
    k.style.transform = "translate(" + (sw - 1280 * scale) / 2 + "px," + (sh - 720 * scale) / 2 + "px) scale(" + scale + ")";
    // Tableten fyller hele skjermflaten: 1280 px bred, høyden følger formatet.
    var tab = $("tab"), tScale = sw / 1280;
    tab.style.height = (sh / tScale) + "px";
    tab.style.transform = "scale(" + tScale + ")";

    if (params.get("diag")) {
        var colors = ["#e6194b", "#3cb44b", "#ffe119", "#4363d8", "#f58231", "#911eb4", "#46f0f0", "#f032e6", "#bcf60c", "#fabebe", "#008080", "#e6beff", "#9a6324", "#800000", "#aaffc3", "#000075"];
        screen.style.left = "0px"; screen.style.top = "0px"; screen.style.width = W + "px"; screen.style.height = H + "px";
        screen.innerHTML = '<div class="diag">' + colors.map(function (c, i) { return '<div style="background:' + c + '">' + (i + 1) + "</div>"; }).join("") + "</div>";
        return;
    }

    var data = null, cat = 0, idx = 0, browsing = false, lastInput = 0, lists = [];

    function esc(v) { return String(v == null ? "" : v).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;"); }
    function kr(v) { return String(Math.floor(v || 0)).replace(/\B(?=(\d{3})+(?!\d))/g, " ") + " kr"; }
    function img(v) {
        var docs = DOCS + encodeURIComponent(v.model) + ".webp";
        return '<img src="' + esc(v.image || docs) + '"' + (v.image ? ' data-next="' + esc(docs) + '"' : "") + ' alt="">';
    }
    document.addEventListener("error", function (e) {
        var el = e.target;
        if (!el || el.tagName !== "IMG") return;
        var next = el.getAttribute("data-next");
        if (next) { el.removeAttribute("data-next"); el.src = next; return; }
        el.outerHTML = window.CAR_SVG;
    }, true);

    function current() { return lists[cat] && lists[cat].items[idx]; }

    function render() {
        if (!data) return;
        var list = lists[cat], v = current();
        if (!v) return;
        document.documentElement.setAttribute("data-brand", data.brand === "r68" ? "r68" : "pdm");
        $("brand").innerHTML = data.brand === "r68"
            ? '<img src="../img/logo_r68.png"><div><b>Route 68</b><small>AUTO SALES · HARMONY</small></div>'
            : '<img src="../img/logo_pdm.png">';
        $("tabs").innerHTML = lists.map(function (l, i) { return '<span class="' + (i === cat ? "on" : "") + '">' + esc(l.label) + "</span>"; }).join("");
        $("kicker").textContent = (v.brand ? v.brand + " · " : "") + list.label;
        $("name").textContent = v.name;
        $("desc").textContent = DESC[v.category] || "";
        $("price").textContent = kr(v.price);
        var st = $("stock");
        st.className = "stock" + (v.stock > 0 ? "" : " out");
        st.textContent = v.stock > 0 ? v.stock + " på lager" : "Bestillingsvare";
        var s = v.stats || { speed: 5, accel: 5, brake: 5, grip: 5 };
        $("specs").innerHTML = [["Toppfart", s.speed], ["Akselerasjon", s.accel], ["Bremser", s.brake], ["Veigrep", s.grip]].map(function (x) {
            var blocks = "";
            for (var i = 0; i < 10; i++) blocks += '<span class="' + (i < Math.round(x[1]) ? "on" : "") + '"></span>';
            return '<div class="spec"><div>' + x[0] + "<b>" + x[1].toFixed(1) + '</b></div><i><u style="width:' + x[1] * 10 + '%"></u></i><span class="blocks">' + blocks + "</span></div>";
        }).join("");
        $("facts").innerHTML = (v.seats ? "<div><b>" + v.seats + "</b><small>seter</small></div>" : "") + (v.class ? "<div><b>" + esc(v.class) + "</b><small>klasse</small></div>" : "") + "<div><b>" + esc(list.label) + "</b><small>kategori</small></div>";
        $("hero").innerHTML = img(v);
        $("sticker").innerHTML = "<small>KUN</small><b>" + kr(v.price) + "</b><em>" + (v.stock > 0 ? v.stock + " PÅ LAGER" : "BESTILLINGSVARE") + "</em>";
        // Karusell: sju biler rundt den valgte.
        var items = list.items, start = Math.max(0, Math.min(idx - 3, items.length - 7));
        $("strip").innerHTML = items.slice(start, start + 7).map(function (x, i) {
            return '<div class="' + (start + i === idx ? "on" : "") + '"><span class="t">' + img(x) + "</span>" + esc(x.name) + "</div>";
        }).join("");
        $("hint").textContent = sellerNote();
        $("pageNo").textContent = (idx + 1) + " / " + items.length;
        if (browsing) renderTablet();
    }

    function sellerNote() {
        return data && data.brand === "r68" ? "Spør karene i skranken om kjøp eller prøvetur." : "Vil du kjøpe eller prøvekjøre? Snakk med en selger.";
    }

    // ---------------------------------------------------------------------
    // Tablet: rutenett med biler per kategori, trykk på en bil for detaljer.
    // ---------------------------------------------------------------------
    var tb = { cat: 0, detail: -1 };
    var ARROW = '<svg viewBox="0 0 24 24">' + (window.ICONS && window.ICONS.arrow || '<path d="M5 12h14M12 5l7 7-7 7"/>') + "</svg>";

    function stockPill(v) {
        return '<span class="pill' + (v.stock > 0 ? "" : " out") + '">' + (v.stock > 0 ? v.stock + " på lager" : "Bestillingsvare") + "</span>";
    }

    function renderTablet() {
        var list = lists[tb.cat];
        if (!data || !list) return;
        $("tbBrand").innerHTML = data.brand === "r68" ? '<img src="../img/logo_r68.png"><b>Route 68</b>' : '<img src="../img/logo_pdm.png">';
        $("tbCats").innerHTML = lists.map(function (l, i) {
            return '<button data-cat="' + i + '" class="' + (i === tb.cat ? "on" : "") + '">' + esc(l.label) + "</button>";
        }).join("");
        tab.classList.toggle("tb-detailOn", tb.detail >= 0);
        if (tb.detail < 0) {
            $("tbGrid").innerHTML = list.items.map(function (v, i) {
                return '<div class="tb-card" data-car="' + i + '"><div class="ph">' + img(v) + '</div><div class="tx"><small>' + esc(v.brand || list.label) + "</small><b>" + esc(v.name) +
                    '</b><div class="pr"><span>' + kr(v.price) + "</span>" + stockPill(v) + "</div></div></div>";
            }).join("");
            return;
        }
        var v = list.items[tb.detail];
        if (!v) { tb.detail = -1; return renderTablet(); }
        var s = v.stats || { speed: 5, accel: 5, brake: 5, grip: 5 };
        var stats = [["Toppfart", s.speed], ["Akselerasjon", s.accel], ["Bremser", s.brake], ["Veigrep", s.grip]].map(function (x) {
            return '<div class="stat"><div>' + x[0] + "<b>" + x[1].toFixed(1) + '</b></div><i><u style="width:' + x[1] * 10 + '%"></u></i></div>';
        }).join("");
        var facts = (v.seats ? "<div><b>" + v.seats + "</b><small>seter</small></div>" : "") + (v.class ? "<div><b>" + esc(v.class) + "</b><small>klasse</small></div>" : "") + "<div><b>" + esc(list.label) + "</b><small>kategori</small></div>";
        $("tbDetail").innerHTML =
            '<div class="left"><div class="bar"><button class="tb-btn" data-act="back">' + ARROW + "Alle biler</button>" +
            '<span class="count">' + (tb.detail + 1) + " / " + list.items.length + "</span></div>" +
            '<div class="stage">' + img(v) +
            (list.items.length > 1 ? '<button class="tb-arrow prev" data-act="prev">' + ARROW + '</button><button class="tb-arrow next" data-act="next">' + ARROW + "</button>" : "") +
            "</div></div>" +
            '<div class="right"><span class="kick">' + esc((v.brand ? v.brand + " · " : "") + list.label) + "</span><h2>" + esc(v.name) + "</h2>" +
            '<div class="price">' + kr(v.price) + stockPill(v) + "</div>" +
            (DESC[v.category] ? '<p class="desc2">' + esc(DESC[v.category]) + "</p>" : "") +
            '<div class="stats">' + stats + '</div><div class="facts2">' + facts + '</div><div class="note">' + esc(sellerNote()) + "</div></div>";
    }

    function tabletNav(dir) {
        var list = lists[tb.cat]; if (!list) return;
        if (tb.detail >= 0) {
            if (dir === "next") tb.detail = (tb.detail + 1) % list.items.length;
            else if (dir === "prev") tb.detail = (tb.detail - 1 + list.items.length) % list.items.length;
            else if (dir === "up") tb.detail = -1;
            renderTablet();
            return;
        }
        if (dir === "next" || dir === "prev") {
            tb.cat = (tb.cat + (dir === "next" ? 1 : lists.length - 1)) % lists.length;
            renderTablet();
            $("tbGrid").scrollTop = 0;
        } else {
            $("tbGrid").scrollTop += dir === "down" ? 240 : -240;
        }
    }

    tab.addEventListener("click", function (e) {
        var el = e.target.closest("[data-cat],[data-car],[data-act]");
        if (!el) return;
        lastInput = Date.now();
        if (el.hasAttribute("data-cat")) { tb.cat = Number(el.getAttribute("data-cat")); tb.detail = -1; renderTablet(); $("tbGrid").scrollTop = 0; }
        else if (el.hasAttribute("data-car")) { tb.detail = Number(el.getAttribute("data-car")); renderTablet(); }
        else {
            var act = el.getAttribute("data-act");
            if (act === "back") { tb.detail = -1; renderTablet(); }
            else tabletNav(act);
        }
    });

    // Pekeren: DUI-en får musebevegelsene fra spillet, men tegner ingen peker selv.
    var cursor = $("cursor");
    document.addEventListener("mousemove", function (e) {
        cursor.style.left = e.clientX + "px";
        cursor.style.top = e.clientY + "px";
        cursor.classList.toggle("hot", !!(e.target.closest && e.target.closest("button,.tb-card")));
        lastInput = Date.now();
    });
    document.addEventListener("mousedown", function () { cursor.classList.add("down"); });
    document.addEventListener("mouseup", function () { cursor.classList.remove("down"); });

    function move(dir) {
        var list = lists[cat]; if (!list) return;
        if (dir === "next") { idx = (idx + 1) % list.items.length; }
        else if (dir === "prev") { idx = (idx - 1 + list.items.length) % list.items.length; }
        else if (dir === "down") { cat = (cat + 1) % lists.length; idx = 0; }
        else if (dir === "up") { cat = (cat - 1 + lists.length) % lists.length; idx = 0; }
        render();
    }

    // Når ingen bruker skjermen: bytt bil av seg selv.
    setInterval(function () {
        if (!data || browsing || Date.now() - lastInput < 15000) return;
        var list = lists[cat];
        if (idx + 1 >= list.items.length) { cat = (cat + 1) % lists.length; idx = 0; } else idx++;
        render();
    }, 7000);

    window.addEventListener("message", function (e) {
        var m = e.data;
        if (typeof m === "string") { try { m = JSON.parse(m); } catch (err) { return; } }
        if (!m || !m.action) return;
        if (m.action === "catalogue") {
            var keep = current() && current().model;
            data = m.payload;
            lists = (data.categories || []).map(function (c) {
                return { id: c.id, label: c.label, items: data.vehicles.filter(function (v) { return v.category === c.id; }) };
            }).filter(function (l) { return l.items.length; });
            if (!lists.length) return;
            if (cat >= lists.length) cat = 0;
            if (keep) {
                var found = lists[cat].items.findIndex(function (v) { return v.model === keep; });
                idx = found >= 0 ? found : Math.min(idx, lists[cat].items.length - 1);
            }
            render();
        } else if (m.action === "browse") {
            browsing = !!m.on; lastInput = Date.now();
            if (browsing) { tb.cat = Math.min(cat, Math.max(0, lists.length - 1)); tb.detail = -1; }
            document.body.classList.toggle("tablet", browsing);
            render();
            if (browsing) $("tbGrid").scrollTop = 0;
        } else if (m.action === "nav") {
            lastInput = Date.now();
            if (browsing) tabletNav(m.dir); else move(m.dir);
        }
    });
})();
