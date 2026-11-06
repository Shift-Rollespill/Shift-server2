-- /klesoppsett (admin): sett opp garderober i spillet.
--   «Sett plassering»: en linje fra hånda med en prikk der du peker; venstre mus setter punktet.
--   Interaksjon «Target»: ox_target-kule akkurat der prikken var.
--   Interaksjon «E og G»: en boks (sone) som justeres med tastene etterpå.
-- Lagres på serveren i wardrobes.json (server/wardrobe_setup.lua).
WardrobeSetupEditing = false

local MENU, DRAFT_MENU = "illenium_wardrobe_setup", "illenium_wardrobe_draft"
local DEFAULT_SIZE = { x = 2.0, y = 2.0, z = 2.5 }
local DEFAULT_RADIUS = 0.5
local CYAN, GREEN, YELLOW, WHITE = { 0, 200, 255 }, { 60, 220, 120 }, { 255, 200, 40 }, { 230, 230, 230 }

local showAll = false
local currentDraft = nil

local function notify(description, kind)
    lib.notify({ description = description, type = kind or "inform", position = Config.NotifyOptions.position })
end

local function jobs()
    return GetResourceState("qbx_core") == "started" and exports.qbx_core:GetJobs() or {}
end

local function jobLabel(name)
    local job = name and jobs()[name]
    return job and job.label or name
end

local function jobOptions()
    local list = {}
    for name, job in pairs(jobs()) do
        if name ~= "unemployed" then list[#list + 1] = { value = name, label = ("%s (%s)"):format(job.label or name, name) } end
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    return list
end

-- Tegning ------------------------------------------------------------------

local function corners(c, size, heading)
    local h = math.rad(heading or 0)
    local cs, sn = math.cos(h), math.sin(h)
    local hx, hy, hz = size.x / 2, size.y / 2, size.z / 2
    local out = {}
    for _, z in ipairs({ -hz, hz }) do
        for _, p in ipairs({ { -hx, -hy }, { hx, -hy }, { hx, hy }, { -hx, hy } }) do
            out[#out + 1] = vec3(c.x + p[1] * cs - p[2] * sn, c.y + p[1] * sn + p[2] * cs, c.z + z)
        end
    end
    return out
end

local function line(a, b, color, alpha)
    DrawLine(a.x, a.y, a.z, b.x, b.y, b.z, color[1], color[2], color[3], alpha or 255)
end

local function poly(a, b, c, color, alpha)
    DrawPoly(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z, color[1], color[2], color[3], alpha)
    DrawPoly(c.x, c.y, c.z, b.x, b.y, b.z, a.x, a.y, a.z, color[1], color[2], color[3], alpha)
end

local function drawBox(c, size, heading, color, alpha)
    local p = corners(c, size, heading)
    for i = 1, 4 do
        local n = i % 4 + 1
        line(p[i], p[n], color, alpha)
        line(p[i + 4], p[n + 4], color, alpha)
        line(p[i], p[i + 4], color, alpha)
    end
    poly(p[1], p[2], p[3], color, 45)
    poly(p[1], p[3], p[4], color, 45)
end

local function drawSphere(c, radius, color, alpha)
    DrawMarker(28, c.x, c.y, c.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, radius, radius, radius,
        color[1], color[2], color[3], alpha or 90, false, false, 2, false, nil, nil, false)
end

local function text3d(pos, text)
    SetDrawOrigin(pos.x, pos.y, pos.z, 0)
    SetTextScale(0.3, 0.3)
    SetTextFont(4)
    SetTextCentre(true)
    SetTextOutline()
    SetTextColour(255, 255, 255, 230)
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

local function drawWardrobe(w, color, alpha)
    if w.mode == "zone" then
        drawBox(w.coords, w.size, w.heading, color, alpha)
    else
        drawSphere(w.coords, w.radius or DEFAULT_RADIUS, color, alpha and math.floor(alpha / 2) or 90)
    end
    text3d(w.coords, ("#%s %s"):format(w.id or "ny", w.label or ""))
end

-- Sikting: linje fra hånda til der kameraet peker, med en prikk på treffpunktet.
-- Strålen leses neste bilde, så tegningen aldri hopper over et bilde.
local probe, lastHit

local function resetAim() probe, lastHit = nil, nil end

local function updateAim()
    if probe then
        local result, hit, endCoords = GetShapeTestResult(probe)
        if result ~= 1 then
            probe = nil
            lastHit = (hit == 1 or hit == true) and endCoords or nil
        end
    end
    if not probe then
        local origin, rot = GetFinalRenderedCamCoord(), GetFinalRenderedCamRot(2)
        local pitch, yaw = math.rad(rot.x), math.rad(rot.z)
        local dir = vec3(-math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch))
        local dest = origin + dir * 25.0
        probe = StartShapeTestLosProbe(origin.x, origin.y, origin.z, dest.x, dest.y, dest.z, 17, cache.ped, 4)
    end
    return lastHit
end

local function drawAim(hit)
    local hand = GetPedBoneCoords(cache.ped, 57005, 0.0, 0.0, 0.0)
    line(hand, hit, CYAN)
    DrawMarker(28, hit.x, hit.y, hit.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.06, 0.06, 0.06,
        255, 255, 255, 255, false, false, 2, false, nil, nil, false)
end

-- Bare kamera, gange og push-to-talk er på mens man plasserer.
local function disableControls()
    DisableAllControlActions(0)
    for _, key in ipairs({ 1, 2, 30, 31, 32, 33, 34, 35, 249 }) do EnableControlAction(0, key, true) end
end

local function pressed(key) return IsDisabledControlPressed(0, key) end

-- Klikket/Enter som valgte menypunktet skal ikke også sette punktet.
local armedAt = 0
local function arm() armedAt = GetGameTimer() + 250 end
local function justPressed(key) return GetGameTimer() > armedAt and IsDisabledControlJustPressed(0, key) end

-- Utkast -------------------------------------------------------------------

local function copySize(s) return s and { x = s.x, y = s.y, z = s.z } or nil end

-- Bunnen av sonen står på punktet man pekte på.
local function setPoint(draft, hit)
    draft.point = hit
    if draft.mode == "zone" then
        draft.size = draft.size or copySize(DEFAULT_SIZE)
        draft.heading = draft.heading or GetEntityHeading(cache.ped)
        draft.coords = hit + vec3(0.0, 0.0, draft.size.z / 2 - 0.05)
    else
        draft.radius = draft.radius or DEFAULT_RADIUS
        draft.coords = hit
    end
end

local function newDraft()
    local data = GetResourceState("qbx_core") == "started" and exports.qbx_core:GetPlayerData() or nil
    local job = data and data.job and data.job.name
    local hasJob = job and job ~= "unemployed"
    return { label = "Garderobe", type = hasJob and "job" or "regular", job = hasJob and job or nil, mode = "zone" }
end

local function fromWardrobe(w)
    local coords = vec3(w.coords.x, w.coords.y, w.coords.z)
    local draft = {
        id = w.id, label = w.label, type = w.type, job = w.job, mode = w.mode, coords = coords,
        size = copySize(w.size), heading = w.heading, radius = w.radius,
    }
    draft.point = w.mode == "zone" and coords - vec3(0.0, 0.0, w.size.z / 2 - 0.05) or coords
    return draft
end

local function clamp(value, min, max) return math.max(min, math.min(max, value)) end

-- «Sett plassering»: returnerer punktet, eller nil ved avbryt.
local function placePoint()
    WardrobeSetupEditing = true
    resetAim()
    arm()
    lib.showTextUI("Pek på stedet  ·  Venstre mus / Enter: sett her  ·  Backspace: avbryt")
    local result
    while true do
        Wait(0)
        disableControls()
        local hit = updateAim()
        if hit then drawAim(hit) end
        if hit and (justPressed(24) or justPressed(191)) then result = hit break end
        if justPressed(177) then break end
    end
    lib.hideTextUI()
    WardrobeSetupEditing = false
    return result
end

-- Justering av sone (E og G) eller target. Enter beholder, Backspace angrer.
local function editShape(draft)
    local backup = { coords = draft.coords, point = draft.point, size = copySize(draft.size), heading = draft.heading, radius = draft.radius }
    local zone = draft.mode == "zone"
    WardrobeSetupEditing = true
    resetAim()
    arm()
    lib.showTextUI(zone
        and "Piler: bredde/lengde  ·  Page Up/Down: høyde  ·  Q/E: roter  ·  Venstre mus: flytt dit du peker  ·  Shift: raskere  ·  Enter: ferdig  ·  Backspace: angre"
        or "Pil opp/ned: størrelse  ·  Venstre mus: flytt dit du peker  ·  Shift: raskere  ·  Enter: ferdig  ·  Backspace: angre")
    local accepted = false
    while true do
        Wait(0)
        disableControls()
        local dt = GetFrameTime()
        local fast = pressed(21) and 3.0 or 1.0
        local hit = updateAim()
        if hit then drawAim(hit) end
        if hit and justPressed(24) then setPoint(draft, hit) end
        if zone then
            local s, step = draft.size, 1.0 * dt * fast
            if pressed(175) then s.x = clamp(s.x + step, 0.3, 30) elseif pressed(174) then s.x = clamp(s.x - step, 0.3, 30) end
            if pressed(172) then s.y = clamp(s.y + step, 0.3, 30) elseif pressed(173) then s.y = clamp(s.y - step, 0.3, 30) end
            local oldZ = s.z
            if pressed(10) then s.z = clamp(s.z + step, 0.3, 30) elseif pressed(11) then s.z = clamp(s.z - step, 0.3, 30) end
            if s.z ~= oldZ then draft.coords = draft.coords + vec3(0.0, 0.0, (s.z - oldZ) / 2) end -- bunnen står stille
            if pressed(44) then draft.heading = (draft.heading - 60 * dt * fast) % 360
            elseif pressed(38) then draft.heading = (draft.heading + 60 * dt * fast) % 360 end
            local preview = { _coords = draft.coords, _reach = #(vec3(s.x, s.y, s.z)) / 2, size = s, heading = draft.heading }
            local inside = WardrobeZoneContains(preview, GetEntityCoords(cache.ped))
            drawBox(draft.coords, s, draft.heading, inside and GREEN or CYAN)
            text3d(draft.coords, ("%.1f × %.1f × %.1f m  ·  %d°%s"):format(s.x, s.y, s.z, math.floor(draft.heading + 0.5), inside and "  ·  du står i sonen" or ""))
        else
            local step = 0.5 * dt * fast
            if pressed(172) then draft.radius = clamp(draft.radius + step, 0.2, 3)
            elseif pressed(173) then draft.radius = clamp(draft.radius - step, 0.2, 3) end
            drawSphere(draft.coords, draft.radius, CYAN)
            text3d(draft.coords, ("radius %.2f m"):format(draft.radius))
        end
        if justPressed(191) then accepted = true break end
        if justPressed(177) then break end
    end
    lib.hideTextUI()
    WardrobeSetupEditing = false
    if not accepted then
        draft.coords, draft.point, draft.size, draft.heading, draft.radius = backup.coords, backup.point, backup.size, backup.heading, backup.radius
    end
    return accepted
end

-- Menyer -------------------------------------------------------------------

local openMainMenu, openDraftMenu

local function chooseUser(draft)
    local input = lib.inputDialog("Hvem kan bruke garderoben", {
        { type = "select", label = "Type", required = true, default = draft.type, options = {
            { value = "job", label = "Én jobb – jobbantrekk, må være på vakt" },
            { value = "regular", label = "Alle – vanlig garderobe" },
        } },
        { type = "select", label = "Jobb (bare for jobbgarderobe)", options = jobOptions(), default = draft.job, searchable = true, clearable = true },
    })
    if not input then return end
    if input[1] == "job" and not input[2] then notify("Velg en jobb for jobbgarderoben.", "error") return end
    draft.type = input[1]
    draft.job = input[1] == "job" and input[2] or nil
end

local function chooseMode(draft)
    local input = lib.inputDialog("Interaksjon", {
        { type = "select", label = "Hvordan åpnes garderoben", required = true, default = draft.mode, options = {
            { value = "zone", label = "E og G – sone man står i" },
            { value = "target", label = "Target – pek på punktet (ox_target)" },
        } },
    })
    if not input or input[1] == draft.mode then return end
    draft.mode = input[1]
    if draft.point then
        setPoint(draft, draft.point)
        if draft.mode == "zone" then editShape(draft) end
    end
end

local function save(draft)
    local payload = {
        label = draft.label, type = draft.type, job = draft.job, mode = draft.mode,
        coords = { x = draft.coords.x, y = draft.coords.y, z = draft.coords.z },
    }
    if draft.mode == "zone" then
        payload.size, payload.heading = copySize(draft.size), draft.heading
    else
        payload.radius = draft.radius
    end
    local result = lib.callback.await("illenium-appearance:server:saveWardrobe", false, draft.id, payload)
    if result and result.ok then
        notify(("«%s» er lagret og aktiv for alle spillere."):format(draft.label), "success")
        currentDraft = nil
        return true
    end
    notify(result and result.error or "Kunne ikke lagre garderoben.", "error")
end

openDraftMenu = function(draft)
    currentDraft = draft
    local placed = draft.coords ~= nil
    local ready = placed and (draft.type ~= "job" or draft.job)
    local who = draft.type == "job" and ("Jobb: " .. (draft.job and jobLabel(draft.job) or "velg jobb")) or "Alle (vanlig garderobe)"
    local reopen = function() openDraftMenu(draft) end
    local options = {
        { title = "Navn", description = draft.label, icon = "pen", onSelect = function()
            local input = lib.inputDialog("Navn", { { type = "input", label = "Navn", default = draft.label, required = true, max = 50 } })
            if input then draft.label = input[1] end
            reopen()
        end },
        { title = "Hvem kan bruke den", description = who, icon = "user-tie", onSelect = function() chooseUser(draft) reopen() end },
        { title = "Interaksjon", description = draft.mode == "target" and "Target" or "E og G (sone)", icon = "hand-pointer",
          onSelect = function() chooseMode(draft) reopen() end },
        { title = placed and "Flytt plassering" or "Sett plassering", icon = "location-crosshairs",
          description = "Pek med linjen og trykk venstre mus",
          onSelect = function()
              local hit = placePoint()
              if hit then
                  setPoint(draft, hit)
                  if draft.mode == "zone" then editShape(draft) end
              end
              reopen()
          end },
    }
    if placed then
        options[#options + 1] = { title = draft.mode == "zone" and "Juster sone" or "Juster target", icon = "up-down-left-right",
            description = draft.mode == "zone"
                and ("%.1f × %.1f × %.1f m, %d°"):format(draft.size.x, draft.size.y, draft.size.z, math.floor(draft.heading + 0.5))
                or ("radius %.2f m"):format(draft.radius),
            onSelect = function() editShape(draft) reopen() end }
    end
    options[#options + 1] = { title = "Lagre", icon = "floppy-disk", disabled = not ready,
        description = not placed and "Sett plassering først" or (not ready and "Velg jobb først") or nil,
        onSelect = function() if not save(draft) then reopen() end end }
    if draft.id then
        options[#options + 1] = { title = "Teleporter dit", icon = "location-arrow", onSelect = function()
            local p = draft.point or draft.coords
            SetEntityCoords(cache.ped, p.x, p.y, p.z, false, false, false, false)
            reopen()
        end }
        options[#options + 1] = { title = "Slett garderoben", icon = "trash", iconColor = "#e5484d", onSelect = function()
            if lib.alertDialog({ header = ("Slett «%s»?"):format(draft.label), content = "Garderoben fjernes for alle spillere.", centered = true, cancel = true }) ~= "confirm" then
                return reopen()
            end
            local result = lib.callback.await("illenium-appearance:server:deleteWardrobe", false, draft.id)
            if result and result.ok then
                notify(("«%s» er slettet."):format(draft.label), "success")
                currentDraft = nil
            else
                notify(result and result.error or "Kunne ikke slette garderoben.", "error")
                reopen()
            end
        end }
    end
    lib.registerContext({
        id = DRAFT_MENU, title = draft.id and ("#%d %s"):format(draft.id, draft.label) or "Ny garderobe", menu = MENU,
        onBack = function() currentDraft = nil end, onExit = function() currentDraft = nil end, options = options,
    })
    lib.showContext(DRAFT_MENU)
end

openMainMenu = function()
    currentDraft = nil
    local me = GetEntityCoords(cache.ped)
    local list = {}
    for _, w in ipairs(GetWardrobeList()) do list[#list + 1] = { w = w, dist = #(me - w._coords) } end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    local options = {
        { title = "Ny garderobe", icon = "plus", onSelect = function() openDraftMenu(newDraft()) end },
        { title = showAll and "Skjul markeringer" or "Vis alle garderober", icon = "eye",
          description = "Tegner soner og targets innen 40 m", onSelect = function() showAll = not showAll openMainMenu() end },
    }
    for _, item in ipairs(list) do
        local w = item.w
        options[#options + 1] = {
            title = ("#%d %s"):format(w.id, w.label),
            description = ("%s  ·  %s  ·  %d m"):format(w.type == "job" and jobLabel(w.job) or "Alle",
                w.mode == "target" and "Target" or "E og G", math.floor(item.dist + 0.5)),
            icon = w.mode == "target" and "bullseye" or "vector-square",
            onSelect = function() openDraftMenu(fromWardrobe(w)) end,
        }
    end
    lib.registerContext({ id = MENU, title = "Klesoppsett", options = options })
    lib.showContext(MENU)
end

RegisterCommand("klesoppsett", function()
    if WardrobeSetupEditing then return end
    if not lib.callback.await("illenium-appearance:server:wardrobeSetupAllowed", false) then
        notify("Du har ikke tilgang til klesoppsettet.", "error")
        return
    end
    openMainMenu()
end, false)

-- Forhåndsvisning: utkastet mens menyen er åpen, og de andre garderobene når
-- «Vis alle» er på eller man plasserer/justerer.
CreateThread(function()
    while true do
        local sleep = 500
        if showAll or currentDraft then
            sleep = 0
            local me = GetEntityCoords(cache.ped)
            if showAll or WardrobeSetupEditing then
                for _, w in ipairs(GetWardrobeList()) do
                    if not (currentDraft and currentDraft.id == w.id) and #(me - w._coords) < 40 then
                        drawWardrobe(w, w.type == "job" and YELLOW or WHITE, 160)
                    end
                end
            end
            if currentDraft and currentDraft.coords and not WardrobeSetupEditing then
                drawWardrobe(currentDraft, CYAN)
            end
        end
        Wait(sleep)
    end
end)
