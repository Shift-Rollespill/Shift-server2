local bridgeResources = {
    { resource = "ND_Core", framework = "nd" },
    { resource = "ox_core", framework = "ox" },
    { resource = "es_extended", framework = "esx" },
    { resource = "qbx_core", framework = "qbx" },
    { resource = "qb-core", framework = "qb" }
}

local function getBridge()
    for i = 1, #bridgeResources do
        local bridge = bridgeResources[i]
        if GetResourceState(bridge.resource):find("start") then
            return ("bridge.%s.%s"):format(bridge.framework, lib.context)
        end
    end
    return ("bridge.standalone.%s"):format(lib.context)
end

Bridge = require(getBridge())
