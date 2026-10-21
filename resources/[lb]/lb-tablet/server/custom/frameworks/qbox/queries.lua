if Config.Framework ~= "qbox" then
    return
end

while not QB do
    Wait(0)
end

MySQL.ready(function()
    while not GetCollationsForTables do
        Wait(0)
    end

    local collations = GetCollationsForTables({
        players = "citizenid",
        player_vehicles = "plate"
    })

    UsersCollate = collations.players or ""
    VehiclesCollate = collations.player_vehicles or ""
end)

Queries = {}

Queries.Users = {}

Queries.Users = {}
Queries.Users.Table = "players"
Queries.Users.Select = {
    identifier = "user.citizenid",
    name = "CONCAT(user.lbtablet_firstname, ' ', user.lbtablet_lastname)",
    dob = "user.lbtablet_birthdate",
    isMale = "user.lbtablet_gender = 0",
    fingerprint = "user.lbtablet_fingerprint",
}

Queries.Users.Filter = {}
Queries.Users.Filter.Jobs = "user.lbtablet_job_name IN (?)"
Queries.Users.Filter.Gender = "user.lbtablet_gender = ?"
---@type table<string, string>
Queries.Users.Filter.License = {
    driver = "user.lbtablet_license_driver = 1",
    weapon = "user.lbtablet_license_weapon = 1"
}

if Config.JailScript == "qb" then
    Queries.Users.Filter.ExcludeJailed = "NOT EXISTS (SELECT 1 FROM lbtablet_mdt_jail jail WHERE jail.prisoner = user.citizenid {USERS_COLLATE} AND jail.remaining_time > 0)"
end

Queries.Users.FetchProfile = [[
    SELECT
        user.citizenid AS id,
        profile.id AS profileId,
        profile.avatar,
        CONCAT(user.lbtablet_firstname, ' ', user.lbtablet_lastname) AS `name`,
        user.lbtablet_birthdate AS dob,
        user.lbtablet_gender = 0 AS isMale,
        user.lbtablet_bloodtype AS bloodType,
        user.lbtablet_fingerprint AS fingerprint,
        user.lbtablet_job_grade_name AS jobGrade,
        user.lbtablet_job_label AS job,
        -- shift_telefon: telefonen personen har i inventaret (ogsa gamle lb-phone-nummer som ikke er apnet i iFruit),
        -- ellers nyeste telefon personen eier (samme oppslag som shift_telefon/server/bank.lua)
        COALESCE(
            (
                SELECT COALESCE(inv.num, inv.lbnum)
                FROM JSON_TABLE(IF(JSON_VALID(user.inventory), user.inventory, '[]'), '$[*]' COLUMNS (
                    name VARCHAR(50) PATH '$.name',
                    slot INT PATH '$.slot',
                    num VARCHAR(12) PATH '$.metadata.number',
                    lbnum VARCHAR(12) PATH '$.metadata.lbPhoneNumber'
                )) inv
                WHERE inv.name = 'phone' AND COALESCE(inv.num, inv.lbnum) IS NOT NULL
                ORDER BY inv.slot
                LIMIT 1
            ),
            (
                SELECT phone.number FROM telefon_phones phone
                WHERE phone.first_owner = user.citizenid {USERS_COLLATE}
                ORDER BY phone.last_used DESC
                LIMIT 1
            )
        ) AS phoneNumber

    FROM players user

    LEFT JOIN lbtablet_mdt_profiles profile ON
        profile.profile_id = user.citizenid {USERS_COLLATE}
        AND profile.profile_type = 'player'
        AND profile.department = ?

    WHERE user.citizenid = ?
]]

Queries.Vehicles = {}
Queries.Vehicles.Table = "player_vehicles"
Queries.Vehicles.Select = {
    plate = "vehicle.plate",
    owner = "vehicle.citizenid",
    vehicle = "vehicle.vehicle",
    mods = "vehicle.mods",
    model = "vehicle.lbtablet_model",
}

Queries.Vehicles.BasicFetch = "SELECT vehicle, mods FROM player_vehicles WHERE plate = ?"
