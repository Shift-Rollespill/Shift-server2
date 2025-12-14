local ScriptName = "estrp-kiiyar68robbery"

Version = {
    DB = "https://raw.githubusercontent.com/Crow3dits/VersionChecker/main/versioncheck.json",
    Loop = false,
    LoopTime = 1000
}

SetTimeout(1000, function()
    VersionCheck()
end)

local currentResource = GetCurrentResourceName()

-- Make NeedUpdate dynamic with resource name
NeedUpdate = "^2[" .. currentResource .. "]^7 Update: ^3There is a new update for this script."

VersionCheck = function()
    local ver = GetResourceMetadata(currentResource, "version", 0)

    PerformHttpRequest(Version.DB, function (err, data, headers)
        if err ~= 200 then
            print("^1[Version Check Error]^7 Could not fetch version file.")
            return
        end

        local versions = json.decode(data)

        for _, v in pairs(versions) do
            if v.script == ScriptName then
                if ver ~= v.version then
                    print(NeedUpdate .. ' ^2[New Version: ' .. v.version .. ']')

                    if v.updatenotes then
                        print("^3Update Notes:^7 " .. v.updatenotes)
                    end

                    while Version.Loop do 
                        print(NeedUpdate .. ' ^2[New Version: ' .. v.version .. ']')
                        if v.updatenotes then
                            print("^3Update Notes:^7 " .. v.updatenotes)
                        end
                        Citizen.Wait(Version.LoopTime)
                    end
                end
                break
            end
        end
    end)
end
