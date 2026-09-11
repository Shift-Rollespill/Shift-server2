-- Orbit coordinates are evaluated around the target, never interpolated through the ped.
AppearanceCameraMath = {}
function AppearanceCameraMath.position(state, origin)
    local horizontal = math.cos(state.pitch) * state.distance
    local x = origin.x + state.x - math.sin(state.yaw) * horizontal
    local y = origin.y + state.y + math.cos(state.yaw) * horizontal
    local z = origin.z + state.z + math.sin(state.pitch) * state.distance
    -- A conservative full-height capsule keeps the camera outside clothing/body.
    local dx,dy=x-origin.x,y-origin.y
    local length=math.sqrt(dx*dx+dy*dy)
    if length < 0.62 then
        if length < 0.001 then dx,dy=-math.sin(state.yaw),math.cos(state.yaw) length=1 end
        x,y=origin.x+dx/length*0.62,origin.y+dy/length*0.62
    end
    return x,y,z
end
function AppearanceCameraMath.step(current,target,alpha)
    for _,key in ipairs({'x','y','z','pitch','distance'}) do current[key]=current[key]+(target[key]-current[key])*alpha end
    local angle=(target.yaw-current.yaw+math.pi)%(2*math.pi)-math.pi
    current.yaw=current.yaw+angle*alpha
end
