local layout, movie, signature, started, closingAt
RegisterNUICallback('appearance_instructional_layout',function(data,cb)
    if type(data)=='table' and type(data.labels)=='table' and #data.labels==8 and client.getConfig() then
        for _,label in ipairs(data.labels) do if type(label)~='string' or #label>80 then cb(0) return end end
        if not layout then started=GetGameTimer() end
        if data.closing and not closingAt then closingAt=GetGameTimer() end
        layout=data
    else layout=nil end
    cb(1)
end)
local function method(name,values)
    BeginScaleformMovieMethod(movie,name)
    for _,value in ipairs(values or {}) do
        if type(value)=='boolean' then ScaleformMovieMethodAddParamBool(value)
        elseif type(value)=='number' then ScaleformMovieMethodAddParamInt(value)
        else ScaleformMovieMethodAddParamPlayerNameString(value) end
    end
    EndScaleformMovieMethod()
end
CreateThread(function()
    while true do
        if layout and client.getConfig() then
            if not movie then movie=RequestScaleformMovieInstance('INSTRUCTIONAL_BUTTONS') end
            if HasScaleformMovieLoaded(movie) then
                local nextSignature=table.concat(layout.labels,'|')
                if signature~=nextSignature then
                    method('CLEAR_ALL')
                    method('TOGGLE_MOUSE_BUTTONS',{false})
                    BeginScaleformMovieMethod(movie,'SET_MAX_WIDTH')
                    ScaleformMovieMethodAddParamFloat(0.42)
                    EndScaleformMovieMethod()
                    local controls={348,238,241,237,172,201,202,37}
                    for i=8,1,-1 do
                        BeginScaleformMovieMethod(movie,'SET_DATA_SLOT')
                        ScaleformMovieMethodAddParamInt(8-i)
                        if i==5 then ScaleformMovieMethodAddParamInt(47)
                        else ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(0,controls[i],true)) end
                        ScaleformMovieMethodAddParamPlayerNameString(layout.labels[i])
                        EndScaleformMovieMethod()
                    end
                    method('SET_BACKGROUND_COLOUR',{8,11,8,166})
                    method('DRAW_INSTRUCTIONAL_BUTTONS',{0})
                    signature=nextSignature
                    SendNUIMessage({type='appearance_native_hints',ready=true})
                end
                local elapsed=math.min(1,(GetGameTimer()-(closingAt or started))/600)
                local offset=closingAt and elapsed^3 or (1-elapsed)^3
                DrawScaleformMovie(movie,0.5+offset,0.5,1.0,1.0,255,255,255,255,0)
            end
            Wait(0)
        else
            if movie then SetScaleformMovieAsNoLongerNeeded(movie) SendNUIMessage({type='appearance_native_hints',ready=false}) end
            layout,movie,signature,started,closingAt=nil,nil,nil,nil,nil
            Wait(100)
        end
    end
end)
