
local QBCore = exports[Config.CoreFolder]:GetCoreObject()

-- Get Player Images Functions
function GetPlayerImage(citizenid)
	local normalimage =  Config.DefultPicture
	if citizenid then
		local PlayerData = MySQL.Sync.prepare('SELECT * FROM players where citizenid = ?', {citizenid})
		if PlayerData then
			PlayerData.metadata = json.decode(PlayerData.metadata)

			return PlayerData.metadata.phone.profilepicture or normalimage
		end
	end
	return normalimage
end

function ProfilePic(pId)
	local normalimage =  Config.DefultPicture
	local Player = QBCore.Functions.GetPlayer(pId)
	if Player then
		return Player.PlayerData.metadata.phone.profilepicture or normalimage
	end
	return normalimage
end

function RemoveMoney(source)
	local xPlayer = QBCore.Functions.GetPlayer(source)
    local cash = xPlayer.PlayerData.money.cash
    local bank = xPlayer.PlayerData.money.bank
	if cash >= Config.LobbyPrice then
		xPlayer.Functions.RemoveMoney('cash', Config.LobbyPrice, "PaintBall")
		return true
	elseif bank >= Config.LobbyPrice then
		xPlayer.Functions.RemoveMoney('bank', Config.LobbyPrice, "PaintBall")
		return true
	else
		return false
	end
end