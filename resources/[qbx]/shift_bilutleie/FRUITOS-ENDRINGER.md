# Endringer i shift_fruitos for bilutleie

shift_bilutleie kan erstattes i sin helhet. shift_fruitos kan ikke erstattes, så disse endringene må legges inn for hånd.

**Uten disse endringene virker bilutleie fortsatt**, bare uten tre forbedringer:

- **Speiling:** Tilskuere ser fortsatt økten på begge tablettene.
- **Treg oppstart:** Tabletten kan fortsatt henge på ventebildet i opptil 3 sekunder før katalogen vises.
- **FPS:** Ventebildet og kveldsdempingen er fortsatt tyngre enn nødvendig.

Alle endringene er av typen *finn denne teksten → bytt den ut*. Rekkefølgen spiller ingen rolle. Restart `shift_fruitos` når du er ferdig. Du trenger ikke `refresh`.

---

## 1. config.lua: bilutleie-oppsettet

Finn `bilutleie = {` i `Config.Machines`.

**Finn:**
```lua
        idle = { url = 'nui://shift_bilutleie/html/idle.html' },
        hints = false,
```
**Bytt med:**
```lua
        idle = { url = 'nui://shift_bilutleie/html/idle.html', width = 1024, range = 25.0 },
        hints = false,
        -- Ingen speiling: tablettene er samme modell og deler skjermteksturen.
        mirror = false,
```

---

## 2. server/main.lua: ingen speiling når `mirror = false`

I tråden som sjekker hvem som står ved en maskin («Hvem står ved en maskin i bruk?»).

**Finn:**
```lua
                local machine = machines[machineId]
                if machine and session.boot then
```
**Bytt med:**
```lua
                local machine = machines[machineId]
                local profile = machine and Config.Machines[machine.profile]
                if machine and session.boot and not (profile and profile.mirror == false) then
```

---

## 3. client/main.lua

### 3a. `destroyScreen`

**Finn:**
```lua
    screen.waitIdle = false
```
(Linjen står rett under `screen.dui, screen.ready, screen.queue, ... = nil, false, {}, {}, {}`.)

**Bytt med:**
```lua
    screen.waitIdle, screen.desktopReady, screen.kiosk = false, false, false
```

### 3b. `showScreenOn`

**Finn hele blokken:**
```lua
    if IdleIsApplied and IdleIsApplied() then
        if not screen.waitIdle then
            screen.waitIdle = true
            local serial = screen.serial
            -- Reserve: kommer ikke osReady, byttes det likevel etter 3 s
            SetTimeout(3000, function()
                if screen.serial == serial and screen.waitIdle and ShowDesktopOverIdle then ShowDesktopOverIdle() end
            end)
        end
        return
    end
```
**Bytt med:**
```lua
    if IdleIsApplied and IdleIsApplied() then
        -- Skrivebordet/appen kan allerede være klart (osReady kommer ofte før
        -- kameraet er framme); da byttes det med en gang.
        if screen.desktopReady then
            ShowDesktopOverIdle()
            return
        end
        if not screen.waitIdle then
            screen.waitIdle = true
            local serial = screen.serial
            -- Reserve: blir skrivebordet aldri meldt klart, byttes det likevel.
            SetTimeout(4000, function()
                if screen.serial == serial and screen.waitIdle then
                    screen.desktopReady = true
                    ShowDesktopOverIdle()
                end
            end)
        end
        screen.waitIdle = true
        return
    end
```

### 3c. `ShowDesktopOverIdle` og `osReady`

**Finn:**
```lua
function ShowDesktopOverIdle()
    if not screen.waitIdle then return end
    screen.waitIdle = false
```
**Bytt med:**
```lua
function ShowDesktopOverIdle()
    if not screen.dui then return end
    if not screen.desktopReady then return end
    if not screen.waitIdle then
        -- Ventebildet kan ha blitt lagt på etter at skjermen ble vist.
        if #screen.replaced > 0 and IdleIsApplied and IdleIsApplied() then screen.waitIdle = true else return end
    end
    screen.waitIdle = false
```

**Finn:**
```lua
RegisterNUICallback('osReady', function(_, cb)
    screen.ready = true
    -- Litt tid til at skrivebordet faktisk er tegnet før byttet
    SetTimeout(150, ShowDesktopOverIdle)
```
**Bytt med:**
```lua
local function markDesktopReady(serial)
    if screen.serial ~= serial or not screen.dui or screen.desktopReady then return end
    screen.desktopReady = true
    ShowDesktopOverIdle()
end

RegisterNUICallback('kioskReady', function(_, cb)
    cb('ok')
    local serial = screen.serial
    SetTimeout(60, function() markDesktopReady(serial) end)
end)

RegisterNUICallback('osReady', function(_, cb)
    screen.ready = true
    local serial = screen.serial
    if screen.kiosk then
        -- Kiosk: ventebildet står til appen sier at den er tegnet. Reserve etter 3 s.
        SetTimeout(3000, function() markDesktopReady(serial) end)
    else
        SetTimeout(150, function() markDesktopReady(serial) end)
    end
```

### 3d. `openMachine`

**Finn:**
```lua
        lib.notify({ type = 'error', description = 'Skjermen kunne ikke startes.' })
        return
    end

    local active = spawnActiveCopy(entity, propConfig)
```
**Bytt med:**
```lua
        lib.notify({ type = 'error', description = 'Skjermen kunne ikke startes.' })
        return
    end
    -- Kiosk (bare én app i fullskjerm): ventebildet står til appen er tegnet.
    local auto = (Config.Machines[machine.profile] or {}).autostart
    screen.kiosk = type(auto) == 'table' and auto.kiosk == true and apps[auto.id] ~= nil

    local active = spawnActiveCopy(entity, propConfig)
```

### 3e. `shift_fruitos:mirrorOpen`

**Finn** (inne i `RegisterNetEvent('shift_fruitos:mirrorOpen', ...)`):
```lua
    if not prop or not entity or not DoesEntityExist(entity) then return end
    local current = { machineId = machineId, entity = entity }
```
**Bytt med:**
```lua
    if not prop or not entity or not DoesEntityExist(entity) then return end
    if (Config.Machines[machine.profile] or {}).mirror == false then return end
    local current = { machineId = machineId, entity = entity }
```

### 3f. `idleTarget`: avstand per oppsett

**Finn:**
```lua
            if d <= IDLE_RANGE * IDLE_RANGE and (not bestDist or d < bestDist) then best, bestDist = machine, d end
```
**Bytt med:**
```lua
            local range = profile.idle.range or IDLE_RANGE
            if idle and idle.machineId == id then range = range + 5.0 end
            if d <= range * range and (not bestDist or d < bestDist) then best, bestDist = machine, d end
```

---

## 4. html/os.js

### 4a. Fargefilteret

**Finn:**
```js
    (function () {
        var gain = Number((location.search.match(/[?&]gain=([^&]+)/) || [])[1] || 1);
```
**Bytt med:**
```js
    var filterK = 1, filterB = 1, lightLevel = 1, hasDisplayFilter = false;
    (function () {
        var gain = Number((location.search.match(/[?&]gain=([^&]+)/) || [])[1] || 1);
```

**Finn:**
```js
        var k = 1 / (1 + 2 * icept / slope), b = slope / k;
        document.documentElement.style.filter = "contrast(" + k.toFixed(4) + ") brightness(" + b.toFixed(4) + ")";
    })();
```
**Bytt med:**
```js
        filterK = 1 / (1 + 2 * icept / slope);
        filterB = slope / filterK;
        hasDisplayFilter = true;
    })();
    // Kveldsdempingen ganges inn i samme filter (ett filter i stedet for to).
    function applyFilter() {
        var b = filterB * lightLevel;
        var parts = [];
        if (hasDisplayFilter) parts.push("contrast(" + filterK.toFixed(4) + ")");
        if (Math.abs(b - 1) > 0.0005) parts.push("brightness(" + b.toFixed(4) + ")");
        document.documentElement.style.filter = parts.join(" ");
    }
    applyFilter();
```

### 4b. Kveldsdempingen (meldingen `light`)

**Finn:**
```js
            var l = Number(m.level);
            screenEl.style.transition = "filter 4s linear";
            screenEl.style.filter = l > 0 && l < 1 ? "brightness(" + l + ")" : "";
```
**Bytt med:**
```js
            var l = Number(m.level);
            lightLevel = l > 0 && l < 1 ? l : 1;
            applyFilter();
```

### 4c. Kiosk-app lastet (i `openWindow`)

**Finn:**
```js
            iframe.addEventListener("load", function () {
                w.loaded = true;
```
**Bytt med:**
```js
            iframe.addEventListener("load", function () {
                w.loaded = true;
                if (w.kiosk) setTimeout(function () { if (state.windows.indexOf(w) !== -1) kioskReady(); }, 1200);
```

### 4d. Oppstart (`boot`)

**Finn:**
```js
    function boot(data, quiet) {
```
**Bytt med:**
```js
    var kioskSent = null;
    function kioskReady() {
        if (kioskSent === state.boot || mirror()) return;
        kioskSent = state.boot;
        requestAnimationFrame(function () { requestAnimationFrame(function () { post("kioskReady"); }); });
    }

    function boot(data, quiet) {
```

**Finn** (lenger ned i `boot`):
```js
        if (quiet) { b.classList.add("fade"); return; }
        b.classList.add("run");
        setTimeout(function () { b.classList.add("fade"); }, 1100);

        // Maskiner/props kan starte en app automatisk (f.eks. bilkjøp i
        // fullskjerm på infotabletten), bare hvis appen finnes på maskinen.
        var auto = data.autostart;
        if (auto && auto.id) {
            setTimeout(function () {
                if (state.boot !== data) return;
                var w = openApp(auto.id);
                if (w && auto.fullscreen) { w.el.classList.add("maximized"); updateDock(); }
            }, data.kiosk ? 250 : 1150);
        }
```
**Bytt med:**
```js
        if (quiet) { b.classList.add("fade"); return; }

        var auto = data.autostart;
        if (data.kiosk) {
            // Kiosk: ingen oppstartsanimasjon; appen lastes med en gang.
            b.classList.add("fade");
            var kw = auto && auto.id ? openApp(auto.id) : null;
            if (kw && kw.el) { if (auto.fullscreen) kw.el.classList.add("maximized"); }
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
```

### 4e. Meldingen `ready` fra appen

**Finn:**
```js
            if (from && m.fruitosApp === "captureEscape") from.captureEsc = m.on === true;
```
**Legg til linjen under:**
```js
            if (from && m.fruitosApp === "ready" && from.kiosk) kioskReady();
```

---

## 5. html/sdk/fruitos-app.js

**Finn:**
```js
        notify: function (text, kind) { if (window.parent !== window) window.parent.postMessage({ fruitosApp: "notify", text: String(text || ""), kind: kind || "ok" }, "*"); }
```
**Bytt med** (merk kommaet etter `}` på første linje):
```js
        notify: function (text, kind) { if (window.parent !== window) window.parent.postMessage({ fruitosApp: "notify", text: String(text || ""), kind: kind || "ok" }, "*"); },
        ready: function () { if (window.parent !== window) window.parent.postMessage({ fruitosApp: "ready" }, "*"); }
```

---

## 6. html/os.css

**Finn:**
```css
.window.kiosk .titlebar { display: none; }
```
**Legg til under:**
```css
body.kiosk .wallpaper { display: none; }
body.kiosk #screen { background: #000; }
```

---

## 7. html/os.html

Tell opp versjonsnumrene, så spillerne ikke får gamle filer fra hurtigbufferen: `os.css?v=…` og `os.js?v=…` skal ha ett høyere tall enn det som står der nå. Står det for eksempel `v=5`, bytter du til `v=6`.
