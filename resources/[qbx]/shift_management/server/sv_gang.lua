local QBCore = exports['qb-core']:GetCoreObject()

-- Get Employees
QBCore.Functions.CreateCallback('qb-gangmenu:server:GetEmployees', function(source, cb, gangname)
	local src = source
	local Player = QBCore.Functions.GetPlayer(src)

	if not Player or not Player.PlayerData.gang.isboss then
		TriggerClientEvent('QBCore:Notify', src, 'Du har ikke tilgang til denne handlingen.', 'error')
		cb({})
		return
	end

	-- Bruk bossens egen gang; hindrer SQL-injeksjon via gangname
	gangname = Player.PlayerData.gang.name

	local employees = {}
	local players = MySQL.query.await("SELECT citizenid FROM `players` WHERE `gang` LIKE ?", { '%' .. gangname .. '%' })
	if players[1] ~= nil then
		for _, value in pairs(players) do
			local Target = QBCore.Functions.GetPlayerByCitizenId(value.citizenid) or QBCore.Functions.GetOfflinePlayerByCitizenId(value.citizenid)

			if Target and Target.PlayerData.gang.name == gangname then
				local isOnline = Target.PlayerData.source
				employees[#employees + 1] = {
					empSource = Target.PlayerData.citizenid,
					grade = Target.PlayerData.gang.grade,
					isboss = Target.PlayerData.gang.isboss,
					name = (isOnline and '🟢 ' or '❌ ') .. Target.PlayerData.charinfo.firstname .. ' ' .. Target.PlayerData.charinfo.lastname
				}
			end
		end
	end
	cb(employees)
end)

RegisterNetEvent('qb-gangmenu:server:stash', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local playerGang = Player.PlayerData.gang
    if not playerGang or not playerGang.isboss then return end  -- Sikrer, at spilleren er boss

    local playerPed = GetPlayerPed(src)
    local playerCoords = GetEntityCoords(playerPed)
    if not Config.GangMenus[playerGang.name] then return end

    local bossCoords = Config.GangMenus[playerGang.name]
    for i = 1, #bossCoords do
        local coords = bossCoords[i]
        if #(playerCoords - coords) < 2.5 then
            local stashName = 'boss_' .. playerGang.name
            local stashSlots = 50  -- Antal slots
            local stashWeight = 200000  -- Max vægt

            -- Opret stash i ox_inventory (hvis det ikke findes)
            exports.ox_inventory:RegisterStash(stashName, "Gang Storage", stashSlots, stashWeight)

            -- Åbn stash for spilleren
            TriggerClientEvent('ox_inventory:openInventory', src, 'stash', stashName)
            return
        end
    end
end)

-- Grade Change
RegisterNetEvent('qb-gangmenu:server:GradeUpdate', function(data)
	local src = source
	local Player = QBCore.Functions.GetPlayer(src)
    if type(data) ~= 'table' or type(data.cid) ~= 'string' then return end
	local Employee = QBCore.Functions.GetPlayerByCitizenId(data.cid) or QBCore.Functions.GetOfflinePlayerByCitizenId(data.cid)

	if not Player or not Player.PlayerData.gang.isboss then
		TriggerClientEvent('QBCore:Notify', src, 'Du har ikke tilgang til denne handlingen.', 'error')
		return
	end
	data.grade = tonumber(data.grade)
	if not data.grade then return end
	if data.grade < 0 or data.grade % 1 ~= 0 or data.grade >= Player.PlayerData.gang.grade.level then
		TriggerClientEvent('QBCore:Notify', src, 'You cannot promote to this rank!', 'error')
		return
	end

    if Employee and (Employee.PlayerData.citizenid == Player.PlayerData.citizenid or Employee.PlayerData.gang.name ~= Player.PlayerData.gang.name or Employee.PlayerData.gang.grade.level >= Player.PlayerData.gang.grade.level) then return end
	if Employee then
		if exports.qbx_core:SetGang(Employee.PlayerData.citizenid, Player.PlayerData.gang.name, data.grade) then
			TriggerClientEvent('QBCore:Notify', src, 'Successfully promoted!', 'success')


			if Employee.PlayerData.source then
				TriggerClientEvent('QBCore:Notify', Employee.PlayerData.source, 'Graden din er oppdatert.', 'success')
			end
		else
			TriggerClientEvent('QBCore:Notify', src, 'Grade does not exist.', 'error')
		end
	end
	TriggerClientEvent('qb-gangmenu:client:OpenMenu', src)
end)

-- Fire Member
RegisterNetEvent('qb-gangmenu:server:FireMember', function(target)
	local src = source
	local Player = QBCore.Functions.GetPlayer(src)
    if type(target) ~= 'string' then return end
	local Employee = QBCore.Functions.GetPlayerByCitizenId(target) or QBCore.Functions.GetOfflinePlayerByCitizenId(target)

	if not Player or not Player.PlayerData.gang.isboss then
		TriggerClientEvent('QBCore:Notify', src, 'Du har ikke tilgang til denne handlingen.', 'error')
		return
	end

    if Employee and (Employee.PlayerData.citizenid == Player.PlayerData.citizenid or Employee.PlayerData.gang.name ~= Player.PlayerData.gang.name or Employee.PlayerData.gang.grade.level >= Player.PlayerData.gang.grade.level) then return end
	if Employee then
		if target == Player.PlayerData.citizenid then
			TriggerClientEvent('QBCore:Notify', src, 'You can\'t kick yourself out of the gang!', 'error')
			return
		elseif Employee.PlayerData.gang.grade.level > Player.PlayerData.gang.grade.level then
			TriggerClientEvent('QBCore:Notify', src, 'You cannot fire this citizen!', 'error')
			return
		end
		if exports.qbx_core:RemovePlayerFromGang(Employee.PlayerData.citizenid, Player.PlayerData.gang.name) then

			TriggerEvent('qb-log:server:CreateLog', 'gangmenu', 'Gang Fire', 'orange', Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname .. ' successfully fired ' .. Employee.PlayerData.charinfo.firstname .. ' ' .. Employee.PlayerData.charinfo.lastname .. ' (' .. Player.PlayerData.gang.name .. ')', false)
			TriggerClientEvent('QBCore:Notify', src, 'Gang Member fired!', 'success')

			if Employee.PlayerData.source then -- Player is online
				TriggerClientEvent('QBCore:Notify', Employee.PlayerData.source, 'You have been expelled from the gang!', 'error')
			end
		else
			TriggerClientEvent('QBCore:Notify', src, 'Error.', 'error')
		end
	end
	TriggerClientEvent('qb-gangmenu:client:OpenMenu', src)
end)

-- Recruit Player
RegisterNetEvent('qb-gangmenu:server:HireMember', function(recruit)
	local src = source
	local Player = QBCore.Functions.GetPlayer(src)
	local Target = QBCore.Functions.GetPlayer(recruit)

	if not Player or not Player.PlayerData.gang.isboss then
		TriggerClientEvent('QBCore:Notify', src, 'Du har ikke tilgang til denne handlingen.', 'error')
		return
	end

    if not Target or Target.PlayerData.citizenid == Player.PlayerData.citizenid or Player.PlayerData.gang.grade.level <= 0 then return end
    if Target.PlayerData.gang.name == Player.PlayerData.gang.name and Target.PlayerData.gang.grade.level >= Player.PlayerData.gang.grade.level then return end
    if GetPlayerRoutingBucket(src) ~= GetPlayerRoutingBucket(recruit) or #(GetEntityCoords(GetPlayerPed(src))-GetEntityCoords(GetPlayerPed(recruit))) > 10 then return end
	if Target and Target.Functions.SetGang(Player.PlayerData.gang.name, 0) then
		TriggerClientEvent('QBCore:Notify', src, 'You hired ' .. (Target.PlayerData.charinfo.firstname .. ' ' .. Target.PlayerData.charinfo.lastname) .. ' come ' .. Player.PlayerData.gang.label .. '', 'success')
		TriggerClientEvent('QBCore:Notify', Target.PlayerData.source, 'You have been hired as ' .. Player.PlayerData.gang.label .. '', 'success')
		TriggerEvent('qb-log:server:CreateLog', 'gangmenu', 'Recruit', 'yellow', (Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname) .. ' successfully recruited ' .. Target.PlayerData.charinfo.firstname .. ' ' .. Target.PlayerData.charinfo.lastname .. ' (' .. Player.PlayerData.gang.name .. ')', false)
	end
	TriggerClientEvent('qb-gangmenu:client:OpenMenu', src)
end)

-- Get closest player sv
QBCore.Functions.CreateCallback('qb-gangmenu:getplayers', function(source, cb)
	local src = source
	local players = {}
    local actor = QBCore.Functions.GetPlayer(src)
    if not actor or not actor.PlayerData.gang.isboss then cb({}) return end
	local PlayerPed = GetPlayerPed(src)
	local pCoords = GetEntityCoords(PlayerPed)
	for _, v in pairs(QBCore.Functions.GetPlayers()) do
		local targetped = GetPlayerPed(v)
		local tCoords = GetEntityCoords(targetped)
		local dist = #(pCoords - tCoords)
		if PlayerPed ~= targetped and dist < 10 then
			local ped = QBCore.Functions.GetPlayer(v)
			players[#players + 1] = {
				id = v,
				coords = GetEntityCoords(targetped),
				name = ped.PlayerData.charinfo.firstname .. ' ' .. ped.PlayerData.charinfo.lastname,
				citizenid = ped.PlayerData.citizenid,
				sources = GetPlayerPed(ped.PlayerData.source),
				sourceplayer = ped.PlayerData.source
			}
		end
	end
	table.sort(players, function(a, b)
		return a.name < b.name
	end)
	cb(players)
end)
