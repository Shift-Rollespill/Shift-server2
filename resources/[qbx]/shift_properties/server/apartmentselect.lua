RegisterNetEvent('qbx_properties:server:apartmentSelect', function(apartmentIndex)
    local playerSource = source --[[@as number]]
    local player = exports.qbx_core:GetPlayer(playerSource)
    if not ApartmentOptions[apartmentIndex] then return end

    local hasApartment = MySQL.single.await('SELECT * FROM properties WHERE owner = ?', {player.PlayerData.citizenid})
    if hasApartment then return end

    local interior = ApartmentOptions[apartmentIndex].interior
    local interactData = {
        {
            type = 'logout',
            coords = Interiors[interior].logout
        },
        {
            type = 'clothing',
            coords = Interiors[interior].clothing
        },
        {
            type = 'exit',
            coords = Interiors[interior].exit
        }
    }
    local stashData = {
        {
            coords = Interiors[interior].stash,
            slots = ApartmentStash.slots,
            maxWeight = ApartmentStash.maxWeight,
        }
    }

    local result = MySQL.single.await('SELECT id FROM properties ORDER BY id DESC')
    local apartmentNumber = result?.id or 0

    ::again::

    apartmentNumber += 1
    local numberExists = MySQL.single.await('SELECT * FROM properties WHERE property_name = ?', {string.format('%s %s', ApartmentOptions[apartmentIndex].label, apartmentNumber)})
    if numberExists then goto again end

    local id = MySQL.insert.await('INSERT INTO `properties` (`coords`, `property_name`, `owner`, `interior`, `interact_options`, `stash_options`) VALUES (?, ?, ?, ?, ?, ?)', {
        json.encode(ApartmentOptions[apartmentIndex].enter),
        string.format('%s %s', ApartmentOptions[apartmentIndex].label, apartmentNumber),
        player.PlayerData.citizenid,
        interior,
        json.encode(interactData),
        json.encode(stashData),
    })

    TriggerClientEvent('qbx_properties:client:addProperty', -1, ApartmentOptions[apartmentIndex].enter)
    EnterProperty(playerSource, id, true)
    Wait(200)
    TriggerClientEvent('qb-clothes:client:CreateFirstCharacter', playerSource)
end)

-- The 'apartments:client:setupSpawnUI' scaleform picker below this used to
-- fire here for any property-less character on every single spawn (this
-- resource is unconditionally started, and shift_multikarakter's own
-- doSpawn() fires QBCore:Server:OnPlayerLoaded on every spawn, not just new
-- characters). That picker is dead code -- it only ever populates
-- ApartmentOptions via 'ps-housing:setApartments', and no ps-housing
-- resource exists on this server, so ApartmentOptions was always nil. The
-- client handler still teleported+froze the player first (ManagePlayer())
-- before erroring out trying to read the nil ApartmentOptions, permanently
-- stranding any property-less character. Characters should never be forced
-- to spawn inside a property selection anyway -- shift_multikarakter
-- already places existing characters at last saved position (and new
-- characters at Config.NewCharacterSpawnCoords) -- so this handler is intentionally a
-- no-op now instead of trying to fix the ps-housing integration.
