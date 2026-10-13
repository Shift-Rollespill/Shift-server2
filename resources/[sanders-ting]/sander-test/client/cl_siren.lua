--[[
---------------------------------------------------
LUXART VEHICLE CONTROL ELS CLICKS (2.1 Bug Fix) (FOR FIVEM)
---------------------------------------------------
Last revision: MAY 01 2017 (VERS. 1.01)
Coded by Lt.Caine
ELS Clicks by Faction
---------------------------------------------------
NOTES
	LVC will automatically apply to all emergency vehicles (vehicle class 18)
---------------------------------------------------
CONTROLS	
	Right indicator:	=	(Next Custom Radio Track)
	Left indicator:		-	(Previous Custom Radio Track)
	Hazard lights:	Backspace	(Phone Cancel)
	Toggle emergency lights:	Y	(Text Chat Team)
	Airhorn:	E	(Horn)
	Toggle siren:	,	(Previous Radio Station)
	Manual siren / Change siren tone:	N	(Next Radio Station)
	Auxiliary siren:	Down Arrow	(Phone Up)
---------------------------------------------------
]]

local count_bcast_timer = 0
local delay_bcast_timer = 200

local count_sndclean_timer = 0
local delay_sndclean_timer = 400

local actv_ind_timer = false
local count_ind_timer = 0
local delay_ind_timer = 180

local actv_lxsrnmute_temp = false
local srntone_temp = 0
local dsrn_mute = true

local state_indic = {}
local state_lxsiren = {}
local state_pwrcall = {}
local state_airmanu = {}
local state_radiomuted = {}

local ind_state_o = 0
local ind_state_l = 1
local ind_state_r = 2
local ind_state_h = 3

local snd_lxsiren = {}
local snd_pwrcall = {}
local snd_airmanu = {}

-- these models will use their real wail siren, as determined by their assigned audio hash in vehicles.meta
local eModelsWithFireSrn =
{
	"FIRETRUK",
}

-- models listed below will use AMBULANCE_WARNING as auxiliary siren
-- unlisted models will instead use the default wail as the auxiliary siren
local eModelsWithPcall =
{	
	"AMBULANCE",
	"FIRETRUK",
	"LGUARD",
}
----------------------------------------------------------------------------------------------------
function ShowDebug(text)
	SetNotificationTextEntry("STRING")
	AddTextComponentString(text)
	DrawNotification(false, false)
end
----------------------------------------------------------------------------------------------------
-- Ytelse: hashene bygges en gang. Var GetHashKey("...") (streng-hashing) for hver modell, hvert kall.
local fireSrnHashes, pcallHashes = {}, {}
for i = 1, #eModelsWithFireSrn, 1 do fireSrnHashes[GetHashKey(eModelsWithFireSrn[i])] = true end
for i = 1, #eModelsWithPcall, 1 do pcallHashes[GetHashKey(eModelsWithPcall[i])] = true end

function useFiretruckSiren(veh)
	return fireSrnHashes[GetEntityModel(veh)] == true
end
----------------------------------------------------------------------------------------------------
function usePowercallAuxSrn(veh)
	return pcallHashes[GetEntityModel(veh)] == true
end
----------------------------------------------------------------------------------------------------
function CleanupSounds()
	do
		for k, v in pairs(state_lxsiren) do
			if v > 0 then
				if not DoesEntityExist(k) or IsEntityDead(k) then
					if snd_lxsiren[k] ~= nil then
						StopSound(snd_lxsiren[k])
						ReleaseSoundId(snd_lxsiren[k])
						snd_lxsiren[k] = nil
						state_lxsiren[k] = nil
					end
				end
			end
		end
----------------------------------------------------------------------------------------------------
		for k, v in pairs(state_pwrcall) do
			if v == true then
				if not DoesEntityExist(k) or IsEntityDead(k) then
					if snd_pwrcall[k] ~= nil then
						StopSound(snd_pwrcall[k])
						ReleaseSoundId(snd_pwrcall[k])
						snd_pwrcall[k] = nil
						state_pwrcall[k] = nil
					end
				end
			end
		end
----------------------------------------------------------------------------------------------------
		for k, v in pairs(state_airmanu) do
			if v == true then
				if not DoesEntityExist(k) or IsEntityDead(k) or IsVehicleSeatFree(k, -1) then
					if snd_airmanu[k] ~= nil then
						StopSound(snd_airmanu[k])
						ReleaseSoundId(snd_airmanu[k])
						snd_airmanu[k] = nil
						state_airmanu[k] = nil
					end
				end
			end
		end
	end
end
----------------------------------------------------------------------------------------------------
function TogIndicStateForVeh(veh, newstate)
	if DoesEntityExist(veh) and not IsEntityDead(veh) then
		if newstate == ind_state_o then
			SetVehicleIndicatorLights(veh, 0, false) -- R
			SetVehicleIndicatorLights(veh, 1, false) -- L
		elseif newstate == ind_state_l then
			SetVehicleIndicatorLights(veh, 0, false) -- R
			SetVehicleIndicatorLights(veh, 1, true) -- L
		elseif newstate == ind_state_r then
			SetVehicleIndicatorLights(veh, 0, true) -- R
			SetVehicleIndicatorLights(veh, 1, false) -- L
		elseif newstate == ind_state_h then
			SetVehicleIndicatorLights(veh, 0, true) -- R
			SetVehicleIndicatorLights(veh, 1, true) -- L
		end
		state_indic[veh] = newstate
	end
end
----------------------------------------------------------------------------------------------------
function TogMuteDfltSrnForVeh(veh, toggle)
	if DoesEntityExist(veh) and not IsEntityDead(veh) then
		DisableVehicleImpactExplosionActivation(veh, toggle)
	end
end

----------------------------------------------------------------------------------------------------
function SetLxSirenStateForVeh(veh, newstate)
	if DoesEntityExist(veh) and not IsEntityDead(veh) then
		if newstate ~= state_lxsiren[veh] then
----------------------------------------------------------------------------------------------------

			if snd_lxsiren[veh] ~= nil then
				StopSound(snd_lxsiren[veh])
				ReleaseSoundId(snd_lxsiren[veh])
				snd_lxsiren[veh] = nil
			end
----------------------------------------------------------------------------------------------------
			if newstate == 1 then
				if useFiretruckSiren(veh) then
					TogMuteDfltSrnForVeh(veh, false)
				else
					snd_lxsiren[veh] = GetSoundId()	
					PlaySoundFromEntity(snd_lxsiren[veh], "VEHICLES_HORNS_SIREN_1", veh, 0, 0, 0)
					TogMuteDfltSrnForVeh(veh, true)
				end
----------------------------------------------------------------------------------------------------
			elseif newstate == 2 then
				snd_lxsiren[veh] = GetSoundId()
				PlaySoundFromEntity(snd_lxsiren[veh], "VEHICLES_HORNS_SIREN_2", veh, 0, 0, 0)
				TogMuteDfltSrnForVeh(veh, true)
----------------------------------------------------------------------------------------------------
			elseif newstate == 3 then
				snd_lxsiren[veh] = GetSoundId()
				if useFiretruckSiren(veh) then
					PlaySoundFromEntity(snd_lxsiren[veh], "VEHICLES_HORNS_AMBULANCE_WARNING", veh, 0, 0, 0)
				else
					PlaySoundFromEntity(snd_lxsiren[veh], "VEHICLES_HORNS_POLICE_WARNING", veh, 0, 0, 0)
				end
				TogMuteDfltSrnForVeh(veh, true)
				
			else
				TogMuteDfltSrnForVeh(veh, true)
				
			end				
				
			state_lxsiren[veh] = newstate
		end
	end
end
----------------------------------------------------------------------------------------------------
function TogPowercallStateForVeh(veh, toggle)
	if DoesEntityExist(veh) and not IsEntityDead(veh) then
		if toggle == true then
			if snd_pwrcall[veh] == nil then
				snd_pwrcall[veh] = GetSoundId()
				if usePowercallAuxSrn(veh) then
					PlaySoundFromEntity(snd_pwrcall[veh], "VEHICLES_HORNS_AMBULANCE_WARNING", veh, 0, 0, 0)
				else
					PlaySoundFromEntity(snd_pwrcall[veh], "VEHICLES_HORNS_SIREN_1", veh, 0, 0, 0)
				end
			end
----------------------------------------------------------------------------------------------------
		else
			if snd_pwrcall[veh] ~= nil then
				StopSound(snd_pwrcall[veh])
				ReleaseSoundId(snd_pwrcall[veh])
				snd_pwrcall[veh] = nil
			end
		end
		state_pwrcall[veh] = toggle
	end
end
----------------------------------------------------------------------------------------------------
function SetAirManuStateForVeh(veh, newstate)
	if DoesEntityExist(veh) and not IsEntityDead(veh) then
		if newstate ~= state_airmanu[veh] then
				
			if snd_airmanu[veh] ~= nil then
				StopSound(snd_airmanu[veh])
				ReleaseSoundId(snd_airmanu[veh])
				snd_airmanu[veh] = nil
			end
----------------------------------------------------------------------------------------------------
			if newstate == 1 then
				snd_airmanu[veh] = GetSoundId()
				if useFiretruckSiren(veh) then
					PlaySoundFromEntity(snd_airmanu[veh], "VEHICLES_HORNS_FIRETRUCK_WARNING", veh, 0, 0, 0)
				else
					PlaySoundFromEntity(snd_airmanu[veh], "SIRENS_AIRHORN", veh, 0, 0, 0)
				end
----------------------------------------------------------------------------------------------------
			elseif newstate == 2 then
				snd_airmanu[veh] = GetSoundId()
				PlaySoundFromEntity(snd_airmanu[veh], "VEHICLES_HORNS_SIREN_1", veh, 0, 0, 0)
			
			elseif newstate == 3 then
				snd_airmanu[veh] = GetSoundId()
				PlaySoundFromEntity(snd_airmanu[veh], "VEHICLES_HORNS_SIREN_2", veh, 0, 0, 0)
			end				
----------------------------------------------------------------------------------------------------
			state_airmanu[veh] = newstate
		end
	end
end
----------------------------------------------------------------------------------------------------
function SetAirManuStateForVehClick(veh, newstate)
	if DoesEntityExist(veh) and not IsEntityDead(veh) then
		if newstate ~= state_airmanu[veh] then
				
			if snd_airmanu[veh] ~= nil then
				StopSound(snd_airmanu[veh])
				ReleaseSoundId(snd_airmanu[veh])
				snd_airmanu[veh] = nil
			end
----------------------------------------------------------------------------------------------------
			if newstate == 1 then
				snd_airmanu[veh] = GetSoundId()
				if useFiretruckSiren(veh) then
					PlaySoundFromEntity(snd_airmanu[veh], "VEHICLES_HORNS_FIRETRUCK_WARNING", veh, 0, 0, 0)
					TriggerEvent("lux_vehcontrol:ELSClick", "Upgrade", 0.7)
				else
					TriggerEvent("lux_vehcontrol:ELSClick", "Upgrade", 0.7)
					PlaySoundFromEntity(snd_airmanu[veh], "SIRENS_AIRHORN", veh, 0, 0, 0)
				end
----------------------------------------------------------------------------------------------------
			elseif newstate == 2 then
				snd_airmanu[veh] = GetSoundId()
				TriggerEvent("lux_vehcontrol:ELSClick", "Upgrade", 0.7)
				PlaySoundFromEntity(snd_airmanu[veh], "VEHICLES_HORNS_SIREN_1", veh, 0, 0, 0)
			
			elseif newstate == 3 then
				snd_airmanu[veh] = GetSoundId()
				TriggerEvent("lux_vehcontrol:ELSClick", "Upgrade", 0.7)
				PlaySoundFromEntity(snd_airmanu[veh], "VEHICLES_HORNS_SIREN_2", veh, 0, 0, 0)
			end				
----------------------------------------------------------------------------------------------------
			state_airmanu[veh] = newstate
		end
	end
end
----------------------------------------------------------------------------------------------------
RegisterNetEvent("lvc_TogIndicState_c")
AddEventHandler("lvc_TogIndicState_c", function(sender, newstate)
	local player_s = GetPlayerFromServerId(sender)
	local ped_s = GetPlayerPed(player_s)
	if DoesEntityExist(ped_s) and not IsEntityDead(ped_s) then
		if ped_s ~= GetPlayerPed(-1) then
			if IsPedInAnyVehicle(ped_s, false) then
				local veh = GetVehiclePedIsUsing(ped_s)
				TogIndicStateForVeh(veh, newstate)
			end
		end
	end
end)
----------------------------------------------------------------------------------------------------
AddEventHandler('lux_vehcontrol:ELSClick', function(soundFile, soundVolume)
SendNUIMessage({
  transactionType     = 'playSound',
  transactionFile     = soundFile,
  transactionVolume   = soundVolume
})
end)
----------------------------------------------------------------------------------------------------
RegisterNetEvent("lvc_TogDfltSrnMuted_c")
AddEventHandler("lvc_TogDfltSrnMuted_c", function(sender, toggle)
	local player_s = GetPlayerFromServerId(sender)
	local ped_s = GetPlayerPed(player_s)
	if DoesEntityExist(ped_s) and not IsEntityDead(ped_s) then
		if ped_s ~= GetPlayerPed(-1) then
			if IsPedInAnyVehicle(ped_s, false) then
				local veh = GetVehiclePedIsUsing(ped_s)
				TogMuteDfltSrnForVeh(veh, toggle)
			end
		end
	end
end)
----------------------------------------------------------------------------------------------------
RegisterNetEvent("lvc_SetLxSirenState_c")
AddEventHandler("lvc_SetLxSirenState_c", function(sender, newstate)
	local player_s = GetPlayerFromServerId(sender)
	local ped_s = GetPlayerPed(player_s)
	if DoesEntityExist(ped_s) and not IsEntityDead(ped_s) then
		if ped_s ~= GetPlayerPed(-1) then
			if IsPedInAnyVehicle(ped_s, false) then
				local veh = GetVehiclePedIsUsing(ped_s)
				SetLxSirenStateForVeh(veh, newstate)
			end
		end
	end
end)
----------------------------------------------------------------------------------------------------
RegisterNetEvent("lvc_TogPwrcallState_c")
AddEventHandler("lvc_TogPwrcallState_c", function(sender, toggle)
	local player_s = GetPlayerFromServerId(sender)
	local ped_s = GetPlayerPed(player_s)
	if DoesEntityExist(ped_s) and not IsEntityDead(ped_s) then
		if ped_s ~= GetPlayerPed(-1) then
			if IsPedInAnyVehicle(ped_s, false) then
				local veh = GetVehiclePedIsUsing(ped_s)
				TogPowercallStateForVeh(veh, toggle)
			end
		end
	end
end)
----------------------------------------------------------------------------------------------------
RegisterNetEvent("lvc_SetAirManuState_c")
AddEventHandler("lvc_SetAirManuState_c", function(sender, newstate)
	local player_s = GetPlayerFromServerId(sender)
	local ped_s = GetPlayerPed(player_s)
	if DoesEntityExist(ped_s) and not IsEntityDead(ped_s) then
		if ped_s ~= GetPlayerPed(-1) then
			if IsPedInAnyVehicle(ped_s, false) then
				local veh = GetVehiclePedIsUsing(ped_s)
				SetAirManuStateForVeh(veh, newstate)
			end
		end
	end
end)
----------------------------------------------------------------------------------------------------
RegisterNetEvent("Setlvc_SetAirManuState_clientclick")
AddEventHandler("Setlvc_SetAirManuState_clientclick", function(sender, newstate)
	local player_s = GetPlayerFromServerId(sender)
	local ped_s = GetPlayerPed(player_s)
	if DoesEntityExist(ped_s) and not IsEntityDead(ped_s) then
		if ped_s ~= GetPlayerPed(-1) then
			if IsPedInAnyVehicle(ped_s, false) then
				local veh = GetVehiclePedIsUsing(ped_s)
				SetAirManuStateForVehClick(veh, newstate)
			end
		end
	end
end)
----------------------------------------------------------------------------------------------------
-- Ytelse: hovedløkka er delt i to takter.
--  * Per frame, bare mens du er sjåfør: det som MÅ være per frame -- sperre og lese taster
--    (JustReleased er bare sann i én frame).
--  * Hvert 100. ms: kjøretøy-tilstand, tidtakere, kringkasting. Kjøretøyklasse og
--    modellsjekk caches per kjøretøy, og sjåfør/bil leses fra ox_lib sin cache i stedet for
--    fire native-kall per frame.
-- Tidtakerne var frame-tellere (200 frames ~ 3,3 s ved 60 fps, dobbelt så raskt ved 120);
-- de er nå tid i millisekunder. All logikk og alle server-hendelser er uendret.
local SLOW_INTERVAL = 100
local IND_TIMEOUT_MS = 3000      -- var delay_ind_timer = 180 frames
local BCAST_INTERVAL_MS = 3300   -- var delay_bcast_timer = 200 frames
local CLEANUP_INTERVAL_MS = 6600 -- var delay_sndclean_timer = 400 frames
local MUTE_REAPPLY_MS = 500

local indSince = nil
local bcastDue = false
local nextBcastAt = 0
local nextSlowAt = 0
local nextCleanupAt = 0
local nextMuteAt = 0
local ctxVeh, ctxClass, ctxFire = nil, 0, false

local function queueBroadcast() bcastDue = true end
local function resetIndTimer() indSince = nil end

local function isLandClass(vehClass)
	return vehClass ~= 14 and vehClass ~= 15 and vehClass ~= 16 and vehClass ~= 21
end

local function broadcastStates(veh, vehClass)
	if vehClass == 18 then
		-- Regnes ut fra gjeldende tilstand rett før sending (ikke den siste 100ms-verdien).
		dsrn_mute = not (ctxFire and state_lxsiren[veh] == 1)
		TriggerServerEvent("lvc_TogDfltSrnMuted_s", dsrn_mute)
		TriggerServerEvent("lvc_SetLxSirenState_s", state_lxsiren[veh])
		TriggerServerEvent("lvc_TogPwrcallState_s", state_pwrcall[veh])
		TriggerServerEvent("lvc_SetAirManuState_s", state_airmanu[veh])
		TriggerEvent("Setlvc_SetAirManuState_clientclick")
	end
	TriggerServerEvent("lvc_TogIndicState_s", state_indic[veh])
end

-- Tilstandsvedlikehold som før kjørte hver frame.
local function slowTick(veh, vehClass, fire, now)
	if state_indic[veh] ~= ind_state_o and state_indic[veh] ~= ind_state_l and state_indic[veh] ~= ind_state_r and state_indic[veh] ~= ind_state_h then
		state_indic[veh] = ind_state_o
	end

	-- INDIC AUTO CONTROL
	if actv_ind_timer == true then
		if state_indic[veh] == ind_state_l or state_indic[veh] == ind_state_r then
			if GetEntitySpeed(veh) < 6 then
				indSince = nil
			else
				indSince = indSince or now
				if now - indSince > IND_TIMEOUT_MS then
					indSince = nil
					actv_ind_timer = false
					state_indic[veh] = ind_state_o
					TogIndicStateForVeh(veh, state_indic[veh])
					queueBroadcast()
				end
			end
		end
	end

	--- IS EMERG VEHICLE ---
	if vehClass == 18 then
		if not state_radiomuted[veh] then
			SetVehRadioStation(veh, "OFF")
			SetVehicleRadioEnabled(veh, false)
			state_radiomuted[veh] = true
		end

		if state_lxsiren[veh] ~= 1 and state_lxsiren[veh] ~= 2 and state_lxsiren[veh] ~= 3 then
			state_lxsiren[veh] = 0
		end
		if state_pwrcall[veh] ~= true then
			state_pwrcall[veh] = false
		end
		if state_airmanu[veh] ~= 1 and state_airmanu[veh] ~= 2 and state_airmanu[veh] ~= 3 then
			state_airmanu[veh] = 0
		end

		-- Var kalt hver frame. Flagget sitter på kjøretøyet, så det settes ved endring og
		-- ellers på nytt hvert 500. ms.
		local muted = not (fire and state_lxsiren[veh] == 1)
		if muted ~= dsrn_mute or now >= nextMuteAt then
			nextMuteAt = now + MUTE_REAPPLY_MS
			TogMuteDfltSrnForVeh(veh, muted)
		end
		dsrn_mute = muted

		if not IsVehicleSirenOn(veh) and state_lxsiren[veh] > 0 then
			SetLxSirenStateForVeh(veh, 0)
			queueBroadcast()
		end
		if not IsVehicleSirenOn(veh) and state_pwrcall[veh] == true then
			TogPowercallStateForVeh(veh, false)
			queueBroadcast()
		end
	end

	----- AUTO BROADCAST VEH STATES -----
	if isLandClass(vehClass) and now >= nextBcastAt then
		bcastDue = true
	end
end

Citizen.CreateThread(function()
	while true do
		local wait = 250
		local now = GetGameTimer()

		if now >= nextCleanupAt then
			nextCleanupAt = now + CLEANUP_INTERVAL_MS
			if next(state_lxsiren) ~= nil or next(state_pwrcall) ~= nil or next(state_airmanu) ~= nil then
				CleanupSounds()
			end
		end

		----- IS DRIVER ----- (ox_lib cache.vehicle/cache.seat: oppdateres av ox_lib, ingen egne native-kall)
		local veh = cache.vehicle
		if veh and cache.seat == -1 then
			wait = 0

			if veh ~= ctxVeh then
				ctxVeh = veh
				bcastDue = false
				ctxClass = GetVehicleClass(veh)
				ctxFire = useFiretruckSiren(veh)
				nextBcastAt = now + BCAST_INTERVAL_MS
				resetIndTimer()
				-- Tilstanden må være satt opp før første tastetrykk behandles.
				slowTick(veh, ctxClass, ctxFire, now)
				nextSlowAt = now + SLOW_INTERVAL
			elseif now >= nextSlowAt then
				nextSlowAt = now + SLOW_INTERVAL
				slowTick(veh, ctxClass, ctxFire, now)
			end
			local vehClass = ctxClass

			DisableControlAction(0, 84, true) -- INPUT_VEH_PREV_RADIO_TRACK
			DisableControlAction(0, 83, true) -- INPUT_VEH_NEXT_RADIO_TRACK

			--- IS EMERG VEHICLE ---
			if vehClass == 18 then

				local actv_manu = false
				local actv_horn = false

				DisableControlAction(0, 86, true) -- INPUT_VEH_HORN
				DisableControlAction(0, 172, true) -- INPUT_CELLPHONE_UP
				DisableControlAction(0, 81, true) -- INPUT_VEH_NEXT_RADIO
				DisableControlAction(0, 82, true) -- INPUT_VEH_PREV_RADIO
				DisableControlAction(0, 19, true) -- INPUT_CHARACTER_WHEEL
				DisableControlAction(0, 85, true) -- INPUT_VEH_RADIO_WHEEL
				DisableControlAction(0, 80, true) -- INPUT_VEH_CIN_CAM

				----- CONTROLS -----
				if not IsPauseMenuActive() then

					-- TOG DFLT SRN LIGHTS
					if IsDisabledControlJustReleased(0, 85) or IsDisabledControlJustReleased(0, 246) then
						if IsVehicleSirenOn(veh) then
							TriggerEvent("lux_vehcontrol:ELSClick", "Off", 0.7) -- Off
							SetVehicleSiren(veh, false)
						else
							TriggerEvent("lux_vehcontrol:ELSClick", "On", 0.5) -- On
							Citizen.Wait(150)
							SetVehicleSiren(veh, true)
							queueBroadcast()
						end
					-- TOG LX SIREN
					elseif IsDisabledControlJustReleased(0, 19) or IsDisabledControlJustReleased(0, 82) then
						local cstate = state_lxsiren[veh]
						if cstate == 0 then
							if IsVehicleSirenOn(veh) then
								TriggerEvent("lux_vehcontrol:ELSClick", "Upgrade", 0.7) -- Upgrade
								SetLxSirenStateForVeh(veh, 1)
								queueBroadcast()
							end
						else
							TriggerEvent("lux_vehcontrol:ELSClick", "Downgrade", 1) -- Downgrade
							SetLxSirenStateForVeh(veh, 0)
							queueBroadcast()
						end
					-- POWERCALL
					elseif IsDisabledControlJustReleased(0, 172) then
						if state_pwrcall[veh] == true then
							TriggerEvent("lux_vehcontrol:ELSClick", "Downgrade", 1) -- Downgrade
							TogPowercallStateForVeh(veh, false)
							queueBroadcast()
						else
							if IsVehicleSirenOn(veh) then
								TriggerEvent("lux_vehcontrol:ELSClick", "Upgrade", 0.7) -- Upgrade
								TogPowercallStateForVeh(veh, true)
								queueBroadcast()
							end
						end

					end
					-- BROWSE LX SRN TONES
					if state_lxsiren[veh] > 0 then
						if IsDisabledControlJustReleased(0, 80) or IsDisabledControlJustReleased(0, 81) then
							if IsVehicleSirenOn(veh) then
								local cstate = state_lxsiren[veh]
								local nstate = 1
								TriggerEvent("lux_vehcontrol:ELSClick", "Upgrade", 0.7)
								if cstate == 1 then
									nstate = 2
								elseif cstate == 2 then
									nstate = 3
								else
									nstate = 1
								end
								SetLxSirenStateForVeh(veh, nstate)
								queueBroadcast()
							end
						end
					end
					-- MANU
					if state_lxsiren[veh] < 1 then
						if IsDisabledControlPressed(0, 80) or IsDisabledControlPressed(0, 81) then
							actv_manu = true
						else
							actv_manu = false
						end
					else
						actv_manu = false
					end
					-- HORN
					if IsDisabledControlPressed(0, 86) then
						actv_horn = true
					else
						actv_horn = false
					end

				end
				---- ADJUST HORN / MANU STATE ----
				local hmanu_state_new = 0
				if actv_horn == true and actv_manu == false then
					hmanu_state_new = 1
				elseif actv_horn == false and actv_manu == true then
					hmanu_state_new = 2
				elseif actv_horn == true and actv_manu == true then
					hmanu_state_new = 3
				end
				if hmanu_state_new == 1 then
					if not ctxFire then
						if state_lxsiren[veh] > 0 and actv_lxsrnmute_temp == false then
							srntone_temp = state_lxsiren[veh]
							SetLxSirenStateForVeh(veh, 0)
							actv_lxsrnmute_temp = true
						end
					end
				else
					if not ctxFire then
						if actv_lxsrnmute_temp == true then
							SetLxSirenStateForVeh(veh, srntone_temp)
							actv_lxsrnmute_temp = false
						end
					end
				end
				if state_airmanu[veh] ~= hmanu_state_new then
					SetAirManuStateForVehClick(veh, hmanu_state_new)
					queueBroadcast()
				end
			end

			--- IS ANY LAND VEHICLE ---
			if isLandClass(vehClass) then
				----- CONTROLS -----
				if not IsPauseMenuActive() then
					-- IND L
					if IsDisabledControlJustReleased(0, 84) then -- INPUT_VEH_PREV_RADIO_TRACK
						local cstate = state_indic[veh]
						if cstate == ind_state_l then
							state_indic[veh] = ind_state_o
							actv_ind_timer = false
						else
							state_indic[veh] = ind_state_l
							actv_ind_timer = true
						end
						TogIndicStateForVeh(veh, state_indic[veh])
						resetIndTimer()
						queueBroadcast()
					-- IND R
					elseif IsDisabledControlJustReleased(0, 83) then -- INPUT_VEH_NEXT_RADIO_TRACK
						local cstate = state_indic[veh]
						if cstate == ind_state_r then
							state_indic[veh] = ind_state_o
							actv_ind_timer = false
						else
							state_indic[veh] = ind_state_r
							actv_ind_timer = true
						end
						TogIndicStateForVeh(veh, state_indic[veh])
						resetIndTimer()
						queueBroadcast()
					-- IND H
					elseif IsControlJustReleased(0, 202) then -- INPUT_FRONTEND_CANCEL / Backspace
						if GetLastInputMethod(0) then -- last input was with kb
							local cstate = state_indic[veh]
							if cstate == ind_state_h then
								state_indic[veh] = ind_state_o
							else
								state_indic[veh] = ind_state_h
							end
							TogIndicStateForVeh(veh, state_indic[veh])
							actv_ind_timer = false
							resetIndTimer()
							queueBroadcast()
						end
					end
				end
				----- BROADCAST VEH STATES (umiddelbart ved endring; ellers hvert 3,3 s) -----
				if bcastDue then
					bcastDue = false
					nextBcastAt = now + BCAST_INTERVAL_MS
					broadcastStates(veh, vehClass)
				end
			end
		else
			ctxVeh = nil
		end

		Citizen.Wait(wait)
	end
end)
