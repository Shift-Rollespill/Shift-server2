local function safeCall(fn, fallback)
    local ok, result = pcall(fn)
    return ok and result or fallback
end

RegisterNUICallback('getDirectory', function(data, cb)
    local result = safeCall(function()
        return lib.callback.await('shift-bykatalogen:getDirectory', false, data and data.query or '')
    end, { ok = false, people = {}, count = 0 })

    cb(result)
end)

RegisterNUICallback('addContact', function(data, cb)
    local result = safeCall(function()
        return lib.callback.await('shift-bykatalogen:addContact', false, data or {})
    end, { ok = false, msg = 'Kunne ikke legge til kontakt' })

    cb(result)
end)
