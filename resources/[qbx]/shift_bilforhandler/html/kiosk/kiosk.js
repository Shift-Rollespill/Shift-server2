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
    // Fyller hele utsnittet (skjermen er nesten 16:9, så strekkingen synes ikke).
    k.style.transform = "scale(" + sw / 1280 + "," + sh / 720 + ")";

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
        if (!v.image) return window.CAR_SVG;
        return '<img src="' + esc(v.image) + '" alt="">';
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
        $("tabs").innerHTML = lists.map(function (l, i) { return '<span data-act="cat" data-i="' + i + '" class="' + (i === cat ? "on" : "") + '">' + esc(l.label) + "</span>"; }).join("");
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
            return '<div data-act="car" data-i="' + (start + i) + '" class="' + (start + i === idx ? "on" : "") + '"><span class="t">' + img(x) + "</span><b>" + esc(x.name) + "</b></div>";
        }).join("");
        $("pageNo").textContent = (idx + 1) + " / " + items.length;
        document.body.classList.toggle("browsing", browsing);
    }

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

    // Mus: klientspillet sender musebevegelser og klikk til DUI-en (SendDuiMouse*).
    // Siden tegner sin egen peker, siden DUI ikke viser systempekeren.
    var cursor = $("cursor");
    document.addEventListener("mousemove", function (e) {
        var r = k.getBoundingClientRect();
        var x = (e.clientX - r.left) / r.width * 1280, y = (e.clientY - r.top) / r.height * 720;
        cursor.style.transform = "translate(" + (x - 3) + "px," + (y - 2) + "px)";
        cursor.classList.add("on");
    });
    document.addEventListener("click", function (e) {
        if (!browsing || !data) return;
        var el = e.target.closest && e.target.closest("[data-act]");
        if (!el) return;
        lastInput = Date.now();
        var act = el.getAttribute("data-act"), i = Number(el.getAttribute("data-i"));
        if (act === "cat" && lists[i]) { cat = i; idx = 0; render(); }
        else if (act === "car") { idx = i; render(); }
        else move(act);
    });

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
            browsing = !!m.on; lastInput = Date.now(); render();
        } else if (m.action === "nav") {
            lastInput = Date.now(); move(m.dir);
        }
    });
})();
