-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
if not wsb then return print((Strings.no_wsb):format(GetCurrentResourceName())) end
if not Config.UseRadialMenu then return end

function AddRadialItems()
	Wait(100) -- Don't remove this, for some reason it's needed during job changes
	if wsb.hasGroup(Config.ambulanceJobs or Config.ambulanceJob) then
		if wsb.isOnDuty() then
			exports.ox_lib:addRadialItem({
				{
					id = 'ems_general',
					label = 'EMS',
					icon = 'ambulance',
					menu = 'ems_menu'
				},
			})
        else
           exports.ox_lib:removeRadialItem('ems_general')
        end
    end
end

function RemoveRadialItems()
	exports.ox_lib:removeRadialItem('ems_general')
end

function DisableRadial(state)
	exports.ox_lib:disableRadial(state)
end

exports.ox_lib:registerRadial({ -- EMS menu
	id = 'ems_menu',
	items = {
		{
			label = 'Legg pasient i seng',
			icon = 'bed',
			onSelect = function()
				TriggerEvent('wasabi_ambulance:shiftPlacePatient')
			end
		},
		{
			label = 'Diagnose',
			icon = 'stethoscope',
			onSelect = function()
				TriggerEvent('wasabi_ambulance:diagnosePlayer')
			end
		},
		{
			label = 'Gjenoppliv',
			icon = 'heartbeat',
			onSelect = function()
				TriggerEvent('wasabi_ambulance:reviveTarget')
			end
		},
		{
			label = 'Behandle',
			icon = 'band-aid',
			onSelect = function()
				TriggerEvent('wasabi_ambulance:healTarget')
			end
		},
		{
			label = 'Seder',
			icon = 'suitcase-medical',
			onSelect = function()
				TriggerEvent('wasabi_ambulance:useSedative')
			end
		},
		{
			label = 'Inn/ut av kjøretøy',
			icon = 'door-open',
			onSelect = function()
				TriggerEvent('wasabi_ambulance:placeInVehicle')
			end
		},
		{
			label = 'Nødsignaler',
			icon = 'user-injured',
			onSelect = function()
				TriggerEvent('wasabi_ambulance:dispatchMenu')
			end
		},
		{
			label = 'Panikk knapp',
			icon = 'bell',
			onSelect = function()
				ExecuteCommand('meg *Trykker på Panikk-knapp*')
				if GetResourceState('ps-dispatch') == 'started' then
					exports['ps-dispatch']:EmsDown()
				end
			end
		},
	}
})
