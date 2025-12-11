local bridge = {}

--- @param source integer
function bridge.getPlayer(source)
    return exports.qbx_core:GetPlayer(source)
end

function bridge.checkCopCount()
    return exports.qbx_core:GetDutyCountType('leo')
end

--- @param source integer
function bridge.hasPoliceJob(source)
    return exports.qbx_core:HasPrimaryGroup(source, 'police') or false
end

-- Disse eventene trenger ingen LocalPlayer bruk.
AddEventHandler('QBCore:Server:OnPlayerLoaded', function(playerId)
    -- Her kan du gjøre noe server-side når en spiller loader
    -- men du kan IKKE bruke LocalPlayer
    print(('Player %s loaded'):format(playerId))
end)

return bridge
