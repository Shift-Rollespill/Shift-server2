-- TEST-KOMMANDO /avhengighet - trygt å fjerne senere: slett denne filen og
-- linjen 'server/nicotine_debug.lua' i fxmanifest.lua. Rører ingenting annet
-- i nikotin-systemet (bruker kun det eksporterte isAddicted-kallet i
-- server/nicotine.lua, som kan bli stående uansett).
RegisterCommand('avhengighet', function(source)
    if source == 0 then return end
    if not IsPlayerAceAllowed(source, 'admin') then return end

    local addicted = exports.shift_drugs:isAddicted(source)
    TriggerClientEvent('ox_lib:notify', source, {
        title = 'Nikotin (test)',
        description = addicted and 'Du er avhengig av nikotin.' or 'Du er ikke avhengig av nikotin.',
        type = addicted and 'warning' or 'inform',
    })
end, false)
