if not Framework.QBCore() then return end

local QBCore = exports["qb-core"]:GetCoreObject()

function Framework.GetPlayerID(src)
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        return Player.PlayerData.citizenid
    end
end

function Framework.HasMoney(src, type, money)
    local Player = QBCore.Functions.GetPlayer(src)
    return Player and (Player.PlayerData.money[type] or 0) >= money or false
end

function Framework.RemoveMoney(src, type, money)
    local Player = QBCore.Functions.GetPlayer(src)
    return Player and Player.Functions.RemoveMoney(type, money) or false
end

function Framework.GetJob(src)
    local Player = QBCore.Functions.GetPlayer(src)
    return Player.PlayerData.job
end

function Framework.GetGang(src)
    local Player = QBCore.Functions.GetPlayer(src)
    return Player.PlayerData.gang
end

-- Shift: the three steps used to run one by one. If the insert failed (player
-- left, SQL error, skin too long for the column), the character was left with
-- NO active skin and spawned in underwear on the next login. One transaction:
-- either the new skin is saved, or the old one stays.
function Framework.SaveAppearance(appearance, citizenID)
    if not citizenID or type(appearance) ~= "table" or type(appearance.model) ~= "string" then return false end
    local ok, encoded = pcall(json.encode, appearance)
    if not ok or type(encoded) ~= "string" then return false end
    local saved = MySQL.transaction.await({
        { query = "UPDATE playerskins SET active = 0 WHERE citizenid = ?", values = { citizenID } },
        { query = "DELETE FROM playerskins WHERE citizenid = ? AND model = ?", values = { citizenID, appearance.model } },
        { query = "INSERT INTO playerskins (citizenid, model, skin, active) VALUES (?, ?, ?, 1)", values = { citizenID, appearance.model, encoded } },
    })
    if not saved then print(("^1[illenium-appearance] skin NOT saved for %s (old skin kept)^7"):format(citizenID)) end
    return saved
end

local function decodeSkin(raw)
    if type(raw) ~= "string" then return nil end
    local ok, value = pcall(json.decode, raw)
    if ok and type(value) == "table" and value.model then return value end
    return nil
end

-- Shift: never answer "no skin" while the character has a usable saved one.
-- No active row, or a broken one: use the newest row that decodes and make it
-- the active one again, so the multicharacter preview also finds it.
function Framework.GetAppearance(citizenID, model)
    if not citizenID then return nil end
    local appearance = decodeSkin(Database.PlayerSkins.GetByCitizenID(citizenID, model))
    if appearance or model ~= nil then return appearance end
    local rows = MySQL.query.await("SELECT id, skin FROM playerskins WHERE citizenid = ? ORDER BY active DESC, id DESC", { citizenID }) or {}
    for _, row in ipairs(rows) do
        appearance = decodeSkin(row.skin)
        if appearance then
            MySQL.transaction.await({
                { query = "UPDATE playerskins SET active = 0 WHERE citizenid = ?", values = { citizenID } },
                { query = "UPDATE playerskins SET active = 1 WHERE id = ?", values = { row.id } },
            })
            print(("^3[illenium-appearance] %s had no usable active skin, restored skin #%s^7"):format(citizenID, row.id))
            return appearance
        end
    end
    return nil
end

-- Shift: playerskins.skin was TEXT (max 65 535 bytes). A character with many
-- tattoos can go past that: the save failed or was cut off, and the broken skin
-- meant no clothes at the next login. LONGTEXT holds far more; widening the
-- column never changes existing data.
CreateThread(function()
    local column = MySQL.single.await("SELECT DATA_TYPE AS t FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'playerskins' AND COLUMN_NAME = 'skin'")
    if column and column.t and column.t:lower() ~= "longtext" then
        MySQL.query.await("ALTER TABLE playerskins MODIFY skin LONGTEXT NOT NULL")
        print("^3[illenium-appearance] playerskins.skin changed to LONGTEXT^7")
    end
end)
