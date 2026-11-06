-- ===========================================================================
-- Shift: karakternavn til «Spillere i nærheten» (se core/shift/client.lua)
-- ===========================================================================
lib.callback.register("shift_builderjob:getNames", function(source, ids)
    local names = {}
    if type(ids) ~= "table" then return names end

    for _, id in ipairs(ids) do
        id = tonumber(id)
        if id and GetPlayerName(id) then
            local name
            local ok, player = pcall(function() return exports.qbx_core:GetPlayer(id) end)
            if ok and player and player.PlayerData and player.PlayerData.charinfo then
                local c = player.PlayerData.charinfo
                name = ((c.firstname or "") .. " " .. (c.lastname or "")):gsub("^%s+", ""):gsub("%s+$", "")
                if name == "" then name = nil end
            end
            names[tostring(id)] = name or GetPlayerName(id)
        end
    end
    return names
end)
