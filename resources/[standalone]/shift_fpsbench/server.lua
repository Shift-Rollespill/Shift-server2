-- /fpsbench <navn>: restricted = krever ACE command.fpsbench (group.admin har `command`).
RegisterCommand('fpsbench', function(source, args)
    if source == 0 then
        print('[fpsbench] Kjøres i spillet av en admin: /fpsbench <navn>')
        return
    end
    local label = (args[1] or 'uten-navn'):gsub('[^%w%-_]', '')
    TriggerClientEvent('shift_fpsbench:start', source, label)
end, true)

local RESULT_FILE = 'resultater.json'

RegisterNetEvent('shift_fpsbench:result', function(label, rows, meta)
    local src = source
    if not IsPlayerAceAllowed(src, 'command.fpsbench') then return end
    if type(rows) ~= 'table' or type(label) ~= 'string' then return end

    local name = GetPlayerName(src) or tostring(src)
    print(('[fpsbench] ===== %s (%s) | %s | oppløsning %s =====')
        :format(label, name, os.date('%Y-%m-%d %H:%M:%S'), tostring(meta and meta.resolution)))
    -- Hvilke tunge kart-ressurser som faktisk kjørte, så en kjøring ikke kan forveksles med en annen.
    local states = {}
    for _, res in ipairs({ 'shift_extratrees', 'nopixel4_mission_row_police_department', 'tstudio_legionsquare',
        'kiiya_pillbox', 'cfx-mxc-kebabstore', 'wxmaps_lsimpound', 'cfx-mxc-realestateagency', 'cfx-mxc-hayesauto',
        'cfx-mxc-jewelry', 'mc_harmony' }) do
        states[#states + 1] = ('%s=%s'):format(res, GetResourceState(res) == 'started' and 'på' or 'av')
    end
    print('[fpsbench] kart: ' .. table.concat(states, ' '))
    -- Skog har ingen MLO-er eller by, så den er kontrollpunktet: "% av Skog" kan sammenlignes
    -- mellom kjøringer selv om PC-en er mer eller mindre belastet fra gang til gang.
    local skog
    for _, r in ipairs(rows) do
        if r.name == 'Skog' then skog = tonumber(r.avg) end
    end
    local sumAvg, sumLow, n = 0, 0, 0
    for _, r in ipairs(rows) do
        local avg = tonumber(r.avg) or 0
        print(('[fpsbench] %-14s snitt %6.1f fps | 1%%-lav %6.1f fps | maks frametid %6.1f ms | %d frames | %3d %% av Skog')
            :format(tostring(r.name), avg, tonumber(r.low1) or 0, tonumber(r.maxMs) or 0, tonumber(r.frames) or 0,
                skog and skog > 0 and math.floor(avg / skog * 100 + 0.5) or 0))
        sumAvg, sumLow, n = sumAvg + (tonumber(r.avg) or 0), sumLow + (tonumber(r.low1) or 0), n + 1
    end
    if n > 0 then
        print(('[fpsbench] %-14s snitt %6.1f fps | 1%%-lav %6.1f fps'):format('SAMLET', sumAvg / n, sumLow / n))
    end

    local raw = LoadResourceFile(cache.resource, RESULT_FILE)
    local all = raw and json.decode(raw) or {}
    all[#all + 1] = { label = label, player = name, time = os.date('%Y-%m-%d %H:%M:%S'), meta = meta, rows = rows }
    SaveResourceFile(cache.resource, RESULT_FILE, json.encode(all, { indent = true }), -1)
end)

-- Spawn-måling: én linje per 5 sekunder (snitt-FPS og verste bilde) etter innlogging.
RegisterNetEvent('shift_fpsbench:spawn', function(secs, meta)
    local src = source
    if not IsPlayerAceAllowed(src, 'command.fpsbench') then return end
    if type(secs) ~= 'table' then return end

    print(('[fpsbench] ===== spawn (%s) | %s | oppløsning %s =====')
        :format(GetPlayerName(src) or tostring(src), os.date('%Y-%m-%d %H:%M:%S'), tostring(meta and meta.resolution)))
    for s = 1, #secs, 5 do
        local sum, worst, n = 0, 0, 0
        for i = s, math.min(s + 4, #secs) do
            local r = secs[i]
            sum, n = sum + (tonumber(r and r.fps) or 0), n + 1
            worst = math.max(worst, tonumber(r and r.maxMs) or 0)
        end
        print(('[fpsbench] spawn %3d-%3d s  snitt %6.1f fps | verste bilde %7.1f ms'):format(s, s + n - 1, sum / n, worst))
    end
end)
