if Config.Framework ~= "qbox" then
    return
end

while not QB do
    Wait(0)
end

---@param source number
function IsOnDuty(source)
    local qPlayer = QB.Functions.GetPlayer(tonumber(source))

    if qPlayer?.PlayerData?.job then
        return qPlayer.PlayerData.job.onduty
    end

    return true
end

---@param source number
---@return { name: string, label: string, grade: number, grade_label: string }
function GetJob(source)
    local qPlayer = QB.Functions.GetPlayer(tonumber(source))

    if not qPlayer then
        return {
            name = "unemployed",
            label = "Unemployed",
            grade = 0,
            grade_label = "Unemployed"
        }
    end

    local job = qPlayer.PlayerData.job

    return {
        name = job.name,
        label = job.label,
        grade = job.grade.level,
        grade_label = job.grade.name
    }
end

---@param jobs string | string[]
---@return { grades: { [string]: { grade: number, label: string }[] }, labels: { [string]: string } }
function GetJobGrades(jobs)
    if type(jobs) == "string" then
        jobs = { jobs }
    end

    local qbJobs = QB.Shared.Jobs
    local grades = {}
    local labels = {}

    for i = 1, #jobs do
        local job = jobs[i]
        local jobData = qbJobs[job]

        if not jobData then
            debugprint("Invalid job: " .. job)
            goto continue
        end

        grades[job] = {}
        labels[job] = jobData.label

        local amountGrades = 0

        for gradeLevel, gradeData in pairs(jobData.grades) do
            amountGrades += 1
            grades[job][amountGrades] = {
                grade = tonumber(gradeLevel),
                label = gradeData.name
            }
        end

        table.sort(grades[job], function(a, b)
            return a.grade < b.grade
        end)

        ::continue::
    end

    return {
        grades = grades,
        labels = labels
    }
end

---@param mdt string
function GetEmployees(mdt)
    local query = [[
        SELECT
            u.citizenid AS id,
            e.callsign,
            e.avatar,
            CONCAT(u.lbtablet_firstname, ' ', u.lbtablet_lastname) AS `name`,
            u.lbtablet_job_grade_level AS rank,
            u.lbtablet_job_name AS job
            {PHONE_SELECT}

        FROM players u

        LEFT JOIN lbtablet_mdt_employees e
            ON e.id = u.citizenid {COLLATE} AND e.department = ?

        {PHONE_JOIN}

        WHERE
            u.lbtablet_job_name IN (?)
    ]]

    if Config.LBPhone then
        local phoneConfig = GetPhoneConfig()

        query = query:gsub("{PHONE_SELECT}", ", p.phone_number AS phoneNumber")

        if phoneConfig?.Item?.Unique then
            query = query:gsub("{PHONE_JOIN}", "LEFT JOIN phone_last_phone p ON u.citizenid {COLLATE} = p.id")
        else
            query = query:gsub("{PHONE_JOIN}", "LEFT JOIN phone_phones p ON u.citizenid {COLLATE} = p.id")
        end
    elseif IFruitActive() then
        query = query:gsub("{PHONE_SELECT}", ", p.phone_number AS phoneNumber")
        query = query:gsub("{PHONE_JOIN}", IFruitPhoneJoin("p", "u.citizenid {COLLATE}"))
    else
        query = query:gsub("{PHONE_SELECT}", "")
        query = query:gsub("{PHONE_JOIN}", "")
    end

    query = query:gsub("{COLLATE}", UsersCollate)

    local employees = MySQL.query.await(query, { mdt, MDTs[mdt].jobsArray })

    for i = 1, #employees do
        employees[i].rank = tonumber(employees[i].rank)
    end

    return employees
end

---@param jobs { [string]: any }
---@return { source: number, name: string, rank: string, identifier: string }[]
function GetOnDutyEmployees(jobs)
    ---@type { source: number, name: string, rank: string, identifier: string }[]
    local employees = {}

    for job in pairs(jobs) do
        local _, playerSources = exports.qbx_core:GetDutyCountJob(job)

        for i = 1, #playerSources do
            local source = playerSources[i]
            local qPlayer = exports.qbx_core:GetPlayer(source)
            local playerData = qPlayer and qPlayer.PlayerData

            if playerData then
                employees[#employees+1] = {
                    source = playerData.source,
                    name = playerData.charinfo.firstname .. " " .. playerData.charinfo.lastname,
                    rank = playerData.job.grade.name,
                    identifier = playerData.citizenid
                }
            end
        end
    end

    return employees
end

---@param jobs string | string[]
---@return string[]
function GetIdentifiersWithJob(jobs)
    if type(jobs) == "string" then
        jobs = { jobs }
    end

    local identifiers = MySQL.query.await("SELECT citizenid FROM players WHERE lbtablet_job_name IN (?)", { jobs })
    local result = {}

    for i = 1, #identifiers do
        result[i] = identifiers[i].citizenid
    end

    return result
end

AddEventHandler("QBCore:Server:OnJobUpdate", function(source, job)
    Wait(0)
    TriggerEvent("lb-tablet:jobUpdated", source, job.name, IsOnDuty(source))
end)
