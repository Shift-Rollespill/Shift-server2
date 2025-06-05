Framework = exports["qb-core"]:GetCoreObject()

Functions = {
	ExecuteSQL = function(query, params)
		local retVal = promise.new()

		if type(query) ~= "string" then
			return
		end
		if type(params) ~= "table" then
			params = {}
		end

		exports.oxmysql:update(query, params, function(resp)
			retVal:resolve(resp)
		end)

		Citizen.Await(retVal)
		return retVal.value
	end,

	InsertSQL = function(query, params)
		local retVal = promise.new()

		if type(query) ~= "string" then
			return
		end
		if type(params) ~= "table" then
			params = {}
		end

		exports.oxmysql:insert(query, params, function(resp)
			retVal:resolve(resp)
		end)

		Citizen.Await(retVal)
		return retVal.value
	end,

	SelectSQL = function(query, params)
		local retVal = promise.new()

		if type(query) ~= "string" then
			return
		end
		if type(params) ~= "table" then
			params = {}
		end

		exports.oxmysql:query(query, params, function(resp)
			retVal:resolve(resp)
		end)

		Citizen.Await(retVal)
		return retVal.value
	end,

	GeneratePlate = function()
		local space = ""
		if Config.PlateUseSpace then
			space = " "
		end
		local plate = ""
		for i = 1, Config.PlateFirstString do
			plate = plate .. string.upper(string.char(math.random(97, 122)))
		end
		plate = plate .. space
		for i = 1, Config.PlateLastString do
			plate = plate .. tonumber(math.random(1, 9))
		end
		return plate
	end,

	GetJobMoney = function(job)
		if Config.JobScript == "qb-bossmenu" then
			return exports["qb-bossmenu"]:GetAccount(job)
		elseif Config.JobScript == "renewedbanking" then
			return exports["Renewed-Banking"]:getAccountMoney(job)
		elseif Config.JobScript == "qb-management" then
			return exports["qb-management"]:GetAccount(job)
		elseif Config.JobScript == "qb-banking" then
			return exports["qb-banking"]:GetAccountBalance(job)
		elseif Config.JobScript == "710-management" then
			return exports["710-management"]:GetManagementAccount(job).balance
		elseif Config.JobScript == "fd_banking" then
			return exports["fd_banking"]:GetAccount(job)
		elseif Config.JobScript == "okokBanking" then
			return exports['okokBanking']:GetAccount(job)
		end
	end,

	RemoveJobMoney = function(job, money)
		if Config.JobScript == "qb-bossmenu" then
			TriggerEvent("qb-bossmenu:server:removeAccountMoney", job, money)
		elseif Config.JobScript == "renewedbanking" then
			exports["Renewed-Banking"]:removeAccountMoney(job, money)
		elseif Config.JobScript == "qb-management" then
			exports["qb-management"]:RemoveMoney(job, money)
		elseif Config.JobScript == "qb-banking" then
			exports["qb-banking"]:RemoveMoney(job, money)
		elseif Config.JobScript == "710-management" then
			exports["710-management"]:RemoveAccountMoney(job, money)
		elseif Config.JobScript == "fd_banking" then
			exports["fd_banking"]:RemoveMoney(job, money, "")
		elseif Config.JobScript == "okokBanking" then
			exports['okokBanking']:RemoveMoney(job, money)
		end
	end,

	AddJobMoney = function(job, money)
		if Config.JobScript == "qb-bossmenu" then
			TriggerEvent("qb-bossmenu:server:addAccountMoney", job, money, "success")
		elseif Config.JobScript == "renewedbanking" then
			exports["Renewed-Banking"]:addAccountMoney(job, money)
		elseif Config.JobScript == "qb-management" then
			exports["qb-management"]:AddMoney(job, money)
		elseif Config.JobScript == "qb-banking" then
			exports["qb-banking"]:AddMoney(job, money)
		elseif Config.JobScript == "710-management" then
			exports["710-management"]:AddAccountMoney(job, money)
		elseif Config.JobScript == "fd_banking" then
			exports["fd_banking"]:AddMoney(job, money, "")
		elseif Config.JobScript == "okokBanking" then
			exports['okokBanking']:AddMoney(job, money)
		end
	end,

	BuyVehicle = function(vehicleData, buyerSource, sellerSource, jobName)
		if GetResourceState("okokBanking") == "started" then
			local label = nil

			for _, v in pairs(Config.Positions) do
				if v.job == jobName or v.customname == jobName then
					label = v.label
					break
				end
			end

			if label then
				local Seller = Framework.Functions.GetPlayer(sellerSource)

				if Seller then
					TriggerEvent('okokBanking:AddNewTransaction', label, jobName,
						Seller.PlayerData.charinfo.firstname .. " " .. Seller.PlayerData.charinfo.lastname,
						Seller.PlayerData.citizenid,
						vehicleData.saleprice, "Purchased vehicle")
				end
			end
		end
	end,
}
