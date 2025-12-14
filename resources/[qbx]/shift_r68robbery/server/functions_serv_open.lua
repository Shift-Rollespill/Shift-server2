RegisterServerEvent('estrp-r68robbery:robberyinprogress')
AddEventHandler('estrp-r68robbery:robberyinprogress', function(playerCoords,currentStreetName)
TriggerClientEvent('estrp-r68robbery:robberyinprogress', -1, playerCoords,currentStreetName)
end)